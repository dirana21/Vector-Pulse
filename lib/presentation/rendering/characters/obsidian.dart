import 'dart:math';

import 'package:flutter/material.dart';

void drawObsidian(Canvas canvas, double time, Color color) {
  canvas.save();
  canvas.rotate(time * 0.45);
  for (var i = 0; i < 7; i++) {
    canvas.save();
    canvas.rotate(i * 2 * pi / 7);
    final height = 18.0 + (i % 3) * 5 + sin(time * 4 + i) * 2;
    final spike = Path()
      ..moveTo(-7, -18)
      ..lineTo(0, -18 - height)
      ..lineTo(7, -18)
      ..close();
    canvas.drawPath(spike, Paint()..color = const Color(0xFF201008));
    canvas.drawPath(
      spike,
      Paint()
        ..color = i.isEven ? color : Colors.white70
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7,
    );
    canvas.restore();
  }
  canvas.restore();

  final crystal = Path()
    ..moveTo(0, -27)
    ..lineTo(22, -8)
    ..lineTo(17, 22)
    ..lineTo(-17, 22)
    ..lineTo(-22, -8)
    ..close();
  canvas.drawPath(crystal, Paint()..color = const Color(0xFF170D08));
  canvas.drawPath(
    crystal,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5,
  );
  canvas.drawLine(
    const Offset(0, -27),
    const Offset(0, 18),
    Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.4,
  );
  canvas.drawCircle(
    Offset.zero,
    6 + sin(time * 5) * 1.5,
    Paint()..color = color,
  );
}
