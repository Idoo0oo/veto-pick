import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/controllers/deck_controller.dart';
import '../../core/widgets/editorial_card.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final DeckController controller;

  String _formatTimestamp(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month • $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final records = controller.history;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat & Cooldown'),
            actions: [
              if (records.isNotEmpty)
                TextButton(
                  onPressed: () async {
                    await controller.resetAllCooldowns();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Semua Smart Cooldown telah direset.'),
                      ),
                    );
                  },
                  child: Text(
                    'Reset Cooldown',
                    style: textTheme.labelLarge?.copyWith(color: tokens.coral),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            child: records.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: EditorialCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.history_rounded,
                              size: 40,
                              color: tokens.inkSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Belum ada keputusan tercatat',
                              style: textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Hasil Veto Bareng dan Pilih Sendiri bakal muncul di sini otomatis beserta status Smart Cooldown-nya.',
                              style: textTheme.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                    itemCount: records.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final record = records[index];
                      final deck = controller.findDeck(record.deckId);
                      final matchingOption = deck?.options
                          .where((o) => o.id == record.optionId)
                          .firstOrNull;
                      final cooldownDays =
                          matchingOption?.remainingCooldownDays() ?? 0;

                      return EditorialCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.muted,
                                    borderRadius: BorderRadius.circular(
                                      VetoTokens.radiusSm,
                                    ),
                                  ),
                                  child: Text(
                                    record.mode.badge,
                                    style: tokens.monoBadge(fontSize: 10),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _formatTimestamp(record.decidedAt),
                                  style: tokens.monoBadge(
                                    color: tokens.inkSecondary,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              record.optionTitle,
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${record.deckTitle} • ${record.eliminatedCount} opsi dicoret',
                              style: textTheme.bodySmall,
                            ),
                            if (cooldownDays > 0) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Text(
                                    'COOLDOWN ${cooldownDays}H LAGI',
                                    style: tokens.monoBadge(
                                      color: tokens.tagAmber,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const Spacer(),
                                  TextButton(
                                    onPressed: () =>
                                        controller.clearOptionCooldown(
                                      record.deckId,
                                      record.optionId,
                                    ),
                                    child: const Text('Buka Sekarang'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}
