import 'dart:math';

import 'package:flutter/material.dart';

void drawAtlas(Canvas canvas, double time, Color color) {
  canvas.drawCircle(
    Offset.zero,
    28,
    Paint()
      ..color = color.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
  );

  canvas.save();
  canvas.rotate(time * 0.65);
  final rock = Path();
  const radii = [25.0, 21.0, 27.0, 22.0, 26.0, 20.0, 28.0, 23.0];
  for (var i = 0; i < radii.length; i++) {
    final angle = i * pi / 4;
    final point = Offset(cos(angle) * radii[i], sin(angle) * radii[i]);
    i == 0 ? rock.moveTo(point.dx, point.dy) : rock.lineTo(point.dx, point.dy);
  }
  rock.close();
  canvas.drawPath(rock, Paint()..color = const Color(0xFF401010));
  canvas.drawPath(
    rock,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5,
  );

  for (var i = 0; i < 4; i++) {
    final angle = i * pi / 2 + 0.35;
    canvas.drawLine(
      Offset(cos(angle) * 5, sin(angle) * 5),
      Offset(cos(angle) * 20, sin(angle) * 20),
      Paint()
        ..color = i.isEven ? Colors.orangeAccent : Colors.white
        ..strokeWidth = 2,
    );
  }
  canvas.restore();

  for (var i = 0; i < 5; i++) {
    final angle = -time * (1.1 + i * 0.05) + i * 2 * pi / 5;
    final radius = 35.0 + sin(time * 4 + i) * 4;
    canvas.drawCircle(
      Offset(cos(angle) * radius, sin(angle) * radius),
      3.5 - i * 0.35,
      Paint()..color = i.isEven ? color : Colors.orangeAccent,
    );
  }
}
