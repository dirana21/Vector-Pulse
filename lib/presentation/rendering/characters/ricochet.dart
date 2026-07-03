import 'dart:math';

import 'package:flutter/material.dart';

void drawRicochet(Canvas canvas, double time, Color color) {
  final coreRotation = time * 1.4;

  canvas.save();
  canvas.rotate(coreRotation);
  final core = Path();
  for (var i = 0; i < 6; i++) {
    final angle = -pi / 2 + i * pi / 3;
    final point = Offset(cos(angle) * 19, sin(angle) * 19);
    i == 0 ? core.moveTo(point.dx, point.dy) : core.lineTo(point.dx, point.dy);
  }
  core.close();
  canvas.drawPath(core, Paint()..color = color.withValues(alpha: 0.18));
  canvas.drawPath(
    core,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4,
  );
  canvas.drawCircle(Offset.zero, 7, Paint()..color = Colors.white);
  canvas.restore();

  canvas.save();
  canvas.rotate(-time * 2.6);
  for (var i = 0; i < 3; i++) {
    canvas.save();
    canvas.rotate(i * 2 * pi / 3);
    final center = Offset(0, -37 - sin(time * 5 + i) * 3);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: center.distance),
      -pi / 2 - 0.55,
      0.45,
      false,
      Paint()
        ..color = color.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      center,
      8,
      Paint()
        ..color = color.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(center, 6.5, Paint()..color = color);
    canvas.drawLine(
      center + const Offset(-4, 3),
      center + const Offset(4, -3),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }
  canvas.restore();
}
