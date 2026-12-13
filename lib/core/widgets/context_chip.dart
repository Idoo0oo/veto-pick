import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_tokens.dart';

class ContextChip extends StatelessWidget {
  const ContextChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.activeColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final fillColor = selected
        ? (activeColor ?? tokens.ink)
        : tokens.surface;
    final textColor = selected
        ? (activeColor != null ? const Color(0xFFFFFDF8) : tokens.canvas)
        : tokens.ink;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(VetoTokens.radiusFull),
            border: Border.all(
              color: selected ? fillColor : tokens.border,
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: textColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: tokens.monoBadge(color: textColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
