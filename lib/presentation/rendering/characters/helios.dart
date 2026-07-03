import 'dart:math';

import 'package:flutter/material.dart';

void drawHelios(Canvas canvas, double time, Color color) {
  final pulse = 1.0 + sin(time * 4.0) * 0.08;

  canvas.drawCircle(
    Offset.zero,
    30,
    Paint()
      ..color = color.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
  );

  canvas.save();
  canvas.rotate(time * 0.7);
  for (var i = 0; i < 8; i++) {
    canvas.save();
    canvas.rotate(i * pi / 4);
    final rayLength = i.isEven ? 15.0 : 10.0;
    final ray = Path()
      ..moveTo(0, -31)
      ..lineTo(4.5, -31 - rayLength / 2)
      ..lineTo(0, -31 - rayLength)
      ..lineTo(-4.5, -31 - rayLength / 2)
      ..close();
    canvas.drawPath(ray, Paint()..color = color.withValues(alpha: 0.28));
    canvas.drawPath(
      ray,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.restore();
  }
  canvas.restore();

  canvas.save();
  canvas.scale(pulse);
  final coreRect = Rect.fromCircle(center: Offset.zero, radius: 22);
  canvas.drawCircle(
    Offset.zero,
    22,
    Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, Colors.amberAccent, color],
        stops: const [0.0, 0.35, 1.0],
      ).createShader(coreRect),
  );
  canvas.drawCircle(
    Offset.zero,
    22,
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5,
  );
  canvas.restore();

  for (var i = 0; i < 4; i++) {
    final angle = -time * 1.8 + i * pi / 2;
    final radius = 38.0 + sin(time * 3 + i) * 3;
    canvas.drawCircle(
      Offset(cos(angle) * radius, sin(angle) * radius),
      2.2 + (i.isEven ? 1 : 0),
      Paint()..color = i.isEven ? Colors.white : Colors.amberAccent,
    );
  }
}
