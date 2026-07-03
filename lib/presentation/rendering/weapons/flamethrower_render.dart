import 'package:flutter/material.dart';
import 'dart:math';

class FlamethrowerRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    Color color, {
    double rangeMult = 1.0,
    bool evolved = false,
    double angle = 0.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle + sin(time * 8) * 0.025);

    
    for (int i = 0; i < 6; i++) {
      double progress = (time * 15 + i * 0.2) % 1.0;
      double size = (10 + progress * 40) * (evolved ? 1.25 : 1.0);
      double distance = progress * (evolved ? 250 : 170) * rangeMult;

      
      double wobble = sin(progress * pi * 4 + i) * 15;

      Color flameColor = Color.lerp(
        Colors.yellowAccent,
        Colors.deepOrange,
        progress,
      )!;
      double alpha = (1.0 - progress).clamp(0.0, 1.0);

      canvas.drawCircle(
        Offset(distance, wobble),
        size,
        Paint()
          ..color = flameColor.withValues(alpha: alpha * 0.6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );

      
      canvas.drawCircle(
        Offset(distance, wobble),
        size * 0.5,
        Paint()..color = Colors.white.withValues(alpha: alpha * 0.8),
      );
    }
    canvas.restore();
  }
}
