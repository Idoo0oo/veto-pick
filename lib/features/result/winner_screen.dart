import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/models/decision_deck.dart';
import '../../core/models/decision_option.dart';
import '../../core/models/decision_record.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';
import '../../core/widgets/ticket_divider.dart';
import '../../core/widgets/veto_stamp_badge.dart';

class WinnerScreen extends StatefulWidget {
  const WinnerScreen({
    super.key,
    required this.deck,
    required this.winner,
    required this.mode,
    required this.eliminatedCount,
    required this.playerCount,
    required this.onPlayAgain,
  });

  final DecisionDeck deck;
  final DecisionOption winner;
  final DecisionMode mode;
  final int eliminatedCount;
  final int playerCount;
  final VoidCallback onPlayAgain;

  @override
  State<WinnerScreen> createState() => _WinnerScreenState();
}

class _WinnerScreenState extends State<WinnerScreen> {
  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();
  }

  Future<void> _copyShareSummary() async {
    final totalConsidered = widget.eliminatedCount + 1;
    final modeLine = widget.mode == DecisionMode.vetoGroup
        ? 'Veto Bareng (${widget.playerCount} orang)'
        : 'Pilih Sendiri';
    final shareText =
        'DEAL! Pemenang dari "${widget.deck.title}":\n'
        '→ ${widget.winner.title}\n'
        '(${widget.eliminatedCount} dari $totalConsidered opsi dicoret via $modeLine — VetoPick)';

    await Clipboard.setData(ClipboardData(text: shareText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hasil disalin — siap tempel ke WhatsApp atau chat!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final totalOptions = widget.eliminatedCount + 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'HASIL FINAL',
                    style: tokens.monoCounter(color: tokens.inkSecondary),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Kembali ke Beranda',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () =>
                        Navigator.of(context).popUntil((route) => route.isFirst),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const Spacer(),
              EditorialCard(
                radius: VetoTokens.radiusXl,
                padding: EdgeInsets.zero,
                hardShadow: true,
                borderWidth: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.winnerAccent,
                                  borderRadius: BorderRadius.circular(
                                    VetoTokens.radiusFull,
                                  ),
                                ),
                                child: Text(
                                  widget.mode.badge,
                                  style: tokens.monoBadge(
                                    color: tokens.winnerOnAccent,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              VetoStampBadge(
                                text: 'DEAL!',
                                color: tokens.winnerAccent,
                                angleDegrees: 8,
                                fontSize: 14,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            widget.deck.title.toUpperCase(),
                            style: tokens.monoBadge(color: tokens.inkSecondary),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.winner.title,
                            style: textTheme.displaySmall,
                          ),
                          if (widget.winner.note.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              widget.winner.note,
                              style: textTheme.bodyLarge?.copyWith(
                                color: tokens.inkSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const TicketDivider(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 22),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          _MetaPill(
                            text: '${widget.eliminatedCount}/$totalOptions DICORET',
                          ),
                          _MetaPill(text: widget.winner.budget.shortCode),
                          _MetaPill(text: widget.winner.timeSlot.shortCode),
                          _MetaPill(text: widget.winner.energy.shortCode),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Opsi ini otomatis masuk Smart Cooldown 3 hari biar nggak bosan.',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
              const Spacer(),
              TactilePressButton(
                label: 'Salin & Bagikan ke Chat',
                icon: Icons.share_rounded,
                variant: TactileButtonVariant.winner,
                onPressed: _copyShareSummary,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TactilePressButton(
                      label: 'Veto Ulang',
                      variant: TactileButtonVariant.secondary,
                      onPressed: widget.onPlayAgain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TactilePressButton(
                      label: 'Beranda',
                      variant: TactileButtonVariant.dark,
                      onPressed: () => Navigator.of(context)
                          .popUntil((route) => route.isFirst),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tokens.muted,
        borderRadius: BorderRadius.circular(VetoTokens.radiusSm),
      ),
      child: Text(
        text,
        style: tokens.monoBadge(color: tokens.ink, fontSize: 11),
      ),
    );
  }
}
