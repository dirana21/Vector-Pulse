import 'package:flutter/material.dart';
import 'dart:math';

class AuraRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    double r,
    bool isZero,
    Color color,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);

    
    double pulse = 1.0 + sin(time * 5.0) * 0.05;
    canvas.scale(pulse);

    
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = color.withValues(alpha: 0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
    );

    if (isZero) {
      
      canvas.rotate(time * 1.0);
      Path ice = Path();
      for (int i = 0; i < 12; i++) {
        double a = i * (pi / 6);
        double dist = i % 2 == 0 ? r : r * 0.8; 
        if (i == 0) {
          ice.moveTo(cos(a) * dist, sin(a) * dist);
        } else {
          ice.lineTo(cos(a) * dist, sin(a) * dist);
        }
      }
      ice.close();
      canvas.drawPath(
        ice,
        Paint()
          ..color = color.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

      
      canvas.rotate(-time * 2.0);
      for (int i = 0; i < 6; i++) {
        canvas.rotate(pi / 3);
        canvas.drawLine(
          const Offset(0, 0),
          Offset(r * 0.6, 0),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.5)
            ..strokeWidth = 2,
        );
        canvas.drawCircle(Offset(r * 0.6, 0), 3, Paint()..color = Colors.white);
      }
    } else {
      
      canvas.rotate(time * 2.0);
      Paint arc = Paint()
        ..color = color.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 4; i++) {
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: r * 0.9),
          i * pi / 2,
          pi / 3,
          false,
          arc,
        );
      }
      canvas.rotate(
        -time * 4.0,
      ); 
      for (int i = 0; i < 6; i++) {
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: r * 0.75),
          i * pi / 3,
          pi / 6,
          false,
          arc
            ..strokeWidth = 2
            ..color = Colors.white.withValues(alpha: 0.7),
        );
      }
    }
    canvas.restore();
  }
}
