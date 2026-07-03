import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/enemy_theme.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/core/assets/sprite_cache.dart';
import 'package:vector_pulse/presentation/rendering/characters/character_dispatcher.dart';
import 'package:vector_pulse/presentation/rendering/characters/skin_sprite_renderer.dart';
import 'package:vector_pulse/presentation/rendering/render_culling.dart';

class EntityPainter {
  static const int _enemyModelFrames = 24;
  static const double _enemyModelFps = 12.0;
  static const int _enemyModelCacheLimit = 720;
  static final Map<_EnemyModelCacheKey, ui.Picture> _enemyModelPictureCache =
      {};

  static int get debugEnemyModelCacheSize => _enemyModelPictureCache.length;

  static void clearEnemyModelCache() {
    for (final picture in _enemyModelPictureCache.values) {
      picture.dispose();
    }
    _enemyModelPictureCache.clear();
  }

  static void warmEnemyModelCacheForMap(int mapId) {
    for (final type in EnemyType.values) {
      for (var frame = 0; frame < _enemyModelFrames; frame++) {
        _enemyModelPicture(
          _EnemyModelCacheKey(
            mapId: mapId,
            type: type,
            sizeBucket: _enemyVisualSizeForType(type).round(),
            frame: frame,
            isDashing: false,
          ),
        );
      }
      if (type == EnemyType.dasher || type == EnemyType.charger) {
        for (var frame = 0; frame < _enemyModelFrames; frame++) {
          _enemyModelPicture(
            _EnemyModelCacheKey(
              mapId: mapId,
              type: type,
              sizeBucket: _enemyVisualSizeForType(type).round(),
              frame: frame,
              isDashing: true,
            ),
          );
        }
      }
    }
    _trimEnemyModelCache();
  }

  static double _enemyVisualSizeForType(EnemyType type) {
    return switch (type) {
      EnemyType.standard => 27.0,
      EnemyType.fast => 17.0,
      EnemyType.tank => 52.0,
      EnemyType.dasher => 24.0,
      EnemyType.swarmer => 14.0,
      EnemyType.zigzag => 25.0,
      EnemyType.charger => 32.0,
    };
  }

  static int _enemyAnimationFrame(double time) {
    final frame = (time * _enemyModelFps).floor() % _enemyModelFrames;
    return frame < 0 ? frame + _enemyModelFrames : frame;
  }

  static ui.Picture _enemyModelPicture(_EnemyModelCacheKey key) {
    final cached = _enemyModelPictureCache[key];
    if (cached != null) return cached;

    final recorder = ui.PictureRecorder();
    final modelCanvas = Canvas(recorder);
    final modelEnemy = Enemy(
      position: Offset.zero,
      size: key.sizeBucket.toDouble(),
      speed: 0,
      type: key.type,
      mapId: key.mapId,
      maxHealth: 1,
      damage: 0,
    )..state = key.isDashing ? 2 : 0;

    _drawEnemyModel(modelCanvas, modelEnemy, key.frame / _enemyModelFps);
    final picture = recorder.endRecording();
    _enemyModelPictureCache[key] = picture;
    _trimEnemyModelCache();
    return picture;
  }

  static void _trimEnemyModelCache() {
    if (_enemyModelPictureCache.length <= _enemyModelCacheLimit) return;
    final overflow = _enemyModelPictureCache.length - _enemyModelCacheLimit;
    final keysToRemove = _enemyModelPictureCache.keys
        .take(overflow + 48)
        .toList();
    for (final key in keysToRemove) {
      _enemyModelPictureCache.remove(key)?.dispose();
    }
  }

  static Color getEnemyColor(EnemyType type, {int mapId = 1}) {
    return enemyVariantFor(mapId, type).primaryColor;
  }

  static void drawEnemyShape(Canvas canvas, Enemy enemy, GameEngine engine) {
    final time = enemy.stateTimer + enemy.visualSeed;
    final toPlayer = engine.player.position - enemy.position;
    final facing = atan2(toPlayer.dy, toPlayer.dx);
    final breathing = 1.0 + sin(time * 4.2) * 0.055;
    final isDashing =
        (enemy.type == EnemyType.dasher || enemy.type == EnemyType.charger) &&
        enemy.state == 2;
    final key = _EnemyModelCacheKey(
      mapId: enemy.mapId,
      type: enemy.type,
      sizeBucket: enemy.size.round(),
      frame: _enemyAnimationFrame(time),
      isDashing: isDashing,
    );

    canvas.save();
    canvas.translate(enemy.position.dx, enemy.position.dy);
    canvas.rotate(facing);
    canvas.scale(
      isDashing ? 1.32 : breathing,
      isDashing ? 0.72 : 1 / breathing,
    );
    canvas.drawPicture(_enemyModelPicture(key));
    canvas.restore();
  }

  static void _drawEnemyModel(
    Canvas canvas,
    Enemy enemy,
    double time,
  ) {
    final variant = enemyVariantFor(enemy.mapId, enemy.type);
    final color = variant.primaryColor;
    final secondaryColor = variant.secondaryColor;
    final s = enemy.size / 2;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, s * 0.72),
        width: s * 2.1,
        height: s * 0.62,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(
      Offset.zero,
      s * 1.55,
      Paint()
        ..color = color.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    Path polygon(
      int sides,
      double radius, {
      double rotation = 0,
      double alternate = 1,
    }) {
      final path = Path();
      for (var i = 0; i < sides; i++) {
        final angle = rotation + i * 2 * pi / sides;
        final r = i.isEven ? radius : radius * alternate;
        final point = Offset(cos(angle), sin(angle)) * r;
        i == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      return path..close();
    }

    void drawBody(Path path, {double stroke = 1.8}) {
      canvas.drawPath(
        path,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.78),
                  color,
                  const Color(0xFF070910),
                ],
                stops: const [0, 0.32, 1],
              ).createShader(
                Rect.fromCircle(center: Offset.zero, radius: s * 1.45),
              ),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }

