import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/controllers/deck_controller.dart';
import '../../core/models/decision_deck.dart';
import '../../core/models/decision_option.dart';
import '../../core/models/decision_record.dart';
import '../../core/widgets/editorial_card.dart';
import '../result/winner_screen.dart';
import 'bracket_engine.dart';
import 'solo_filter_screen.dart';

class BracketDuelScreen extends StatefulWidget {
  const BracketDuelScreen({
    super.key,
    required this.controller,
    required this.deck,
    required this.options,
  });

  final DeckController controller;
  final DecisionDeck deck;
  final List<DecisionOption> options;

  @override
  State<BracketDuelScreen> createState() => _BracketDuelScreenState();
}

class _BracketDuelScreenState extends State<BracketDuelScreen> {
  late final BracketEngine _engine;

  @override
  void initState() {
    super.initState();
    _engine = BracketEngine(options: widget.options);
  }

  Future<void> _pick(bool pickFirst) async {
    HapticFeedback.selectionClick();
    if (pickFirst) {
      _engine.pickFirst();
    } else {
      _engine.pickSecond();
    }

    if (_engine.isComplete && _engine.winner != null) {
      final winner = _engine.winner!;
      await widget.controller.recordDecision(
        deck: widget.deck,
        winner: winner,
        mode: DecisionMode.soloBracket,
        eliminatedCount: _engine.eliminatedCount,
        playerCount: 1,
      );
      if (!mounted) return;
      final refreshed =
          widget.controller.findDeck(widget.deck.id) ?? widget.deck;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => WinnerScreen(
            deck: refreshed,
            winner: winner,
            mode: DecisionMode.soloBracket,
            eliminatedCount: _engine.eliminatedCount,
            playerCount: 1,
            onPlayAgain: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => SoloFilterScreen(
                    controller: widget.controller,
                    deck: refreshed,
                  ),
                ),
              );
            },
          ),
        ),
      );
      return;
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final pair = _engine.currentPair;
    final duelNumber = (_engine.completedDuels + 1).clamp(1, _engine.totalDuels);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Kembali',
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TAP YANG LEBIH BIKIN PENGEN',
                          style: tokens.monoBadge(
                            color: tokens.coral,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          'DUEL $duelNumber/${_engine.totalDuels} • RONDE ${_engine.roundNumber}',
                          style: tokens.monoCounter(
                            color: tokens.inkSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(VetoTokens.radiusFull),
                child: LinearProgressIndicator(
                  value: _engine.progress,
                  minHeight: 8,
                  backgroundColor: tokens.muted,
                  valueColor: AlwaysStoppedAnimation<Color>(tokens.coral),
                ),
              ),
              const SizedBox(height: 18),
              if (pair != null)
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: _DuelOptionCard(
                          badge: 'OPSI A',
                          option: pair.first,
                          onTap: () => _pick(true),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Container(
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tokens.ink,
                            shape: BoxShape.circle,
                            border: Border.all(color: tokens.border, width: 1.5),
                          ),
                          child: Text(
                            'VS',
                            style: tokens.monoCounter(
                              color: tokens.canvas,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: _DuelOptionCard(
                          badge: 'OPSI B',
                          option: pair.second,
                          onTap: () => _pick(false),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: Center(
                    child: Text(
                      'Menyiapkan hasil...',
                      style: textTheme.bodyLarge,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DuelOptionCard extends StatelessWidget {
  const _DuelOptionCard({
    required this.badge,
    required this.option,
    required this.onTap,
  });

  final String badge;
  final DecisionOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: 'Pilih ${option.title}',
      child: EditorialCard(
        radius: VetoTokens.radiusLg,
        padding: const EdgeInsets.all(22),
        hardShadow: true,
        borderWidth: 2,
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Text(
                    badge,
                    style: tokens.monoBadge(color: tokens.coral, fontSize: 11),
                  ),
                  const Spacer(),
                  Text(
                    '${option.budget.shortCode} • ${option.timeSlot.shortCode}',
                    style: tokens.monoBadge(
                      color: tokens.inkSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                option.title,
                style: textTheme.headlineLarge,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (option.note.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  option.note,
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.inkSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
