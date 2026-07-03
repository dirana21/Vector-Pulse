import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/core/assets/sprite_cache.dart';
import 'package:vector_pulse/presentation/rendering/render_culling.dart';


import 'package:vector_pulse/domain/models/exp_drop.dart';

class EnvironmentPainter {
  static void paint(Canvas canvas, GameEngine engine) {
    final time = engine.totalGameTime;
    final itemView = RenderCulling.visibleWorldRect(engine, padding: 260);
    final gridPaintSmall = Paint()
      ..color = engine.selectedMap.primaryColor.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final gridPaintLarge = Paint()
      ..color = engine.selectedMap.secondaryColor.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    const zoomFactor = GameEngine.cameraZoom;
    const backgroundPadding = 220.0;
    double extendX = engine.screenSize.width / (2 * zoomFactor) + backgroundPadding;
    double extendY = engine.screenSize.height / (2 * zoomFactor) + backgroundPadding;

    double leftEdge = engine.player.position.dx - extendX;
    double rightEdge = engine.player.position.dx + extendX;
    double topEdge = engine.player.position.dy - extendY;
    double bottomEdge = engine.player.position.dy + extendY;

    canvas.drawRect(
      Rect.fromLTRB(leftEdge, topEdge, rightEdge, bottomEdge),
      Paint()..color = engine.selectedMap.backgroundColor,
    );

    void drawGrid(double step, Paint paint) {
      int firstX = (leftEdge / step).floor();
      int lastX = (rightEdge / step).ceil();
      for (int i = firstX; i <= lastX; i++) {
        canvas.drawLine(
          Offset(i * step, topEdge),
          Offset(i * step, bottomEdge),
          paint,
        );
      }
      int firstY = (topEdge / step).floor();
      int lastY = (bottomEdge / step).ceil();
      for (int i = firstY; i <= lastY; i++) {
        canvas.drawLine(
          Offset(leftEdge, i * step),
          Offset(rightEdge, i * step),
          paint,
        );
      }
    }

    void drawTiledMap(
      ui.Image? image, {
      double tileSize = 1280.0,
      double darkness = 0.0,
    }) {
      if (image == null) return;

      final imageSource = Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height.toDouble(),
      );
      final startTileX = (leftEdge / tileSize).floor() - 1;
      final endTileX = (rightEdge / tileSize).ceil() + 1;
      final startTileY = (topEdge / tileSize).floor() - 1;
      final endTileY = (bottomEdge / tileSize).ceil() + 1;
      final imagePaint = Paint()
        ..filterQuality = FilterQuality.low
        ..isAntiAlias = false;

      for (var tx = startTileX; tx <= endTileX; tx++) {
        for (var ty = startTileY; ty <= endTileY; ty++) {
          final center = Offset((tx + 0.5) * tileSize, (ty + 0.5) * tileSize);
          canvas.save();
          canvas.translate(center.dx, center.dy);
          if ((tx + ty).isOdd) {
            canvas.scale(-1, 1);
          }
          if ((tx - ty).isOdd) {
            canvas.scale(1, -1);
          }
          canvas.drawImageRect(
            image,
            imageSource,
            Rect.fromCenter(
              center: Offset.zero,
              width: tileSize,
              height: tileSize,
            ),
            imagePaint,
          );
          canvas.restore();
        }
      }

      if (darkness > 0) {
        canvas.drawRect(
          Rect.fromLTRB(leftEdge, topEdge, rightEdge, bottomEdge),
          Paint()..color = Colors.black.withValues(alpha: darkness),
        );
      }
    }

    if (engine.selectedMap.id != 1 &&
        engine.selectedMap.id != 2 &&
        engine.selectedMap.id != 3 &&
        engine.selectedMap.id != 4 &&
        engine.selectedMap.id != 5 &&
        engine.selectedMap.id != 6 &&
        engine.selectedMap.id != 7 &&
        engine.selectedMap.id != 8 &&
        engine.selectedMap.id != 9 &&
        engine.selectedMap.id != 10) {
      drawGrid(80.0, gridPaintSmall);
      drawGrid(320.0, gridPaintLarge);
    }

