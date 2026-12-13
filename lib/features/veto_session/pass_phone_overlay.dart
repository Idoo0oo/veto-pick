import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/widgets/editorial_card.dart';
import '../../core/widgets/tactile_press_button.dart';
import '../../core/widgets/ticket_divider.dart';

class PassPhoneOverlay extends StatelessWidget {
  const PassPhoneOverlay({
    super.key,
    required this.playerName,
    required this.roundNumber,
    required this.remainingCount,
    required this.onReady,
  });

  final String playerName;
  final int roundNumber;
  final int remainingCount;
  final VoidCallback onReady;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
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
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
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
                              color: tokens.ink,
                              borderRadius: BorderRadius.circular(
                                VetoTokens.radiusFull,
                              ),
                            ),
                            child: Text(
                              'RONDE $roundNumber',
                              style: tokens.monoBadge(
                                color: tokens.canvas,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '$remainingCount OPSI TERSISA',
                            style: tokens.monoBadge(color: tokens.inkSecondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        'SERAHKAN HP KE',
                        style: tokens.monoBadge(color: tokens.coral),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        playerName,
                        style: textTheme.displaySmall,
                      ),
                    ],
                  ),
                ),
                const TicketDivider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Row(
                    children: [
                      Icon(
                        Icons.visibility_off_outlined,
                        color: tokens.inkSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Kartu disembunyikan supaya pemain lain tidak ikut mengintip pilihan coretanmu.',
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          TactilePressButton(
            label: 'Saya $playerName — Buka Kartu',
            icon: Icons.lock_open_rounded,
            variant: TactileButtonVariant.primary,
            onPressed: onReady,
          ),
        ],
      ),
    );
  }
}
