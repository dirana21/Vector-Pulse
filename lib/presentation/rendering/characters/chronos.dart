import 'dart:math';

import 'package:flutter/material.dart';

void drawChronos(Canvas canvas, double time, Color color) {
  canvas.save();
  canvas.rotate(sin(time * 1.2) * 0.18);
  final frame = Path()
    ..moveTo(-18, -27)
    ..lineTo(18, -27)
    ..lineTo(7, 0)
    ..lineTo(18, 27)
    ..lineTo(-18, 27)
    ..lineTo(-7, 0)
    ..close();
  canvas.drawPath(frame, Paint()..color = color.withValues(alpha: 0.14));
  canvas.drawPath(
    frame,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2,
  );
  canvas.drawCircle(
    Offset(0, 9 + sin(time * 2.4) * 8),
    5,
    Paint()..color = Colors.white,
  );
  canvas.restore();

  canvas.save();
  canvas.rotate(-time * 2.2);
  for (var i = 0; i < 2; i++) {
    canvas.save();
    canvas.rotate(i * pi);
    final blade = Path()
      ..moveTo(0, -35)
      ..quadraticBezierTo(18, -45, 25, -27)
      ..lineTo(16, -29)
      ..quadraticBezierTo(11, -35, 0, -30)
      ..close();
    canvas.drawPath(blade, Paint()..color = color);
    canvas.drawPath(
      blade,
      Paint()
        ..color = Colors.white70
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.restore();
  }
  canvas.restore();
}
