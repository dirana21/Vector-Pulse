import 'package:flutter/material.dart';

class BoomerangRender {
  
  static void drawEffect(
    Canvas canvas,
    Offset center,
    Color color,
    double rotationAngle, {
    bool evolved = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotationAngle);

    
    canvas.drawCircle(
      Offset.zero,
      evolved ? 24 : 18,
      Paint()
        ..color = color.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    
    Path boom = Path();
    boom.moveTo(0, evolved ? -27 : -20);
    boom.quadraticBezierTo(
      evolved ? 27 : 20,
      evolved ? -21 : -15,
      evolved ? 34 : 25,
      evolved ? 7 : 5,
    );
    boom.quadraticBezierTo(10, -5, 0, 0); 
    boom.quadraticBezierTo(-10, -5, evolved ? -34 : -25, evolved ? 7 : 5);
    boom.quadraticBezierTo(
      evolved ? -27 : -20,
      evolved ? -21 : -15,
      0,
      evolved ? -27 : -20,
    );
    boom.close();

    canvas.drawPath(boom, Paint()..color = color); 
    canvas.drawPath(
      boom,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    ); 

    canvas.restore();
  }

  
  static void drawDemo(Canvas canvas, Offset center, double time, Color color) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    double bt = (time % 2.0);
    double dist = bt < 1.0 ? bt * 100 : (2.0 - bt) * 100;

    
    canvas.rotate(time * 3);
    canvas.translate(dist, 0);

    
    drawEffect(canvas, Offset.zero, color, time * 25);
    canvas.restore();
  }
}
