import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';

class DeckIconBadge extends StatelessWidget {
  const DeckIconBadge({
    super.key,
    required this.iconKey,
    this.size = 42,
    this.accentColor,
  });

  final String iconKey;
  final double size;
  final Color? accentColor;

  static IconData resolveIcon(String key) {
    return switch (key) {
      'food' => Icons.restaurant_rounded,
      'hangout' => Icons.local_cafe_rounded,
      'watch' => Icons.movie_creation_outlined,
      'recharge' => Icons.bolt_rounded,
      'work' => Icons.work_outline_rounded,
      'travel' => Icons.explore_outlined,
      _ => Icons.style_outlined,
    };
  }

  static const List<({String key, String label})> selectableIcons = [
    (key: 'food', label: 'Kuliner'),
    (key: 'hangout', label: 'Hangout'),
    (key: 'watch', label: 'Tontonan'),
    (key: 'recharge', label: 'Santai'),
    (key: 'work', label: 'Kerja'),
    (key: 'travel', label: 'Jalan'),
    (key: 'layers', label: 'Umum'),
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final tint = accentColor ?? tokens.muted;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(VetoTokens.radiusSm),
        border: Border.all(color: tokens.border, width: 1.5),
      ),
      child: Icon(
        resolveIcon(iconKey),
        size: size * 0.52,
        color: tokens.ink,
      ),
    );
  }
}
