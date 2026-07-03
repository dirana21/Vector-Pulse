import 'dart:math';

import 'package:flutter/material.dart';

void drawOracle(Canvas canvas, double time, Color color) {
  canvas.save();
  canvas.rotate(sin(time * 0.8) * 0.12);

  final prism = Path()
    ..moveTo(0, -34)
    ..lineTo(31, 22)
    ..lineTo(-31, 22)
    ..close();
  canvas.drawPath(prism, Paint()..color = color.withValues(alpha: 0.1));
  canvas.drawPath(
    prism,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2,
  );

  final eye = Path()
    ..moveTo(-23, 2)
    ..quadraticBezierTo(0, -16, 23, 2)
    ..quadraticBezierTo(0, 20, -23, 2)
    ..close();
  canvas.drawPath(eye, Paint()..color = Colors.black87);
  canvas.drawPath(
    eye,
    Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5,
  );
  canvas.drawCircle(
    Offset.zero,
    9 + sin(time * 5) * 1.5,
    Paint()..color = color,
  );
  canvas.drawCircle(Offset.zero, 4, Paint()..color = Colors.white);
  canvas.restore();

  final scanAngle = time * 1.7;
  final scanEnd = Offset(cos(scanAngle) * 45, sin(scanAngle) * 45);
  canvas.drawLine(
    Offset.zero,
    scanEnd,
    Paint()
      ..color = color.withValues(alpha: 0.65)
      ..strokeWidth = 1.4,
  );
  canvas.drawCircle(scanEnd, 2.5, Paint()..color = Colors.white);

  canvas.save();
  canvas.rotate(-time * 1.1);
  for (var i = 0; i < 3; i++) {
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 38 + i * 4),
      i * 2 * pi / 3,
      0.42,
      false,
      Paint()
        ..color = i == 1 ? Colors.white54 : color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }
  canvas.restore();
}
