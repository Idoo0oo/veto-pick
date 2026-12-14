import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';

class ResponsiveAppFrame extends StatelessWidget {
  const ResponsiveAppFrame({
    super.key,
    required this.child,
    this.maxWidth = 480,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    if (screenWidth <= maxWidth + 40) {
      return child;
    }

    final tokens = context.tokens;
    return ColoredBox(
      color: tokens.muted,
      child: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          decoration: BoxDecoration(
            color: tokens.canvas,
            border: Border.symmetric(
              vertical: BorderSide(
                color: tokens.border.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
