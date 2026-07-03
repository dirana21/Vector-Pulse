import 'package:flutter/material.dart';
import 'dart:math';

class DroneSummonRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    Color color, {
    bool evolved = false,
  }) {
    canvas.save();

    
    double hover = sin(time * 5.0) * 5.0;
    canvas.translate(center.dx, center.dy + hover);

    
    canvas.rotate(sin(time * 2.0) * 0.1);

    
    double thrusterGlow = 6 + sin(time * 20) * 2; 
    canvas.drawCircle(
      const Offset(-15, 0),
      thrusterGlow,
      Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    
    Path body = Path();
    body.moveTo(15, 0); 
    body.lineTo(5, 10); 
    body.lineTo(-15, 5); 
    body.lineTo(-15, -5); 
    body.lineTo(5, -10); 
    body.close();

    
    canvas.drawPath(body, Paint()..color = Colors.grey[800]!);
    
    canvas.drawPath(
      body,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    if (evolved) {
      canvas.drawCircle(
        const Offset(2, 0),
        18,
        Paint()
          ..color = color.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-4, -14, 13, 5),
        Paint()..color = Colors.orangeAccent,
      );
      canvas.drawRect(
        const Rect.fromLTWH(-4, 9, 13, 5),
        Paint()..color = Colors.orangeAccent,
      );
    }

    
    double eyeX = 5 + sin(time * 3) * 4;
    canvas.drawCircle(
      Offset(eyeX, 0),
      4,
      Paint()
        ..color = Colors.redAccent
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(Offset(eyeX, 0), 2, Paint()..color = Colors.white);

    canvas.restore();
  }
}