    void drawCore(double radius, {Offset center = Offset.zero}) {
      canvas.drawCircle(
        center,
        radius * (1.8 + sin(time * 7) * 0.18),
        Paint()
          ..color = color.withValues(alpha: 0.38)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(center, radius, Paint()..color = Colors.white);
      canvas.drawCircle(
        center + Offset(radius * 0.22, -radius * 0.2),
        radius * 0.46,
        Paint()..color = secondaryColor,
      );
    }

    void drawMapAccent() {
      final paint = Paint()
        ..color = secondaryColor.withValues(alpha: 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, s * 0.08)
        ..strokeCap = StrokeCap.round;
      switch (enemy.mapId) {
        case 1:
          canvas.drawLine(Offset(-s, 0), Offset(s, 0), paint);
          canvas.drawLine(Offset(0, -s), Offset(0, s), paint);
        case 2:
          canvas.drawArc(
            Rect.fromCircle(center: Offset.zero, radius: s * 0.88),
            time,
            pi * 1.25,
            false,
            paint,
          );
        case 3:
          for (var i = 0; i < 4; i++) {
            canvas.save();
            canvas.rotate(i * pi / 2 + time * 0.15);
            canvas.drawLine(Offset(s * 0.42, 0), Offset(s * 1.14, 0), paint);
            canvas.restore();
          }
        case 4:
          canvas.drawCircle(Offset.zero, s * 0.78, paint);
          canvas.drawCircle(Offset.zero, s * 0.42, paint);
        case 5:
          canvas.drawPath(
            Path()
              ..moveTo(0, -s * 1.05)
              ..lineTo(s * 0.9, 0)
              ..lineTo(0, s * 1.05)
              ..lineTo(-s * 0.9, 0)
              ..close(),
            paint,
          );
        case 6:
          for (var i = 0; i < 8; i++) {
            canvas.save();
            canvas.rotate(i * pi / 4 + time * 0.25);
            canvas.drawLine(Offset(s * 0.68, 0), Offset(s * 0.96, 0), paint);
            canvas.restore();
          }
        case 7:
          final wave = Path();
          for (var i = 0; i <= 8; i++) {
            final x = -s + i * s * 0.25;
            final y = sin(i * 1.2 + time * 3) * s * 0.18;
            i == 0 ? wave.moveTo(x, y) : wave.lineTo(x, y);
          }
          canvas.drawPath(wave, paint);
        case 8:
          for (var ix = -1; ix <= 1; ix++) {
            for (var iy = -1; iy <= 1; iy++) {
              if ((ix + iy + enemy.type.index).isEven) {
                canvas.drawRect(
                  Rect.fromCenter(
                    center: Offset(ix * s * 0.36, iy * s * 0.36),
                    width: s * 0.16,
                    height: s * 0.16,
                  ),
                  Paint()..color = secondaryColor.withValues(alpha: 0.56),
                );
              }
            }
          }
        case 9:
          for (var i = 0; i < 6; i++) {
            canvas.save();
            canvas.rotate(i * pi / 3);
            canvas.drawLine(Offset.zero, Offset(s * 0.92, 0), paint);
            canvas.restore();
          }
        case 10:
          canvas.drawCircle(Offset.zero, s * 0.92, paint);
          canvas.drawCircle(Offset.zero, s * 0.58, paint);
          canvas.drawLine(Offset(-s * 0.72, 0), Offset(s * 0.72, 0), paint);
        default:
          canvas.drawCircle(Offset.zero, s * 0.68, paint);
      }
    }

    switch (enemy.type) {
      case EnemyType.standard:
        for (final side in [-1.0, 1.0]) {
          final clawWave = sin(time * 5 + side) * s * 0.16;
          final arm = Path()
            ..moveTo(-s * 0.15, side * s * 0.42)
            ..quadraticBezierTo(
              s * 0.55,
              side * (s * 0.75 + clawWave),
              s * 1.15,
              side * s * 0.72,
            )
            ..quadraticBezierTo(
              s * 0.72,
              side * s * 0.42,
              s * 0.38,
              side * s * 0.18,
            );
          canvas.drawPath(
            arm,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = s * 0.26
              ..strokeCap = StrokeCap.round,
          );
          final claw = Path()
            ..moveTo(s * 1.02, side * s * 0.68)
            ..lineTo(s * 1.42, side * s * 0.42)
            ..lineTo(s * 1.22, side * s * 0.88)
            ..close();
          canvas.drawPath(claw, Paint()..color = Colors.white70);
        }
        drawBody(polygon(8, s, rotation: pi / 8, alternate: 0.78));
        drawCore(s * 0.25);
      case EnemyType.fast:
        for (var i = 0; i < 3; i++) {
          final wave = sin(time * 11 + i) * s * 0.18;
          canvas.drawLine(
            Offset(-s * (0.55 + i * 0.3), wave),
            Offset(-s * (1.35 + i * 0.5), wave * 1.8),
            Paint()
              ..color = color.withValues(alpha: 0.52 - i * 0.12)
              ..strokeWidth = 3.2 - i * 0.6
              ..strokeCap = StrokeCap.round,
          );
        }
        final razor = Path()
          ..moveTo(s * 1.45, 0)
          ..lineTo(-s * 0.55, -s * 0.78)
          ..lineTo(-s * 0.2, -s * 0.12)
          ..lineTo(-s * 1.0, 0)
          ..lineTo(-s * 0.2, s * 0.12)
          ..lineTo(-s * 0.55, s * 0.78)
          ..close();
        drawBody(razor);
        drawCore(s * 0.2, center: Offset(s * 0.25, 0));
      case EnemyType.tank:
        canvas.save();
        canvas.rotate(time * 0.42);
        for (var i = 0; i < 6; i++) {
          canvas.save();
          canvas.rotate(i * pi / 3);
          final plate = Path()
            ..moveTo(s * 0.52, -s * 0.45)
            ..lineTo(s * 1.18, -s * 0.28)
            ..lineTo(s * 1.28, s * 0.28)
            ..lineTo(s * 0.52, s * 0.45)
            ..close();
          canvas.drawPath(plate, Paint()..color = const Color(0xFF171526));
          canvas.drawPath(
            plate,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          );
          canvas.restore();
        }
        canvas.restore();
        drawBody(polygon(8, s * 0.86, rotation: pi / 8), stroke: 2.8);
        canvas.drawCircle(
          Offset.zero,
          s * 0.55,
          Paint()
            ..color = color.withValues(alpha: 0.18)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5,
        );
        drawCore(s * 0.28);
      case EnemyType.dasher:
        for (final side in [-1.0, 1.0]) {
          final blade = Path()
            ..moveTo(-s * 0.82, side * s * 0.12)
            ..quadraticBezierTo(
              s * 0.2,
              side * s * 1.12,
              s * 1.48,
              side * s * 0.32,
            )
            ..lineTo(s * 0.62, side * s * 0.12)
            ..quadraticBezierTo(
              s * 0.02,
              side * s * 0.56,
              -s * 0.82,
              side * s * 0.12,
            )
            ..close();
          canvas.drawPath(
            blade,
            Paint()
              ..color = side > 0 ? color : Colors.white.withValues(alpha: 0.8),
          );
        }
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: s * 1.45,
            height: s * 0.72,
          ),
          Paint()..color = const Color(0xFF071018),
        );
        drawCore(s * 0.22, center: Offset(s * 0.22, 0));
      case EnemyType.swarmer:
        canvas.save();
        canvas.rotate(time * 2.4);
        for (var i = 0; i < 6; i++) {
          final angle = i * pi / 3;
          final wave = sin(time * 9 + i) * 0.32;
          final start = Offset(cos(angle), sin(angle)) * s * 0.42;
          final end =
              Offset(cos(angle + wave), sin(angle + wave)) *
              s *
              (1.0 + sin(time * 6 + i) * 0.12);
          canvas.drawLine(
            start,
            end,
            Paint()
              ..color = i.isEven ? color : Colors.white54
              ..strokeWidth = 2.2
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawCircle(end, s * 0.12, Paint()..color = color);
        }
        canvas.restore();
        drawBody(polygon(10, s * 0.62, alternate: 0.72));
        drawCore(s * 0.23);
      case EnemyType.zigzag:
        canvas.rotate(sin(time * 4.6) * 0.26);
        final diamond = Path()
          ..moveTo(s * 1.15, 0)
          ..lineTo(0, -s * 0.84)
          ..lineTo(-s * 0.9, 0)
          ..lineTo(0, s * 0.84)
          ..close();
        drawBody(diamond);
        for (final side in [-1.0, 1.0]) {
          final orbit = Offset(
            sin(time * 5 + side) * s * 0.12,
            side * s * (1.04 + cos(time * 4 + side) * 0.12),
          );
          canvas.drawLine(
            Offset.zero,
            orbit,
            Paint()
              ..color = color.withValues(alpha: 0.4)
              ..strokeWidth = 1.4,
          );
          canvas.drawCircle(orbit, s * 0.18, Paint()..color = Colors.white);
          canvas.drawCircle(orbit, s * 0.09, Paint()..color = color);
        }
        drawCore(s * 0.21, center: Offset(s * 0.2, 0));
      case EnemyType.charger:
        canvas.save();
        canvas.rotate(time * (enemy.state == 2 ? 12 : 3.4));
        for (var i = 0; i < 10; i++) {
          canvas.save();
          canvas.rotate(i * pi / 5);
          final tooth = Path()
            ..moveTo(s * 0.72, -s * 0.16)
            ..lineTo(s * 1.22, 0)
            ..lineTo(s * 0.72, s * 0.16)
            ..close();
          canvas.drawPath(
            tooth,
            Paint()..color = i.isEven ? color : Colors.white70,
          );
          canvas.restore();
        }
        canvas.restore();
        final ram = Path()
          ..moveTo(s * 1.52, -s * 0.14)
          ..lineTo(s * 0.7, -s * 0.62)
          ..lineTo(-s * 0.82, -s * 0.54)
          ..lineTo(-s * 0.98, 0)
          ..lineTo(-s * 0.82, s * 0.54)
          ..lineTo(s * 0.7, s * 0.62)
          ..lineTo(s * 1.52, s * 0.14)
          ..lineTo(s * 0.7, 0)
          ..close();
        drawBody(ram, stroke: 2.4);
        final flameLength = s * (0.55 + sin(time * 17) * 0.18);
        final flame = Path()
          ..moveTo(-s * 0.88, -s * 0.25)
          ..lineTo(-s * 0.88 - flameLength, 0)
          ..lineTo(-s * 0.88, s * 0.25)
          ..close();
        canvas.drawPath(flame, Paint()..color = Colors.cyanAccent);
        drawCore(s * 0.24, center: Offset(s * 0.12, 0));
    }
    drawMapAccent();
  }

  static void _drawEnemyCombatEffects(
    Canvas canvas,
    Enemy enemy,
    GameEngine engine,
  ) {
    final color = getEnemyColor(enemy.type, mapId: enemy.mapId);
    if (enemy.visualPulse > 0) {
      final progress = 1 - enemy.visualPulse;
      canvas.drawCircle(
        enemy.position,
        enemy.size * (0.65 + progress * 0.85),
        Paint()
          ..color = color.withValues(alpha: enemy.visualPulse * 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }

    if (enemy.type == EnemyType.tank && enemy.state == 1) {
      final progress = (enemy.abilityTimer / 0.78).clamp(0.0, 1.0);
      canvas.drawCircle(
        enemy.position,
        205 * progress,
        Paint()
          ..color = Colors.deepPurpleAccent.withValues(
            alpha: 0.18 + progress * 0.28,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 - progress * 2,
      );
    }

    final isAiming =
        (enemy.type == EnemyType.dasher || enemy.type == EnemyType.charger) &&
        enemy.state == 1;
    if (isAiming) {
      final chargeDuration = enemy.type == EnemyType.charger ? 0.72 : 0.42;
      final progress = (enemy.abilityTimer / chargeDuration).clamp(0.0, 1.0);
      final length = enemy.type == EnemyType.charger ? 410.0 : 245.0;
      final direction = enemy.dashDir == Offset.zero
          ? (engine.player.position - enemy.position).normalize()
          : enemy.dashDir;
      canvas.drawLine(
        enemy.position,
        enemy.position + direction * length,
        Paint()
          ..color = color.withValues(alpha: 0.22 + progress * 0.55)
          ..strokeWidth = 2 + progress * 3
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        enemy.position,
        enemy.size * (0.7 + progress * 0.45),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45 + progress * 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }

    final isDashing =
        (enemy.type == EnemyType.dasher || enemy.type == EnemyType.charger) &&
        enemy.state == 2 &&
        enemy.dashDir != Offset.zero;
    if (isDashing) {
      for (var i = 1; i <= 3; i++) {
        canvas.drawCircle(
          enemy.position - enemy.dashDir * enemy.size * i.toDouble() * 0.55,
          enemy.size * (0.48 - i * 0.08),
          Paint()..color = color.withValues(alpha: 0.28 / i),
        );
      }
    }
  }

  static void _drawForgeBoss(Canvas canvas, Boss boss, double time) {
    final phaseColor = switch (boss.phase) {
      BossPhase.sentinel => Colors.amberAccent,
      BossPhase.fracture => Colors.deepOrangeAccent,
      BossPhase.overload => Colors.redAccent,
    };
    final assembly = boss.phaseTransitionTimer <= 0
        ? 1.0
        : (1 - boss.phaseTransitionTimer / 2.4).clamp(0.0, 1.0).toDouble();
    final armorLayers = switch (boss.phase) {
      BossPhase.sentinel => 1,
      BossPhase.fracture => 2,
      BossPhase.overload => 3,
    };

    canvas.save();
    final pulse = 1 + sin(time * 4) * 0.025;
    canvas.scale(pulse);
    canvas.drawCircle(
      Offset.zero,
      boss.size * 1.72,
      Paint()
        ..color = phaseColor.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25),
    );

    canvas.save();
    canvas.rotate(time * (boss.phase == BossPhase.overload ? 1.15 : 0.55));
    for (var i = 0; i < 16; i++) {
      canvas.save();
      canvas.rotate(i * 2 * pi / 16);
      final tooth = Rect.fromCenter(
        center: Offset(0, -boss.size * 1.25),
        width: i.isEven ? 13 : 8,
        height: 25,
      );
      canvas.drawRect(
        tooth,
        Paint()..color = i.isEven ? phaseColor : Colors.white38,
      );
      canvas.restore();
    }
    canvas.restore();

    for (var layer = 0; layer < armorLayers; layer++) {
      final pieces = 6 + layer * 2;
      for (var i = 0; i < pieces; i++) {
        final angle =
            i * 2 * pi / pieces +
            layer * 0.22 +
            time * (layer.isEven ? 0.18 : -0.14);
        final assembledRadius = 54.0 + layer * 25;
        final incomingRadius = assembledRadius + 120 + layer * 30;
        final radius =
            incomingRadius + (assembledRadius - incomingRadius) * assembly;
        final center = Offset(cos(angle), sin(angle)) * radius;
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(angle + pi / 2);
        final plate = Path()
          ..moveTo(-17 - layer * 2, 9)
          ..lineTo(-12, -10)
          ..lineTo(12, -10)
          ..lineTo(17 + layer * 2, 9)
          ..lineTo(0, 17)
          ..close();
        canvas.drawPath(
          plate,
          Paint()
            ..shader = LinearGradient(
              colors: [
                const Color(0xFF151515),
                phaseColor.withValues(alpha: 0.78),
              ],
            ).createShader(const Rect.fromLTWH(-20, -15, 40, 35)),
        );
        canvas.drawPath(
          plate,
          Paint()
            ..color = phaseColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        canvas.restore();
      }
    }

    if (boss.phase == BossPhase.overload) {
      for (var side in [-1.0, 1.0]) {
        final arm = Path()
          ..moveTo(side * 34, -25)
          ..lineTo(side * 92, -48)
          ..lineTo(side * 116, -18)
          ..lineTo(side * 74, 2)
          ..lineTo(side * 42, 22)
          ..close();
        canvas.drawPath(arm, Paint()..color = const Color(0xFF1C1C1C));
        canvas.drawPath(
          arm,
          Paint()
            ..color = phaseColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
      }
    }

    final core = Path();
    for (var i = 0; i < 6; i++) {
      final angle = -pi / 2 + i * pi / 3;
      final point = Offset(cos(angle), sin(angle)) * 43.0;
      i == 0
          ? core.moveTo(point.dx, point.dy)
          : core.lineTo(point.dx, point.dy);
    }
    core.close();
    canvas.drawPath(core, Paint()..color = const Color(0xFF090909));
    canvas.drawPath(
      core,
      Paint()
        ..color = phaseColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    final furnaceColor = boss.vulnerabilityTimer > 0
        ? Colors.cyanAccent
        : phaseColor;
    canvas.drawCircle(
      Offset.zero,
      25 + sin(time * 8) * 4,
      Paint()
        ..color = furnaceColor.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(Offset.zero, 16, Paint()..color = furnaceColor);
    canvas.drawRect(
      const Rect.fromLTWH(-5, -25, 10, 50),
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
    canvas.restore();
  }

  static void _drawNullBoss(Canvas canvas, Boss boss, double time) {
    final phaseColor = switch (boss.phase) {
      BossPhase.sentinel => const Color(0xFF7C4DFF),
      BossPhase.fracture => const Color(0xFF18FFFF),
      BossPhase.overload => Colors.white,
    };
    final transition = boss.phaseTransitionTimer <= 0
        ? 1.0
        : (1 - boss.phaseTransitionTimer / 2.4).clamp(0.0, 1.0).toDouble();
    final shellCount = switch (boss.phase) {
      BossPhase.sentinel => 1,
      BossPhase.fracture => 2,
      BossPhase.overload => 3,
    };

    canvas.save();
    canvas.drawCircle(
      Offset.zero,
      boss.size * 1.8,
      Paint()
        ..color = phaseColor.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );

    if (boss.phase != BossPhase.sentinel) {
      for (var mirror = -1; mirror <= 1; mirror += 2) {
        canvas.save();
        canvas.translate(
          mirror * (90 + sin(time * 2.7) * 14) * transition,
          cos(time * 2.1 + mirror) * 18,
        );
        canvas.scale(0.62, 0.62);
        canvas.rotate(mirror * time * 0.35);
        canvas.drawCircle(
          Offset.zero,
          46,
          Paint()
            ..color = phaseColor.withValues(alpha: 0.08)
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          Offset.zero,
          46,
          Paint()
            ..color = phaseColor.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
        canvas.restore();
      }
    }

    for (var shell = 0; shell < shellCount; shell++) {
      canvas.save();
      canvas.rotate(time * (shell.isEven ? 0.52 : -0.67) + shell * pi / 4);
      final radius = (57.0 + shell * 27) * transition;
      final diamond = Path()
        ..moveTo(0, -radius)
        ..lineTo(radius * 0.72, 0)
        ..lineTo(0, radius)
        ..lineTo(-radius * 0.72, 0)
        ..close();
      canvas.drawPath(
        diamond,
        Paint()
          ..color = shell.isEven
              ? phaseColor.withValues(alpha: 0.16)
              : const Color(0xFF7C4DFF).withValues(alpha: 0.14)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        diamond,
        Paint()
          ..color = shell.isEven ? phaseColor : const Color(0xFF7C4DFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 - shell * 0.45,
      );
      canvas.restore();
    }

    if (boss.phase == BossPhase.overload) {
      for (var i = 0; i < 10; i++) {
        final angle = -time * 1.2 + i * 2 * pi / 10;
        final radius = 128 + sin(time * 5 + i) * 9;
        final center = Offset(cos(angle), sin(angle)) * radius;
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(angle);
        final shard = Path()
          ..moveTo(15, 0)
          ..lineTo(-9, -5)
          ..lineTo(-3, 0)
          ..lineTo(-9, 5)
          ..close();
        canvas.drawPath(
          shard,
          Paint()
            ..color = i.isEven
                ? const Color(0xFF18FFFF)
                : const Color(0xFF7C4DFF),
        );
        canvas.restore();
      }
    }

    canvas.drawCircle(Offset.zero, 38, Paint()..color = Colors.black);
    canvas.drawCircle(
      Offset.zero,
      38,
      Paint()
        ..color = phaseColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final eyeColor = boss.vulnerabilityTimer > 0
        ? Colors.amberAccent
        : phaseColor;
    canvas.drawOval(
      const Rect.fromLTRB(-28, -10, 28, 10),
      Paint()..color = eyeColor.withValues(alpha: 0.8),
    );
    canvas.drawCircle(Offset.zero, 7, Paint()..color = Colors.black);
    canvas.drawCircle(const Offset(-2, -2), 2.5, Paint()..color = Colors.white);
    canvas.restore();
  }

  static bool _drawNewBoss(Canvas canvas, Boss boss, double time) {
    switch (boss.archetype) {
      case BossArchetype.tesseract:
        if (boss.phase == BossPhase.overload) {
          final pulse = 1.0 + sin(time * 18) * 0.18;
          canvas.drawCircle(
            Offset.zero,
            boss.size * 1.8 * pulse,
            Paint()
              ..color = const Color(0xFFFF2BD6).withValues(alpha: 0.16)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
          );
          for (var i = 0; i < 8; i++) {
            final angle = time * 2.9 + i * pi / 4;
            final start = Offset(cos(angle), sin(angle)) * boss.size * 0.55;
            final end = Offset(cos(angle), sin(angle)) * boss.size * 2.2;
            canvas.drawLine(
              start,
              end,
              Paint()
                ..color = Colors.white.withValues(alpha: 0.55)
                ..strokeWidth = 2.4,
            );
          }
          return true;
        }

        if (boss.phase == BossPhase.fracture) {
          final tile = boss.size * 0.46;
          final centers = [
            Offset.zero,
            Offset(tile, 0),
            Offset(-tile, 0),
            Offset(0, tile),
            Offset(0, -tile),
            Offset(tile * 2, 0),
            Offset(-tile * 2, 0),
            Offset(0, -tile * 2),
          ];
          canvas.save();
          canvas.rotate(boss.patternAngle * 0.82 + time * 0.35);
          final netPath = Path();
          for (final center in centers) {
            final rect = Rect.fromCenter(
              center: center,
              width: tile,
              height: tile,
            );
            netPath.addRect(rect);
          }
          canvas.drawPath(
            netPath,
            Paint()
              ..color = const Color(0xFFFF2BD6).withValues(alpha: 0.3)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
          );
          canvas.drawPath(
            netPath,
            Paint()
              ..color = const Color(0xFF00E5FF).withValues(alpha: 0.88)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.5,
          );
          canvas.drawLine(
            Offset(-tile * 2.5, 0),
            Offset(tile * 2.5, 0),
            Paint()
              ..color = Colors.white.withValues(alpha: 0.65)
              ..strokeWidth = 3,
          );
          canvas.drawLine(
            Offset(0, -tile * 2.5),
            Offset(0, tile * 1.5),
            Paint()
              ..color = Colors.white.withValues(alpha: 0.65)
              ..strokeWidth = 3,
          );
          canvas.restore();
          return true;
        }

        const vertices = [
          [-1.0, -1.0, -1.0],
          [1.0, -1.0, -1.0],
          [1.0, 1.0, -1.0],
          [-1.0, 1.0, -1.0],
          [-1.0, -1.0, 1.0],
          [1.0, -1.0, 1.0],
          [1.0, 1.0, 1.0],
          [-1.0, 1.0, 1.0],
        ];
        const edges = [
          [0, 1],
          [1, 2],
          [2, 3],
          [3, 0],
          [4, 5],
          [5, 6],
          [6, 7],
          [7, 4],
          [0, 4],
          [1, 5],
          [2, 6],
          [3, 7],
        ];
        Offset project(List<double> vertex, double scale, double phaseOffset) {
          var x = vertex[0];
          var y = vertex[1];
          var z = vertex[2];
          final ax = time * 0.72 + phaseOffset;
          final ay = time * 0.53 + phaseOffset * 0.7;
          final az = time * 0.39 + phaseOffset * 0.4;
          var y1 = y * cos(ax) - z * sin(ax);
          var z1 = y * sin(ax) + z * cos(ax);
          y = y1;
          z = z1;
          var x1 = x * cos(ay) + z * sin(ay);
          z1 = -x * sin(ay) + z * cos(ay);
          x = x1;
          z = z1;
          x1 = x * cos(az) - y * sin(az);
          y1 = x * sin(az) + y * cos(az);
          final depth = 2.8 / (2.8 + z);
          return Offset(x1 * depth * scale, y1 * depth * scale);
        }

        final outer = vertices
            .map((vertex) => project(vertex, boss.size * 0.74, 0.0))
            .toList();
        final inner = vertices
            .map((vertex) => project(vertex, boss.size * 0.42, 1.1))
            .toList();
        final outerPath = Path();
        final innerPath = Path();
        for (final edge in edges) {
          outerPath
            ..moveTo(outer[edge[0]].dx, outer[edge[0]].dy)
            ..lineTo(outer[edge[1]].dx, outer[edge[1]].dy);
          innerPath
            ..moveTo(inner[edge[0]].dx, inner[edge[0]].dy)
            ..lineTo(inner[edge[1]].dx, inner[edge[1]].dy);
        }
        final glow = Paint()
          ..color = const Color(0xFF00E5FF).withValues(alpha: 0.38)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
        final line = Paint()
          ..color = const Color(0xFF00E5FF).withValues(alpha: 0.92)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2;
        final bridge = Paint()
          ..color = Colors.white.withValues(alpha: 0.36)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8;
        canvas.drawPath(outerPath, glow);
        canvas.drawPath(innerPath, glow);
        canvas.drawPath(outerPath, line);
        canvas.drawPath(innerPath, line);
        for (var i = 0; i < outer.length; i++) {
          canvas.drawLine(outer[i], inner[i], bridge);
          canvas.drawCircle(
            outer[i],
            3.8,
            Paint()..color = Colors.white.withValues(alpha: 0.82),
          );
        }
        return true;

      case BossArchetype.pulsar:
        if (boss.phase == BossPhase.fracture) {
          final flicker = 1.0 + sin(time * 26.0) * 0.24;
          canvas.drawCircle(
            Offset.zero,
            42.0 * flicker,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.16)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.0,
          );
          canvas.drawCircle(
            Offset.zero,
            10.0 * flicker,
            Paint()
              ..color = Colors.white
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
          );
          canvas.drawCircle(
            Offset.zero,
            3.4,
            Paint()..color = const Color(0xFFFFEA00),
          );
          return true;
        }

        final coreRadius = boss.phase == BossPhase.overload
            ? boss.size * (0.82 + sin(time * 12) * 0.06)
            : boss.size * (0.62 + sin(time * 5.2) * 0.16);
        final haloColor = boss.phase == BossPhase.overload
            ? Colors.white
            : const Color(0xFFFFEA00);
        for (var r = 0.55; r <= 1.65; r += 0.28) {
          canvas.drawCircle(
            Offset.zero,
            coreRadius * r + sin(time * 4.4 + r) * 5,
            Paint()
              ..color = haloColor.withValues(alpha: 0.10)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6,
          );
        }
        for (var arm = 0; arm < 2; arm++) {
          final path = Path();
          for (var i = 0; i < 52; i++) {
            final t = i / 51;
            final angle = boss.patternAngle * 0.7 + arm * pi + t * pi * 4.0;
            final radius = coreRadius * (0.32 + t * 1.62);
            final point = Offset(cos(angle), sin(angle)) * radius;
            i == 0
                ? path.moveTo(point.dx, point.dy)
                : path.lineTo(point.dx, point.dy);
          }
          canvas.drawPath(
            path,
            Paint()
              ..color = const Color(0xFF80D8FF).withValues(alpha: 0.58)
              ..style = PaintingStyle.stroke
              ..strokeWidth = boss.phase == BossPhase.overload ? 3.5 : 5
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.drawCircle(
          Offset.zero,
          coreRadius,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.18)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
        );
        canvas.drawCircle(
          Offset.zero,
          coreRadius * 0.72,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          Offset.zero,
          coreRadius * 0.42,
          Paint()..color = const Color(0xFFFFEA00).withValues(alpha: 0.86),
        );
        if (boss.phase == BossPhase.overload) {
          for (var i = 0; i < 10; i++) {
            final angle = time * 0.8 + i * pi / 5;
            canvas.drawLine(
              Offset(cos(angle), sin(angle)) * (coreRadius * 0.9),
              Offset(cos(angle), sin(angle)) * (coreRadius * 1.75),
              Paint()
                ..color = Colors.white.withValues(alpha: 0.62)
                ..strokeWidth = 2.2,
            );
          }
        }
        return true;

      case BossArchetype.ferroSwarm:
        if (boss.phase == BossPhase.sentinel) {
          canvas.drawCircle(
            Offset.zero,
            boss.size * 0.92,
            Paint()
              ..color = Colors.black.withValues(alpha: 0.32)
              ..style = PaintingStyle.fill,
          );
          canvas.drawCircle(
            Offset.zero,
            boss.size,
            Paint()
              ..color = const Color(0xFFFF6D00).withValues(alpha: 0.16)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6,
          );
        }
        final blackPath = Path();
        final hotPath = Path();
        final source = boss.ferroTriangles;
        final count = source.isEmpty ? 120 : source.length;
        for (var i = 0; i < count; i++) {
          final fallbackAngle = i * 2.399 + time * 0.35;
          final fallbackRadius = boss.size * sqrt((i + 1) / count);
          final local = source.isEmpty
              ? Offset(cos(fallbackAngle), sin(fallbackAngle)) * fallbackRadius
              : source[i].position - boss.position;
          final velocity = source.isEmpty ? Offset.zero : source[i].velocity;
          final angle = velocity.distance > 1
              ? atan2(velocity.dy, velocity.dx)
              : fallbackAngle;
          final seed = source.isEmpty ? (i % 17) / 17.0 : source[i].seed;
          final size = 4.0 + seed * 4.5;
          final path = i % 11 == 0 ? hotPath : blackPath;
          path
            ..moveTo(
              local.dx + cos(angle) * (size * 1.45),
              local.dy + sin(angle) * (size * 1.45),
            )
            ..lineTo(
              local.dx + cos(angle + 2.34) * size,
              local.dy + sin(angle + 2.34) * size,
            )
            ..lineTo(
              local.dx + cos(angle - 2.34) * size,
              local.dy + sin(angle - 2.34) * size,
            )
            ..close();
        }
        canvas.drawPath(blackPath, Paint()..color = Colors.black87);
        canvas.drawPath(
          hotPath,
          Paint()..color = const Color(0xFFFF6D00).withValues(alpha: 0.82),
        );
        return true;

      case BossArchetype.ouroboros:
        final color = switch (boss.phase) {
          BossPhase.sentinel => const Color(0xFFB388FF),
          BossPhase.fracture => const Color(0xFFFF4081),
          BossPhase.overload => Colors.white,
        };
        final coreColor = boss.vulnerabilityTimer > 0
            ? Colors.cyanAccent
            : color;

        if (boss.phase == BossPhase.fracture) {
          final thread = Path();
          for (var i = 0; i <= 110; i++) {
            final u = i / 110.0 * 2.0 - 1.0;
            final x = u * boss.size * 2.2;
            final y =
                sin(u * pi * 3.0 + time * 5.2) * boss.size * 0.34 +
                sin(u * pi * 7.0 - time * 2.4) * boss.size * 0.12;
            i == 0 ? thread.moveTo(x, y) : thread.lineTo(x, y);
          }
          canvas.drawPath(
            thread,
            Paint()
              ..color = color.withValues(alpha: 0.52)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 12
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
          );
          canvas.drawPath(
            thread,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.86)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.6
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round,
          );
          canvas.drawCircle(Offset.zero, 16, Paint()..color = coreColor);
          return true;
        }

        if (boss.phase == BossPhase.overload) {
          canvas.drawCircle(
            Offset.zero,
            boss.size * 0.95,
            Paint()
              ..color = const Color(0xFFFF4081).withValues(alpha: 0.22)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
          );
          for (var i = 0; i < 3; i++) {
            canvas.drawCircle(
              Offset.zero,
              boss.size * (0.55 + i * 0.26 + sin(time * 3 + i) * 0.025),
              Paint()
                ..color = (i.isEven ? const Color(0xFFB388FF) : color)
                    .withValues(alpha: 0.5 - i * 0.1)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3.5,
            );
          }
          canvas.drawCircle(Offset.zero, 18, Paint()..color = coreColor);
          canvas.drawCircle(Offset.zero, 7, Paint()..color = Colors.black);
          return true;
        }

        for (var layer = 0; layer < 3; layer++) {
          final path = Path();
          final layerScale = 1.0 + layer * 0.16;
          final phase = time * (0.55 + layer * 0.14) + layer * pi / 5;
          for (var i = 0; i <= 180; i++) {
            final t = i / 180 * 2 * pi + phase;
            final x = sin(t) * boss.size * 1.22 * layerScale;
            final y = sin(t * 2) * boss.size * 0.62 * layerScale;
            i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
          }
          canvas.drawPath(
            path,
            Paint()
              ..color = color.withValues(alpha: 0.54 - layer * 0.12)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 8 - layer * 1.7
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
          );
          canvas.drawPath(
            path,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.58 - layer * 0.12)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0,
          );
        }
        canvas.drawCircle(Offset.zero, 20, Paint()..color = coreColor);
        canvas.drawCircle(Offset.zero, 8, Paint()..color = Colors.black);
        return true;

      case BossArchetype.prism:
        final color = switch (boss.phase) {
          BossPhase.sentinel => const Color(0xFFE1F5FE),
          BossPhase.fracture => const Color(0xFF80D8FF),
          BossPhase.overload => const Color(0xFFFFF59D),
        };
        final coreColor = boss.vulnerabilityTimer > 0
            ? Colors.cyanAccent
            : color;

        if (boss.phase == BossPhase.overload) {
          for (var i = 0; i < 7; i++) {
            final angle = i * 2 * pi / 7 + time * 1.4;
            final radius = boss.size * (0.34 + (i % 3) * 0.18);
            canvas.save();
            canvas.translate(cos(angle) * radius, sin(angle) * radius);
            canvas.rotate(-time * 1.8 + i);
            final shard = Path()
              ..moveTo(boss.size * 0.30, 0)
              ..lineTo(-boss.size * 0.20, boss.size * 0.24)
              ..lineTo(-boss.size * 0.16, -boss.size * 0.28)
              ..close();
            canvas.drawPath(
              shard,
              Paint()
                ..color = color.withValues(alpha: 0.34)
                ..style = PaintingStyle.fill,
            );
            canvas.drawPath(
              shard,
              Paint()
                ..color = Colors.white.withValues(alpha: 0.62)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.4,
            );
            canvas.restore();
          }
          canvas.drawCircle(Offset.zero, 13, Paint()..color = coreColor);
          return true;
        }

        final shellPulse = 1.0 + sin(time * 3.2) * 0.025;
        canvas.save();
        canvas.scale(shellPulse);
        for (var i = 0; i < 14; i++) {
          final angle = i * 2 * pi / 14 + time * 0.25;
          final next = angle + pi * (0.33 + (i % 3) * 0.035);
          final outer = boss.size * (0.94 + (i % 2) * 0.18);
          final path = Path()
            ..moveTo(0, -boss.size * 0.18)
            ..lineTo(cos(angle) * outer, sin(angle) * outer)
            ..lineTo(cos(next) * boss.size * 0.92, sin(next) * boss.size * 0.92)
            ..close();
          canvas.drawPath(
            path,
            Paint()
              ..color = (i.isEven ? color : const Color(0xFFE1BEE7)).withValues(
                alpha: boss.phase == BossPhase.fracture ? 0.14 : 0.21,
              ),
          );
          canvas.drawPath(
            path,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.42)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
        }
        canvas.restore();
        if (boss.phase != BossPhase.sentinel) {
          for (var i = 0; i < 4; i++) {
            final angle = time + i * pi / 2;
            canvas.drawCircle(
              Offset(cos(angle), sin(angle)) * boss.size * 1.35,
              18,
              Paint()
                ..color = const Color(0xFF00B0FF).withValues(alpha: 0.24)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 3,
            );
          }
        }
        canvas.drawCircle(
          Offset.zero,
          boss.size * 0.30,
          Paint()
            ..color = coreColor.withValues(alpha: 0.85)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        canvas.drawCircle(
          Offset.zero,
          boss.size * 0.10,
          Paint()..color = Colors.white,
        );
        return true;

      case BossArchetype.astrolabe:
        final sheet = switch (boss.phase) {
          BossPhase.sentinel => SpriteCache.bossAstrolabeIdleSheet,
          BossPhase.fracture => SpriteCache.bossAstrolabeFractureSheet,
          BossPhase.overload => SpriteCache.bossAstrolabeOverloadSheet,
        };
        if (sheet != null) {
          const columns = 4;
          const frameCount = 16;
          final frameRate = switch (boss.phase) {
            BossPhase.sentinel => 0.0,
            BossPhase.fracture => 7.0,
            BossPhase.overload => 8.0,
          };
          final frame = boss.phase == BossPhase.sentinel
              ? 0
              : (time * frameRate).floor() % frameCount;
          final cellW = sheet.width / columns;
          final cellH = sheet.height / columns;
          final source = Rect.fromLTWH(
            (frame % columns) * cellW,
            (frame ~/ columns) * cellH,
            cellW,
            cellH,
          );
          final pulse = 1.0 + sin(time * 3.8) * 0.025;
          final drawSize =
              boss.size *
              switch (boss.phase) {
                BossPhase.sentinel => 5.62,
                BossPhase.fracture => 6.18,
                BossPhase.overload => 6.58,
              } *
              pulse;
          canvas.drawCircle(
            Offset.zero,
            drawSize * 0.32,
            Paint()
              ..color = const Color(0xFF00E5FF).withValues(alpha: 0.12)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
          );
          canvas.save();
          if (boss.phase == BossPhase.sentinel) {
            canvas.rotate(time * 0.32);
          }
          canvas.drawImageRect(
            sheet,
            source,
            Rect.fromCenter(
              center: Offset.zero,
              width: drawSize,
              height: drawSize,
            ),
            Paint()
              ..filterQuality = FilterQuality.medium
              ..isAntiAlias = true,
          );
          canvas.restore();
          return true;
        }

        final color = const Color(0xFFFFD54F);
        for (var ring = 0; ring < 4; ring++) {
          final radius = boss.size * (0.48 + ring * 0.28);
          canvas.save();
          canvas.rotate(time * (ring.isEven ? 0.8 : -0.65));
          canvas.drawCircle(
            Offset.zero,
            radius,
            Paint()
              ..color = color.withValues(alpha: 0.5 - ring * 0.08)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4,
          );
          for (var i = 0; i < 8 + ring * 2; i++) {
            final a = i * 2 * pi / (8 + ring * 2);
            canvas.drawLine(
              Offset(cos(a), sin(a)) * (radius - 8),
              Offset(cos(a), sin(a)) * (radius + 8),
              Paint()
                ..color = Colors.white.withValues(alpha: 0.48)
                ..strokeWidth = 2,
            );
          }
          canvas.restore();
        }
        return true;

      case BossArchetype.resonance:
        final sheet = switch (boss.phase) {
          BossPhase.sentinel => SpriteCache.bossResonanceSentinelSheet,
          BossPhase.fracture => SpriteCache.bossResonanceFractureSheet,
          BossPhase.overload => SpriteCache.bossResonanceOverloadSheet,
        };
        if (sheet != null) {
          const columns = 4;
          const frameCount = 16;
          final frameRate = switch (boss.phase) {
            BossPhase.sentinel => 8.0,
            BossPhase.fracture => 9.0,
            BossPhase.overload => 10.0,
          };
          final frame = (time * frameRate).floor() % frameCount;
          final cellW = sheet.width / columns;
          final cellH = sheet.height / columns;
          final source = Rect.fromLTWH(
            (frame % columns) * cellW,
            (frame ~/ columns) * cellH,
            cellW,
            cellH,
          );
          final pulse = 1.0 + sin(time * 7.5) * 0.025;
          final drawSize =
              boss.size *
              switch (boss.phase) {
                BossPhase.sentinel => 5.10,
                BossPhase.fracture => 5.72,
                BossPhase.overload => 5.58,
              } *
              pulse;
          canvas.drawCircle(
            Offset.zero,
            drawSize * 0.34,
            Paint()
              ..color = const Color(0xFF76FF03).withValues(alpha: 0.16)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
          );
          canvas.save();
          canvas.rotate(sin(time * 1.3) * 0.025);
          canvas.drawImageRect(
            sheet,
            source,
            Rect.fromCenter(
              center: Offset.zero,
              width: drawSize,
              height: drawSize,
            ),
            Paint()
              ..filterQuality = FilterQuality.medium
              ..isAntiAlias = true,
          );
          canvas.restore();
          return true;
        }

        final color = const Color(0xFF76FF03);
        for (var i = 0; i < 9; i++) {
          canvas.drawCircle(
            Offset.zero,
            boss.size * (0.25 + i * 0.18) + sin(time * 7 + i) * 5,
            Paint()
              ..color = (i.isEven ? color : const Color(0xFFFFF176)).withValues(
                alpha: 0.42 - i * 0.035,
              )
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          );
        }
        final wave = Path();
        for (var i = 0; i <= 80; i++) {
          final x = (i / 80 - 0.5) * boss.size * 2.5;
          final y = sin(i * 0.32 + time * 6) * boss.size * 0.24;
          i == 0 ? wave.moveTo(x, y) : wave.lineTo(x, y);
        }
        canvas.drawPath(
          wave,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.76)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
        return true;

      case BossArchetype.algorithm:
        final sheet = switch (boss.phase) {
          BossPhase.sentinel => SpriteCache.bossAlgorithmSentinelSheet,
          BossPhase.fracture => SpriteCache.bossAlgorithmFractureSheet,
          BossPhase.overload => SpriteCache.bossAlgorithmOverloadSheet,
        };
        if (sheet != null) {
          const columns = 4;
          const frameCount = 16;
          final frameRate = switch (boss.phase) {
            BossPhase.sentinel => 9.0,
            BossPhase.fracture => 7.5,
            BossPhase.overload => 8.5,
          };
          final frame = (time * frameRate).floor() % frameCount;
          final cellW = sheet.width / columns;
          final cellH = sheet.height / columns;
          final source = Rect.fromLTWH(
            (frame % columns) * cellW,
            (frame ~/ columns) * cellH,
            cellW,
            cellH,
          );
          final pulse = 1.0 + sin(time * 6.0) * 0.018;
          final drawSize =
              boss.size *
              switch (boss.phase) {
                BossPhase.sentinel => 3.35,
                BossPhase.fracture => 3.78,
                BossPhase.overload => 4.08,
              } *
              pulse;
          canvas.drawCircle(
            Offset.zero,
            drawSize * 0.34,
            Paint()
              ..color = const Color(0xFF00E676).withValues(alpha: 0.18)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
          );
          canvas.save();
          canvas.rotate(sin(time * 1.1) * 0.025);
          canvas.drawImageRect(
            sheet,
            source,
            Rect.fromCenter(
              center: Offset.zero,
              width: drawSize,
              height: drawSize,
            ),
            Paint()
              ..filterQuality = FilterQuality.medium
              ..isAntiAlias = true,
          );
          canvas.restore();
          return true;
        }

        final color = const Color(0xFF00E676);
        const cell = 13.0;
        for (var y = -5; y <= 5; y++) {
          for (var x = -5; x <= 5; x++) {
            final alive = ((x * 3 + y * 5 + time.floor()) % 4) != 0;
            if (!alive) continue;
            final rect = Rect.fromCenter(
              center: Offset(x * cell, y * cell),
              width: cell * 0.8,
              height: cell * 0.8,
            );
            canvas.drawRect(
              rect,
              Paint()
                ..color = color.withValues(
                  alpha: 0.25 + ((x + y).abs() % 3) * 0.18,
                ),
            );
          }
        }
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: boss.size * 1.35,
            height: boss.size * 1.35,
          ),
          Paint()
            ..color = color.withValues(alpha: 0.65)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
        return true;

      case BossArchetype.kochFractal:
        final sheet = switch (boss.phase) {
          BossPhase.sentinel => SpriteCache.bossKochSentinelSheet,
          BossPhase.fracture => SpriteCache.bossKochFractureSheet,
          BossPhase.overload => SpriteCache.bossKochOverloadSheet,
        };
        if (sheet != null) {
          const columns = 6;
          const frameCount = 24;
          final frameRate = switch (boss.phase) {
            BossPhase.sentinel => 8.5,
            BossPhase.fracture => 10.0,
            BossPhase.overload => 11.0,
          };
          final frame = (time * frameRate).floor() % frameCount;
          final cellW = sheet.width / columns;
          final cellH = sheet.height / 4;
          final source = Rect.fromLTWH(
            (frame % columns) * cellW,
            (frame ~/ columns) * cellH,
            cellW,
            cellH,
          );
          final pulse = 1.0 + sin(time * 5.4) * 0.015;
          final drawSize =
              boss.size *
              switch (boss.phase) {
                BossPhase.sentinel => 3.28,
                BossPhase.fracture => 3.62,
                BossPhase.overload => 4.18,
              } *
              pulse;
          canvas.drawCircle(
            Offset.zero,
            drawSize * 0.36,
            Paint()
              ..color = const Color(0xFF40C4FF).withValues(alpha: 0.20)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28),
          );
          canvas.save();
          canvas.rotate(
            boss.phase == BossPhase.fracture
                ? boss.patternAngle * 0.32
                : sin(time * 0.9) * 0.028,
          );
          canvas.drawImageRect(
            sheet,
            source,
            Rect.fromCenter(
              center: Offset.zero,
              width: drawSize,
              height: drawSize,
            ),
            Paint()
              ..filterQuality = FilterQuality.medium
              ..isAntiAlias = true,
          );
          canvas.restore();
          return true;
        }

        final color = const Color(0xFFB3E5FC);
        for (var side = 0; side < 6; side++) {
          canvas.save();
          canvas.rotate(side * pi / 3 + time * 0.25);
          var start = Offset.zero;
          for (var step = 1; step <= 4; step++) {
            final end = Offset(0, -boss.size * (0.36 + step * 0.23));
            canvas.drawLine(
              start,
              end,
              Paint()
                ..color = step.isEven ? Colors.white : color
                ..strokeWidth = max(1.5, 5.0 - step),
            );
            canvas.drawLine(
              end,
              end + Offset(-18 / step, 16 / step),
              Paint()..color = color.withValues(alpha: 0.8),
            );
            canvas.drawLine(
              end,
              end + Offset(18 / step, 16 / step),
              Paint()..color = color.withValues(alpha: 0.8),
            );
            start = end;
          }
          canvas.restore();
        }
        return true;

      case BossArchetype.primeArchitect:
        final sheet = switch (boss.phase) {
          BossPhase.sentinel => SpriteCache.bossPrimeSentinelSheet,
          BossPhase.fracture => SpriteCache.bossPrimeFractureSheet,
          BossPhase.overload => SpriteCache.bossPrimeOverloadSheet,
        };
        if (sheet != null) {
          const columns = 6;
          const frameCount = 24;
          final frameRate = switch (boss.phase) {
            BossPhase.sentinel => 8.0,
            BossPhase.fracture => 9.0,
            BossPhase.overload => 10.5,
          };
          final frame = (time * frameRate).floor() % frameCount;
          final cellW = sheet.width / columns;
          final cellH = sheet.height / 4;
          final source = Rect.fromLTWH(
            (frame % columns) * cellW,
            (frame ~/ columns) * cellH,
            cellW,
            cellH,
          );
          final drawSize =
              boss.size *
              switch (boss.phase) {
                BossPhase.sentinel => 3.35,
                BossPhase.fracture => 3.78,
                BossPhase.overload => 3.62,
              } *
              (1.0 + sin(time * 4.8) * 0.012);
          canvas.drawCircle(
            Offset.zero,
            drawSize * 0.36,
            Paint()
              ..color =
                  (boss.phase == BossPhase.overload
                          ? Colors.white
                          : const Color(0xFFFFD740))
                      .withValues(alpha: 0.18)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
          );
          canvas.save();
          canvas.rotate(
            boss.phase == BossPhase.overload
                ? sin(time * 0.7) * 0.018
                : boss.patternAngle * 0.08,
          );
          canvas.drawImageRect(
            sheet,
            source,
            Rect.fromCenter(
              center: Offset.zero,
              width: drawSize,
              height: drawSize,
            ),
            Paint()
              ..filterQuality = FilterQuality.medium
              ..isAntiAlias = true,
          );
          canvas.restore();
          return true;
        }

        final color = const Color(0xFFFFD740);
        for (var i = 0; i < 5; i++) {
          canvas.save();
          canvas.rotate(time * (0.25 + i * 0.08) + i * pi / 5);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: boss.size * (2.0 - i * 0.16),
              height: boss.size * (0.72 + i * 0.12),
            ),
            Paint()
              ..color = color.withValues(alpha: 0.36)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3,
          );
          canvas.restore();
        }
        final eye = Path()
          ..moveTo(0, -boss.size * 0.62)
          ..lineTo(boss.size * 0.54, 0)
          ..lineTo(0, boss.size * 0.62)
          ..lineTo(-boss.size * 0.54, 0)
          ..close();
        canvas.drawPath(
          eye,
          Paint()..color = Colors.white.withValues(alpha: 0.9),
        );
        canvas.drawPath(
          eye,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5,
        );
        canvas.drawCircle(Offset.zero, 13, Paint()..color = Colors.black);
        return true;

      default:
        return false;
    }
  }

  static void drawProceduralBoss(Canvas canvas, Boss boss, double time) {
    if (_drawNewBoss(canvas, boss, time)) return;
    if (boss.archetype == BossArchetype.forgeArchitect) {
      _drawForgeBoss(canvas, boss, time);
      return;
    }
    if (boss.archetype == BossArchetype.nullSovereign) {
      _drawNullBoss(canvas, boss, time);
      return;
    }
    final phaseColor = switch (boss.phase) {
      BossPhase.sentinel => Colors.purpleAccent,
      BossPhase.fracture => Colors.deepOrangeAccent,
      BossPhase.overload => Colors.redAccent,
    };
    final coreColor = boss.vulnerabilityTimer > 0
        ? Colors.cyanAccent
        : phaseColor;
    final attackPulse = boss.animState == BossAnimState.attack
        ? 1.0 + sin(time * 18) * 0.07
        : 1.0 + sin(time * 3.5) * 0.025;

    canvas.save();
    canvas.scale(attackPulse);
    canvas.drawCircle(
      Offset.zero,
      boss.size * 1.65,
      Paint()
        ..color = phaseColor.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );

    canvas.save();
    canvas.rotate(time * (boss.phase == BossPhase.overload ? 1.35 : 0.7));
    final segmentCount = boss.phase == BossPhase.sentinel ? 8 : 10;
    for (var i = 0; i < segmentCount; i++) {
      final start = i * 2 * pi / segmentCount + 0.08;
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: boss.size * 1.18),
        start,
        2 * pi / segmentCount - 0.22,
        false,
        Paint()
          ..color = i.isEven ? phaseColor : Colors.white70
          ..style = PaintingStyle.stroke
          ..strokeWidth = boss.phase == BossPhase.overload ? 7 : 5
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();

    canvas.save();
    canvas.rotate(-time * 0.95);
    final spikeCount = boss.phase == BossPhase.sentinel ? 6 : 8;
    for (var i = 0; i < spikeCount; i++) {
      canvas.save();
      canvas.rotate(i * 2 * pi / spikeCount);
      final spikeLength = boss.phase == BossPhase.overload ? 36.0 : 25.0;
      final spike = Path()
        ..moveTo(-8, -boss.size * 0.9)
        ..lineTo(0, -boss.size * 0.9 - spikeLength)
        ..lineTo(8, -boss.size * 0.9)
        ..close();
      canvas.drawPath(
        spike,
        Paint()..color = phaseColor.withValues(alpha: 0.82),
      );
      canvas.drawPath(
        spike,
        Paint()
          ..color = Colors.white54
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      canvas.restore();
    }
    canvas.restore();

    final body = Path();
    for (var i = 0; i < 12; i++) {
      final angle = -pi / 2 + i * pi / 6;
      final radius = i.isEven ? boss.size * 0.78 : boss.size * 0.58;
      final point = Offset(cos(angle) * radius, sin(angle) * radius);
      i == 0
          ? body.moveTo(point.dx, point.dy)
          : body.lineTo(point.dx, point.dy);
    }
    body.close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF303040),
            const Color(0xFF11111D),
            phaseColor.withValues(alpha: 0.75),
          ],
          stops: const [0.0, 0.62, 1.0],
        ).createShader(Rect.fromCircle(center: Offset.zero, radius: boss.size)),
    );
    canvas.drawPath(
      body,
      Paint()
        ..color = phaseColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    if (boss.phase != BossPhase.sentinel) {
      final shardCount = boss.phase == BossPhase.fracture ? 4 : 6;
      for (var i = 0; i < shardCount; i++) {
        final angle = time * (i.isEven ? 1.1 : -1.25) + i * 2 * pi / shardCount;
        final radius = boss.size * 1.42 + sin(time * 4 + i) * 7;
        final center = Offset(cos(angle) * radius, sin(angle) * radius);
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(angle);
        final shard = Path()
          ..moveTo(12, 0)
          ..lineTo(-7, -6)
          ..lineTo(-3, 0)
          ..lineTo(-7, 6)
          ..close();
        canvas.drawPath(shard, Paint()..color = phaseColor);
        canvas.restore();
      }
    }

    final eye = Path()
      ..moveTo(-boss.size * 0.43, 0)
      ..quadraticBezierTo(0, -boss.size * 0.28, boss.size * 0.43, 0)
      ..quadraticBezierTo(0, boss.size * 0.28, -boss.size * 0.43, 0)
      ..close();
    canvas.drawPath(eye, Paint()..color = Colors.black);
    canvas.drawPath(
      eye,
      Paint()
        ..color = coreColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(
      Offset.zero,
      18 + sin(time * 7) * 3,
      Paint()
        ..color = coreColor.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawCircle(Offset.zero, 12, Paint()..color = coreColor);
    canvas.drawCircle(const Offset(-4, -4), 4, Paint()..color = Colors.white);

    if (boss.phase == BossPhase.overload) {
      for (var i = 0; i < 5; i++) {
        final angle = time * 1.8 + i * 2 * pi / 5;
        final start = Offset(cos(angle) * 28, sin(angle) * 28);
        final middle = Offset(cos(angle + 0.18) * 52, sin(angle + 0.18) * 52);
        final end = Offset(cos(angle) * 73, sin(angle) * 73);
        canvas.drawPath(
          Path()
            ..moveTo(start.dx, start.dy)
            ..lineTo(middle.dx, middle.dy)
            ..lineTo(end.dx, end.dy),
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }
    }
    canvas.restore();
  }

  static void paint(Canvas canvas, GameEngine engine) {
    final enemyView = RenderCulling.visibleWorldRect(engine, padding: 220);
    for (var enemy in engine.enemies) {
      if (!RenderCulling.circleIsVisible(
        enemyView,
        enemy.position,
        enemy.size * 2.4,
      )) {
        continue;
      }
      _drawEnemyCombatEffects(canvas, enemy, engine);
      drawEnemyShape(canvas, enemy, engine);

      if (enemy.hitFlashTimer > 0) {
        final flash = (enemy.hitFlashTimer / 0.095).clamp(0.0, 1.0);
        canvas.drawCircle(
          enemy.position,
          enemy.size * 0.72,
          Paint()
            ..color = Colors.white.withValues(alpha: flash * 0.72)
            ..blendMode = BlendMode.screen,
        );
        canvas.drawCircle(
          enemy.position,
          enemy.size * (0.82 + (1 - flash) * 0.35),
          Paint()
            ..color = Colors.white.withValues(alpha: flash * 0.85)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
      }

      if (enemy.health < enemy.maxHealth) {
        double hpPercent = (enemy.health / enemy.maxHealth).clamp(0.0, 1.0);
        canvas.drawRect(
          Rect.fromLTWH(
            enemy.position.dx - 12,
            enemy.position.dy + enemy.size / 2 + 3,
            24,
            3.5,
          ),
          Paint()..color = Colors.grey.withValues(alpha: 0.6),
        );
        canvas.drawRect(
          Rect.fromLTWH(
            enemy.position.dx - 12,
            enemy.position.dy + enemy.size / 2 + 3,
            24 * hpPercent,
            3.5,
          ),
          Paint()..color = Colors.lightGreenAccent,
        );
      }
    }

    if (engine.boss != null) {
      final boss = engine.boss!;
      canvas.save();
      canvas.translate(boss.position.dx, boss.position.dy);
      drawProceduralBoss(canvas, boss, engine.totalGameTime);
      canvas.restore();
      if (boss.hitFlashTimer > 0) {
        final flash = (boss.hitFlashTimer / 0.11).clamp(0.0, 1.0);
        canvas.drawCircle(
          boss.position,
          boss.size * (1.08 + (1 - flash) * 0.2),
          Paint()
            ..color = Colors.white.withValues(alpha: flash * 0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5,
        );
      }
      double hpPercent = (boss.health / boss.maxHealth).clamp(0.0, 1.0);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(boss.position.dx, boss.position.dy + boss.size + 45),
          width: 150,
          height: 10,
        ),
        Paint()..color = Colors.black87,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(
            boss.position.dx - 75 + (150 * hpPercent) / 2,
            boss.position.dy + boss.size + 45,
          ),
          width: 150 * hpPercent,
          height: 10,
        ),
        Paint()
          ..color = boss.vulnerabilityTimer > 0
              ? Colors.cyanAccent
              : Colors.redAccent,
      );
      final phaseText = TextPainter(
        text: TextSpan(
          text: boss.phaseName,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      phaseText.paint(
        canvas,
        Offset(
          boss.position.dx - phaseText.width / 2,
          boss.position.dy + boss.size + 53,
        ),
      );
    }

    
    
    
    canvas.save();
    canvas.translate(engine.player.position.dx, engine.player.position.dy);

    final char = engine.selectedCharacter;
    final double time =
        engine.totalGameTime; 

    
    canvas.drawCircle(
      Offset.zero,
      38.0 + sin(time * 6.0) * 3,
      Paint()
        ..color = char.displayColor.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    
    if (engine.shieldTimer > 0) {
      double pulse = 4.5 + sin(time * 20.0) * 1.5;
      canvas.drawCircle(
        Offset.zero,
        engine.player.animatedSize * 2.3,
        Paint()
          ..color = Colors.cyanAccent.withValues(alpha: 0.18)
          ..style = PaintingStyle.fill
          ..blendMode = BlendMode.screen,
      );
      canvas.drawCircle(
        Offset.zero,
        engine.player.animatedSize * 2.3,
        Paint()
          ..color = Colors.cyanAccent.withValues(
            alpha: (engine.shieldTimer / 6.0).clamp(0.25, 1.0),
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = pulse,
      );
    }

    final drewSkinSprite = SkinSpriteRenderer.drawEquipped(
      canvas,
      time,
      char,
      size: 96,
    );

    if (drewSkinSprite) {
      
    } else if (char.name == 'АВАНГАРД') {
      double coreScale = 1.0 + sin(time * 5.0) * 0.08;
      canvas.save();
      canvas.scale(coreScale);
      canvas.drawCircle(
        Offset.zero,
        24.0,
        Paint()..color = char.displayColor.withValues(alpha: 0.15),
      );
      canvas.drawCircle(
        Offset.zero,
        24.0,
        Paint()
          ..color = char.displayColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.drawCircle(Offset.zero, 10.0, Paint()..color = Colors.white);
      canvas.restore();

      Paint shieldPaint = Paint()
        ..color = char.displayColor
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
    } else if (char.name == 'ФАНТОМ') {
      double distortX = 1.0 + sin(time * 8.0) * 0.12;
      double distortY = 1.0 + cos(time * 8.0) * 0.12;
      canvas.save();
      canvas.scale(distortX, distortY);
      canvas.drawCircle(Offset.zero, 18.0, Paint()..color = Colors.black);
      canvas.drawCircle(
        Offset.zero,
        18.0,
        Paint()
          ..color = char.displayColor.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.restore();

      double bladeSlide = 32.0 + sin(time * 10.0) * 6.0;
      canvas.save();
      canvas.rotate((-time * 4.0) % (2 * pi));
      Paint bladePaint = Paint()
        ..color = char.displayColor
        ..style = PaintingStyle.fill;
      for (int i = 0; i < 3; i++) {
        canvas.save();
        canvas.rotate(i * 2 * pi / 3);
        Path bladePath = Path();
        bladePath.moveTo(0, -bladeSlide + 10);
        bladePath.lineTo(7, -bladeSlide);
        bladePath.lineTo(0, -bladeSlide - 14);
        bladePath.lineTo(-7, -bladeSlide);
        bladePath.close();
        canvas.drawPath(
          bladePath,
          Paint()
            ..color = char.displayColor.withValues(alpha: 0.3)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
        canvas.drawPath(bladePath, bladePaint);
        canvas.drawPath(
          bladePath,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        canvas.restore();
      }
      canvas.restore();
    } else if (char.name == 'ТЕХНОМАНТ') {
      canvas.save();
      canvas.rotate((time * 1.0) % (2 * pi));
      double size1 = 28.0 + sin(time * 7.0) * 3.0;
      double size2 = 28.0 + cos(time * 7.0) * 3.0;
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: size1, height: size1),
        Paint()..color = char.displayColor.withValues(alpha: 0.1),
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: size1, height: size1),
        Paint()
          ..color = char.displayColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.rotate(pi / 4);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: size2, height: size2),
        Paint()..color = Colors.white.withValues(alpha: 0.05),
      );
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: size2, height: size2),
        Paint()
          ..color = Colors.white54
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      canvas.restore();

      canvas.save();
      double orbitAngle = (-time * 2.2) % (2 * pi);
      for (int t = 0; t < 4; t++) {
        double ghostOpacity = (1.0 - t * 0.25).clamp(0.0, 1.0);
        canvas.save();
        canvas.rotate(orbitAngle + (t * 0.08));
        for (int j = 0; j < 4; j++) {
          double a = j * pi / 2;
          canvas.drawCircle(
            Offset(cos(a) * 42, sin(a) * 42),
            4.0 - t * 0.8,
            Paint()..color = char.displayColor.withValues(alpha: ghostOpacity),
          );
        }
        canvas.restore();
      }
      canvas.restore();
    } else if (char.name == 'ТЕРАВАТТ') {
      double jitterX = sin(time * 41.0) * 1.75;
      double jitterY = cos(time * 37.0 + 0.8) * 1.75;
      canvas.save();
      canvas.translate(jitterX, jitterY);
      canvas.rotate((time * 3.5) % (2 * pi));

      Path tri1 = Path()
        ..moveTo(0, -32)
        ..lineTo(26, 14)
        ..lineTo(-26, 14)
        ..close();
      Path tri2 = Path()
        ..moveTo(0, -24)
        ..lineTo(18, 10)
        ..lineTo(-18, 10)
        ..close();
      canvas.drawPath(
        tri1,
        Paint()
          ..color = char.displayColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
      canvas.drawPath(
        tri2,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.2)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        tri2,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      canvas.restore();

      if (sin(time * 23.0) > -0.35) {
        Paint lightningPaint = Paint()
          ..color = Colors.white
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        double randAngle = (time * 17.0 + sin(time * 9.0) * 1.7) % (2 * pi);
        Path voltArc = Path();
        voltArc.moveTo(cos(randAngle) * 30, sin(randAngle) * 30);
        voltArc.lineTo(
          cos(randAngle) * 15 + sin(time * 31.0) * 3,
          sin(randAngle) * 15 + cos(time * 27.0) * 3,
        );
        voltArc.lineTo(0, 0);
        canvas.drawPath(voltArc, lightningPaint);
      }
      canvas.drawCircle(
        Offset.zero,
        8.0 + sin(time * 12.0) * 2.0,
        Paint()..color = Colors.white,
      );
    } else {
      CharacterDemoDispatcher.draw(canvas, time, char);
    }

    if (engine.damageFlashTimer > 0) {
      double flashOpacity =
          (engine.damageFlashTimer / 0.3).clamp(0.0, 1.0) * 0.4;
      canvas.drawPaint(
        Paint()
          ..color = Colors.redAccent.withValues(alpha: flashOpacity)
          ..blendMode = BlendMode.srcOver,
      );
    }

    canvas.restore();
  }
}

class _EnemyModelCacheKey {
  final int mapId;
  final EnemyType type;
  final int sizeBucket;
  final int frame;
  final bool isDashing;

  const _EnemyModelCacheKey({
    required this.mapId,
    required this.type,
    required this.sizeBucket,
    required this.frame,
    required this.isDashing,
  });

  @override
  bool operator ==(Object other) {
    return other is _EnemyModelCacheKey &&
        other.mapId == mapId &&
        other.type == type &&
        other.sizeBucket == sizeBucket &&
        other.frame == frame &&
        other.isDashing == isDashing;
  }

  @override
  int get hashCode => Object.hash(mapId, type, sizeBucket, frame, isDashing);
}
