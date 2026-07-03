import 'dart:math';

import 'package:flutter/material.dart';
import 'package:vector_pulse/core/assets/sprite_cache.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/hero_skin.dart';

class SkinSpriteRenderer {
  static const int columns = 4;
  static const int rows = 4;
  static const int frameCount = columns * rows;

  static bool drawEquipped(
    Canvas canvas,
    double time,
    CharacterDef character, {
    double size = 92,
  }) {
    final skin = heroSkinById(SaveSystem.equippedSkinForHero(character.name));
    if (skin == null) return false;
    return drawSkin(canvas, time, skin, size: size);
  }

  static bool drawSkin(
    Canvas canvas,
    double time,
    HeroSkinDef skin, {
    double size = 92,
  }) {
    final sheet = SpriteCache.heroSkinSheet(skin.id);
    if (sheet == null) return false;

    final frame = (time * 12.0).floor() % frameCount;
    final cellW = sheet.width / columns;
    final cellH = sheet.height / rows;
    final src = Rect.fromLTWH(
      (frame % columns) * cellW,
      (frame ~/ columns) * cellH,
      cellW,
      cellH,
    );
    final pulse = 1.0 + sin(time * 5.6) * 0.025;
    final dst = Rect.fromCenter(
      center: Offset.zero,
      width: size * pulse,
      height: size * pulse,
    );

    canvas.drawCircle(
      Offset.zero,
      size * 0.52,
      Paint()
        ..color = skin.color.withValues(alpha: 0.13)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13),
    );
    canvas.drawImageRect(
      sheet,
      src,
      dst,
      Paint()
        ..filterQuality = FilterQuality.high
        ..isAntiAlias = true,
    );
    return true;
  }
}
