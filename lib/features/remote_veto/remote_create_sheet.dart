import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';
import '../../core/models/decision_deck.dart';
import '../../core/widgets/context_chip.dart';
import '../../core/widgets/tactile_press_button.dart';
import 'remote_veto_resolver.dart';

class RemoteCreateConfig {
  const RemoteCreateConfig({
    required this.hostName,
    required this.maxVetoesPerUser,
    required this.respectCooldown,
  });

  final String hostName;
  final int maxVetoesPerUser;
  final bool respectCooldown;
}

class RemoteCreateSheet extends StatefulWidget {
  const RemoteCreateSheet({super.key, required this.deck});

  final DecisionDeck deck;

  static Future<RemoteCreateConfig?> show(
    BuildContext context, {
    required DecisionDeck deck,
  }) {
    return showModalBottomSheet<RemoteCreateConfig>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RemoteCreateSheet(deck: deck),
    );
  }

  @override
  State<RemoteCreateSheet> createState() => _RemoteCreateSheetState();
}

class _RemoteCreateSheetState extends State<RemoteCreateSheet> {
  final TextEditingController _hostController = TextEditingController(
    text: 'Host',
  );
  bool _respectCooldown = true;
  late int _maxVetoes;

  @override
  void initState() {
    super.initState();
    final initialEligible = widget.deck.eligibleOptions(respectCooldown: true);
    _maxVetoes = RemoteVetoResolver.recommendedVetoBudget(
      initialEligible.length,
    );
  }

  @override
  void dispose() {
    _hostController.dispose();
    super.dispose();
  }

  void _confirm() {
    Navigator.of(context).pop(
      RemoteCreateConfig(
        hostName: _hostController.text.trim().isEmpty
            ? 'Host'
            : _hostController.text.trim(),
        maxVetoesPerUser: _maxVetoes,
        respectCooldown: _respectCooldown,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final eligible = widget.deck.eligibleOptions(
      respectCooldown: _respectCooldown,
    );
    final maxAllowed = (eligible.length - 1).clamp(1, 3);
    if (_maxVetoes > maxAllowed) {
      _maxVetoes = maxAllowed;
    }
    final cooldownCount = widget.deck.cooldownCount();
    final budgetChoices = [for (var i = 1; i <= maxAllowed; i++) i];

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
                  'VETO REMOTE • 1 LINK WA',
                  style: tokens.monoBadge(color: tokens.coral),
                ),
                const SizedBox(height: 4),
                Text(widget.deck.title, style: textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  '${eligible.length} opsi siap diadu. Teman di Android & iPhone cukup buka link di browser — tanpa install & tanpa login.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 18),
                Text('Nama kamu (Host)', style: textTheme.titleSmall),
                const SizedBox(height: 8),
                TextField(
                  controller: _hostController,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 30,
                  decoration: const InputDecoration(
                    hintText: 'Mis. Dimas',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 16),
                Text('Kuota coret rahasia per orang', style: textTheme.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: budgetChoices.map((count) {
                    return ContextChip(
                      label: 'MAKS $count CORET',
                      selected: _maxVetoes == count,
                      onTap: () => setState(() => _maxVetoes = count),
                    );
                  }).toList(),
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
                  label: 'Buat Room & Dapatkan Link',
                  icon: Icons.link_rounded,
                  onPressed: eligible.length >= 2 ? _confirm : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
