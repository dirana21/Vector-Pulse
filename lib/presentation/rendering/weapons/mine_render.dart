import 'package:flutter/material.dart';
import 'dart:math';

class MineRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    Color color, {
    bool evolved = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);

    
    double pulse = (sin(time * 4) + 1) / 2;
    canvas.drawCircle(
      Offset.zero,
      evolved ? 55 : 35,
      Paint()
        ..color = color.withValues(alpha: pulse * 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    
    canvas.rotate(time * 2.0);
    Paint ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 12),
      0,
      pi / 2,
      false,
      ringPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 12),
      pi,
      pi / 2,
      false,
      ringPaint,
    );

    
    canvas.drawCircle(Offset.zero, 9, Paint()..color = Colors.grey[900]!);

    
    bool isBlinking = (time * 10) % 2 < 1;
    Color blinkColor = isBlinking
        ? (evolved ? Colors.white : Colors.redAccent)
        : color.withValues(alpha: 0.55);
    canvas.drawCircle(
      Offset.zero,
      4,
      Paint()
        ..color = blinkColor
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(Offset.zero, 2, Paint()..color = Colors.white);

    canvas.restore();
  }
}
