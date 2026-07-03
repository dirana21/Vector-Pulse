import 'dart:math';

import 'package:flutter/material.dart';

void drawSapper(Canvas canvas, double time, Color color) {
  final body = Path();
  for (var i = 0; i < 8; i++) {
    final angle = -pi / 8 + i * pi / 4;
    final point = Offset(cos(angle) * 25, sin(angle) * 25);
    i == 0 ? body.moveTo(point.dx, point.dy) : body.lineTo(point.dx, point.dy);
  }
  body.close();
  canvas.drawPath(body, Paint()..color = color.withValues(alpha: 0.16));
  canvas.drawPath(
    body,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3,
  );

  canvas.save();
  canvas.rotate(time * 0.9);
  for (var i = 0; i < 8; i++) {
    final angle = i * pi / 4;
    final start = Offset(cos(angle) * 27, sin(angle) * 27);
    final end = Offset(cos(angle) * 39, sin(angle) * 39);
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = i.isEven ? Colors.white : color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(end, 3, Paint()..color = color);
  }
  canvas.restore();

  final warning = Path()
    ..moveTo(0, -12)
    ..lineTo(11, 9)
    ..lineTo(-11, 9)
    ..close();
  canvas.drawPath(warning, Paint()..color = Colors.black87);
  canvas.drawPath(
    warning,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5,
  );
  canvas.drawCircle(
    const Offset(0, 4),
    2 + sin(time * 9),
    Paint()..color = color,
  );
}
