import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_tokens.dart';

enum TactileButtonVariant { primary, secondary, winner, dark }

class TactilePressButton extends StatefulWidget {
  const TactilePressButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.variant = TactileButtonVariant.primary,
    this.minHeight = 56,
    this.expand = true,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onPressed;
  final TactileButtonVariant variant;
  final double minHeight;
  final bool expand;

  @override
  State<TactilePressButton> createState() => _TactilePressButtonState();
}

class _TactilePressButtonState extends State<TactilePressButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onPressed == null || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isEnabled = widget.onPressed != null;

    final (bgColor, fgColor, borderColor) = switch (widget.variant) {
      TactileButtonVariant.primary => (
          _isPressed ? tokens.coralPressed : tokens.coral,
          const Color(0xFFFFFDF8),
          tokens.border,
        ),
      TactileButtonVariant.secondary => (
          tokens.surface,
          tokens.ink,
          tokens.border,
        ),
      TactileButtonVariant.winner => (
          tokens.winnerAccent,
          tokens.winnerOnAccent,
          tokens.border,
        ),
      TactileButtonVariant.dark => (
          tokens.ink,
          tokens.canvas,
          tokens.border,
        ),
    };

    const double shadowOffsetY = 4;
    const double shadowOffsetX = 2;
    final translateX = (!disableAnimations && _isPressed) ? shadowOffsetX : 0.0;
    final translateY = (!disableAnimations && _isPressed) ? shadowOffsetY : 0.0;

    final content = AnimatedOpacity(
      duration: const Duration(milliseconds: 120),
      opacity: isEnabled ? 1 : 0.48,
      child: Padding(
        padding: const EdgeInsets.only(right: shadowOffsetX, bottom: shadowOffsetY),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Transform.translate(
                offset: const Offset(shadowOffsetX, shadowOffsetY),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.shadow,
                    borderRadius: BorderRadius.circular(VetoTokens.radiusMd),
                  ),
                ),
              ),
            ),
            AnimatedContainer(
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 80),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(translateX, translateY, 0),
              constraints: BoxConstraints(minHeight: widget.minHeight),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(VetoTokens.radiusMd),
                border: Border.all(color: borderColor, width: 1.75),
              ),
              child: Row(
                mainAxisSize:
                    widget.expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, color: fgColor, size: 22),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: widget.subtitle != null
                          ? CrossAxisAlignment.start
                          : CrossAxisAlignment.center,
                      children: [
                        Text(
                          widget.label,
                          textAlign: widget.subtitle != null
                              ? TextAlign.start
                              : TextAlign.center,
                          style: textTheme.labelLarge?.copyWith(
                            color: fgColor,
                            fontSize: 16,
                          ),
                        ),
                        if (widget.subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            widget.subtitle!,
                            style: textTheme.bodySmall?.copyWith(
                              color: fgColor.withValues(alpha: 0.86),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.subtitle == null
          ? widget.label
          : '${widget.label}, ${widget.subtitle}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: isEnabled ? (_) => _setPressed(true) : null,
        onTapUp: isEnabled ? (_) => _setPressed(false) : null,
        onTapCancel: isEnabled ? () => _setPressed(false) : null,
        onTap: isEnabled
            ? () {
                HapticFeedback.lightImpact();
                widget.onPressed?.call();
              }
            : null,
        child: widget.expand
            ? SizedBox(width: double.infinity, child: content)
            : content,
      ),
    );
  }
}
