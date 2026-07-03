import 'package:flutter/material.dart';
import 'dart:math';

void drawVanguard(Canvas canvas, double time, Color color) {
  double coreScale = 1.0 + sin(time * 5.0) * 0.08;
  canvas.save();
  canvas.scale(coreScale);
  canvas.drawCircle(
    Offset.zero,
    24.0,
    Paint()..color = color.withValues(alpha: 0.15),
  );
  canvas.drawCircle(
    Offset.zero,
    24.0,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0,
  );
  canvas.drawCircle(Offset.zero, 10.0, Paint()..color = Colors.white);
  canvas.restore();

  Paint shieldPaint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.0
    ..strokeCap = StrokeCap.round;
  canvas.save();
  canvas.rotate((time * 1.5) % (2 * pi));
  for (int i = 0; i < 4; i++) {
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 35),
      i * pi / 2 - 0.3,
      0.6,
      false,
      shieldPaint,
    );
  }
  canvas.restore();

  canvas.save();
  canvas.rotate((-time * 2.5) % (2 * pi));
  Paint innerShield = Paint()
    ..color = Colors.white60
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round;
  for (int i = 0; i < 3; i++) {
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 29),
      i * 2 * pi / 3 - 0.2,
      0.4,
      false,
      innerShield,
    );
  }
  canvas.restore();
}
