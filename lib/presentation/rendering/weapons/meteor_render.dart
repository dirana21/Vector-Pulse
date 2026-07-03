import 'package:flutter/material.dart';
import 'dart:math';

class MeteorRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    Color color, {
    bool evolved = false,
  }) {
    
    double mt = time % 1.5;
    double dropY = -200 + mt * 400;
    double alpha = mt > 1.3 ? (1.5 - mt) * 5 : 1.0; 

    canvas.save();
    canvas.translate(center.dx, center.dy + dropY);

    
    Path tail = Path();
    tail.moveTo(0, 10);
    tail.lineTo(-25, -80);
    tail.lineTo(25, -80);
    tail.close();

    canvas.drawPath(
      tail,
      Paint()
        ..color = Colors.orangeAccent.withValues(alpha: alpha * 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
    );

    
    canvas.drawCircle(
      Offset.zero,
      evolved ? 30 : 22,
      Paint()..color = Colors.red[900]!.withValues(alpha: alpha),
    );
    canvas.drawCircle(
      const Offset(-3, 3),
      evolved ? 23 : 16,
      Paint()..color = Colors.deepOrange.withValues(alpha: alpha),
    );
    canvas.drawCircle(
      const Offset(-5, 5),
      evolved ? 12 : 8,
      Paint()..color = Colors.yellowAccent.withValues(alpha: alpha),
    );

    
    for (int i = 0; i < 3; i++) {
      double sparkY = -30.0 - sin(time * 20 + i) * 20;
      double sparkX = cos(time * 15 + i) * 20;
      canvas.drawCircle(
        Offset(sparkX, sparkY),
        3,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }

    canvas.restore();
  }
}
