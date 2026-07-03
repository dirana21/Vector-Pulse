import 'dart:math';

import 'package:flutter/material.dart';

void drawValkyrie(Canvas canvas, double time, Color color) {
  canvas.save();
  canvas.rotate(sin(time * 1.4) * 0.12);

  final body = RRect.fromRectAndRadius(
    Rect.fromCenter(center: Offset.zero, width: 52, height: 20),
    const Radius.circular(6),
  );
  canvas.drawRRect(body, Paint()..color = color.withValues(alpha: 0.2));
  canvas.drawRRect(
    body,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5,
  );

  canvas.drawLine(
    const Offset(-36, -7),
    const Offset(36, -7),
    Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round,
  );
  canvas.drawLine(
    const Offset(-36, 7),
    const Offset(36, 7),
    Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round,
  );
  canvas.drawCircle(Offset.zero, 8, Paint()..color = Colors.black87);
  canvas.drawCircle(
    Offset.zero,
    4 + sin(time * 8),
    Paint()..color = Colors.white,
  );
  canvas.restore();

  final charge = (sin(time * 3) + 1) / 2;
  canvas.drawLine(
    Offset(-42 - charge * 8, 0),
    Offset(42 + charge * 8, 0),
    Paint()
      ..color = color.withValues(alpha: 0.25 + charge * 0.5)
      ..strokeWidth = 1 + charge * 2,
  );
}
