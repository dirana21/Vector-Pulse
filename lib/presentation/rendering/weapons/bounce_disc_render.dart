import 'package:flutter/material.dart';
import 'dart:math';

class BounceDiscRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    Color color, {
    bool evolved = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);

    
    canvas.rotate(time * 20.0);

    
    canvas.drawCircle(
      Offset.zero,
      evolved ? 24 : 18,
      Paint()
        ..color = color.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    
    canvas.drawCircle(
      Offset.zero,
      evolved ? 24 : 18,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    
    canvas.drawCircle(
      Offset.zero,
      evolved ? 19 : 14,
      Paint()..color = Colors.black87,
    );

    
    Paint bladePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 3; i++) {
      canvas.save();
      canvas.rotate(i * (2 * pi / 3));
      Path blade = Path();
      blade.moveTo(3, 0);
      blade.lineTo(evolved ? 22 : 16, evolved ? 11 : 8);
      blade.lineTo(evolved ? 22 : 16, evolved ? -11 : -8);
      blade.close();
      canvas.drawPath(blade, bladePaint);
      canvas.restore();
    }

    
    canvas.drawCircle(
      Offset.zero,
      4,
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );

    canvas.restore();
  }
}
