import 'package:flutter/material.dart';

class RailgunRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    Color color,
  ) {
    double progress = (time * 2) % 1.0;
    if (progress > 0.5) return; 

    double alpha = (1.0 - (progress / 0.5)).clamp(0.0, 1.0);

    canvas.save();
    canvas.translate(center.dx, center.dy);

    
    canvas.drawLine(
      const Offset(-300, 0),
      const Offset(300, 0),
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: alpha * 0.8)
        ..strokeWidth = 40
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
    );

    
    canvas.drawLine(
      const Offset(-300, 0),
      const Offset(300, 0),
      Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..strokeWidth = 6,
    );

    
    for (int i = -2; i <= 2; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(i * 80.0, 0),
          width: 10,
          height: 60 + progress * 50,
        ),
        Paint()
          ..color = Colors.cyanAccent.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    canvas.restore();
  }
}
