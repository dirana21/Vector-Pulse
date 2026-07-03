import 'dart:math';

import 'package:flutter/material.dart';

void drawQuasar(Canvas canvas, double time, Color color) {
  canvas.save();
  canvas.rotate(time * 1.2);
  for (var side in [-1.0, 1.0]) {
    final jet = Path()
      ..moveTo(side * 8, -7)
      ..lineTo(side * (36 + sin(time * 6) * 5), 0)
      ..lineTo(side * 8, 7)
      ..close();
    canvas.drawPath(
      jet,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawPath(
      jet,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }
  canvas.restore();

  canvas.drawCircle(
    Offset.zero,
    25,
    Paint()
      ..color = color.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
  );
  canvas.drawCircle(Offset.zero, 17, Paint()..color = color);
  canvas.drawCircle(
    Offset.zero,
    8 + sin(time * 10) * 2,
    Paint()..color = Colors.white,
  );

  canvas.save();
  canvas.rotate(-time * 2.4);
  canvas.drawArc(
    Rect.fromCircle(center: Offset.zero, radius: 28),
    0,
    pi * 1.35,
    false,
    Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2,
  );
  canvas.restore();
}
