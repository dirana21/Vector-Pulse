import 'package:flutter/material.dart';
import 'dart:math';

class ShrapnelRender {
  
  static void drawPellet(
    Canvas canvas,
    Offset position,
    Offset velocity,
    Color color,
    bool isExplosive,
  ) {
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(atan2(velocity.dy, velocity.dx));

    
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 20, height: 8),
      Paint()..color = Colors.grey[300]!,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 18, height: 6),
      Paint()..color = Colors.white,
    );

    if (isExplosive) {
      
      canvas.drawCircle(
        const Offset(8, 0),
        4,
        Paint()
          ..color = Colors.redAccent
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
    }

    
    canvas.drawLine(
      const Offset(-10, 0),
      const Offset(-40, 0),
      Paint()
        ..color = Colors.orangeAccent.withValues(alpha: 0.6)
        ..strokeWidth = 4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    canvas.restore();
  }

  
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double angle,
    double time,
    Color color,
  ) {
    double progress = (time * 2.5) % 1.0;
    if (progress > 0.6) return;

    double speed = progress * 500;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    
    drawPellet(canvas, Offset(speed, 0), const Offset(1, 0), color, true);

    
    if (progress < 0.2) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(25, 0), width: 50, height: 25),
        Paint()
          ..color = Colors.orangeAccent.withValues(alpha: 0.8)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
    canvas.restore();
  }
}
