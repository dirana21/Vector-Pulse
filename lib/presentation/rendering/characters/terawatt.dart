import 'package:flutter/material.dart';
import 'dart:math';

void drawTerawatt(Canvas canvas, double time, Color color) {
  double jitterX = sin(time * 41.0) * 1.75;
  double jitterY = cos(time * 37.0 + 0.8) * 1.75;
  canvas.save();
  canvas.translate(jitterX, jitterY);
  canvas.rotate((time * 3.5) % (2 * pi));

  Path tri1 = Path()
    ..moveTo(0, -32)
    ..lineTo(26, 14)
    ..lineTo(-26, 14)
    ..close();
  Path tri2 = Path()
    ..moveTo(0, -24)
    ..lineTo(18, 10)
    ..lineTo(-18, 10)
    ..close();
  canvas.drawPath(
    tri1,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0,
  );
  canvas.drawPath(
    tri2,
    Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill,
  );
  canvas.drawPath(
    tri2,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0,
  );
  canvas.restore();

  if (sin(time * 23.0) > -0.35) {
    Paint lightningPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    double randAngle = (time * 17.0 + sin(time * 9.0) * 1.7) % (2 * pi);
    Path voltArc = Path();
    voltArc.moveTo(cos(randAngle) * 30, sin(randAngle) * 30);
    voltArc.lineTo(
      cos(randAngle) * 15 + sin(time * 31.0) * 3,
      sin(randAngle) * 15 + cos(time * 27.0) * 3,
    );
    voltArc.lineTo(0, 0);
    canvas.drawPath(voltArc, lightningPaint);
  }
  canvas.drawCircle(
    Offset.zero,
    8.0 + sin(time * 12.0) * 2.0,
    Paint()..color = Colors.white,
  );
}
