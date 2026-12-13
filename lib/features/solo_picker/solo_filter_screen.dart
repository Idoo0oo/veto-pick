import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/controllers/deck_controller.dart';
import '../../core/models/decision_deck.dart';
import '../../core/models/decision_option.dart';
import '../../core/models/decision_record.dart';
import '../../core/widgets/context_chip.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';
import '../result/winner_screen.dart';
import 'bracket_duel_screen.dart';
import 'bracket_engine.dart';

class SoloFilterScreen extends StatefulWidget {
  const SoloFilterScreen({
    super.key,
    required this.controller,
    required this.deck,
  });

  final DeckController controller;
  final DecisionDeck deck;

  @override
  State<SoloFilterScreen> createState() => _SoloFilterScreenState();
}

class _SoloFilterScreenState extends State<SoloFilterScreen> {
  SoloFilterCriteria _criteria = const SoloFilterCriteria();

  Future<void> _launchWithMatches(List<DecisionOption> matches) async {
    if (matches.isEmpty) return;

    if (matches.length == 1) {
      final onlyWinner = matches.first;
      await widget.controller.recordDecision(
        deck: widget.deck,
        winner: onlyWinner,
        mode: DecisionMode.soloBracket,
        eliminatedCount: (widget.deck.options.length - 1).clamp(0, 999),
        playerCount: 1,
      );
      if (!mounted) return;
      final refreshed =
          widget.controller.findDeck(widget.deck.id) ?? widget.deck;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => WinnerScreen(
            deck: refreshed,
            winner: onlyWinner,
            mode: DecisionMode.soloBracket,
            eliminatedCount: (widget.deck.options.length - 1).clamp(0, 999),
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

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BracketDuelScreen(
          controller: widget.controller,
          deck: widget.deck,
          options: matches,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final filterResult = BracketEngine.filterOptions(widget.deck, _criteria);
    final matches = filterResult.matches;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Sendiri'),
        actions: [
          if (_criteria.hasAnyFilter)
            TextButton(
              onPressed: () =>
                  setState(() => _criteria = const SoloFilterCriteria()),
              child: Text(
                'Reset',
                style: textTheme.labelLarge?.copyWith(color: tokens.coral),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  Text(
                    widget.deck.title.toUpperCase(),
                    style: tokens.monoBadge(color: tokens.coral),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Sesuaikan sama kondisimu sekarang',
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Filter opsional — langsung gas kalau mau adu semua opsi.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 22),
                  _FilterSection(
                    title: 'Energi saat ini',
                    children: EnergyLevel.values.map((level) {
                      final selected = _criteria.energy == level;
                      return ContextChip(
                        label: level.label.toUpperCase(),
                        selected: selected,
                        onTap: () => setState(() {
                          _criteria = _criteria.copyWith(
                            energy: level,
                            clearEnergy: selected,
                          );
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  _FilterSection(
                    title: 'Budget nyaman',
                    children: BudgetTier.values.map((tier) {
                      final selected = _criteria.budget == tier;
                      return ContextChip(
                        label: '${tier.label.toUpperCase()} (${tier.shortCode})',
                        selected: selected,
                        activeColor: tokens.tagAmber,
                        onTap: () => setState(() {
                          _criteria = _criteria.copyWith(
                            budget: tier,
                            clearBudget: selected,
                          );
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  _FilterSection(
                    title: 'Waktu tersedia',
                    children: TimeSlot.values.map((slot) {
                      final selected = _criteria.timeSlot == slot;
                      return ContextChip(
                        label: slot.label.toUpperCase(),
                        selected: selected,
                        activeColor: tokens.tagCobalt,
                        onTap: () => setState(() {
                          _criteria = _criteria.copyWith(
                            timeSlot: slot,
                            clearTimeSlot: selected,
                          );
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  if (matches.isEmpty)
                    EditorialCard(
                      backgroundColor: tokens.muted,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Filter terlalu ketat — belum ada opsi yang pas.',
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Longgarkan salah satu filter atau reset untuk melihat semua opsi.',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 14),
                          TactilePressButton(
                            label: 'Longgarkan Semua Filter',
                            variant: TactileButtonVariant.secondary,
                            minHeight: 48,
                            onPressed: () => setState(
                              () => _criteria = const SoloFilterCriteria(
                                respectCooldown: false,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    EditorialCard(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.winnerAccent,
                              borderRadius: BorderRadius.circular(
                                VetoTokens.radiusSm,
                              ),
                            ),
                            child: Text(
                              '${matches.length}',
                              style: tokens.monoCounter(
                                color: tokens.winnerOnAccent,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  matches.length == 1
                                      ? 'Cuma 1 opsi yang paling pas!'
                                      : '${matches.length} opsi siap diadu cepat',
                                  style: textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  matches.length == 1
                                      ? matches.first.title
                                      : 'Hanya butuh ${matches.length - 1} tap di duel A vs B.',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: TactilePressButton(
                label: matches.length == 1
                    ? 'Langsung Pilih Ini'
                    : 'Mulai Duel Cepat (${matches.length} Opsi)',
                icon: Icons.bolt_rounded,
                onPressed: matches.isNotEmpty
                    ? () => _launchWithMatches(matches)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.titleSmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: children,
        ),
      ],
    );
  }
}
