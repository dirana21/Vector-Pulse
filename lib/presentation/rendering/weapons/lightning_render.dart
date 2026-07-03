import 'package:flutter/material.dart';
import 'dart:math';

class LightningRender {
  static void drawEffect(
    Canvas canvas,
    Offset start,
    Offset end,
    double time,
    Color color,
    double width,
    double lifePercentage,
  ) {
    double alpha = lifePercentage.clamp(0.0, 1.0);
    if (alpha <= 0) return;

    
    Paint glowPaint = Paint()
      ..color = color.withValues(alpha: alpha * 0.7)
      ..strokeWidth = width * 4.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    
    Paint corePaint = Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    Path path = Path();
    path.moveTo(start.dx, start.dy);

    int segments = 6;
    Offset dir = end - start;
    double len = dir.distance;

    if (len > 0) {
      Offset normal = Offset(-dir.dy / len, dir.dx / len);
      for (int i = 1; i < segments; i++) {
        double t = i / segments;
        Offset base = start + dir * t;
        
        final noise =
            sin(
              start.dx * 0.071 +
                  start.dy * 0.047 +
                  end.dx * 0.033 +
                  end.dy * 0.059 +
                  time * 43.0 +
                  i * 12.9898,
            ) *
            cos(time * 29.0 + i * 4.1414);
        double jitter = noise * 22.0;
        path.lineTo(base.dx + normal.dx * jitter, base.dy + normal.dy * jitter);
      }
    }
    path.lineTo(end.dx, end.dy);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, corePaint);

    
    canvas.drawCircle(
      start,
      width * 2,
      Paint()..color = Colors.white.withValues(alpha: alpha),
    );
    canvas.drawCircle(
      end,
      width * 3,
      Paint()
        ..color = color.withValues(alpha: alpha)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
  }
}
