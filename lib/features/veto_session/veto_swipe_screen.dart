import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/controllers/deck_controller.dart';
import '../../core/models/decision_deck.dart';
import '../../core/models/decision_option.dart';
import '../../core/models/decision_record.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';
import '../../core/widgets/veto_stamp_badge.dart';
import '../result/winner_screen.dart';
import 'pass_phone_overlay.dart';
import 'veto_engine.dart';

class VetoSwipeScreen extends StatefulWidget {
  const VetoSwipeScreen({
    super.key,
    required this.controller,
    required this.deck,
    required this.players,
    required this.respectCooldown,
  });

  final DeckController controller;
  final DecisionDeck deck;
  final List<String> players;
  final bool respectCooldown;

  @override
  State<VetoSwipeScreen> createState() => _VetoSwipeScreenState();
}

class _VetoSwipeScreenState extends State<VetoSwipeScreen> {
  late VetoEngine _engine;
  double _dragOffsetX = 0;
  bool _isAnimatingOut = false;

  @override
  void initState() {
    super.initState();
    _initEngine();
  }

  void _initEngine() {
    final options = widget.deck.eligibleOptions(
      respectCooldown: widget.respectCooldown,
    );
    _engine = VetoEngine(
      options: options,
      players: widget.players,
    );
    _dragOffsetX = 0;
    _isAnimatingOut = false;
  }

