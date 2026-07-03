import 'package:flutter/material.dart';

class BladeSweepRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    Color color, {
    double speedMult = 1.0,
    double rangeMult = 1.0,
    bool evolved = false,
  }) {
    final count = evolved ? 2 : 1;
    for (var i = 0; i < count; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(time * 6.0 * speedMult + i * 3.141592653589793);
      final trailPath = Path();
      trailPath.arcTo(
        Rect.fromCircle(
          center: Offset.zero,
          radius: (evolved ? 86 : 70) * rangeMult,
        ),
        0.18,
        evolved ? -2.2 : -1.75,
        true,
      );
      canvas.drawPath(
        trailPath,
        Paint()
          ..color = Colors.lightBlueAccent.withValues(alpha: evolved ? 0.5 : 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = evolved ? 30 : 25
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        const Offset(10, 0),
        Offset((evolved ? 82 : 62) * rangeMult, 0),
        Paint()
          ..color = Colors.grey[600]!
          ..style = PaintingStyle.stroke
          ..strokeWidth = evolved ? 5 : 4
          ..strokeCap = StrokeCap.round,
      );
      final blade = Path();
      blade.moveTo((evolved ? 74 : 54) * rangeMult, -17);
      blade.quadraticBezierTo(
        (evolved ? 112 : 92) * rangeMult,
        -24,
        (evolved ? 132 : 104) * rangeMult,
        0,
      );
      blade.quadraticBezierTo(
        (evolved ? 108 : 84) * rangeMult,
        15,
        (evolved ? 74 : 54) * rangeMult,
        7,
      );
      blade.close();
      canvas.drawPath(
        blade,
        Paint()
          ..color = evolved ? Colors.white : Colors.lightBlueAccent
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        blade,
        Paint()
          ..color = evolved ? Colors.lightBlueAccent : Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.restore();
    }
  }
}
