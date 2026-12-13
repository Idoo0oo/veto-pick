import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/models/decision_deck.dart';
import '../../core/widgets/context_chip.dart';
import '../../core/widgets/tactile_press_button.dart';

class VetoSetupConfig {
  const VetoSetupConfig({
    required this.players,
    required this.respectCooldown,
  });

  final List<String> players;
  final bool respectCooldown;
}

class VetoSetupSheet extends StatefulWidget {
  const VetoSetupSheet({super.key, required this.deck});

  final DecisionDeck deck;

  static Future<VetoSetupConfig?> show(
    BuildContext context, {
    required DecisionDeck deck,
  }) {
    return showModalBottomSheet<VetoSetupConfig>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VetoSetupSheet(deck: deck),
    );
  }

  @override
  State<VetoSetupSheet> createState() => _VetoSetupSheetState();
}

class _VetoSetupSheetState extends State<VetoSetupSheet> {
  int _playerCount = 2;
  bool _respectCooldown = true;
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      4,
      (index) => TextEditingController(text: 'Pemain ${index + 1}'),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _startSession() {
    final players = List.generate(_playerCount, (index) {
      final raw = _controllers[index].text.trim();
      return raw.isEmpty ? 'Pemain ${index + 1}' : raw;
    });
    Navigator.of(context).pop(
      VetoSetupConfig(
        players: players,
        respectCooldown: _respectCooldown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final eligibleCount = widget.deck
        .eligibleOptions(respectCooldown: _respectCooldown)
        .length;
    final cooldownCount = widget.deck.cooldownCount();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: tokens.canvas,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(VetoTokens.radiusXl),
          ),
          border: Border(
            top: BorderSide(color: tokens.border, width: 2),
            left: BorderSide(color: tokens.border, width: 2),
            right: BorderSide(color: tokens.border, width: 2),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: tokens.border.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(VetoTokens.radiusFull),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'PASS-THE-PHONE VETO',
                  style: tokens.monoBadge(color: tokens.coral),
                ),
                const SizedBox(height: 4),
                Text(widget.deck.title, style: textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  '$eligibleCount opsi siap diadu. Tiap giliran coret 1 yang paling nggak mau.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                Text('Berapa orang yang ikut?', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [2, 3, 4].map((count) {
                    return ContextChip(
                      label: '$count ORANG',
                      selected: _playerCount == count,
                      onTap: () => setState(() => _playerCount = count),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Text('Nama singkat (opsional)', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _playerCount,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 52,
                  ),
                  itemBuilder: (context, index) {
                    return TextField(
                      controller: _controllers[index],
                      textInputAction: index == _playerCount - 1
                          ? TextInputAction.done
                          : TextInputAction.next,
                      decoration: InputDecoration(
                        hintText: 'Pemain ${index + 1}',
                        isDense: true,
                      ),
                    );
                  },
                ),
                if (cooldownCount > 0) ...[
                  const SizedBox(height: 14),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Aktifkan Smart Cooldown',
                      style: textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      'Sembunyikan $cooldownCount opsi yang baru menang',
                      style: textTheme.bodySmall,
                    ),
                    value: _respectCooldown,
                    onChanged: (value) =>
                        setState(() => _respectCooldown = value),
                  ),
                ],
                const SizedBox(height: 20),
                TactilePressButton(
                  label: 'Mulai Veto Sekarang',
                  icon: Icons.play_arrow_rounded,
                  onPressed: widget.deck.options.length >= 2
                      ? _startSession
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
