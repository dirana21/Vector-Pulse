part of 'weapon_painter.dart';

void _paintPulsarPatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.pulsar) return;

  if (boss.phase == BossPhase.sentinel) {
    final base = _pulsarSpiralBaseAngle(boss);
    const pointCount = 58;
    for (var arm = 0; arm < 2; arm++) {
      for (var i = 0; i < pointCount; i++) {
        if (_isPulsarSpiralGap(i, boss.attackSequence)) continue;
        final t = i / (pointCount - 1);
        final radius = 64.0 + t * 760.0;
        final angle = base + arm * pi + t * pi * 4.85;
        final point = boss.position + Offset(cos(angle), sin(angle)) * radius;
        final dotSize = 5.0 + t * 6.0;
        final color = arm.isEven
            ? const Color(0xFFFFEA00)
            : const Color(0xFF80D8FF);
        canvas.drawCircle(
          point,
          dotSize + 4.0,
          Paint()..color = color.withValues(alpha: 0.16),
        );
        canvas.drawCircle(
          point,
          dotSize,
          Paint()..color = color.withValues(alpha: 0.72),
        );
        if (i % 7 == 0) {
          canvas.drawCircle(
            point,
            dotSize * 0.38,
            Paint()..color = Colors.white.withValues(alpha: 0.86),
          );
        }
      }
    }
  }

  for (final ring in boss.pulsarRings) {
    final alpha = ring.collapsing ? 0.76 : 0.62;
    canvas.drawCircle(
      ring.center,
      ring.radius,
      Paint()
        ..color = ring.color.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring.width * 2.1,
    );
    canvas.drawCircle(
      ring.center,
      ring.radius,
      Paint()
        ..color = ring.color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring.width,
    );
    canvas.drawCircle(
      ring.center,
      ring.radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  if (boss.phase == BossPhase.overload && boss.pulsarSupernovaTimer > 0) {
    _paintPulsarSupernova(canvas, engine, boss);
  }
}

void _paintFerroPatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.ferroSwarm) return;

  if (boss.phase == BossPhase.fracture) {
    final center =
        boss.position +
        Offset(cos(boss.ferroLearnedAngle), sin(boss.ferroLearnedAngle)) *
            (74.0 * boss.ferroLearningStrength);
    for (var snake = 0; snake < 3; snake++) {
      final path = Path();
      for (var i = 0; i <= 36; i++) {
        final point = _ferroSnakePoint(boss, snake, i / 36.0, center);
        i == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.62)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 38
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFFF6D00).withValues(alpha: 0.36)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  if (boss.phase != BossPhase.overload || boss.ferroNetLines.isEmpty) return;
  final progress = (boss.ferroNetCollapseTimer / 5.9)
      .clamp(0.0, 1.0)
      .toDouble();
  for (final line in boss.ferroNetLines) {
    final isCut = line.cut;
    final growth = _easeOutCubic(line.growProgress);
    final grownSegment = _ferroNetGrownSegment(line, boss.ferroNetCenter);
    final grownStart = grownSegment.start;
    final grownEnd = grownSegment.end;
    final root = _ferroNetLineRoot(line, boss.ferroNetCenter);
    if (!isCut && growth < 1.0) {
      canvas.drawLine(
        line.start,
        line.end,
        Paint()
          ..color = const Color(0xFFFFA040).withValues(alpha: 0.13)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      if (line.growTimer >= line.growDelay) {
        canvas.drawCircle(
          root,
          5.0 + growth * 7.0,
          Paint()
            ..color = const Color(
              0xFFFF6D00,
            ).withValues(alpha: 0.16 + growth * 0.22),
        );
      }
    }
    final alpha = isCut
        ? 0.16
        : line.isActive
        ? 0.44 + (1 - progress) * 0.32
        : 0.18 + growth * 0.26;
    canvas.drawLine(
      grownStart,
      grownEnd,
      Paint()
        ..color = (isCut ? Colors.grey : Colors.black).withValues(
          alpha: alpha,
        )
        ..strokeWidth = isCut
            ? 3.0
            : line.isActive
            ? 12.0 + (1 - progress) * 5.0
            : 5.0 + growth * 7.0
        ..strokeCap = StrokeCap.round,
    );
    if (!isCut) {
      canvas.drawLine(
        grownStart,
        grownEnd,
        Paint()
          ..color = const Color(
            0xFFFF6D00,
          ).withValues(alpha: line.isActive ? 0.42 : 0.18 + growth * 0.18)
          ..strokeWidth = line.isActive
              ? 3.0 + (1 - progress) * 4.0
              : 1.5 + growth * 2.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }
  canvas.drawCircle(
    boss.ferroNetCenter,
    90.0 + (1 - progress) * 380.0,
    Paint()
      ..color = const Color(0xFFFF6D00).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0,
  );
}

void _paintOuroborosPatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.ouroboros) return;

  for (final mine in boss.ouroborosMines) {
    final active = mine.isActive;
    final pulse = 0.55 + sin(engine.totalGameTime * 9.0) * 0.18;
    final radius =
        mine.radius * (active ? 1.0 + pulse * 0.08 : mine.armProgress);
    canvas.drawCircle(
      mine.position,
      max(8.0, radius),
      Paint()
        ..color = const Color(
          0xFFFF4081,
        ).withValues(alpha: active ? 0.16 : 0.08 + mine.armProgress * 0.12)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      mine.position,
      max(8.0, radius),
      Paint()
        ..color = (active ? Colors.white : const Color(0xFFFF4081))
            .withValues(alpha: active ? 0.82 : 0.42 + mine.armProgress * 0.34)
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 4.5 : 2.5 + mine.armProgress * 2.0,
    );
    for (var i = 0; i < 3; i++) {
      final angle = engine.totalGameTime * (1.25 + i * 0.18) + i * 2.1;
      canvas.drawLine(
        mine.position + Offset(cos(angle), sin(angle)) * radius * 0.32,
        mine.position + Offset(cos(angle), sin(angle)) * radius * 0.78,
        Paint()
          ..color = const Color(
            0xFFB388FF,
          ).withValues(alpha: active ? 0.48 : 0.24)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  if (boss.phase == BossPhase.fracture) {
    final points = _ouroborosWhipPoints(boss);
    final active = _isOuroborosWhipActive(boss);
    final warmup = (boss.ouroborosWhipTimer / 0.56)
        .clamp(0.0, 1.0)
        .toDouble();
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(
          0xFFFF4081,
        ).withValues(alpha: active ? 0.46 : 0.13 + warmup * 0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 30.0 : 10.0 + warmup * 10.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, active ? 10 : 5),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = (active ? Colors.white : const Color(0xFFB388FF))
            .withValues(alpha: active ? 0.92 : 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 5.5 : 2.4 + warmup * 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  if (boss.phase == BossPhase.overload && boss.ouroborosCircleTimer > 0) {
    final duration = boss.ouroborosCircleDuration <= 0
        ? 1.0
        : boss.ouroborosCircleDuration;
    final timeProgress = (1.0 - boss.ouroborosCircleTimer / duration)
        .clamp(0.0, 1.0)
        .toDouble();
    final dealt = boss.ouroborosCircleStartHealth - boss.health;
    final breakProgress = boss.ouroborosCircleRequiredDamage <= 0
        ? 1.0
        : (dealt / boss.ouroborosCircleRequiredDamage)
              .clamp(0.0, 1.0)
              .toDouble();
    final center = boss.ouroborosCircleCenter;
    final radius = boss.ouroborosCircleRadius;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(
          0xFFFF4081,
        ).withValues(alpha: 0.20 + timeProgress * 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 30.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.86)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.2 + timeProgress * 2.5,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + 13.0),
      -pi / 2,
      2 * pi * breakProgress,
      false,
      Paint()
        ..color = const Color(0xFF80D8FF).withValues(alpha: 0.96)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 8.0,
    );
    canvas.drawCircle(
      center,
      max(28.0, radius * (0.12 + timeProgress * 0.10)),
      Paint()
        ..color = const Color(0xFFB388FF).withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }
}

bool _isOuroborosWhipActive(Boss boss) {
  return boss.ouroborosWhipTimer >= 0.56 && boss.ouroborosWhipTimer <= 2.05;
}

List<Offset> _ouroborosWhipPoints(Boss boss) {
  final points = <Offset>[];
  final forward = Offset(
    cos(boss.ouroborosWhipAngle),
    sin(boss.ouroborosWhipAngle),
  );
  final normal = Offset(-forward.dy, forward.dx);
  final wavePhase = boss.patternAngle * 3.2 + boss.attackSequence * 0.83;
  final lashPhase = boss.ouroborosWhipTimer * 5.4;
  const halfLength = 515.0;
  for (var i = 0; i <= 40; i++) {
    final u = i / 40.0 * 2.0 - 1.0;
    final bend =
        sin(u * pi * 2.35 + wavePhase) * 118.0 +
        sin(u * pi * 5.1 - wavePhase * 1.25) * 38.0;
    final lash = sin(lashPhase + u * pi * 1.4) * 62.0 * (1.0 - u.abs() * 0.2);
    points.add(
      boss.position + forward * (u * halfLength) + normal * (bend + lash),
    );
  }
  return points;
}

void _paintPrismPatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.prism) return;

  if (boss.prismLaserSegments.isNotEmpty) {
    final activeStart = boss.prismLaserTelegraphTime;
    final activeEnd = activeStart + boss.prismLaserActiveTime;
    final isActive =
        boss.prismLaserElapsed >= activeStart &&
        boss.prismLaserElapsed <= activeEnd;
    final progress = isActive
        ? ((boss.prismLaserElapsed - activeStart) / boss.prismLaserActiveTime)
              .clamp(0.0, 1.0)
              .toDouble()
        : (boss.prismLaserElapsed / boss.prismLaserTelegraphTime)
              .clamp(0.0, 1.0)
              .toDouble();
    for (var i = 0; i < boss.prismLaserSegments.length; i++) {
      final segment = boss.prismLaserSegments[i];
      final hueShift = i % 3;
      final color = switch (hueShift) {
        0 => const Color(0xFF80D8FF),
        1 => const Color(0xFFE1BEE7),
        _ => const Color(0xFFFFF59D),
      };
      canvas.drawLine(
        segment.start,
        segment.end,
        Paint()
          ..color = color.withValues(alpha: isActive ? 0.54 : 0.16)
          ..strokeWidth = isActive ? 46.0 : 10.0 + progress * 12.0
          ..strokeCap = StrokeCap.round
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, isActive ? 12 : 6),
      );
      canvas.drawLine(
        segment.start,
        segment.end,
        Paint()
          ..color = (isActive ? Colors.white : color).withValues(
            alpha: isActive ? 0.94 : 0.54 + progress * 0.25,
          )
          ..strokeWidth = isActive ? 8.0 : 2.0 + progress * 3.0
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  if (boss.phase == BossPhase.fracture) {
    for (final clone in boss.prismClones) {
      if (clone.real) continue;
      final pulse =
          0.55 + sin(engine.totalGameTime * 5.5 + clone.phaseOffset) * 0.16;
      _drawPrismCrystal(
        canvas,
        clone.position,
        boss.size * 0.92,
        engine.totalGameTime + clone.phaseOffset,
        alpha: 0.18 + pulse * 0.16,
        real: false,
      );
      canvas.drawCircle(
        clone.position,
        boss.size * 0.88,
        Paint()
          ..color = const Color(0xFF80D8FF).withValues(alpha: 0.15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  if (boss.phase == BossPhase.overload) {
    for (final shard in boss.prismShards) {
      final velocity = shard.velocity.distance > 0
          ? shard.velocity / shard.velocity.distance
          : const Offset(1, 0);
      canvas.drawLine(
        shard.position - velocity * shard.size * 1.8,
        shard.position,
        Paint()
          ..color = const Color(0xFF80D8FF).withValues(alpha: 0.16)
          ..strokeWidth = shard.size * 0.55
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.save();
      canvas.translate(shard.position.dx, shard.position.dy);
      canvas.rotate(shard.angle);
      final triangle = Path()
        ..moveTo(shard.size * 1.15, 0)
        ..lineTo(-shard.size * 0.72, shard.size * 0.82)
        ..lineTo(-shard.size * 0.52, -shard.size * 0.92)
        ..close();
      canvas.drawPath(
        triangle,
        Paint()
          ..color = const Color(0xFFE1F5FE).withValues(alpha: 0.50)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        triangle,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.74)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.restore();
    }
  }
}

void _drawPrismCrystal(
  Canvas canvas,
  Offset position,
  double size,
  double time, {
  required double alpha,
  required bool real,
}) {
  canvas.save();
  canvas.translate(position.dx, position.dy);
  canvas.rotate(time * (real ? 0.8 : -0.45));
  final palette = [
    const Color(0xFFE1F5FE),
    const Color(0xFF80D8FF),
    const Color(0xFFE1BEE7),
    const Color(0xFFFFF59D),
  ];
  for (var i = 0; i < 10; i++) {
    final angle = i * 2 * pi / 10 + time * 0.18;
    final next = angle + pi * 0.42;
    final facet = Path()
      ..moveTo(0, -size * 0.12)
      ..lineTo(cos(angle) * size, sin(angle) * size)
      ..lineTo(cos(next) * size * 0.82, sin(next) * size * 0.82)
      ..close();
    canvas.drawPath(
      facet,
      Paint()
        ..color = palette[i % palette.length].withValues(alpha: alpha)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      facet,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha + 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = real ? 1.8 : 1.1,
    );
  }
  canvas.drawCircle(
    Offset.zero,
    size * 0.18,
    Paint()..color = Colors.white.withValues(alpha: real ? 0.9 : alpha),
  );
  canvas.restore();
}

void _paintAstrolabePatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.astrolabe) return;
  final toothSprite = SpriteCache.bossAstrolabeAttackTooth;
  final snareSprite = SpriteCache.bossAstrolabeAttackSnare;
  final rewindSprite = SpriteCache.bossAstrolabeAttackRewind;
  final pendulumSprite = SpriteCache.bossAstrolabeAttackPendulum;

  if (boss.phase == BossPhase.sentinel && toothSprite != null) {
    for (var ring = 0; ring < 2; ring++) {
      final config = _astrolabeRingConfigForPaint(boss, ring);
      for (var tooth = 0; tooth < config.teeth; tooth++) {
        final angle = _astrolabeToothAngleForPaint(boss, ring, tooth);
        final axis = Offset(cos(angle), sin(angle));
        final center =
            boss.position + axis * (config.radius + config.length * 0.34);
        _drawAstrolabeSprite(
          canvas,
          toothSprite,
          center,
          width: config.length + 78.0,
          height: config.width * 4.35,
          angle: angle,
          alpha: ring == 0 ? 0.74 : 0.62,
        );
      }
    }
  }

  for (final snare in boss.astrolabeTimeSnares) {
    final charge = (snare.timer / 1.05).clamp(0.0, 1.0).toDouble();
    if (snareSprite != null) {
      _drawAstrolabeSprite(
        canvas,
        snareSprite,
        snare.position,
        width: snare.radius * (1.65 + charge * 0.82),
        height: snare.radius * (1.65 + charge * 0.82),
        angle:
            engine.totalGameTime * (snare.detonated ? -0.72 : 0.42) +
            snare.seed,
        alpha: snare.detonated ? 0.64 : 0.36 + charge * 0.38,
      );
    }
  }

  for (final frozen in boss.astrolabeFrozenProjectiles) {
    final progress = frozen.progress;
    final pulse =
        0.55 + sin(engine.totalGameTime * 9.0 + progress * pi) * 0.2;
    if (snareSprite != null) {
      _drawAstrolabeSprite(
        canvas,
        snareSprite,
        frozen.position,
        width: 68.0 + pulse * 16.0,
        height: 68.0 + pulse * 16.0,
        angle: engine.totalGameTime * 0.75,
        alpha: 0.62,
      );
    }
  }

  if (rewindSprite != null) {
    for (final projectile in engine.bossProjectiles) {
      final velocity = projectile.velocity;
      final angle = velocity.distance > 1.0
          ? atan2(velocity.dy, velocity.dx)
          : boss.patternAngle;
      _drawAstrolabeSprite(
        canvas,
        rewindSprite,
        projectile.position,
        width: 74.0,
        height: 74.0,
        angle: angle,
        alpha: 0.72,
      );
    }
  }

  if (boss.phase == BossPhase.overload &&
      toothSprite != null &&
      pendulumSprite != null) {
    for (var i = 0; i < 4; i++) {
      final segment = _astrolabePendulumSegmentForPaint(boss, i);
      final axis = segment.end - segment.start;
      final length = axis.distance;
      final angle = axis.distance > 1.0
          ? atan2(axis.dy, axis.dx)
          : boss.patternAngle;
      final center = segment.start + axis * 0.5;
      _drawAstrolabeSprite(
        canvas,
        toothSprite,
        center,
        width: length,
        height: segment.width * 4.2,
        angle: angle,
        alpha: 0.48,
      );
      _drawAstrolabeSprite(
        canvas,
        pendulumSprite,
        segment.start,
        width: 112.0,
        height: 112.0,
        angle: angle + pi,
        alpha: 0.76,
      );
      _drawAstrolabeSprite(
        canvas,
        pendulumSprite,
        segment.end,
        width: 112.0,
        height: 112.0,
        angle: angle,
        alpha: 0.76,
      );
    }
  }
}

void _drawAstrolabeSprite(
  Canvas canvas,
  ui.Image image,
  Offset center, {
  required double width,
  required double height,
  double angle = 0.0,
  double alpha = 1.0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(angle);
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    Rect.fromCenter(center: Offset.zero, width: width, height: height),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true
      ..colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0).toDouble()),
        BlendMode.modulate,
      ),
  );
  canvas.restore();
}

void _paintResonancePatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.resonance) return;
  final chladniSprite = SpriteCache.bossResonanceAttackChladni;
  final sineSprite = SpriteCache.bossResonanceAttackSine;
  final bpmSprite = SpriteCache.bossResonanceAttackBpm;
  final barrierSprite = SpriteCache.bossResonanceAttackBarrier;
  final time = engine.totalGameTime;

  for (final plate in boss.resonanceChladniPlates) {
    final charge = plate.chargeProgress;
    final size = plate.radius * (2.15 + charge * 0.58);
    if (chladniSprite != null) {
      _drawResonanceSprite(
        canvas,
        chladniSprite,
        plate.position,
        width: size,
        height: size,
        angle: plate.seed + time * (plate.detonated ? -0.62 : 0.34),
        alpha: plate.detonated ? 0.48 : 0.28 + charge * 0.48,
      );
    }
    for (final node in _resonanceSafeNodesForPaint(plate)) {
      final nodeRadius = 20.0 + charge * 9.0;
      canvas.drawCircle(
        node,
        nodeRadius,
        Paint()
          ..color = Colors.black.withValues(
            alpha: plate.detonated ? 0.42 : 0.56,
          )
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        node,
        nodeRadius + 3.0,
        Paint()
          ..color = const Color(
            0xFFEFFF5B,
          ).withValues(alpha: plate.detonated ? 0.18 : 0.34 + charge * 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }
  }

  if (boss.phase == BossPhase.fracture) {
    final active = _resonanceScissorsActiveForPaint(boss);
    final charge = (boss.shootTimer / 0.82).clamp(0.0, 1.0).toDouble();
    if (sineSprite != null) {
      _drawResonanceSprite(
        canvas,
        sineSprite,
        boss.position,
        width: 760.0,
        height: 430.0,
        angle: _resonanceSineAxisAngleForPaint(boss, 0),
        alpha: active ? 0.22 : 0.10 + charge * 0.12,
      );
    }
    for (var wave = 0; wave < 2; wave++) {
      _paintResonanceScissorWave(
        canvas,
        boss,
        wave,
        time,
        active: active,
        charge: charge,
      );
    }
  }

  if (boss.phase == BossPhase.overload && boss.resonanceBarrierRadius > 0) {
    final barrier = barrierSprite ?? bpmSprite;
    if (barrier != null) {
      final size =
          boss.resonanceBarrierRadius * (2.25 + sin(time * 7.0) * 0.05);
      _drawResonanceSprite(
        canvas,
        barrier,
        boss.position,
        width: size,
        height: size,
        angle: time * 0.18,
        alpha: 0.52,
      );
    }
  }

  if (bpmSprite != null) {
    for (final wave in boss.resonanceShockwaves) {
      final alpha = (1.0 - wave.radius / 980.0).clamp(0.0, 0.72).toDouble();
      _drawResonanceSprite(
        canvas,
        bpmSprite,
        wave.center,
        width: wave.radius * 2.18,
        height: wave.radius * 2.18,
        angle: -time * 0.12,
        alpha: alpha,
      );
    }
  }
}

void _paintKochPatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.kochFractal) return;
  final time = engine.totalGameTime;
  final beamSprite = SpriteCache.bossKochAttackColdBeam;
  final poolSprite = SpriteCache.bossKochAttackSnowflakePool;
  final shardSprite = SpriteCache.bossKochAttackMicroTriangle;
  final avalancheSprite = SpriteCache.bossKochAttackAvalanche;
  const ice = Color(0xFFB3E5FC);
  const cyan = Color(0xFF40C4FF);

  for (final patch in boss.kochIcePatches) {
    final alpha = (1.0 - patch.progress).clamp(0.0, 1.0).toDouble();
    final pulse = 1.0 + sin(time * 5.4 + patch.seed) * 0.035;
    if (poolSprite != null) {
      _drawKochSprite(
        canvas,
        poolSprite,
        patch.position,
        width: patch.radius * 2.7 * pulse,
        height: patch.radius * 2.7 * pulse,
        angle: patch.seed + time * 0.16,
        alpha: 0.18 + alpha * 0.42,
      );
    }
    canvas.drawCircle(
      patch.position,
      patch.radius * (0.92 + patch.progress * 0.12),
      Paint()
        ..color = cyan.withValues(alpha: alpha * 0.12)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      patch.position,
      patch.radius,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * 0.40)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  for (final beam in boss.kochColdBeams) {
    final active = beam.isActive;
    final axis = Offset(cos(beam.angle), sin(beam.angle));
    final start = beam.origin - axis * beam.length;
    final end = beam.origin + axis * beam.length;
    final center = beam.origin;
    final glowWidth =
        beam.width * (active ? 4.2 + sin(time * 24.0) * 0.22 : 1.6);
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = cyan.withValues(
          alpha: active ? 0.28 : 0.08 + beam.chargeProgress * 0.18,
        )
        ..strokeWidth = glowWidth
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = Colors.white.withValues(
          alpha: active ? 0.82 : 0.22 + beam.chargeProgress * 0.36,
        )
        ..strokeWidth = active ? beam.width * 0.52 : 2.2
        ..strokeCap = StrokeCap.round,
    );
    if (beamSprite != null) {
      _drawKochSprite(
        canvas,
        beamSprite,
        center,
        width: beam.length * 2.05,
        height: active ? beam.width * 5.8 : beam.width * 2.8,
        angle: beam.angle,
        alpha: active ? 0.58 : 0.24 + beam.chargeProgress * 0.20,
      );
    }
  }

  for (final shard in boss.kochShards) {
    final velocity = shard.velocity.distance > 1.0
        ? shard.velocity / shard.velocity.distance
        : const Offset(1, 0);
    final angle = atan2(velocity.dy, velocity.dx) + time * 1.7;
    if (shardSprite != null) {
      _drawKochSprite(
        canvas,
        shardSprite,
        shard.position,
        width: shard.size * 3.6,
        height: shard.size * 3.6,
        angle: angle,
        alpha: 0.42,
      );
    } else {
      canvas.drawCircle(
        shard.position,
        shard.size,
        Paint()..color = ice.withValues(alpha: 0.54),
      );
    }
    canvas.drawLine(
      shard.position - velocity * shard.size * 3.5,
      shard.position,
      Paint()
        ..color = cyan.withValues(alpha: 0.12)
        ..strokeWidth = shard.size * 0.8
        ..strokeCap = StrokeCap.round,
    );
  }

  for (final avalanche in boss.kochAvalanches) {
    _paintKochAvalanche(
      canvas,
      avalanche,
      time,
      avalancheSprite,
      ice,
      cyan,
    );
  }
}

void _paintPrimePatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.primeArchitect) return;
  final time = engine.totalGameTime;
  const gold = Color(0xFFFFD740);
  const amber = Color(0xFFFFB74D);
  final bulletSprite = SpriteCache.bossPrimeSpiralBullet;
  final traceSprite = SpriteCache.bossPrimeTriangleTrace;
  final erasureSprite = SpriteCache.bossPrimeErasureDisc;

  if (bulletSprite != null) {
    for (final projectile in engine.bossProjectiles) {
      final velocity = projectile.velocity.distance > 1.0
          ? projectile.velocity / projectile.velocity.distance
          : const Offset(1, 0);
      for (var i = 0; i < projectile.trail.length; i++) {
        final alpha = (i + 1) / projectile.trail.length;
        canvas.drawCircle(
          projectile.trail[i],
          3.0 + alpha * 6.0,
          Paint()..color = gold.withValues(alpha: alpha * 0.18),
        );
      }
      _drawPrimeSprite(
        canvas,
        bulletSprite,
        projectile.position,
        width: 52.0,
        height: 52.0,
        angle: atan2(velocity.dy, velocity.dx) + pi / 2,
        alpha: 0.86,
      );
    }
  }

  final trial = boss.primeTriangleTrial;
  if (trial != null) {
    _paintPrimeTriangleTrial(canvas, trial, time, traceSprite, gold, amber);
  }

  for (final field in boss.primeErasureFields) {
    _paintPrimeErasureField(canvas, engine, field, time, erasureSprite);
  }
}

void _paintPrimeTriangleTrial(
  Canvas canvas,
  PrimeTriangleTrial trial,
  double time,
  ui.Image? traceSprite,
  Color gold,
  Color amber,
) {
  final vertices = trial.boundaryVertices;
  final glyphs = trial.glyphs;
  final boundary = Path()
    ..moveTo(vertices[0].dx, vertices[0].dy)
    ..lineTo(vertices[1].dx, vertices[1].dy)
    ..lineTo(vertices[2].dx, vertices[2].dy)
    ..close();
  final pulse = 0.5 + sin(time * 8.0) * 0.18;
  final reset = trial.resetFlash.clamp(0.0, 1.0).toDouble();
  final solved = trial.solved;
  final edgeColor = solved
      ? Colors.white
      : Color.lerp(gold, Colors.redAccent, reset) ?? gold;

  canvas.drawPath(
    boundary,
    Paint()
      ..color = edgeColor.withValues(alpha: solved ? 0.20 : 0.08 + pulse * 0.06)
      ..style = PaintingStyle.fill,
  );
  canvas.drawPath(
    boundary,
    Paint()
      ..color = edgeColor.withValues(alpha: solved ? 0.92 : 0.58 + pulse * 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = solved ? 7.0 : 4.0 + trial.progress * 2.6
      ..strokeJoin = StrokeJoin.round,
  );
  canvas.drawPath(
    boundary,
    Paint()
      ..color = edgeColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24.0
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );

  for (var i = 0; i < glyphs.length; i++) {
    final active = !solved && i == trial.glyphIndex % glyphs.length;
    final reached = trial.glyphIndex > i;
    final radius = active ? 28.0 + sin(time * 9.0) * 3.5 : 20.0;
    canvas.drawCircle(
      glyphs[i],
      radius + 14.0,
      Paint()
        ..color = (active ? Colors.white : amber).withValues(
          alpha: active ? 0.16 : 0.08,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    final diamond = Path()
      ..moveTo(glyphs[i].dx, glyphs[i].dy - radius)
      ..lineTo(glyphs[i].dx + radius, glyphs[i].dy)
      ..lineTo(glyphs[i].dx, glyphs[i].dy + radius)
      ..lineTo(glyphs[i].dx - radius, glyphs[i].dy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()
        ..color = (reached ? Colors.white : gold).withValues(
          alpha: active ? 0.92 : 0.58,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 4.2 : 2.7,
    );
  }

  if (trial.path.length > 1) {
    final path = Path()
      ..moveTo(trial.path.first.dx, trial.path.first.dy);
    for (final point in trial.path.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = (solved ? Colors.white : gold).withValues(alpha: 0.26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 18
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = (solved ? Colors.white : gold).withValues(alpha: 0.86)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    if (traceSprite != null) {
      for (var i = 1; i < trial.path.length; i += 5) {
        final a = trial.path[i - 1];
        final b = trial.path[i];
        final segment = b - a;
        final length = segment.distance;
        if (length < 10.0) continue;
        _drawPrimeSprite(
          canvas,
          traceSprite,
          a + segment * 0.5,
          width: length + 18.0,
          height: 24.0,
          angle: atan2(segment.dy, segment.dx),
          alpha: solved ? 0.58 : 0.34,
        );
      }
    }
  }
}

void _paintPrimeErasureField(
  Canvas canvas,
  GameEngine engine,
  PrimeErasureField field,
  double time,
  ui.Image? erasureSprite,
) {
  final player = engine.player;
  final zoom = GameEngine.cameraZoom;
  final halfW = engine.screenSize.width / zoom;
  final halfH = engine.screenSize.height / zoom;
  final viewRect = Rect.fromLTRB(
    player.position.dx - halfW,
    player.position.dy - halfH,
    player.position.dx + halfW,
    player.position.dy + halfH,
  ).inflate(140.0);
  var dangerPath = Path()..addRect(viewRect);
  final safePath = Path();
  final safePulse = 1.0 + sin(time * 6.0 + field.seed) * 0.045;
  for (final zone in field.safeZones) {
    safePath.addOval(
      Rect.fromCircle(center: zone, radius: field.safeRadius * safePulse),
    );
  }
  dangerPath = Path.combine(PathOperation.difference, dangerPath, safePath);
  final active = field.isActive;
  final alpha = active
      ? 0.62 + field.activeProgress * 0.22
      : 0.08 + field.chargeProgress * 0.22;
  canvas.drawPath(
    dangerPath,
    Paint()..color = Colors.white.withValues(alpha: alpha),
  );

  if (erasureSprite != null) {
    _drawPrimeSprite(
      canvas,
      erasureSprite,
      field.center,
      width: field.radius * (active ? 1.32 : 0.52 + field.chargeProgress),
      height: field.radius * (active ? 1.32 : 0.52 + field.chargeProgress),
      angle: time * 0.08,
      alpha: active ? 0.22 : 0.10 + field.chargeProgress * 0.16,
    );
  }

  for (final zone in field.safeZones) {
    canvas.drawCircle(
      zone,
      field.safeRadius * safePulse,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.82)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      zone,
      field.safeRadius * safePulse,
      Paint()
        ..color = (active ? Colors.white : const Color(0xFFFFD740))
            .withValues(alpha: active ? 0.92 : 0.66)
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 5.0 : 3.0,
    );
  }
}

void _drawPrimeSprite(
  Canvas canvas,
  ui.Image image,
  Offset center, {
  required double width,
  required double height,
  double angle = 0.0,
  double alpha = 1.0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(angle);
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    Rect.fromCenter(center: Offset.zero, width: width, height: height),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true
      ..colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0).toDouble()),
        BlendMode.modulate,
      ),
  );
  canvas.restore();
}

void _paintKochAvalanche(
  Canvas canvas,
  KochAvalanche avalanche,
  double time,
  ui.Image? sprite,
  Color ice,
  Color cyan,
) {
  final basis = _kochAvalancheBasisForPaint(avalanche.side);
  final progress = _easeOutCubic(avalanche.sweepProgress);
  final travel = avalanche.length + avalanche.width;
  final centerAlong = -travel + progress * travel * 2.0;
  final center = avalanche.anchor + basis.axis * centerAlong;
  final gapStart = avalanche.gapCenter - avalanche.gapHalf;
  final gapEnd = avalanche.gapCenter + avalanche.gapHalf;
  final fullStart = -avalanche.length;
  final fullEnd = avalanche.length;
  final active = avalanche.isActive;
  final charge = avalanche.chargeProgress;
  final alpha = active ? 0.46 : 0.10 + charge * 0.18;

  void drawSegment(double a, double b) {
    if (b <= a) return;
    final start = center + basis.normal * a;
    final end = center + basis.normal * b;
    final segmentCenter = (start + end) * 0.5;
    final segmentLength = (end - start).distance;
    final angle = atan2(basis.normal.dy, basis.normal.dx);
    if (sprite != null) {
      _drawKochSprite(
        canvas,
        sprite,
        segmentCenter,
        width: segmentLength,
        height: avalanche.width * (active ? 1.75 : 1.18),
        angle: angle,
        alpha: alpha,
      );
    }
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = ice.withValues(alpha: active ? 0.28 : 0.12 + charge * 0.18)
        ..strokeWidth = avalanche.width * (active ? 0.82 : 0.34)
        ..strokeCap = StrokeCap.round
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, active ? 14 : 6),
    );
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = Colors.white.withValues(alpha: active ? 0.34 : 0.18)
        ..strokeWidth = active ? 6.5 : 2.8
        ..strokeCap = StrokeCap.round,
    );
  }

  drawSegment(fullStart, gapStart);
  drawSegment(gapEnd, fullEnd);

  final gapCenter = center + basis.normal * avalanche.gapCenter;
  canvas.drawLine(
    gapCenter - basis.normal * avalanche.gapHalf,
    gapCenter + basis.normal * avalanche.gapHalf,
    Paint()
      ..color = cyan.withValues(alpha: active ? 0.22 : 0.12 + charge * 0.10)
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round,
  );
}