    switch (engine.selectedMap.id) {
      case 1:
        drawTiledMap(SpriteCache.mapNeonMatrix, darkness: 0.22);
        final beat = 0.55 + sin(time * 6.0) * 0.45;
        final axisPaint = Paint()
          ..color = engine.selectedMap.primaryColor.withValues(
            alpha: 0.12 + beat * 0.14,
          )
          ..strokeWidth = 3.0 + beat * 2.0
          ..style = PaintingStyle.stroke;
        final nodePaint = Paint()
          ..color = engine.selectedMap.secondaryColor.withValues(
            alpha: 0.13 + beat * 0.18,
          )
          ..style = PaintingStyle.fill;
        for (
          var x = (leftEdge / 320).floor() * 320.0;
          x <= rightEdge;
          x += 320
        ) {
          canvas.drawLine(Offset(x, topEdge), Offset(x, bottomEdge), axisPaint);
        }
        for (
          var y = (topEdge / 320).floor() * 320.0;
          y <= bottomEdge;
          y += 320
        ) {
          canvas.drawLine(Offset(leftEdge, y), Offset(rightEdge, y), axisPaint);
        }
        for (
          var x = (leftEdge / 160).floor() * 160.0;
          x <= rightEdge;
          x += 160
        ) {
          for (
            var y = (topEdge / 160).floor() * 160.0;
            y <= bottomEdge;
            y += 160
          ) {
            final phase = sin(x * 0.015 + y * 0.011 + time * 5);
            if (phase < 0.12) continue;
            canvas.drawCircle(Offset(x, y), 2.0 + beat * 2.0, nodePaint);
          }
        }
      case 2:
        drawTiledMap(SpriteCache.mapQuantumReactor);
      case 3:
        drawTiledMap(SpriteCache.mapMagneticWastelands);
      case 4:
        drawTiledMap(SpriteCache.mapFractalAbyss, darkness: 0.38);

        final voidWashPaint = Paint()
          ..shader =
              RadialGradient(
                colors: [
                  engine.selectedMap.primaryColor.withValues(alpha: 0.10),
                  engine.selectedMap.secondaryColor.withValues(alpha: 0.04),
                  Colors.transparent,
                ],
              ).createShader(
                Rect.fromCircle(center: engine.player.position, radius: 920),
              );
        canvas.drawRect(
          Rect.fromLTRB(leftEdge, topEdge, rightEdge, bottomEdge),
          voidWashPaint,
        );

        final spiralPaint = Paint()
          ..color = engine.selectedMap.primaryColor.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 2.2;
        final crackPaint = Paint()
          ..color = engine.selectedMap.secondaryColor.withValues(alpha: 0.13)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.3;

        const spiralStep = 640.0;
        for (
          var sx = (leftEdge / spiralStep).floor() * spiralStep;
          sx <= rightEdge + spiralStep;
          sx += spiralStep
        ) {
          for (
            var sy = (topEdge / spiralStep).floor() * spiralStep;
            sy <= bottomEdge + spiralStep;
            sy += spiralStep
          ) {
            final seed = sin(sx * 0.011 + sy * 0.017);
            final center = Offset(sx + seed * 70, sy - seed * 50);
            final path = Path();
            for (var i = 0; i < 130; i++) {
              final t = i / 17.0;
              final ripple = sin(t * 2.7 + seed * 4.0) * 18.0;
              final radius = t * 12.0 + ripple;
              final angle = t * 1.18 + seed * pi + time * 0.025;
              final point = center + Offset(cos(angle), sin(angle)) * radius;
              i == 0
                  ? path.moveTo(point.dx, point.dy)
                  : path.lineTo(point.dx, point.dy);
            }
            canvas.drawPath(path, spiralPaint);

            for (var arm = 0; arm < 4; arm++) {
              final angle =
                  seed * pi + arm * pi / 2 + time * 0.01;
              final start = center + Offset(cos(angle), sin(angle)) * 92;
              final end = center + Offset(cos(angle), sin(angle)) * 280;
              canvas.drawLine(start, end, crackPaint);
            }
          }
        }
      case 5:
        drawTiledMap(SpriteCache.mapGlassLabyrinth);
      case 6:
        drawTiledMap(SpriteCache.mapChronosChamber);
      case 7:
        drawTiledMap(SpriteCache.mapAcousticVoid, darkness: 0.08);
      case 8:
        drawTiledMap(SpriteCache.mapDataSea, darkness: 0.24);
        final rainPaint = Paint()
          ..color = engine.selectedMap.primaryColor.withValues(alpha: 0.14)
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;
        final bitPaint = Paint()
          ..color = engine.selectedMap.secondaryColor.withValues(alpha: 0.20);
        for (var x = (leftEdge / 96).floor() * 96.0; x <= rightEdge; x += 96) {
          final seed = sin(x * 0.017);
          final scroll = (time * (48 + seed * 16)) % 360;
          for (
            var y = (topEdge / 360).floor() * 360.0 - 360 + scroll;
            y <= bottomEdge + 360;
            y += 360
          ) {
            final start = Offset(x + seed * 22, y);
            final end = start + Offset(0, 96 + seed.abs() * 42);
            canvas.drawLine(start, end, rainPaint);
            for (var i = 0; i < 5; i++) {
              final bit = start + Offset(0, i * 22.0);
              canvas.drawRect(
                Rect.fromCenter(center: bit, width: 7, height: 12),
                bitPaint,
              );
            }
          }
        }
        final codePaint = Paint()
          ..color = engine.selectedMap.primaryColor.withValues(alpha: 0.16);
        for (var x = leftEdge - 60; x < rightEdge + 60; x += 72) {
          for (var y = topEdge - 60; y < bottomEdge + 60; y += 72) {
            final on = sin(x * 0.11 + y * 0.07 + time) > 0.15;
            if (!on) continue;
            canvas.drawRect(
              Rect.fromCenter(center: Offset(x, y), width: 18, height: 18),
              codePaint,
            );
          }
        }
      case 9:
        drawTiledMap(SpriteCache.mapAbsoluteZero, darkness: 0.18);
        final hexPaint = Paint()
          ..color = engine.selectedMap.secondaryColor.withValues(alpha: 0.17)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.7;
        final frostPaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.18)
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.2;
        const hexRadius = 54.0;
        final rowHeight = hexRadius * 1.5;
        for (var y = topEdge - 120; y < bottomEdge + 120; y += rowHeight) {
          final row = (y / rowHeight).round();
          for (
            var x = leftEdge - 120;
            x < rightEdge + 120;
            x += hexRadius * sqrt(3)
          ) {
            final center = Offset(x + (row.isEven ? 0 : hexRadius * 0.86), y);
            final hex = Path();
            for (var i = 0; i < 6; i++) {
              final angle = pi / 6 + i * pi / 3;
              final point = center + Offset(cos(angle), sin(angle)) * hexRadius;
              i == 0
                  ? hex.moveTo(point.dx, point.dy)
                  : hex.lineTo(point.dx, point.dy);
            }
            hex.close();
            canvas.drawPath(hex, hexPaint);
          }
        }
        for (var x = (leftEdge / 180).floor() * 180.0; x <= rightEdge; x += 180) {
          final seed = sin(x * 0.021);
          final fall = (time * (18.0 + seed.abs() * 14.0)) % 260;
          for (
            var y = (topEdge / 260).floor() * 260.0 - 260 + fall;
            y <= bottomEdge + 260;
            y += 260
          ) {
            final start = Offset(x + seed * 38.0, y);
            canvas.drawLine(start, start + const Offset(18, 28), frostPaint);
          }
        }
      case 10:
        break;
      default:
        break;
    }

    for (var drop in engine.expDrops) {
      final dropSize = (22.0 + log(drop.value + 1) * 4.5)
          .clamp(22.0, 42.0)
          .toDouble();
      if (!RenderCulling.circleIsVisible(itemView, drop.position, dropSize + 28)) {
        continue;
      }
      if (SpriteCache.dropExp != null) {
        canvas.save();
        canvas.translate(drop.position.dx, drop.position.dy);
        canvas.scale(1.0 + sin(time * 5.0 + drop.position.dx) * 0.15);
        Rect src = Rect.fromLTWH(
          0,
          0,
          SpriteCache.dropExp!.width.toDouble(),
          SpriteCache.dropExp!.height.toDouble(),
        );
        Rect dst = Rect.fromCenter(
          center: Offset.zero,
          width: dropSize,
          height: dropSize,
        );
        canvas.drawImageRect(
          SpriteCache.dropExp!,
          src,
          dst,
          Paint()..blendMode = BlendMode.screen,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(
          drop.position,
          dropSize * 0.22,
          Paint()..color = Colors.blueAccent,
        );
      }
      if (drop.value > 1) {
        _drawStackValue(
          canvas,
          drop.position + Offset(0, dropSize * 0.55),
          '×${drop.value}',
          Colors.cyanAccent,
        );
      }
    }

    for (var gold in engine.goldDrops) {
      final dropSize = (25.0 + log(gold.value / 5 + 1) * 4.5)
          .clamp(25.0, 43.0)
          .toDouble();
      if (!RenderCulling.circleIsVisible(itemView, gold.position, dropSize + 28)) {
        continue;
      }
      if (SpriteCache.dropGold != null) {
        canvas.save();
        canvas.translate(gold.position.dx, gold.position.dy);
        canvas.scale(1.0 + sin(time * 5.0 + gold.position.dy) * 0.15);
        Rect src = Rect.fromLTWH(
          0,
          0,
          SpriteCache.dropGold!.width.toDouble(),
          SpriteCache.dropGold!.height.toDouble(),
        );
        Rect dst = Rect.fromCenter(
          center: Offset.zero,
          width: dropSize,
          height: dropSize,
        );
        canvas.drawImageRect(
          SpriteCache.dropGold!,
          src,
          dst,
          Paint()..blendMode = BlendMode.screen,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(
          gold.position,
          dropSize * 0.2,
          Paint()..color = Colors.yellowAccent,
        );
      }
      if (gold.value > 5) {
        _drawStackValue(
          canvas,
          gold.position + Offset(0, dropSize * 0.55),
          '+${gold.value}',
          Colors.yellowAccent,
        );
      }
    }

    for (var cry in engine.crystalDrops) {
      if (!RenderCulling.circleIsVisible(itemView, cry.position, 32)) continue;
      canvas.save();
      canvas.translate(cry.position.dx, cry.position.dy);
      canvas.rotate(pi / 4);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 16, height: 16),
        Paint()
          ..color = Colors.purpleAccent.withValues(alpha: 0.25)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 10, height: 10),
        Paint()..color = Colors.purpleAccent,
      );
      canvas.restore();
    }

    for (final chest in engine.chestDrops) {
      if (!RenderCulling.circleIsVisible(itemView, chest.position, 48)) continue;
      final pulse = 1.0 + sin(time * 5.55 + chest.position.dx) * 0.08;
      canvas.save();
      canvas.translate(chest.position.dx, chest.position.dy);
      canvas.scale(pulse);
      canvas.drawCircle(
        Offset.zero,
        28,
        Paint()
          ..color = Colors.amberAccent.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14)
          ..blendMode = BlendMode.screen,
      );
      final body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, 5), width: 34, height: 24),
        const Radius.circular(6),
      );
      final lid = RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, -7), width: 38, height: 14),
        const Radius.circular(7),
      );
      canvas.drawRRect(
        body,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF7A3D12), Color(0xFFFFB74D)],
          ).createShader(body.outerRect),
      );
      canvas.drawRRect(
        lid,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFE082), Color(0xFFB45C18)],
          ).createShader(lid.outerRect),
      );
      canvas.drawLine(
        const Offset(-17, 2),
        const Offset(17, 2),
        Paint()
          ..color = Colors.black.withValues(alpha: 0.45)
          ..strokeWidth = 2.5,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: const Offset(0, 5), width: 9, height: 12),
          const Radius.circular(2),
        ),
        Paint()..color = Colors.yellowAccent,
      );
      canvas.drawRRect(
        body,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      canvas.drawRRect(
        lid,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.restore();
    }

    for (var pu in engine.powerUps) {
      if (!RenderCulling.circleIsVisible(itemView, pu.position, 44)) continue;
      canvas.save();
      canvas.translate(pu.position.dx, pu.position.dy);
      canvas.scale(1.0 + sin(time * 6.65) * 0.1);
      Paint glowPaint = Paint()
        ..style = PaintingStyle.fill
        ..blendMode = BlendMode.screen;
      Paint strokePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;
      if (pu.type == PowerUpType.magnet) {
        glowPaint.color = Colors.blue.withValues(alpha: 0.2);
        strokePaint.color = Colors.blueAccent;
        canvas.drawCircle(Offset.zero, 18.0, glowPaint);
        Path mPath = Path();
        mPath.addOval(Rect.fromCircle(center: Offset.zero, radius: 10));
        canvas.drawPath(mPath, strokePaint);
      } else if (pu.type == PowerUpType.nuke) {
        glowPaint.color = Colors.red.withValues(alpha: 0.25);
        strokePaint.color = Colors.redAccent;
        canvas.drawCircle(Offset.zero, 18.0, glowPaint);
        canvas.drawCircle(
          Offset.zero,
          5,
          strokePaint..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          Offset.zero,
          11,
          strokePaint..style = PaintingStyle.stroke,
        );
      } else if (pu.type == PowerUpType.shield) {
        glowPaint.color = Colors.cyan.withValues(alpha: 0.2);
        strokePaint.color = Colors.cyanAccent;
        canvas.drawCircle(Offset.zero, 18.0, glowPaint);
        Path sPath = Path();
        sPath.moveTo(0, -11);
        sPath.lineTo(9, -4);
        sPath.lineTo(6, 8);
        sPath.lineTo(-6, 8);
        sPath.lineTo(-9, -4);
        sPath.close();
        canvas.drawPath(sPath, strokePaint);
      } else if (pu.type == PowerUpType.doubleDamage) {
        glowPaint.color = Colors.orange.withValues(alpha: 0.2);
        strokePaint.color = Colors.orangeAccent;
        canvas.drawCircle(Offset.zero, 18.0, glowPaint);
        Path dPath = Path();
        dPath.moveTo(-8, 4);
        dPath.lineTo(0, -4);
        dPath.lineTo(8, 4);
        dPath.moveTo(-8, 10);
        dPath.lineTo(0, 2);
        dPath.lineTo(8, 10);
        canvas.drawPath(dPath, strokePaint..style = PaintingStyle.stroke);
      }
      canvas.restore();
    }

    if (engine.merchant != null) {
      final merchant = engine.merchant!;
      if (RenderCulling.circleIsVisible(
        itemView,
        merchant.position,
        merchant.size * 2,
      )) {
        final pulse = 1.0 + sin(time * 4.0) * 0.08;
      canvas.save();
      canvas.translate(merchant.position.dx, merchant.position.dy);
      canvas.scale(pulse);
      canvas.drawCircle(
        Offset.zero,
        merchant.size * 1.5,
        Paint()
          ..color = Colors.amberAccent.withValues(alpha: 0.18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
      canvas.drawCircle(
        Offset.zero,
        merchant.size,
        Paint()
          ..color = Colors.black
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        Offset.zero,
        merchant.size,
        Paint()
          ..color = Colors.amberAccent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      final merchantIcon = TextPainter(
        text: const TextSpan(
          text: '₿',
          style: TextStyle(
            color: Colors.amberAccent,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      merchantIcon.paint(
        canvas,
        Offset(-merchantIcon.width / 2, -merchantIcon.height / 2),
      );
        canvas.restore();
      }
    }

    for (var obs in engine.obstacles) {
      if (!RenderCulling.circleIsVisible(itemView, obs.position, obs.radius + 24)) {
        continue;
      }
      Color baseColor = obs.isDestroyable
          ? engine.selectedMap.secondaryColor
          : engine.selectedMap.primaryColor;
      canvas.drawCircle(
        obs.position,
        obs.radius,
        Paint()
          ..color = baseColor.withValues(alpha: 0.15)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        obs.position,
        obs.radius,
        Paint()
          ..color = baseColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.save();
      canvas.translate(obs.position.dx, obs.position.dy);
      canvas.rotate(obs.position.dx);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: obs.radius * 0.5,
          height: obs.radius * 0.5,
        ),
        Paint()
          ..color = baseColor.withValues(alpha: 0.1)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: obs.radius * 0.5,
          height: obs.radius * 0.5,
        ),
        Paint()
          ..color = Colors.white30
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.restore();
      if (obs.isDestroyable && obs.health < obs.maxHealth) {
        double hpPercent = (obs.health / obs.maxHealth).clamp(0.0, 1.0);
        canvas.drawArc(
          Rect.fromCircle(center: obs.position, radius: obs.radius + 6),
          -pi / 2,
          2 * pi * hpPercent,
          false,
          Paint()
            ..color = Colors.orangeAccent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5,
        );
      }
    }

    for (var p in engine.particles) {
      if (!RenderCulling.circleIsVisible(itemView, p.position, 42)) continue;
      double lifetimePercent = (p.life / p.maxLife).clamp(0.0, 1.0);
      Paint particlePaint = Paint()
        ..color = p.color.withValues(alpha: lifetimePercent)
        ..blendMode = BlendMode.plus
        ..style = PaintingStyle.fill;
      canvas.save();
      canvas.translate(p.position.dx, p.position.dy);
      double angle = atan2(p.velocity.dy, p.velocity.dx);
      canvas.rotate(angle);
      double speed = p.velocity.distance;
      double length = 5.0 + speed * 0.06;
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: length, height: 3.5),
        particlePaint,
      );
      canvas.restore();
    }
  }

  static void _drawStackValue(
    Canvas canvas,
    Offset position,
    String text,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(position.dx - painter.width / 2, position.dy));
  }
}
