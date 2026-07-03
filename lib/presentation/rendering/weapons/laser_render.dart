import 'package:flutter/material.dart';

class LaserRender {
  static void drawEffect(
    Canvas canvas,
    Offset start,
    Offset end,
    double lifePercentage,
    Color color, {
    double width = 10.0,
  }) {
    double alpha = lifePercentage.clamp(0.0, 1.0);
    if (alpha <= 0) return;

    
    double thickness = width * alpha;

    
    Paint glowPaint = Paint()
      ..color = color.withValues(alpha: alpha * 0.8)
      ..strokeWidth = thickness * 2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    
    Paint corePaint = Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..strokeWidth = thickness * 0.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(start, end, glowPaint);
    canvas.drawLine(start, end, corePaint);

    
    canvas.drawCircle(
      start,
      15 * alpha,
      Paint()
        ..color = color.withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(
      start,
      5 * alpha,
      Paint()..color = Colors.white.withValues(alpha: alpha),
    );

    
    canvas.drawCircle(
      end,
      20 * alpha,
      Paint()
        ..color = color.withValues(alpha: alpha * 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      end,
      8 * alpha,
      Paint()..color = Colors.white.withValues(alpha: alpha),
    );
  }
}