  Future<bool> _confirmExit() async {
    if (_engine.isComplete) return true;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Keluar dari sesi Veto?'),
          content: const Text(
            'Progres eliminasi ronde ini akan direset kalau kamu keluar sekarang.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Lanjut Main'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
    return shouldLeave ?? false;
  }

  Future<void> _handleVeto() async {
    if (_isAnimatingOut || _engine.isComplete) return;
    HapticFeedback.mediumImpact();

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (!disableAnimations) {
      setState(() {
        _isAnimatingOut = true;
        _dragOffsetX = -MediaQuery.sizeOf(context).width * 0.9;
      });
      await Future<void>.delayed(const Duration(milliseconds: 190));
    }

    if (!mounted) return;
    _engine.vetoCurrentCard();

    if (_engine.isComplete && _engine.winner != null) {
      final winner = _engine.winner!;
      await widget.controller.recordDecision(
        deck: widget.deck,
        winner: winner,
        mode: DecisionMode.vetoGroup,
        eliminatedCount: _engine.eliminatedCount,
        playerCount: widget.players.length,
      );
      if (!mounted) return;
      final refreshedDeck =
          widget.controller.findDeck(widget.deck.id) ?? widget.deck;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => WinnerScreen(
            deck: refreshedDeck,
            winner: winner,
            mode: DecisionMode.vetoGroup,
            eliminatedCount: _engine.eliminatedCount,
            playerCount: widget.players.length,
            onPlayAgain: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => VetoSwipeScreen(
                    controller: widget.controller,
                    deck: refreshedDeck,
                    players: widget.players,
                    respectCooldown: widget.respectCooldown,
                  ),
                ),
              );
            },
          ),
        ),
      );
      return;
    }

    setState(() {
      _dragOffsetX = 0;
      _isAnimatingOut = false;
    });
  }

  void _handleSkip() {
    if (_isAnimatingOut || _engine.isComplete) return;
    HapticFeedback.selectionClick();
    setState(() {
      _engine.skipCurrentCard();
      _dragOffsetX = 0;
    });
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (_isAnimatingOut) return;
    setState(() {
      _dragOffsetX = (_dragOffsetX + details.delta.dx).clamp(-260.0, 90.0);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (_isAnimatingOut) return;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final vetoThreshold = screenWidth * 0.30;
    final velocity = details.primaryVelocity ?? 0;

    if (_dragOffsetX <= -vetoThreshold || velocity < -650) {
      _handleVeto();
    } else if (_dragOffsetX >= 65 || velocity > 650) {
      _handleSkip();
    } else {
      setState(() => _dragOffsetX = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        final canExit = await _confirmExit();
        if (canExit && mounted) {
          navigator.pop();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _VetoTopBar(
                deckTitle: widget.deck.title,
                roundNumber: _engine.roundNumber,
                remainingCount: _engine.remainingCount,
                onClose: () async {
                  final navigator = Navigator.of(context);
                  if (await _confirmExit() && mounted) {
                    navigator.pop();
                  }
                },
              ),
              Expanded(
                child: _engine.needsHandover
                    ? PassPhoneOverlay(
                        playerName: _engine.currentPlayerName,
                        roundNumber: _engine.roundNumber,
                        remainingCount: _engine.remainingCount,
                        onReady: () => setState(_engine.acknowledgeHandover),
                      )
                    : _buildArena(context, tokens),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArena(BuildContext context, VetoTokens tokens) {
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final current = _engine.currentCard;
    final next = _engine.nextCard;
    final vetoProgress = (-_dragOffsetX / 110).clamp(0.0, 1.0);
    final rotationRadians =
        disableAnimations ? 0.0 : (_dragOffsetX / 1600).clamp(-0.16, 0.08);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: tokens.coral,
                  borderRadius: BorderRadius.circular(VetoTokens.radiusFull),
                ),
                child: Text(
                  'GILIRAN ${_engine.currentPlayerName.toUpperCase()}',
                  style: tokens.monoBadge(
                    color: const Color(0xFFFFFDF8),
                    fontSize: 11,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'GESER KIRI = CORET',
                style: tokens.monoBadge(
                  color: tokens.inkSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            // Safe 24px horizontal padding keeps swipe away from system edge-back zone.
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Stack(
              alignment: Alignment.center,
              children: [
                if (next != null)
                  Transform.translate(
                    offset: const Offset(0, 14),
                    child: Transform.scale(
                      scale: 0.94,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: 0.72,
                          child: _OptionDeckCard(option: next),
                        ),
                      ),
                    ),
                  ),
                RepaintBoundary(
                  child: GestureDetector(
                    onHorizontalDragUpdate: _onHorizontalDragUpdate,
                    onHorizontalDragEnd: _onHorizontalDragEnd,
                    child: AnimatedContainer(
                      duration: _dragOffsetX == 0 || _isAnimatingOut
                          ? (disableAnimations
                              ? Duration.zero
                              : const Duration(milliseconds: 180))
                          : Duration.zero,
                      curve: Curves.easeOutBack,
                      transform: Matrix4.identity()
                        ..translateByDouble(_dragOffsetX, 0, 0, 1)
                        ..rotateZ(rotationRadians),
                      transformAlignment: Alignment.center,
                      child: Stack(
                        children: [
                          _OptionDeckCard(
                            option: current,
                            isHighlighted: vetoProgress > 0.35,
                          ),
                          if (vetoProgress > 0.1)
                            Positioned(
                              top: 24,
                              right: 22,
                              child: Opacity(
                                opacity: vetoProgress,
                                child: const VetoStampBadge(
                                  text: 'VETOED',
                                  angleDegrees: -12,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            children: [
              Text(
                'Coret 1 opsi yang paling nggak kamu mau, atau simpan dulu buat lihat kartu lain.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TactilePressButton(
                      label: 'Coret Ini',
                      icon: Icons.close_rounded,
                      variant: TactileButtonVariant.primary,
                      onPressed: _handleVeto,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TactilePressButton(
                      label: 'Lihat Lain',
                      icon: Icons.redo_rounded,
                      variant: TactileButtonVariant.secondary,
                      onPressed: _engine.remainingCount > 1 ? _handleSkip : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _VetoTopBar extends StatelessWidget {
  const _VetoTopBar({
    required this.deckTitle,
    required this.roundNumber,
    required this.remainingCount,
    required this.onClose,
  });

  final String deckTitle;
  final int roundNumber;
  final int remainingCount;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 6),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Keluar sesi',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: onClose,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deckTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                Text(
                  'RND $roundNumber • SISA $remainingCount OPSI',
                  style: tokens.monoBadge(
                    color: tokens.inkSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionDeckCard extends StatelessWidget {
  const _OptionDeckCard({
    required this.option,
    this.isHighlighted = false,
  });

  final DecisionOption option;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return EditorialCard(
      radius: VetoTokens.radiusXl,
      padding: const EdgeInsets.all(24),
      hardShadow: true,
      borderWidth: 2,
      borderColor: isHighlighted ? tokens.coral : tokens.border,
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _TagChip(
                  label: option.budget.label.toUpperCase(),
                  color: tokens.tagAmber,
                ),
                _TagChip(
                  label: option.timeSlot.shortCode,
                  color: tokens.tagCobalt,
                ),
                _TagChip(
                  label: option.energy.label.toUpperCase(),
                  color: tokens.inkSecondary,
                ),
              ],
            ),
            const Spacer(),
            Text(
              option.title,
              style: textTheme.displaySmall,
            ),
            if (option.note.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                option.note,
                style: textTheme.bodyLarge?.copyWith(
                  color: tokens.inkSecondary,
                ),
              ),
            ],
            const Spacer(),
            Divider(color: tokens.border.withValues(alpha: 0.16)),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.swipe_left_rounded, size: 18, color: tokens.coral),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Geser kiri untuk coret dari daftar',
                    style: textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(VetoTokens.radiusFull),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1.2),
      ),
      child: Text(
        label,
        style: tokens.monoBadge(color: color, fontSize: 11),
      ),
    );
  }
}
