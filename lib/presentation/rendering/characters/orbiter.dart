import 'dart:math';

import 'package:flutter/material.dart';

void drawOrbiter(Canvas canvas, double time, Color color) {
  canvas.drawCircle(
    Offset.zero,
    21,
    Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, color, const Color(0xFF123300)],
      ).createShader(Rect.fromCircle(center: Offset.zero, radius: 21)),
  );

  for (var ring = 0; ring < 2; ring++) {
    canvas.save();
    canvas.rotate((ring == 0 ? 0.55 : -0.7) + sin(time * 0.8) * 0.12);
    canvas.scale(1, 0.38 + ring * 0.12);
    canvas.drawOval(
      Rect.fromCircle(center: Offset.zero, radius: 35 + ring * 7),
      Paint()
        ..color = ring == 0 ? color : Colors.white70
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.restore();
  }

  for (var i = 0; i < 3; i++) {
    final angle = time * (1.3 + i * 0.18) + i * 2 * pi / 3;
    final radius = 35.0 + i * 5;
    final point = Offset(cos(angle) * radius, sin(angle) * radius * 0.58);
    canvas.drawCircle(
      point,
      4.5 - i * 0.7,
      Paint()..color = i == 1 ? Colors.white : color,
    );
  }
}
