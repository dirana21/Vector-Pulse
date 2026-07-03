import 'package:flutter/material.dart';

class PulseRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double radius,
    double maxRadius,
    bool isSuperPulse,
    Color color,
  ) {
    double progress = radius / maxRadius;
    double alpha = (1.0 - progress).clamp(0.0, 1.0);

    
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: alpha * 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSuperPulse ? 25.0 : 15.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    
    canvas.drawCircle(
      center,
      radius * 0.9,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSuperPulse ? 4.0 : 2.0,
    );

    
    if (progress < 0.3) {
      canvas.drawCircle(
        center,
        maxRadius * 0.2,
        Paint()
          ..color = color.withValues(alpha: (0.3 - progress) * 2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
      );
    }
  }
}
