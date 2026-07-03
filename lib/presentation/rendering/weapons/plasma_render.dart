import 'package:flutter/material.dart';

class PlasmaRender {
  static void drawEffect(
    Canvas canvas,
    Offset position,
    double angle,
    Color color,
  ) {
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle);

    
    Path tail = Path();
    tail.moveTo(10, 0);
    tail.lineTo(-30, -10);
    tail.quadraticBezierTo(-15, 0, -30, 10);
    tail.close();

    canvas.drawPath(
      tail,
      Paint()
        ..color = color.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    
    canvas.drawCircle(
      const Offset(5, 0),
      12,
      Paint()
        ..color = color.withValues(alpha: 0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(const Offset(8, 0), 6, Paint()..color = Colors.white);

    canvas.restore();
  }
}
