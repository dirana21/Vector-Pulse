import 'package:flutter/material.dart';
import 'dart:math';

void drawPhantom(Canvas canvas, double time, Color color) {
  double distortX = 1.0 + sin(time * 8.0) * 0.12;
  double distortY = 1.0 + cos(time * 8.0) * 0.12;
  canvas.save();
  canvas.scale(distortX, distortY);
  canvas.drawCircle(Offset.zero, 18.0, Paint()..color = Colors.black);
  canvas.drawCircle(
    Offset.zero,
    18.0,
    Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );
  canvas.restore();

  double bladeSlide = 32.0 + sin(time * 10.0) * 6.0;
  canvas.save();
  canvas.rotate((-time * 4.0) % (2 * pi));
  Paint bladePaint = Paint()
    ..color = color
    ..style = PaintingStyle.fill;
  for (int i = 0; i < 3; i++) {
    canvas.save();
    canvas.rotate(i * 2 * pi / 3);
    Path bladePath = Path();
    bladePath.moveTo(0, -bladeSlide + 10);
    bladePath.lineTo(7, -bladeSlide);
    bladePath.lineTo(0, -bladeSlide - 14);
    bladePath.lineTo(-7, -bladeSlide);
    bladePath.close();
    canvas.drawPath(
      bladePath,
      Paint()
        ..color = color.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(bladePath, bladePaint);
    canvas.drawPath(
      bladePath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();
  }
  canvas.restore();
}
