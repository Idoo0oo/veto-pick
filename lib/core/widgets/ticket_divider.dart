import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';

class TicketDivider extends StatelessWidget {
  const TicketDivider({
    super.key,
    this.notchColor,
    this.dashColor,
  });

  final Color? notchColor;
  final Color? dashColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final effectiveNotch = notchColor ?? tokens.canvas;
    final effectiveDash = dashColor ?? tokens.border.withValues(alpha: 0.35);

    return SizedBox(
      height: 24,
      width: double.infinity,
      child: CustomPaint(
        painter: _TicketDividerPainter(
          notchColor: effectiveNotch,
          dashColor: effectiveDash,
          borderColor: tokens.border,
        ),
      ),
    );
  }
}

class _TicketDividerPainter extends CustomPainter {
  const _TicketDividerPainter({
    required this.notchColor,
    required this.dashColor,
    required this.borderColor,
  });

  final Color notchColor;
  final Color dashColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    const notchRadius = 10.0;

    final dashPaint = Paint()
      ..color = dashColor
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    const dashWidth = 6.0;
    const dashGap = 6.0;
    var startX = notchRadius + 8;
    final endX = size.width - notchRadius - 8;

    while (startX < endX) {
      final segmentEnd = (startX + dashWidth).clamp(0.0, endX);
      canvas.drawLine(
        Offset(startX, centerY),
        Offset(segmentEnd, centerY),
        dashPaint,
      );
      startX += dashWidth + dashGap;
    }

    final notchPaint = Paint()..color = notchColor;
    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final leftCenter = Offset(0, centerY);
    final rightCenter = Offset(size.width, centerY);

    canvas.drawCircle(leftCenter, notchRadius, notchPaint);
    canvas.drawCircle(rightCenter, notchRadius, notchPaint);
    canvas.drawArc(
      Rect.fromCircle(center: leftCenter, radius: notchRadius),
      -1.57,
      3.14,
      false,
      strokePaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: rightCenter, radius: notchRadius),
      1.57,
      3.14,
      false,
      strokePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TicketDividerPainter oldDelegate) {
    return notchColor != oldDelegate.notchColor ||
        dashColor != oldDelegate.dashColor ||
        borderColor != oldDelegate.borderColor;
  }
}
