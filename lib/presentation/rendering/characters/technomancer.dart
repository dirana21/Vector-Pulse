import 'package:flutter/material.dart';
import 'dart:math';

void drawTechnomancer(Canvas canvas, double time, Color color) {
  canvas.save();
  canvas.rotate((time * 1.0) % (2 * pi));
  double size1 = 28.0 + sin(time * 7.0) * 3.0;
  double size2 = 28.0 + cos(time * 7.0) * 3.0;
  canvas.drawRect(
    Rect.fromCenter(center: Offset.zero, width: size1, height: size1),
    Paint()..color = color.withValues(alpha: 0.1),
  );
  canvas.drawRect(
    Rect.fromCenter(center: Offset.zero, width: size1, height: size1),
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );
  canvas.rotate(pi / 4);
  canvas.drawRect(
    Rect.fromCenter(center: Offset.zero, width: size2, height: size2),
    Paint()..color = Colors.white.withValues(alpha: 0.05),
  );
  canvas.drawRect(
    Rect.fromCenter(center: Offset.zero, width: size2, height: size2),
    Paint()
      ..color = Colors.white54
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0,
  );
  canvas.restore();

  canvas.save();
  double orbitAngle = (-time * 2.2) % (2 * pi);
  for (int t = 0; t < 4; t++) {
    double ghostOpacity = (1.0 - t * 0.25).clamp(0.0, 1.0);
    canvas.save();
    canvas.rotate(orbitAngle + (t * 0.08));
    for (int j = 0; j < 4; j++) {
      double a = j * pi / 2;
      canvas.drawCircle(
        Offset(cos(a) * 42, sin(a) * 42),
        4.0 - t * 0.8,
        Paint()..color = color.withValues(alpha: ghostOpacity),
      );
    }
    canvas.restore();
  }
  canvas.restore();
}
