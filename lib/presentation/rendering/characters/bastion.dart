import 'dart:math';

import 'package:flutter/material.dart';

void drawBastion(Canvas canvas, double time, Color color) {
  final shieldPulse = 1.0 + sin(time * 2.6) * 0.045;

  canvas.save();
  canvas.scale(shieldPulse);
  for (var layer = 0; layer < 2; layer++) {
    final radius = layer == 0 ? 33.0 : 24.0;
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final angle = -pi / 2 + i * pi / 3;
      final point = Offset(cos(angle) * radius, sin(angle) * radius);
      i == 0 ? hex.moveTo(point.dx, point.dy) : hex.lineTo(point.dx, point.dy);
    }
    hex.close();
    if (layer == 1) {
      canvas.drawPath(hex, Paint()..color = color.withValues(alpha: 0.2));
    }
    canvas.drawPath(
      hex,
      Paint()
        ..color = layer == 0 ? color : Colors.white70
        ..style = PaintingStyle.stroke
        ..strokeWidth = layer == 0 ? 3.2 : 1.5,
    );
  }
  canvas.restore();

  canvas.save();
  canvas.rotate(time * 0.55);
  for (var i = 0; i < 4; i++) {
    canvas.save();
    canvas.rotate(i * pi / 2);
    final plate = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(0, -41), width: 14, height: 8),
      const Radius.circular(3),
    );
    canvas.drawRRect(plate, Paint()..color = color.withValues(alpha: 0.32));
    canvas.drawRRect(
      plate,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.restore();
  }
  canvas.restore();

  final crossPaint = Paint()
    ..color = Colors.white
    ..strokeWidth = 5
    ..strokeCap = StrokeCap.round;
  canvas.drawLine(const Offset(-9, 0), const Offset(9, 0), crossPaint);
  canvas.drawLine(const Offset(0, -9), const Offset(0, 9), crossPaint);
  canvas.drawCircle(
    Offset.zero,
    14 + sin(time * 4) * 2,
    Paint()
      ..color = color.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );
}