({Offset axis, Offset normal}) _kochAvalancheBasisForPaint(int side) {
  return switch (side) {
    0 => (axis: const Offset(1, 0), normal: const Offset(0, 1)),
    1 => (axis: const Offset(-1, 0), normal: const Offset(0, 1)),
    2 => (axis: const Offset(0, 1), normal: const Offset(1, 0)),
    _ => (axis: const Offset(0, -1), normal: const Offset(1, 0)),
  };
}

void _drawKochSprite(
  Canvas canvas,
  ui.Image image,
  Offset center, {
  required double width,
  required double height,
  double angle = 0.0,
  double alpha = 1.0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(angle);
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    Rect.fromCenter(center: Offset.zero, width: width, height: height),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true
      ..colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0).toDouble()),
        BlendMode.modulate,
      ),
  );
  canvas.restore();
}

void _paintAlgorithmPatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.algorithm) return;
  final time = engine.totalGameTime;
  final green = const Color(0xFF00E676);
  final mint = const Color(0xFF69F0AE);

  final mazeOffset = Offset(0, boss.algorithmMazeScroll);
  for (final wall in boss.algorithmMazeWalls) {
    final start = wall.start + mazeOffset;
    final end = wall.end + mazeOffset;
    final shownEnd = Offset.lerp(start, end, wall.growProgress) ?? end;
    final alpha = 0.18 + wall.growProgress * 0.58;
    canvas.drawLine(
      start,
      shownEnd,
      Paint()
        ..color = green.withValues(alpha: alpha * 0.46)
        ..strokeWidth = 34
        ..strokeCap = StrokeCap.square
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawLine(
      start,
      shownEnd,
      Paint()
        ..color = green.withValues(alpha: alpha)
        ..strokeWidth = 14
        ..strokeCap = StrokeCap.square,
    );
    canvas.drawLine(
      start,
      shownEnd,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * 0.42)
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.square,
    );
  }

  if (boss.phase == BossPhase.overload &&
      boss.algorithmMazeWalls.isNotEmpty) {
    final exit = boss.algorithmMazeExit + mazeOffset;
    canvas.drawCircle(
      exit,
      126 + sin(time * 5.0) * 9,
      Paint()
        ..color = mint.withValues(alpha: 0.20)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      exit,
      142,
      Paint()
        ..color = mint.withValues(alpha: 0.70)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
  }

  final gliderSprite = SpriteCache.bossAlgorithmAttackGlider;
  for (final block in boss.algorithmBlocks) {
    final arm = (block.timer / 1.05).clamp(0.0, 1.0).toDouble();
    final size = block.size * (block.launched ? 2.25 : 1.75 + arm * 0.35);
    final angle = block.launched
        ? atan2(block.velocity.dy, block.velocity.dx)
        : block.seed + time * 0.25;
    if (gliderSprite != null && block.launched) {
      _drawAlgorithmSprite(
        canvas,
        gliderSprite,
        block.position,
        width: size * 3.4,
        height: size * 3.4,
        angle: angle,
        alpha: block.hasHit ? 0.26 : 0.52,
      );
    }
    final rect = Rect.fromCenter(
      center: block.position,
      width: size,
      height: size,
    );
    canvas.drawRect(
      rect.inflate(block.launched ? 7 : 4),
      Paint()
        ..color = green.withValues(alpha: block.launched ? 0.26 : 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..color = block.launched
            ? mint.withValues(alpha: 0.88)
            : green.withValues(alpha: 0.66 + arm * 0.18),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  final qrBlack = SpriteCache.bossAlgorithmAttackQrBlack;
  final qrWhite = SpriteCache.bossAlgorithmAttackQrWhite;
  for (final tile in boss.algorithmQrTiles) {
    final local = tile.localTime;
    final charge = (local / 1.0).clamp(0.0, 1.0).toDouble();
    final dangerActive = tile.dark && tile.isActive;
    final safeVisible = !tile.dark && local >= 0.0 && local <= 2.55;
    final safePulse = 0.5 + sin(time * 8.0 + tile.center.dx * 0.01) * 0.16;
    final baseColor = tile.dark ? Colors.black : const Color(0xFFE8FFF2);
    final accent = tile.dark ? green : Colors.white;
    final rect = Rect.fromCenter(
      center: tile.center,
      width: tile.size,
      height: tile.size,
    );
    canvas.drawRect(
      rect,
      Paint()
        ..color = baseColor.withValues(
          alpha: dangerActive
              ? 0.72
              : tile.dark
              ? 0.16 + charge * 0.24
              : safeVisible
              ? 0.30 + safePulse * 0.14
              : 0.18,
        ),
    );
    canvas.drawRect(
      rect.deflate(2),
      Paint()
        ..color = accent.withValues(
          alpha: dangerActive
              ? 0.88
              : safeVisible
              ? 0.76
              : 0.34,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = dangerActive || safeVisible ? 4 : 2,
    );
    if (safeVisible && !tile.dark) {
      canvas.drawCircle(
        tile.center,
        tile.size * 0.24,
        Paint()
          ..color = mint.withValues(alpha: 0.28)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        tile.center,
        tile.size * 0.30,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    if (dangerActive) {
      final sprite = tile.dark ? qrBlack : qrWhite;
      if (sprite != null) {
        _drawAlgorithmSprite(
          canvas,
          sprite,
          tile.center,
          width: tile.size * 1.65,
          height: tile.size * 1.65,
          angle: time * (tile.dark ? 0.28 : -0.24),
          alpha: 0.46,
        );
      }
    }
  }

  final trapSprite = SpriteCache.bossAlgorithmAttackMazeTrap;
  for (final trap in boss.algorithmTraps) {
    final arm = (trap.timer / 0.82).clamp(0.0, 1.0).toDouble();
    final active = trap.active;
    final radius = trap.radius * (active ? 1.0 + sin(time * 20) * 0.05 : arm);
    if (trapSprite != null) {
      _drawAlgorithmSprite(
        canvas,
        trapSprite,
        trap.position,
        width: trap.radius * 2.7,
        height: trap.radius * 2.7,
        angle: trap.seed + time * 0.65,
        alpha: active ? 0.58 : 0.22 + arm * 0.28,
      );
    }
    canvas.drawCircle(
      trap.position,
      max(6.0, radius),
      Paint()
        ..color = (active ? Colors.white : green).withValues(
          alpha: active ? 0.26 : 0.15,
        )
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      trap.position,
      max(8.0, radius),
      Paint()
        ..color = (active ? Colors.white : green).withValues(
          alpha: active ? 0.88 : 0.58,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 5 : 3,
    );
  }
}

void _drawAlgorithmSprite(
  Canvas canvas,
  ui.Image image,
  Offset center, {
  required double width,
  required double height,
  double angle = 0.0,
  double alpha = 1.0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(angle);
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    Rect.fromCenter(center: Offset.zero, width: width, height: height),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true
      ..colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0).toDouble()),
        BlendMode.modulate,
      ),
  );
  canvas.restore();
}

void _drawResonanceSprite(
  Canvas canvas,
  ui.Image image,
  Offset center, {
  required double width,
  required double height,
  double angle = 0.0,
  double alpha = 1.0,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(angle);
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    Rect.fromCenter(center: Offset.zero, width: width, height: height),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..isAntiAlias = true
      ..colorFilter = ColorFilter.mode(
        Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0).toDouble()),
        BlendMode.modulate,
      ),
  );
  canvas.restore();
}

List<Offset> _resonanceSafeNodesForPaint(ResonanceChladniPlate plate) {
  final nodes = <Offset>[plate.position];
  for (var i = 0; i < 6; i++) {
    final angle = plate.seed + i * 2 * pi / 6;
    final radius = plate.radius * (i.isEven ? 0.46 : 0.62);
    nodes.add(plate.position + Offset(cos(angle), sin(angle)) * radius);
  }
  return nodes;
}

double _resonanceSineAxisAngleForPaint(Boss boss, int wave) {
  final spread = 0.34 + sin(boss.patternAngle * 0.7) * 0.08;
  return boss.patternAngle * 0.42 +
      (wave == 0 ? -spread : spread) +
      _angleDeltaForPaint(boss.resonanceLearnedAngle, boss.patternAngle) *
          boss.resonanceLearningStrength.clamp(0.0, 1.0).toDouble() *
          0.08;
}

Offset _resonanceSinePointForPaint(Boss boss, int wave, double t) {
  final axisAngle = _resonanceSineAxisAngleForPaint(boss, wave);
  final axis = Offset(cos(axisAngle), sin(axisAngle));
  final normal = Offset(-axis.dy, axis.dx);
  final amplitude = 74.0 + boss.resonanceLearningStrength * 18.0;
  final phase =
      boss.patternAngle * 2.55 + wave * pi + boss.attackSequence * 0.12;
  return boss.position +
      axis * t +
      normal * sin(t / 142.0 + phase) * amplitude;
}

bool _resonanceScissorsActiveForPaint(Boss boss) =>
    boss.shootTimer >= 0.82 && boss.shootTimer <= 1.16;

void _paintResonanceScissorWave(
  Canvas canvas,
  Boss boss,
  int wave,
  double time, {
  required bool active,
  required double charge,
}) {
  const halfLength = 610.0;
  const steps = 48;
  final path = Path();
  for (var i = 0; i <= steps; i++) {
    final t = -halfLength + halfLength * 2 * i / steps;
    final point = _resonanceSinePointForPaint(boss, wave, t);
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }

  final waveColor = wave == 0
      ? const Color(0xFFCCFF00)
      : const Color(0xFF64FFDA);
  final coreColor = active ? Colors.white : waveColor;
  final pulse = 0.5 + sin(time * 18.0 + wave * pi) * 0.18;
  canvas.drawPath(
    path,
    Paint()
      ..color = waveColor.withValues(alpha: active ? 0.30 : 0.10 + charge * 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = active ? 42.0 + pulse * 8.0 : 24.0 + charge * 8.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );
  canvas.drawPath(
    path,
    Paint()
      ..color = coreColor.withValues(alpha: active ? 0.90 : 0.32 + charge * 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = active ? 8.0 : 4.0 + charge * 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
}

({double radius, int teeth, double spin, double length, double width})
_astrolabeRingConfigForPaint(Boss boss, int ring) {
  if (ring == 0) {
    return (
      radius: boss.size * 2.06,
      teeth: 14,
      spin: 1.0,
      length: 92.0,
      width: 15.0,
    );
  }
  return (
    radius: boss.size * 1.34,
    teeth: 10,
    spin: -1.32,
    length: 74.0,
    width: 13.0,
  );
}

double _astrolabeToothAngleForPaint(Boss boss, int ring, int tooth) {
  final config = _astrolabeRingConfigForPaint(boss, ring);
  final learnedPull =
      _angleDeltaForPaint(boss.astrolabeLearnedAngle, boss.patternAngle) *
      boss.astrolabeLearningStrength.clamp(0.0, 1.0).toDouble() *
      0.16;
  return boss.patternAngle * config.spin +
      learnedPull +
      tooth * 2 * pi / config.teeth +
      ring * pi / config.teeth;
}

({Offset start, Offset end, double width})
_astrolabePendulumSegmentForPaint(Boss boss, int index) {
  final restAngle = -pi / 2 + index * pi / 4;
  final speed = 0.78 + index * 0.18;
  final amplitude = 0.42 + index * 0.055;
  final swing =
      sin(boss.astrolabePendulumTimer * speed + index * 1.37) * amplitude;
  final angle = restAngle + swing;
  final axis = Offset(cos(angle), sin(angle));
  final centerDriftAngle =
      boss.patternAngle * 0.28 + index * pi / 2 + boss.attackSequence * 0.07;
  final center =
      boss.position +
      Offset(cos(centerDriftAngle), sin(centerDriftAngle)) *
          (44.0 + index * 18.0);
  final length = 760.0 + index * 72.0;
  return (
    start: center - axis * length * 0.5,
    end: center + axis * length * 0.5,
    width: 18.0 + index * 2.0,
  );
}

double _angleDeltaForPaint(double a, double b) {
  return atan2(sin(a - b), cos(a - b));
}

({Offset start, Offset end}) _ferroNetGrownSegment(
  FerroNetLine line,
  Offset netCenter,
) {
  final progress = _easeOutCubic(line.growProgress);
  final root = _ferroNetLineRoot(line, netCenter);
  return (
    start: root + (line.start - root) * progress,
    end: root + (line.end - root) * progress,
  );
}

Offset _ferroNetLineRoot(FerroNetLine line, Offset netCenter) {
  final segment = line.end - line.start;
  final lengthSquared = segment.distanceSquared;
  if (lengthSquared <= 0) return line.start;
  final relative = netCenter - line.start;
  final t =
      ((relative.dx * segment.dx + relative.dy * segment.dy) / lengthSquared)
          .clamp(0.0, 1.0)
          .toDouble();
  return line.start + segment * t;
}

double _easeOutCubic(double value) {
  final t = value.clamp(0.0, 1.0).toDouble();
  final inverse = 1.0 - t;
  return 1.0 - inverse * inverse * inverse;
}

Offset _ferroSnakePoint(
  Boss boss,
  int snake,
  double t,
  Offset center,
) {
  final learning = boss.ferroLearningStrength;
  final base =
      boss.patternAngle + snake * 2 * pi / 3 + boss.ferroLearnedAngle * 0.25;
  final arc = (t - 0.5) * (pi * (1.34 + learning * 0.18));
  final wave = sin(t * pi * 6.0 + boss.patternAngle * 2.0 + snake) * 34.0;
  final radius = 210.0 + wave + learning * 32.0;
  final angle = base + arc;
  return center + Offset(cos(angle), sin(angle)) * radius;
}

double _pulsarSpiralBaseAngle(Boss boss) {
  final strength = boss.pulsarLearningStrength.clamp(0.0, 1.0).toDouble();
  return boss.patternAngle +
      atan2(
            sin(boss.pulsarLearnedAngle - boss.patternAngle),
            cos(boss.pulsarLearnedAngle - boss.patternAngle),
          ) *
          strength *
          0.42;
}

bool _isPulsarSpiralGap(int index, int sequence) {
  final gap = (index + sequence * 2) % 15;
  return gap == 5 || gap == 6 || gap == 12;
}

void _paintPulsarSupernova(
  Canvas canvas,
  GameEngine engine,
  Boss boss,
) {
  final player = engine.player;
  final zoom = GameEngine.cameraZoom;
  final halfW = engine.screenSize.width / zoom;
  final halfH = engine.screenSize.height / zoom;
  final viewRect = Rect.fromLTRB(
    player.position.dx - halfW,
    player.position.dy - halfH,
    player.position.dx + halfW,
    player.position.dy + halfH,
  );
  final chargeProgress = (1.0 - boss.pulsarSupernovaTimer / 3.15)
      .clamp(0.0, 1.0)
      .toDouble();
  final triangle = _pulsarSafeTriangleVertices(boss);
  final safePath = Path()
    ..moveTo(triangle[0].dx, triangle[0].dy)
    ..lineTo(triangle[1].dx, triangle[1].dy)
    ..lineTo(triangle[2].dx, triangle[2].dy)
    ..close();

  final gridPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.12 + chargeProgress * 0.18)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6 + chargeProgress * 1.6;
  for (var radius = 160.0; radius <= 980.0; radius += 140.0) {
    canvas.drawCircle(boss.position, radius, gridPaint);
  }
  for (var i = 0; i < 18; i++) {
    final angle = i * pi / 9 + engine.totalGameTime * 0.08;
    final direction = Offset(cos(angle), sin(angle));
    canvas.drawLine(
      boss.position - direction * 980.0,
      boss.position + direction * 980.0,
      gridPaint,
    );
  }

  final dangerPath = Path.combine(
    PathOperation.difference,
    Path()..addRect(viewRect.inflate(80.0)),
    safePath,
  );
  final blastAlpha = boss.pulsarSupernovaDetonated
      ? 0.62
      : 0.10 + chargeProgress * 0.20;
  canvas.drawPath(
    dangerPath,
    Paint()..color = Colors.white.withValues(alpha: blastAlpha),
  );
  canvas.drawPath(
    safePath,
    Paint()
      ..color = const Color(0xFF80D8FF).withValues(alpha: 0.20)
      ..style = PaintingStyle.fill,
  );
  canvas.drawPath(
    safePath,
    Paint()
      ..color = const Color(0xFF80D8FF).withValues(alpha: 0.92)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0,
  );
}

List<Offset> _pulsarSafeTriangleVertices(Boss boss) {
  final direction = Offset(
    cos(boss.pulsarSafeAngle),
    sin(boss.pulsarSafeAngle),
  );
  final perpendicular = Offset(-direction.dy, direction.dx);
  final center = boss.position + direction * boss.pulsarSafeRadius;
  return [
    center + direction * 220.0,
    center - direction * 185.0 + perpendicular * 245.0,
    center - direction * 185.0 - perpendicular * 245.0,
  ];
}

void _paintTesseractPatterns(Canvas canvas, GameEngine engine) {
  final boss = engine.boss;
  if (boss == null || boss.archetype != BossArchetype.tesseract) return;

  if (boss.phase == BossPhase.fracture) {
    final angle = boss.patternAngle;
    final axis = Offset(cos(angle), sin(angle));
    final perpendicular = Offset(-axis.dy, axis.dx);
    const length = 1120.0;
    final paints = [
      Paint()
        ..color = const Color(0xFFFF2BD6).withValues(alpha: 0.48)
        ..strokeWidth = 30
        ..strokeCap = StrokeCap.square
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      Paint()
        ..color = const Color(0xFF00E5FF).withValues(alpha: 0.42)
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.square
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.82)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.square,
    ];
    for (final paint in paints) {
      _paintGappedTesseractBeam(canvas, boss.position, axis, length, paint);
      _paintGappedTesseractBeam(
        canvas,
        boss.position,
        perpendicular,
        length,
        paint,
      );
    }
  }

  if (boss.phase != BossPhase.overload) return;
  final trailGlow = Paint()
    ..color = const Color(0xFFFF2BD6).withValues(alpha: 0.38)
    ..strokeWidth = 12
    ..strokeCap = StrokeCap.square
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  final trailCore = Paint()
    ..color = const Color(0xFF00E5FF).withValues(alpha: 0.72)
    ..strokeWidth = 4.2
    ..strokeCap = StrokeCap.square
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  final glow = Paint()
    ..color = const Color(0xFF00E5FF).withValues(alpha: 0.22)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 6;
  final shell = Paint()
    ..color = const Color(0xFFFF2BD6)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.0;
  final core = Paint()
    ..color = Colors.white.withValues(alpha: 0.9)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.7;
  for (final shard in boss.tesseractShards) {
    if (shard.trail.length > 1) {
      final path = Path()..moveTo(shard.trail.first.dx, shard.trail.first.dy);
      for (final point in shard.trail.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      path.lineTo(shard.position.dx, shard.position.dy);
      canvas.drawPath(path, trailGlow);
      canvas.drawPath(path, trailCore);
    }
    canvas.save();
    canvas.translate(shard.position.dx, shard.position.dy);
    canvas.rotate(engine.totalGameTime * 4.6 + shard.phaseOffset);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 30, height: 30),
      glow,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: 24, height: 24),
      shell,
    );
    canvas.drawRect(
      Rect.fromCenter(center: const Offset(6, -6), width: 18, height: 18),
      core,
    );
    canvas.drawLine(const Offset(-12, -12), const Offset(-3, -21), core);
    canvas.drawLine(const Offset(12, -12), const Offset(21, -21), core);
    canvas.drawLine(const Offset(12, 12), const Offset(21, 3), core);
    canvas.drawLine(const Offset(-12, 12), const Offset(-3, 3), core);
    canvas.restore();
  }
}

void _paintGappedTesseractBeam(
  Canvas canvas,
  Offset center,
  Offset axis,
  double halfLength,
  Paint paint,
) {
  const gapHalf = 58.0;
  const gaps = [-540.0, -300.0, 300.0, 540.0];
  var cursor = -halfLength;
  for (final gap in gaps) {
    final segmentEnd = gap - gapHalf;
    if (segmentEnd - cursor > 12.0) {
      canvas.drawLine(
        center + axis * cursor,
        center + axis * segmentEnd,
        paint,
      );
    }
    cursor = gap + gapHalf;
  }
  if (halfLength - cursor > 12.0) {
    canvas.drawLine(
      center + axis * cursor,
      center + axis * halfLength,
      paint,
    );
  }
}
