import 'package:flutter/material.dart';
import 'dart:math';

class BlackHoleRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    double radius,
    bool isSupernova,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-time * 2.0); 

    Color bhColor = isSupernova ? Colors.redAccent : Colors.deepPurpleAccent;

    
    canvas.drawCircle(
      Offset.zero,
      radius * 1.2,
      Paint()
        ..color = bhColor.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
    );

    
    Paint diskPaint = Paint()
      ..color = bhColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    for (int i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius * 0.9),
        i * 2 * pi / 3,
        pi / 2,
        false,
        diskPaint,
      );
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius * 0.6),
        (i * 2 * pi / 3) + time,
        pi / 1.5,
        false,
        diskPaint..strokeWidth = 2.0,
      );
    }

    
    canvas.drawCircle(Offset.zero, radius * 0.5, Paint()..color = Colors.black);
    
    canvas.drawCircle(
      Offset.zero,
      radius * 0.5,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    canvas.restore();
  }
}
