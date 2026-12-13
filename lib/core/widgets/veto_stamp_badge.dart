import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';

class VetoStampBadge extends StatelessWidget {
  const VetoStampBadge({
    super.key,
    required this.text,
    this.color,
    this.angleDegrees = -10,
    this.fontSize = 16,
  });

  final String text;
  final Color? color;
  final double angleDegrees;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final effectiveColor = color ?? tokens.coral;

    return Transform.rotate(
      angle: angleDegrees * math.pi / 180,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: effectiveColor.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(VetoTokens.radiusXs),
          border: Border.all(color: effectiveColor, width: 2.5),
        ),
        child: Text(
          text.toUpperCase(),
          style: tokens.monoCounter(
            color: effectiveColor,
            fontSize: fontSize,
          ).copyWith(letterSpacing: 2.0),
        ),
      ),
    );
  }
}
