import 'package:flutter/material.dart';
import 'dart:math';

class OrbitalRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    Color color, {
    int count = 1,
    bool evolved = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(time * 3.0); 

    for (int i = 0; i < count; i++) {
      double angle = i * (2 * pi / count);
      Offset orbPos = Offset(cos(angle) * 60, sin(angle) * 60);

      
      canvas.save();
      canvas.translate(orbPos.dx, orbPos.dy);
      canvas.rotate(time * 20.0);

      
      canvas.drawCircle(
        Offset.zero,
        evolved ? 27 : 18,
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );

      
      Path saw = Path();
      for (int j = 0; j < 8; j++) {
        double a = j * (pi / 4);
        final coreRadius = evolved ? 14.0 : 10.0;
        final toothRadius = evolved ? 31.0 : 22.0;
        saw.moveTo(cos(a) * coreRadius, sin(a) * coreRadius);
        saw.lineTo(cos(a + 0.2) * toothRadius, sin(a + 0.2) * toothRadius);
        saw.lineTo(cos(a + 0.4) * coreRadius, sin(a + 0.4) * coreRadius);
      }
      saw.close();

      canvas.drawPath(
        saw,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(Offset.zero, 6, Paint()..color = Colors.white);
      canvas.restore();

      
      Path trail = Path();
      trail.addArc(
        Rect.fromCircle(center: Offset.zero, radius: 60),
        angle - 0.6,
        0.5,
      );
      canvas.drawPath(
        trail,
        Paint()
          ..color = color.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = evolved ? 11 : 6
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }
    canvas.restore();
  }
}
