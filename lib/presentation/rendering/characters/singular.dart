import 'dart:math';

import 'package:flutter/material.dart';

void drawSingular(Canvas canvas, double time, Color color) {
  final breathe = 1.0 + sin(time * 3.0) * 0.06;

  canvas.drawCircle(
    Offset.zero,
    29,
    Paint()
      ..color = color.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );

  for (var layer = 0; layer < 3; layer++) {
    canvas.save();
    canvas.rotate(time * (layer.isEven ? 0.9 : -0.65) + layer * pi / 3);
    canvas.scale(1.0, 0.38 + layer * 0.08);
    canvas.drawOval(
      Rect.fromCircle(center: Offset.zero, radius: 35 + layer * 4),
      Paint()
        ..color = layer == 1 ? Colors.white70 : color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4 - layer * 0.45,
    );
    canvas.restore();
  }

  canvas.save();
  canvas.scale(breathe);
  canvas.drawCircle(
    Offset.zero,
    18,
    Paint()
      ..color = Colors.black
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );
  canvas.drawCircle(
    Offset.zero,
    18,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3,
  );
  canvas.drawCircle(Offset(-5, -5), 4, Paint()..color = Colors.white70);
  canvas.restore();

  for (var i = 0; i < 6; i++) {
    final angle = time * (1.2 + i * 0.04) + i * pi / 3;
    final radius = 32.0 + i * 2.2;
    final point = Offset(cos(angle) * radius, sin(angle) * radius * 0.62);
    canvas.drawCircle(
      point,
      1.6 + (i % 3) * 0.7,
      Paint()..color = i.isEven ? color : Colors.white,
    );
  }
}
