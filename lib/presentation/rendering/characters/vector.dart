import 'dart:math';

import 'package:flutter/material.dart';

void drawVector(Canvas canvas, double time, Color color) {
  final charge = (sin(time * 5) + 1) / 2;

  canvas.save();
  canvas.rotate(sin(time * 1.2) * 0.12);
  final hull = Path()
    ..moveTo(30, 0)
    ..lineTo(-12, -23)
    ..lineTo(-5, -7)
    ..lineTo(-28, 0)
    ..lineTo(-5, 7)
    ..lineTo(-12, 23)
    ..close();
  canvas.drawPath(hull, Paint()..color = color.withValues(alpha: 0.18));
  canvas.drawPath(
    hull,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5,
  );
  canvas.drawLine(
    const Offset(-18, 0),
    Offset(34 + charge * 8, 0),
    Paint()
      ..color = Colors.white
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round,
  );
  canvas.restore();

  canvas.drawCircle(
    Offset.zero,
    8 + charge * 3,
    Paint()
      ..color = color.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
  );
  canvas.drawCircle(Offset.zero, 5, Paint()..color = Colors.white);

  canvas.save();
  canvas.rotate(-time * 2.2);
  for (var i = 0; i < 3; i++) {
    final angle = i * 2 * pi / 3;
    final point = Offset(cos(angle) * 37, sin(angle) * 37);
    canvas.drawCircle(point, 3.5, Paint()..color = color);
    canvas.drawLine(
      point,
      point + Offset(cos(angle) * 8, sin(angle) * 8),
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 1.4,
    );
  }
  canvas.restore();
}
