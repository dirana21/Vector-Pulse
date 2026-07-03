import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/hero_skin.dart';

import 'package:vector_pulse/presentation/rendering/characters/character_dispatcher.dart';
import 'package:vector_pulse/presentation/rendering/characters/skin_sprite_renderer.dart';

class GridBackgroundPainter extends CustomPainter {
  final Color color;
  GridBackgroundPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    Paint linePaint = Paint()
      ..color = color.withValues(alpha: 0.1)
      ..strokeWidth = 1.0;
    for (double i = 0; i < size.width; i += 30) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), linePaint);
    }
    for (double i = 0; i < size.height; i += 30) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class MenuHeroPainter extends CustomPainter {
  final CharacterDef char;
  final double time;
  final Color? overrideColor;
  final HeroSkinDef? previewSkin;
  final double spriteSize;
  final bool showEquippedSkin;

  MenuHeroPainter({
    required this.char,
    required this.time,
    this.overrideColor,
    this.previewSkin,
    this.spriteSize = 92,
    this.showEquippedSkin = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);

    final glowColor = overrideColor ?? char.displayColor;
    final pulse = 1.0 + math.sin(time * 2.4) * 0.08;
    canvas.drawCircle(
      Offset.zero,
      44 * pulse,
      Paint()..color = glowColor.withValues(alpha: 0.10),
    );
    canvas.drawCircle(
      Offset.zero,
      30 * pulse,
      Paint()..color = glowColor.withValues(alpha: 0.18),
    );

    final drewSkin = previewSkin != null
        ? SkinSpriteRenderer.drawSkin(
            canvas,
            time,
            previewSkin!,
            size: spriteSize,
          )
        : showEquippedSkin
        ? SkinSpriteRenderer.drawEquipped(canvas, time, char, size: spriteSize)
        : false;
    if (!drewSkin) {
      canvas.scale(1.5);
      CharacterDemoDispatcher.draw(
        canvas,
        time,
        char,
        overrideColor: overrideColor,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
