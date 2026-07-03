import 'package:flutter/material.dart';
import 'dart:math';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/spawner.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/projectile.dart';
import 'package:vector_pulse/domain/models/pulse.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/exp_drop.dart';
import 'package:vector_pulse/domain/models/particle.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

class BossSystem {
  static void update(GameEngine engine, double dt) {
    if (engine.boss == null) return;
    final boss = engine.boss!;
    final player = engine.player;
    final family = boss.behaviorFamily;

    boss.vulnerabilityTimer = max(0.0, boss.vulnerabilityTimer - dt);
    boss.hitFlashTimer = max(0.0, boss.hitFlashTimer - dt);
    boss.contactCooldown = max(0.0, boss.contactCooldown - dt);
    boss.phaseTransitionTimer = max(0.0, boss.phaseTransitionTimer - dt);
    boss.animState = BossAnimState.idle;
    if (boss.phase != boss.previousPhase) {
      boss.previousPhase = boss.phase;
      boss.phaseTransitionTimer = 2.4;
      boss.shootTimer = 0.0;
      boss.summonTimer = 0.0;
      engine.bossProjectiles.clear();
      engine.bossPhaseBannerText = boss.phaseName;
      engine.bossPhaseBannerTimer = 2.8;
      engine.emitAudioCue(
        'boss_transform',
        boss.archetype.index * 3 + boss.phase.index,
      );
      engine.shakeIntensity = 16.0;
      if (boss.archetype == BossArchetype.tesseract) {
        engine.bossHazards.clear();
        if (boss.phase == BossPhase.overload) {
          _seedTesseractShards(engine, boss);
        } else {
          boss.tesseractShards.clear();
        }
      }
      if (boss.archetype == BossArchetype.pulsar) {
        engine.bossHazards.clear();
        engine.bossProjectiles.clear();
        boss.pulsarRings.clear();
        boss.pulsarSupernovaTimer = 0.0;
        boss.pulsarSupernovaDetonated = false;
      }
      if (boss.archetype == BossArchetype.ferroSwarm) {
        engine.bossHazards.clear();
        engine.bossProjectiles.clear();
        boss.ferroNetLines.clear();
        boss.ferroNetCollapseTimer = 0.0;
        boss.ferroVelocity = Offset.zero;
      }
      if (boss.archetype == BossArchetype.ouroboros) {
        engine.bossHazards.clear();
        engine.bossProjectiles.clear();
        boss.ouroborosMines.clear();
        boss.ouroborosWhipTimer = 0.0;
        boss.ouroborosCircleTimer = 0.0;
        boss.ouroborosCircleCooldown = 0.0;
      }
      if (boss.archetype == BossArchetype.prism) {
        engine.bossHazards.clear();
        engine.bossProjectiles.clear();
        boss.prismLaserSegments.clear();
        boss.prismLaserElapsed = 99.0;
        boss.prismClones.clear();
        boss.prismShards.clear();
        if (boss.phase == BossPhase.overload) {
          _seedPrismShards(engine, boss);
        }
      }
      if (boss.archetype == BossArchetype.astrolabe) {
        engine.bossHazards.clear();
        engine.bossProjectiles.clear();
        boss.astrolabeFrozenProjectiles.clear();
        boss.astrolabeTimeSnares.clear();
        boss.astrolabeTimeBreakCooldown = 0.0;
        boss.astrolabePendulumTimer = 0.0;
      }
      if (boss.archetype == BossArchetype.resonance) {
        engine.bossHazards.clear();
        engine.bossProjectiles.clear();
        boss.resonanceChladniPlates.clear();
        boss.resonanceShockwaves.clear();
        boss.resonanceBpmTimer = boss.phase == BossPhase.overload ? 0.82 : 0.0;
        boss.resonanceBarrierRadius = 0.0;
      }
      if (boss.archetype == BossArchetype.algorithm) {
        engine.bossHazards.clear();
        engine.bossProjectiles.clear();
        boss.algorithmBlocks.clear();
        boss.algorithmQrTiles.clear();
        boss.algorithmMazeWalls.clear();
        boss.algorithmTraps.clear();
        boss.algorithmMazeTimer = 99.0;
        boss.algorithmMazeScroll = 0.0;
        boss.algorithmTrapTimer = 0.0;
      }
      if (boss.archetype == BossArchetype.kochFractal) {
        engine.bossHazards.clear();
        engine.bossProjectiles.clear();
        boss.kochColdBeams.clear();
        boss.kochIcePatches.clear();
        boss.kochShards.clear();
        boss.kochAvalanches.clear();
        boss.kochAvalancheTimer = 0.0;
      }
      if (boss.archetype == BossArchetype.primeArchitect) {
        engine.bossHazards.clear();
        engine.bossProjectiles.clear();
        boss.primeTriangleTrial = null;
        boss.primeErasureFields.clear();
        boss.primeTriangleCooldown = 0.0;
        boss.primeErasureTimer = 0.0;
        boss.primeSpiralPulseTimer = 0.0;
      }
      if (family == BossBehaviorFamily.forge &&
          boss.archetype != BossArchetype.algorithm &&
          boss.archetype != BossArchetype.kochFractal &&
          boss.phase != BossPhase.sentinel) {
        _summonGuards(engine, boss, extra: 1);
      }
      if (family == BossBehaviorFamily.nullfield &&
          boss.archetype != BossArchetype.ouroboros &&
          boss.archetype != BossArchetype.prism &&
          boss.archetype != BossArchetype.primeArchitect &&
          boss.phase != BossPhase.sentinel) {
        final teleportAngle = boss.patternAngle + pi * 0.75;
        boss.position =
            player.position +
            Offset(cos(teleportAngle), sin(teleportAngle)) *
                (boss.phase == BossPhase.overload ? 210 : 310);
      }
    }

    if (boss.archetype == BossArchetype.tesseract) {
      _updateTesseract(engine, boss, dt);
      return;
    }
    if (boss.archetype == BossArchetype.pulsar) {
      _updatePulsar(engine, boss, dt);
      return;
    }
    if (boss.archetype == BossArchetype.ferroSwarm) {
      _updateFerroSwarm(engine, boss, dt);
      return;
    }
    if (boss.archetype == BossArchetype.ouroboros) {
      _updateOuroboros(engine, boss, dt);
      return;
    }
    if (boss.archetype == BossArchetype.prism) {
      _updatePrism(engine, boss, dt);
      return;
    }
    if (boss.archetype == BossArchetype.astrolabe) {
      _updateAstrolabe(engine, boss, dt);
      return;
    }
    if (boss.archetype == BossArchetype.resonance) {
      _updateResonance(engine, boss, dt);
      return;
    }
    if (boss.archetype == BossArchetype.algorithm) {
      _updateAlgorithm(engine, boss, dt);
      return;
    }
    if (boss.archetype == BossArchetype.kochFractal) {
      _updateKochFractal(engine, boss, dt);
      return;
    }
    if (boss.archetype == BossArchetype.primeArchitect) {
      _updatePrimeArchitect(engine, boss, dt);
      return;
    }

    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;
    final desiredDistance = switch (boss.phase) {
      BossPhase.sentinel =>
        family == BossBehaviorFamily.forge
            ? 115.0
            : family == BossBehaviorFamily.nullfield
            ? 330.0
            : 290.0,
      BossPhase.fracture =>
        family == BossBehaviorFamily.forge
            ? 90.0
            : family == BossBehaviorFamily.nullfield
            ? 360.0
            : 235.0,
      BossPhase.overload =>
        family == BossBehaviorFamily.forge
            ? 64.0
            : family == BossBehaviorFamily.nullfield
            ? 260.0
            : 150.0,
    };
    boss.speed = switch (boss.phase) {
      BossPhase.sentinel =>
        family == BossBehaviorFamily.forge
            ? 112.0
            : family == BossBehaviorFamily.nullfield
            ? 64.0
            : 46.0,
      BossPhase.fracture =>
        family == BossBehaviorFamily.forge
            ? 138.0
            : family == BossBehaviorFamily.nullfield
            ? 92.0
            : 58.0,
      BossPhase.overload =>
        family == BossBehaviorFamily.forge
            ? 168.0
            : family == BossBehaviorFamily.nullfield
            ? 124.0
            : 82.0,
    };
    if (distance > desiredDistance + 30) {
      boss.position += direction * boss.speed * dt;
    } else if (distance < desiredDistance - 75 &&
        family != BossBehaviorFamily.forge &&
        boss.phase != BossPhase.overload) {
      boss.position -= direction * boss.speed * 0.55 * dt;
    } else if (boss.phase == BossPhase.fracture) {
      boss.position += Offset(-direction.dy, direction.dx) * 34.0 * dt;
    }

    if (distance < boss.size + player.animatedSize &&
        boss.contactCooldown <= 0) {
      if (engine.shieldTimer <= 0) {
        final contactDamage = switch (family) {
          BossBehaviorFamily.forge => switch (boss.phase) {
            BossPhase.sentinel => 18.0,
            BossPhase.fracture => 24.0,
            BossPhase.overload => 34.0,
          },
          BossBehaviorFamily.nullfield => switch (boss.phase) {
            BossPhase.sentinel => 8.0,
            BossPhase.fracture => 11.0,
            BossPhase.overload => 15.0,
          },
          BossBehaviorFamily.core =>
            boss.phase == BossPhase.overload ? 18.0 : 10.0,
        };
        player.takeDamage(contactDamage);
        if (family == BossBehaviorFamily.forge) {
          final knockback = (player.position - boss.position).normalize();
          player.position += knockback * 55;
          engine.targetPos = player.position;
        }
        engine.damageFlashTimer = 0.3;
        engine.emitAudioCue('boss_slam', boss.archetype.index);
      }
      boss.contactCooldown = 0.75;
      if (player.health <= 0) engine.isGameOver = true;
    }

    if (boss.phaseTransitionTimer <= 0) {
      boss.shootTimer += dt;
      switch (family) {
        case BossBehaviorFamily.core:
          _updateCoreWarden(engine, boss, dt, player.position);
        case BossBehaviorFamily.forge:
          _updateForgeArchitect(engine, boss, dt, distance, direction);
        case BossBehaviorFamily.nullfield:
          _updateNullSovereign(engine, boss, dt, player.position);
      }
    }

    _updateBossHazards(engine, dt);

    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _updateTesseract(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;

    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 78.0,
      BossPhase.fracture => 92.0,
      BossPhase.overload => 28.0,
    };

    if (boss.phaseTransitionTimer > 0) {
      boss.patternAngle += dt * (boss.phase == BossPhase.overload ? 5.8 : 2.2);
      if (boss.phase == BossPhase.overload) {
        _updateTesseractShards(engine, boss, dt, allowDamage: false);
      }
      _updateBossHazards(engine, dt);
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    boss.shootTimer += dt;
    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.tesseractShards.clear();
        boss.patternAngle += dt * 0.72;
        boss.speed = 52.0;
        final tangent = direction == Offset.zero
            ? Offset(cos(boss.patternAngle), sin(boss.patternAngle))
            : Offset(-direction.dy, direction.dx);
        if (distance > 330) {
          boss.position += direction * boss.speed * dt;
        } else if (distance < 220 && direction != Offset.zero) {
          boss.position -= direction * boss.speed * 0.72 * dt;
        } else {
          boss.position += tangent * 24.0 * dt;
        }
        if (distance < boss.size + player.animatedSize &&
            boss.contactCooldown <= 0) {
          _damagePlayerFromBoss(engine, 10.0, boss.position, knockback: 30);
          boss.contactCooldown = 0.7;
        }
        if (boss.shootTimer >= 2.18) {
          boss.shootTimer = 0.0;
          boss.attackSequence++;
          _queueTesseractAxisLasers(engine, boss, player.position);
        }

      case BossPhase.fracture:
        boss.tesseractShards.clear();
        boss.patternAngle += dt * 1.75;
        boss.speed = 92.0;
        final orbit =
            Offset(
              cos(boss.patternAngle * 0.42),
              sin(boss.patternAngle * 0.42),
            ) *
            235.0;
        final target = player.position + orbit;
        boss.position += (target - boss.position) * min(1.0, dt * 1.05);
        _damageFromTesseractCross(engine, boss);

      case BossPhase.overload:
        boss.patternAngle += dt * 6.2;
        _updateTesseractShards(engine, boss, dt);
    }

    _updateBossHazards(engine, dt);
    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _updateFerroSwarm(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;

    _ensureFerroTriangles(boss);
    _updateFerroLearning(boss, toPlayer, dt);

    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 124.0 + sin(engine.totalGameTime * 2.4) * 7.0,
      BossPhase.fracture => 78.0,
      BossPhase.overload => 44.0,
    };

    if (boss.phaseTransitionTimer > 0) {
      boss.patternAngle += dt * 1.2;
      _updateFerroTriangles(engine, boss, dt);
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    boss.shootTimer += dt;
    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.ferroNetLines.clear();
        boss.ferroNetCollapseTimer = 0.0;
        _updateFerroBall(engine, boss, dt, player.position, direction);
        _absorbObjectsIntoFerroBall(engine, boss);
        if (boss.shootTimer >= 2.35) {
          boss.shootTimer = 0.0;
          boss.attackSequence++;
          _queueFerroMagneticCrush(engine, boss);
        }

      case BossPhase.fracture:
        boss.ferroNetLines.clear();
        boss.ferroNetCollapseTimer = 0.0;
        boss.patternAngle += dt * (0.72 + boss.ferroLearningStrength * 0.18);
        boss.position +=
            (player.position - boss.position) * min(1.0, dt * 0.72);
        _damageFromFerroSnakes(engine, boss);

      case BossPhase.overload:
        boss.patternAngle += dt * 0.35;
        boss.position +=
            (player.position - boss.position) * min(1.0, dt * 0.45);
        if (boss.ferroNetLines.isEmpty || boss.ferroNetCollapseTimer <= 0) {
          _buildFerroNet(engine, boss, player.position);
        }
        _updateFerroNet(engine, boss, dt);
    }

    _updateFerroTriangles(engine, boss, dt);
    _updateBossHazards(engine, dt);
    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _ensureFerroTriangles(Boss boss) {
    if (boss.ferroTriangles.length == 500) return;
    boss.ferroTriangles.clear();
    for (var i = 0; i < 500; i++) {
      final seed = (sin(i * 12.9898) * 43758.5453).abs() % 1.0;
      final angle = i * 2.399963 + seed * 0.4;
      final radius = sqrt(i / 500.0) * 120.0;
      boss.ferroTriangles.add(
        FerroTriangle(
          position: boss.position + Offset(cos(angle), sin(angle)) * radius,
          velocity: Offset(cos(angle + pi / 2), sin(angle + pi / 2)) * 8.0,
          seed: seed,
        ),
      );
    }
  }

  static void _updateFerroLearning(Boss boss, Offset toPlayer, double dt) {
    if (toPlayer.distanceSquared <= 1) return;
    final playerAngle = atan2(toPlayer.dy, toPlayer.dx);
    if (boss.ferroLearningStrength <= 0) {
      boss.ferroLearnedAngle = playerAngle;
    } else {
      boss.ferroLearnedAngle = _lerpAngle(
        boss.ferroLearnedAngle,
        playerAngle,
        min(1.0, dt * 0.45),
      );
    }
    boss.ferroLearnedDistance +=
        (toPlayer.distance - boss.ferroLearnedDistance) * min(1.0, dt * 0.35);
    boss.ferroLearningStrength = min(
      1.0,
      boss.ferroLearningStrength + dt * 0.032,
    );
  }

  static void _updateFerroBall(
    GameEngine engine,
    Boss boss,
    double dt,
    Offset playerPosition,
    Offset direction,
  ) {
    final learnedLead =
        Offset(cos(boss.ferroLearnedAngle), sin(boss.ferroLearnedAngle)) *
        (70.0 * boss.ferroLearningStrength);
    final target = playerPosition + learnedLead;
    final desired = target - boss.position;
    final desiredDirection = desired.distance > 0
        ? desired / desired.distance
        : direction;
    final oldPosition = boss.position;
    final acceleration =
        desiredDirection * (175.0 + boss.ferroLearningStrength * 58.0);
    boss.ferroVelocity = (boss.ferroVelocity + acceleration * dt) * 0.965;
    final maxSpeed = 225.0 + boss.ferroLearningStrength * 62.0;
    if (boss.ferroVelocity.distance > maxSpeed) {
      boss.ferroVelocity =
          boss.ferroVelocity / boss.ferroVelocity.distance * maxSpeed;
    }
    boss.position += boss.ferroVelocity * dt;
    boss.patternAngle += boss.ferroVelocity.distance * dt * 0.012;

    final player = engine.player;
    final rollHit =
        _distanceToSegment(player.position, oldPosition, boss.position) <
        boss.size + player.animatedSize;
    if (rollHit && boss.contactCooldown <= 0) {
      _damagePlayerFromBoss(engine, 22.0, boss.position, knockback: 66.0);
      boss.contactCooldown = 0.42;
    }
  }

  static void _queueFerroMagneticCrush(GameEngine engine, Boss boss) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_slam', boss.archetype.index);
    engine.bossHazards.add(
      BossHazard(
        type: BossHazardType.forgeSlam,
        start: boss.position,
        radius: boss.size * 1.18,
        telegraphTime: 0.42,
        activeTime: 0.28,
        damage: 16.0,
        color: const Color(0xFFFF6D00),
      ),
    );
  }

  static void _absorbObjectsIntoFerroBall(GameEngine engine, Boss boss) {
    for (var i = engine.enemies.length - 1; i >= 0; i--) {
      if ((engine.enemies[i].position - boss.position).distance < boss.size) {
        engine.enemies.removeAt(i);
        engine.shakeIntensity = max(engine.shakeIntensity, 4.0);
      }
    }
    engine.expDrops.removeWhere(
      (drop) => (drop.position - boss.position).distance < boss.size * 0.86,
    );
    engine.goldDrops.removeWhere(
      (drop) => (drop.position - boss.position).distance < boss.size * 0.86,
    );
    engine.enemyProjectiles.removeWhere(
      (projectile) =>
          (projectile.position - boss.position).distance < boss.size * 0.92,
    );
  }

  static Offset _ferroSnakePoint(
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
    final squeeze =
        0.5 + 0.5 * sin(boss.shootTimer * 1.9 + snake * 0.85 + t * pi);
    final radius = (236.0 + wave + learning * 38.0) * (1.0 - squeeze * 0.48);
    final angle = base + arc;
    return center + Offset(cos(angle), sin(angle)) * radius;
  }

  static void _damageFromFerroSnakes(GameEngine engine, Boss boss) {
    if (boss.contactCooldown > 0) return;
    final player = engine.player;
    final center =
        boss.position +
        Offset(cos(boss.ferroLearnedAngle), sin(boss.ferroLearnedAngle)) *
            (74.0 * boss.ferroLearningStrength);
    for (var snake = 0; snake < 3; snake++) {
      var previous = _ferroSnakePoint(boss, snake, 0.0, center);
      for (var i = 1; i <= 34; i++) {
        final t = i / 34.0;
        final point = _ferroSnakePoint(boss, snake, t, center);
        if (_distanceToSegment(player.position, previous, point) <
            player.animatedSize + 18.0) {
          _damagePlayerFromBoss(engine, 12.0, point, knockback: 28.0);
          boss.contactCooldown = 0.25;
          return;
        }
        previous = point;
      }
    }
  }

  static void _buildFerroNet(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
  ) {
    boss.ferroNetLines.clear();
    boss.ferroNetCycle++;
    boss.ferroNetCollapseTimer = max(
      5.7,
      7.35 - boss.ferroLearningStrength * 1.25,
    );
    final pressure =
        Offset(cos(boss.ferroLearnedAngle), sin(boss.ferroLearnedAngle)) *
        (92.0 * boss.ferroLearningStrength);
    boss.ferroNetCenter = playerPosition + pressure;
    final angle = boss.ferroLearnedAngle * 0.32 + boss.ferroNetCycle * pi / 10;
    final axis = Offset(cos(angle), sin(angle));
    final perpendicular = Offset(-axis.dy, axis.dx);
    const span = 640.0;
    const spacing = 160.0;

    var lineIndex = 0;
    void addLine(Offset start, Offset end) {
      final centerDistance = _distanceToSegment(
        boss.ferroNetCenter,
        start,
        end,
      );
      final delay =
          (centerDistance / 520.0).clamp(0.0, 0.48).toDouble() +
          (lineIndex % 3) * 0.06;
      boss.ferroNetLines.add(
        FerroNetLine(
          start: start,
          end: end,
          growDelay: delay,
          growDuration: 1.05 + (lineIndex % 4) * 0.08,
        ),
      );
      lineIndex++;
    }

    for (var row = -2; row <= 2; row++) {
      final offset = perpendicular * (row * spacing);
      addLine(
        boss.ferroNetCenter - axis * span + offset,
        boss.ferroNetCenter + axis * span + offset,
      );
    }
    final diagonalA = (axis + perpendicular).normalize();
    final diagonalB = (axis - perpendicular).normalize();
    for (var row = -2; row <= 2; row++) {
      final offset = axis * (row * spacing * 0.82);
      addLine(
        boss.ferroNetCenter - diagonalA * 520.0 + offset,
        boss.ferroNetCenter + diagonalA * 520.0 + offset,
      );
      addLine(
        boss.ferroNetCenter - diagonalB * 520.0 + offset,
        boss.ferroNetCenter + diagonalB * 520.0 + offset,
      );
    }
    engine.bossPhaseBannerText = 'Р¤Р•Р Р Рћ-РЎР•РўР¬: Р Р•Р–Р¬ Р›РРќРР';
    engine.bossPhaseBannerTimer = 1.35;
  }

  static void _updateFerroNet(GameEngine engine, Boss boss, double dt) {
    for (final line in boss.ferroNetLines) {
      line.growTimer += dt;
    }
    _cutFerroNetWithWeapons(engine, boss);
    boss.ferroNetCollapseTimer = max(0.0, boss.ferroNetCollapseTimer - dt);
    final total = boss.ferroNetLines.length;
    final cut = boss.ferroNetLines.where((line) => line.cut).length;
    final cutRatio = total == 0 ? 1.0 : cut / total;
    if (cutRatio >= 0.62 && boss.ferroNetCollapseTimer > 1.0) {
      boss.ferroNetCollapseTimer = 1.0;
      boss.vulnerabilityTimer = max(boss.vulnerabilityTimer, 2.4);
    }
    _pressurePlayerInsideFerroNet(engine, boss, dt, cutRatio);
    if (boss.ferroNetCollapseTimer > 0) return;

    if (cutRatio < 0.62) {
      final damage = 18.0 + (1.0 - cutRatio) * 30.0;
      _damagePlayerFromBoss(
        engine,
        damage,
        boss.ferroNetCenter,
        knockback: 48.0,
      );
      engine.shakeIntensity = max(engine.shakeIntensity, 20.0);
    } else {
      boss.vulnerabilityTimer = max(boss.vulnerabilityTimer, 4.0);
      engine.shakeIntensity = max(engine.shakeIntensity, 8.0);
    }
    _buildFerroNet(engine, boss, engine.player.position);
  }

  static void _pressurePlayerInsideFerroNet(
    GameEngine engine,
    Boss boss,
    double dt,
    double cutRatio,
  ) {
    final player = engine.player;
    final collapse = (1.0 - boss.ferroNetCollapseTimer / 5.9)
        .clamp(0.0, 1.0)
        .toDouble();
    final pull = (boss.ferroNetCenter - player.position).normalize();
    if (collapse > 0.42 && pull != Offset.zero && cutRatio < 0.62) {
      player.position += pull * (26.0 + collapse * 48.0) * dt;
      engine.targetPos = player.position;
    }
    if (boss.contactCooldown > 0) return;
    for (final line in boss.ferroNetLines) {
      if (line.cut || !line.isActive) continue;
      if (_distanceToSegment(player.position, line.start, line.end) <
          player.animatedSize + 18.0 + collapse * 14.0) {
        _damagePlayerFromBoss(
          engine,
          8.0 + collapse * 8.0,
          line.start,
          knockback: 20.0 + collapse * 24.0,
        );
        boss.contactCooldown = 0.24;
        return;
      }
    }
  }

  static void _cutFerroNetWithWeapons(GameEngine engine, Boss boss) {
    for (final line in boss.ferroNetLines) {
      if (line.cut) continue;
      if (line.growProgress <= 0.08) continue;
      final grownSegment = _ferroNetGrownSegment(line, boss.ferroNetCenter);
      final grownStart = grownSegment.start;
      final grownEnd = grownSegment.end;
      var cutPower = 0.0;
      for (final laser in engine.lasers) {
        if (_segmentsDistance(grownStart, grownEnd, laser.start, laser.end) <
            28.0 + laser.width) {
          cutPower += 1.0;
        }
      }
      for (final projectile in engine.projectiles) {
        if (_distanceToSegment(projectile.position, grownStart, grownEnd) <
            projectile.radius + 18.0) {
          cutPower += 0.52;
        }
      }
      for (final pulse in engine.pulses) {
        final distance = _distanceToSegment(pulse.center, grownStart, grownEnd);
        if ((distance - pulse.radius).abs() < 24.0) {
          cutPower += 0.48;
        }
      }
      for (final boom in engine.boomerangs) {
        if (_distanceToSegment(boom.position, grownStart, grownEnd) < 30.0) {
          cutPower += 0.45;
        }
      }
      for (final mine in engine.mines) {
        if (_distanceToSegment(mine.position, grownStart, grownEnd) < 42.0) {
          cutPower += 0.5;
        }
      }
      final disc = engine.megaDisc;
      if (disc != null &&
          _distanceToSegment(disc.position, grownStart, grownEnd) < 46.0) {
        cutPower += 0.8;
      }
      line.health -= cutPower;
      if (line.health <= 0) {
        line.cut = true;
      }
    }
  }

  static ({Offset start, Offset end}) _ferroNetGrownSegment(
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

  static Offset _ferroNetLineRoot(FerroNetLine line, Offset netCenter) {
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

  static double _easeOutCubic(double value) {
    final t = value.clamp(0.0, 1.0).toDouble();
    final inverse = 1.0 - t;
    return 1.0 - inverse * inverse * inverse;
  }

  static double _segmentsDistance(Offset a, Offset b, Offset c, Offset d) {
    if (_segmentsIntersect(a, b, c, d)) return 0.0;
    return min(
      min(_distanceToSegment(a, c, d), _distanceToSegment(b, c, d)),
      min(_distanceToSegment(c, a, b), _distanceToSegment(d, a, b)),
    );
  }

  static bool _segmentsIntersect(Offset a, Offset b, Offset c, Offset d) {
    final o1 = _orientation(a, b, c);
    final o2 = _orientation(a, b, d);
    final o3 = _orientation(c, d, a);
    final o4 = _orientation(c, d, b);
    return o1 * o2 < 0 && o3 * o4 < 0;
  }

  static double _orientation(Offset a, Offset b, Offset c) {
    return (b.dx - a.dx) * (c.dy - a.dy) - (b.dy - a.dy) * (c.dx - a.dx);
  }

  static void _updateFerroTriangles(GameEngine engine, Boss boss, double dt) {
    for (var i = 0; i < boss.ferroTriangles.length; i++) {
      final triangle = boss.ferroTriangles[i];
      final target = _ferroTriangleTarget(engine, boss, i);
      final toTarget = target - triangle.position;
      final cohesion =
          toTarget * (boss.phase == BossPhase.overload ? 5.2 : 4.0);
      final swirlAngle = atan2(toTarget.dy, toTarget.dx) + pi / 2;
      final swirl =
          Offset(cos(swirlAngle), sin(swirlAngle)) *
          (18.0 + triangle.seed * 24.0);
      triangle.velocity = (triangle.velocity + (cohesion + swirl) * dt) * 0.82;
      final maxSpeed = boss.phase == BossPhase.sentinel
          ? 230.0
          : boss.phase == BossPhase.fracture
          ? 270.0
          : 320.0;
      if (triangle.velocity.distance > maxSpeed) {
        triangle.velocity =
            triangle.velocity / triangle.velocity.distance * maxSpeed;
      }
      triangle.position += triangle.velocity * dt;
    }
  }

  static Offset _ferroTriangleTarget(GameEngine engine, Boss boss, int index) {
    final seed = boss.ferroTriangles[index].seed;
    switch (boss.phase) {
      case BossPhase.sentinel:
        final angle = index * 2.399963 + boss.patternAngle + seed * 0.7;
        final radius = sqrt(index / 500.0) * boss.size * (0.88 + seed * 0.22);
        return boss.position + Offset(cos(angle), sin(angle)) * radius;

      case BossPhase.fracture:
        final snake = index % 3;
        final t = ((index ~/ 3) % 167) / 166.0;
        final center =
            boss.position +
            Offset(cos(boss.ferroLearnedAngle), sin(boss.ferroLearnedAngle)) *
                (74.0 * boss.ferroLearningStrength);
        final point = _ferroSnakePoint(boss, snake, t, center);
        final normalAngle = boss.patternAngle * 1.7 + seed * pi * 2;
        return point + Offset(cos(normalAngle), sin(normalAngle)) * (seed * 28);

      case BossPhase.overload:
        if (boss.ferroNetLines.isEmpty) return boss.ferroNetCenter;
        final line = boss.ferroNetLines[index % boss.ferroNetLines.length];
        final t = ((index ~/ boss.ferroNetLines.length) % 28) / 27.0;
        final base = line.cut
            ? boss.ferroNetCenter +
                  Offset(cos(index), sin(index * 1.7)) * (260.0 + seed * 220.0)
            : line.start + (line.end - line.start) * t;
        return base + Offset(cos(seed * pi * 2), sin(seed * pi * 2)) * 8.0;
    }
  }

  static void _updateOuroboros(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;

    boss.ouroborosCircleCooldown = max(0.0, boss.ouroborosCircleCooldown - dt);
    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 118.0 + sin(engine.totalGameTime * 2.7) * 6.0,
      BossPhase.fracture => 76.0,
      BossPhase.overload => 54.0,
    };

    if (boss.phaseTransitionTimer > 0) {
      boss.patternAngle += dt * 0.72;
      _updateOuroborosMines(engine, boss, dt);
      _updateBossHazards(engine, dt);
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    boss.shootTimer += dt;
    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.ouroborosWhipTimer = 0.0;
        boss.ouroborosCircleTimer = 0.0;
        boss.patternAngle += dt * 0.62;
        final drift = Offset(
          cos(engine.totalGameTime * 0.44),
          sin(engine.totalGameTime * 0.37),
        );
        final orbit = Offset(
          cos(boss.patternAngle * 0.42),
          sin(boss.patternAngle * 0.42),
        );
        final anchor = player.position + orbit * 285.0 + drift * 86.0;
        boss.position += (anchor - boss.position) * min(1.0, dt * 0.82);
        if (boss.shootTimer >= 1.38) {
          boss.shootTimer = 0.0;
          boss.attackSequence++;
          _spawnOuroborosMines(engine, boss, player.position);
        }
        _damageFromOuroborosKnot(engine, boss);
        _updateOuroborosMines(engine, boss, dt);

      case BossPhase.fracture:
        boss.ouroborosCircleTimer = 0.0;
        boss.patternAngle += dt * 1.08;
        if (direction != Offset.zero) {
          final desiredWhipAngle =
              atan2(direction.dy, direction.dx) +
              sin(engine.totalGameTime * 0.7) * 0.38;
          boss.ouroborosWhipAngle = _lerpAngle(
            boss.ouroborosWhipAngle,
            desiredWhipAngle,
            min(1.0, dt * 0.78),
          );
        }
        final whipDirection = Offset(
          cos(boss.ouroborosWhipAngle),
          sin(boss.ouroborosWhipAngle),
        );
        final side = Offset(-whipDirection.dy, whipDirection.dx);
        final anchor =
            player.position -
            whipDirection * 270.0 +
            side * sin(engine.totalGameTime * 1.15) * 135.0;
        boss.position += (anchor - boss.position) * min(1.0, dt * 0.9);
        boss.ouroborosWhipTimer += dt;
        if (boss.ouroborosWhipTimer >= 2.35) {
          boss.ouroborosWhipTimer = 0.0;
          boss.attackSequence++;
        }
        _damageFromOuroborosWhip(engine, boss);
        _updateOuroborosMines(engine, boss, dt);

      case BossPhase.overload:
        boss.patternAngle += dt * 0.92;
        boss.ouroborosMines.clear();
        boss.ouroborosWhipTimer = 0.0;
        _updateOuroborosCircle(engine, boss, dt);
    }

    _updateBossHazards(engine, dt);
    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _spawnOuroborosMines(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
  ) {
    while (boss.ouroborosMines.length > 8) {
      boss.ouroborosMines.removeAt(0);
    }

    final side = boss.attackSequence.isEven ? 1.0 : -1.0;
    final count = boss.healthRatio < 0.82 ? 2 : 1;
    for (var i = 0; i < count; i++) {
      final loopSide = i == 0 ? side : -side;
      final wobble = sin(boss.patternAngle * 1.7 + i * 2.1);
      final local = Offset(
        loopSide * boss.size * 0.82,
        wobble * boss.size * 0.22,
      );
      final rotation = boss.patternAngle * 0.32;
      var position =
          boss.position +
          Offset(
            local.dx * cos(rotation) - local.dy * sin(rotation),
            local.dx * sin(rotation) + local.dy * cos(rotation),
          );
      final awayFromPlayer = position - playerPosition;
      if (awayFromPlayer.distance < 96.0) {
        final safeDirection = awayFromPlayer.distance > 0
            ? awayFromPlayer / awayFromPlayer.distance
            : Offset(cos(rotation), sin(rotation));
        position = playerPosition + safeDirection * 96.0;
      }
      boss.ouroborosMines.add(
        OuroborosMine(
          position: position,
          radius: 54.0 + boss.ferroLearningStrength * 10.0,
        ),
      );
    }
  }

  static void _updateOuroborosMines(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    for (var i = boss.ouroborosMines.length - 1; i >= 0; i--) {
      final mine = boss.ouroborosMines[i];
      mine.timer += dt;
      if (mine.timer >= mine.armTime + mine.lifeTime) {
        boss.ouroborosMines.removeAt(i);
        continue;
      }
      if (!mine.isActive || mine.hasHit) continue;
      if ((player.position - mine.position).distance <
          mine.radius + player.animatedSize) {
        mine.hasHit = true;
        mine.isDead = true;
        _damagePlayerFromBoss(engine, 12.0, mine.position, knockback: 46.0);
        engine.createExplosion(mine.position, const Color(0xFFFF4081));
        boss.ouroborosMines.removeAt(i);
      }
    }
  }

  static void _damageFromOuroborosKnot(GameEngine engine, Boss boss) {
    if (boss.contactCooldown > 0) return;
    final player = engine.player;
    final points = _ouroborosKnotPoints(boss, engine.totalGameTime);
    for (var i = 1; i < points.length; i++) {
      if (_distanceToSegment(player.position, points[i - 1], points[i]) <
          player.animatedSize + 12.0) {
        _damagePlayerFromBoss(engine, 8.0, points[i], knockback: 28.0);
        boss.contactCooldown = 0.48;
        return;
      }
    }
  }

  static List<Offset> _ouroborosKnotPoints(Boss boss, double time) {
    final points = <Offset>[];
    final rotation = boss.patternAngle * 0.28;
    for (var i = 0; i <= 96; i++) {
      final t = i / 96.0 * 2 * pi + time * 0.55;
      final local = Offset(
        sin(t * 1.0) * boss.size * 1.32,
        sin(t * 2.0) * boss.size * 0.68,
      );
      points.add(
        boss.position +
            Offset(
              local.dx * cos(rotation) - local.dy * sin(rotation),
              local.dx * sin(rotation) + local.dy * cos(rotation),
            ),
      );
    }
    return points;
  }

  static bool _isOuroborosWhipActive(Boss boss) {
    return boss.ouroborosWhipTimer >= 0.56 && boss.ouroborosWhipTimer <= 2.05;
  }

  static List<Offset> _ouroborosWhipPoints(Boss boss) {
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

  static void _damageFromOuroborosWhip(GameEngine engine, Boss boss) {
    if (!_isOuroborosWhipActive(boss) || boss.contactCooldown > 0) return;
    final player = engine.player;
    final points = _ouroborosWhipPoints(boss);
    for (var i = 1; i < points.length; i++) {
      if (_distanceToSegment(player.position, points[i - 1], points[i]) <
          player.animatedSize + 18.0) {
        _damagePlayerFromBoss(engine, 14.0, points[i], knockback: 38.0);
        boss.contactCooldown = 0.32;
        return;
      }
    }
  }

  static void _updateOuroborosCircle(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    if (boss.ouroborosCircleTimer <= 0) {
      if (boss.ouroborosCircleCooldown <= 0) {
        _startOuroborosCircle(engine, boss, player.position);
      } else {
        boss.position +=
            (player.position - boss.position) * min(1.0, dt * 0.65);
        return;
      }
    }

    boss.ouroborosCircleTimer = max(0.0, boss.ouroborosCircleTimer - dt);
    final elapsed = boss.ouroborosCircleDuration - boss.ouroborosCircleTimer;
    final progress = (elapsed / boss.ouroborosCircleDuration)
        .clamp(0.0, 1.0)
        .toDouble();
    final eased = pow(progress, 1.22).toDouble();
    boss.ouroborosCircleRadius =
        boss.ouroborosCircleStartRadius * (1.0 - eased) + 48.0 * eased;
    boss.position = boss.ouroborosCircleCenter;

    final dealt = boss.ouroborosCircleStartHealth - boss.health;
    if (dealt >= boss.ouroborosCircleRequiredDamage) {
      _breakOuroborosCircle(engine, boss);
      return;
    }

    final playerOffset = player.position - boss.ouroborosCircleCenter;
    final playerDistance = playerOffset.distance;
    if (boss.contactCooldown <= 0 &&
        playerDistance >
            boss.ouroborosCircleRadius - player.animatedSize - 22.0) {
      final direction = playerDistance > 0
          ? playerOffset / playerDistance
          : const Offset(1, 0);
      final boundary =
          boss.ouroborosCircleCenter + direction * boss.ouroborosCircleRadius;
      _damagePlayerFromBoss(
        engine,
        9.0 + progress * 10.0,
        boundary,
        knockback: 32.0,
      );
      boss.contactCooldown = 0.42;
    }

    if (boss.ouroborosCircleTimer <= 0 ||
        boss.ouroborosCircleRadius < player.animatedSize + 34.0) {
      _damagePlayerFromBoss(
        engine,
        34.0,
        boss.ouroborosCircleCenter,
        knockback: 68.0,
      );
      engine.shakeIntensity = max(engine.shakeIntensity, 22.0);
      boss.ouroborosCircleTimer = 0.0;
      boss.ouroborosCircleCooldown = 2.2;
    }
  }

  static void _startOuroborosCircle(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
  ) {
    final visibleRadius =
        min(engine.screenSize.width, engine.screenSize.height) /
        GameEngine.cameraZoom *
        0.62;
    boss.ouroborosCircleCenter = playerPosition;
    boss.ouroborosCircleStartRadius = visibleRadius.clamp(430.0, 560.0);
    boss.ouroborosCircleRadius = boss.ouroborosCircleStartRadius;
    boss.ouroborosCircleDuration = 8.2;
    boss.ouroborosCircleTimer = boss.ouroborosCircleDuration;
    boss.ouroborosCircleStartHealth = boss.health;
    boss.ouroborosCircleRequiredDamage = boss.maxHealth * 0.046;
    boss.position = boss.ouroborosCircleCenter;
    boss.animState = BossAnimState.attack;
    engine.bossPhaseBannerText = 'Р РђР—РћР Р’Р РљР РЈР“: DPS';
    engine.bossPhaseBannerTimer = 1.45;
    engine.shakeIntensity = max(engine.shakeIntensity, 10.0);
  }

  static void _breakOuroborosCircle(GameEngine engine, Boss boss) {
    boss.ouroborosCircleTimer = 0.0;
    boss.ouroborosCircleCooldown = 2.8;
    boss.vulnerabilityTimer = max(boss.vulnerabilityTimer, 2.8);
    boss.animState = BossAnimState.attack;
    engine.shakeIntensity = max(engine.shakeIntensity, 16.0);
    engine.createExplosion(boss.ouroborosCircleCenter, const Color(0xFFB388FF));
    engine.createExplosion(
      boss.ouroborosCircleCenter + const Offset(42, -18),
      const Color(0xFFFF4081),
    );
  }

  static void _updatePrism(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;
    final bounds = _prismMirrorBounds(engine);

    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 78.0,
      BossPhase.fracture => 68.0,
      BossPhase.overload => 42.0,
    };
    boss.patternAngle +=
        dt *
        switch (boss.phase) {
          BossPhase.sentinel => 0.55,
          BossPhase.fracture => 0.82,
          BossPhase.overload => 1.35,
        };

    _updatePrismLaser(engine, boss, dt);

    if (boss.phaseTransitionTimer > 0) {
      if (boss.phase == BossPhase.overload) {
        if (boss.prismShards.isEmpty) _seedPrismShards(engine, boss);
        _updatePrismShards(engine, boss, dt, bounds, allowDamage: false);
      }
      _updateBossHazards(engine, dt);
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.prismClones.clear();
        boss.prismShards.clear();
        final orbit = Offset(
          cos(boss.patternAngle * 0.7),
          sin(boss.patternAngle * 0.7),
        );
        final side = direction == Offset.zero
            ? Offset(-orbit.dy, orbit.dx)
            : Offset(-direction.dy, direction.dx);
        final target = player.position - direction * 285.0 + side * 120.0;
        boss.position += (target - boss.position) * min(1.0, dt * 0.82);
        boss.prismLaserCooldown = max(0.0, boss.prismLaserCooldown - dt);
        if (boss.prismLaserCooldown <= 0 &&
            boss.prismLaserElapsed >
                boss.prismLaserTelegraphTime + boss.prismLaserActiveTime) {
          _startPrismLaser(engine, boss, player.position, bounds);
        }

      case BossPhase.fracture:
        boss.prismLaserSegments.clear();
        boss.prismLaserElapsed = 99.0;
        boss.prismShards.clear();
        _updatePrismClones(engine, boss, dt, player.position);

      case BossPhase.overload:
        boss.prismLaserSegments.clear();
        boss.prismLaserElapsed = 99.0;
        boss.prismClones.clear();
        if (boss.prismShards.isEmpty) _seedPrismShards(engine, boss);
        boss.position += (player.position - boss.position) * min(1.0, dt * 0.3);
        _updatePrismShards(engine, boss, dt, bounds, allowDamage: true);
    }

    _updateBossHazards(engine, dt);
    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static Rect _prismMirrorBounds(GameEngine engine) {
    final extendX = engine.screenSize.width / GameEngine.cameraZoom;
    final extendY = engine.screenSize.height / GameEngine.cameraZoom;
    const inset = 84.0;
    return Rect.fromLTRB(
      engine.player.position.dx - extendX + inset,
      engine.player.position.dy - extendY + inset,
      engine.player.position.dx + extendX - inset,
      engine.player.position.dy + extendY - inset,
    );
  }

  static void _startPrismLaser(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
    Rect bounds,
  ) {
    final toPlayer = playerPosition - boss.position;
    final baseAngle = toPlayer.distance > 0
        ? atan2(toPlayer.dy, toPlayer.dx)
        : boss.patternAngle;
    final learnedOffset =
        sin(boss.attackSequence * 1.7 + boss.patternAngle) * 0.16;
    final direction = Offset(
      cos(baseAngle + learnedOffset),
      sin(baseAngle + learnedOffset),
    );
    boss.prismLaserSegments
      ..clear()
      ..addAll(_tracePrismLaser(boss.position, direction, bounds, 10));
    boss.prismLaserElapsed = 0.0;
    boss.prismLaserHasHit = false;
    boss.prismLaserCooldown = 2.75;
    boss.attackSequence++;
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_laser', boss.archetype.index);
  }

  static List<PrismLaserSegment> _tracePrismLaser(
    Offset origin,
    Offset direction,
    Rect bounds,
    int bounces,
  ) {
    final segments = <PrismLaserSegment>[];
    var start = Offset(
      origin.dx.clamp(bounds.left + 2.0, bounds.right - 2.0).toDouble(),
      origin.dy.clamp(bounds.top + 2.0, bounds.bottom - 2.0).toDouble(),
    );
    var dir = direction.distance > 0
        ? direction / direction.distance
        : const Offset(1, 0);
    const epsilon = 0.001;

    for (var bounce = 0; bounce <= bounces; bounce++) {
      final tx = dir.dx > epsilon
          ? (bounds.right - start.dx) / dir.dx
          : dir.dx < -epsilon
          ? (bounds.left - start.dx) / dir.dx
          : double.infinity;
      final ty = dir.dy > epsilon
          ? (bounds.bottom - start.dy) / dir.dy
          : dir.dy < -epsilon
          ? (bounds.top - start.dy) / dir.dy
          : double.infinity;
      final travel = max(0.0, min(tx, ty));
      final end = start + dir * travel;
      segments.add(PrismLaserSegment(start: start, end: end));

      if (tx < ty) {
        dir = Offset(-dir.dx, dir.dy);
      } else {
        dir = Offset(dir.dx, -dir.dy);
      }
      start = end + dir * 0.5;
    }
    return segments;
  }

  static void _updatePrismLaser(GameEngine engine, Boss boss, double dt) {
    if (boss.prismLaserSegments.isEmpty) return;
    boss.prismLaserElapsed += dt;
    final activeStart = boss.prismLaserTelegraphTime;
    final activeEnd = activeStart + boss.prismLaserActiveTime;
    if (boss.prismLaserElapsed > activeEnd) {
      boss.prismLaserSegments.clear();
      return;
    }
    if (boss.prismLaserElapsed < activeStart || boss.prismLaserHasHit) return;

    final player = engine.player;
    for (final segment in boss.prismLaserSegments) {
      if (_distanceToSegment(player.position, segment.start, segment.end) <
          player.animatedSize + 30.0) {
        boss.prismLaserHasHit = true;
        _damagePlayerFromBoss(engine, 24.0, segment.end, knockback: 42.0);
        return;
      }
    }
  }

  static void _updatePrismClones(
    GameEngine engine,
    Boss boss,
    double dt,
    Offset playerPosition,
  ) {
    boss.prismCloneShuffleTimer -= dt;
    if (boss.prismClones.length != 4 || boss.prismCloneShuffleTimer <= 0) {
      _shufflePrismClones(boss, playerPosition);
    }

    final radius = 292.0 + sin(boss.patternAngle * 1.8) * 24.0;
    final baseAngle = boss.patternAngle * 0.55 + boss.attackSequence * pi / 7;
    for (var i = 0; i < boss.prismClones.length; i++) {
      final clone = boss.prismClones[i];
      clone.contactCooldown = max(0.0, clone.contactCooldown - dt);
      final angle = baseAngle + i * pi / 2;
      final wobble = Offset(cos(angle * 2.0), sin(angle * 2.0)) * 28.0;
      final target =
          playerPosition + Offset(cos(angle), sin(angle)) * radius + wobble;
      clone.position += (target - clone.position) * min(1.0, dt * 2.45);
      clone.real = i == boss.prismRealCloneIndex;
      if (clone.real) {
        boss.position += (clone.position - boss.position) * min(1.0, dt * 5.0);
      } else if (clone.contactCooldown <= 0 &&
          (engine.player.position - clone.position).distance <
              boss.size * 0.82 + engine.player.animatedSize) {
        clone.contactCooldown = 0.72;
        _damagePlayerFromBoss(engine, 13.0, clone.position, knockback: 50.0);
      }
    }
  }

  static void _shufflePrismClones(Boss boss, Offset playerPosition) {
    boss.attackSequence++;
    boss.prismRealCloneIndex = (boss.attackSequence * 3 + 1) % 4;
    boss.prismCloneShuffleTimer = 4.4;
    if (boss.prismClones.length != 4) {
      boss.prismClones.clear();
      for (var i = 0; i < 4; i++) {
        final angle = i * pi / 2 + boss.patternAngle;
        boss.prismClones.add(
          PrismClone(
            position: playerPosition + Offset(cos(angle), sin(angle)) * 320.0,
            real: i == boss.prismRealCloneIndex,
            phaseOffset: i * pi / 2,
          ),
        );
      }
    }
  }

  static void _seedPrismShards(GameEngine engine, Boss boss) {
    boss.prismShards.clear();
    final bounds = _prismMirrorBounds(engine);
    final center = Offset(
      boss.position.dx
          .clamp(bounds.left + 180.0, bounds.right - 180.0)
          .toDouble(),
      boss.position.dy
          .clamp(bounds.top + 180.0, bounds.bottom - 180.0)
          .toDouble(),
    );
    for (var i = 0; i < 22; i++) {
      final seed =
          (sin(i * 19.191 + boss.maxHealth * 0.001) * 43758.5453).abs() % 1.0;
      final angle = i * 2.399963 + seed * 0.8;
      final speed = 165.0 + seed * 155.0;
      boss.prismShards.add(
        PrismShard(
          position:
              center + Offset(cos(angle), sin(angle)) * (38.0 + seed * 92.0),
          velocity: Offset(cos(angle + 0.35), sin(angle + 0.35)) * speed,
          angle: angle,
          angularVelocity: (seed > 0.5 ? 1 : -1) * (1.8 + seed * 3.2),
          size: 18.0 + seed * 16.0,
          seed: seed,
        ),
      );
    }
  }

  static void _updatePrismShards(
    GameEngine engine,
    Boss boss,
    double dt,
    Rect bounds, {
    required bool allowDamage,
  }) {
    final player = engine.player;
    for (final shard in boss.prismShards) {
      shard.contactCooldown = max(0.0, shard.contactCooldown - dt);
      shard.position += shard.velocity * dt;
      shard.angle += shard.angularVelocity * dt;

      if (shard.position.dx - shard.size < bounds.left) {
        shard.position = Offset(bounds.left + shard.size, shard.position.dy);
        shard.velocity = Offset(shard.velocity.dx.abs(), shard.velocity.dy);
      } else if (shard.position.dx + shard.size > bounds.right) {
        shard.position = Offset(bounds.right - shard.size, shard.position.dy);
        shard.velocity = Offset(-shard.velocity.dx.abs(), shard.velocity.dy);
      }
      if (shard.position.dy - shard.size < bounds.top) {
        shard.position = Offset(shard.position.dx, bounds.top + shard.size);
        shard.velocity = Offset(shard.velocity.dx, shard.velocity.dy.abs());
      } else if (shard.position.dy + shard.size > bounds.bottom) {
        shard.position = Offset(shard.position.dx, bounds.bottom - shard.size);
        shard.velocity = Offset(shard.velocity.dx, -shard.velocity.dy.abs());
      }

      if (allowDamage &&
          shard.contactCooldown <= 0 &&
          (player.position - shard.position).distance <
              player.animatedSize + shard.size * 0.82) {
        shard.contactCooldown = 0.55;
        _damagePlayerFromBoss(engine, 10.0, shard.position, knockback: 36.0);
      }
    }

    for (var i = 0; i < boss.prismShards.length; i++) {
      for (var j = i + 1; j < boss.prismShards.length; j++) {
        final a = boss.prismShards[i];
        final b = boss.prismShards[j];
        final delta = b.position - a.position;
        final distance = delta.distance;
        final minDistance = (a.size + b.size) * 0.72;
        if (distance <= 0 || distance >= minDistance) continue;
        final normal = delta / distance;
        final overlap = minDistance - distance;
        a.position -= normal * (overlap * 0.5);
        b.position += normal * (overlap * 0.5);
        final relativeSpeed = _dot(a.velocity - b.velocity, normal);
        if (relativeSpeed > 0) {
          a.velocity -= normal * relativeSpeed;
          b.velocity += normal * relativeSpeed;
        }
      }
    }
  }

  static double _dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;

  static void _updateAstrolabe(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;

    _updateAstrolabeLearning(boss, toPlayer, dt);
    _updateAstrolabeFrozenProjectiles(engine, boss, dt);
    _updateAstrolabeTimeSnares(engine, boss, dt);

    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 92.0,
      BossPhase.fracture => 74.0,
      BossPhase.overload => 64.0,
    };
    boss.patternAngle +=
        dt *
        switch (boss.phase) {
          BossPhase.sentinel => 0.42,
          BossPhase.fracture => 0.42,
          BossPhase.overload => 0.54,
        };

    if (boss.phaseTransitionTimer > 0) {
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    boss.shootTimer += dt;
    boss.summonTimer += dt;

    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.astrolabeTimeBreakCooldown = 0.0;
        boss.astrolabePendulumTimer = 0.0;
        boss.astrolabeTimeSnares.clear();
        final orbitAngle = boss.patternAngle * 0.62;
        final orbitRadius = 300.0 + sin(engine.totalGameTime * 0.9) * 34.0;
        final target =
            player.position +
            Offset(cos(orbitAngle), sin(orbitAngle)) * orbitRadius;
        boss.position += (target - boss.position) * min(1.0, dt * 0.9);
        _damageFromAstrolabeTeeth(engine, boss);

      case BossPhase.fracture:
        boss.astrolabePendulumTimer = 0.0;
        final side = direction == Offset.zero
            ? Offset(cos(boss.patternAngle), sin(boss.patternAngle))
            : Offset(-direction.dy, direction.dx);
        final fallback = Offset(cos(boss.patternAngle), sin(boss.patternAngle));
        final target =
            player.position -
            (direction == Offset.zero ? fallback : direction) * 340.0 +
            side * sin(boss.patternAngle * 1.7) * 105.0;
        boss.position += (target - boss.position) * min(1.0, dt * 0.72);
        boss.astrolabeTimeBreakCooldown = max(
          0.0,
          boss.astrolabeTimeBreakCooldown - dt,
        );
        if (boss.astrolabeTimeBreakCooldown <= 0.0) {
          _startAstrolabeTimeBreak(engine, boss);
        }
        if (boss.shootTimer >= 1.08) {
          boss.shootTimer = 0.0;
          _fireAstrolabeRewindFan(engine, boss, player.position);
        }
        if (boss.summonTimer >= 3.15) {
          boss.summonTimer = 0.0;
          _seedAstrolabeTimeSnares(engine, boss);
        }

      case BossPhase.overload:
        boss.astrolabeTimeBreakCooldown = 0.0;
        boss.astrolabeTimeSnares.clear();
        boss.astrolabePendulumTimer += dt;
        final drift = Offset(
          cos(boss.patternAngle * 0.4),
          sin(boss.patternAngle * 0.4),
        );
        boss.position +=
            (player.position + drift * 120.0 - boss.position) *
            min(1.0, dt * 0.38);
        _damageFromAstrolabePendulums(engine, boss);
    }

    _updateBossHazards(engine, dt);
    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _updateAstrolabeLearning(Boss boss, Offset toPlayer, double dt) {
    if (toPlayer.distanceSquared <= 1.0) return;
    final playerAngle = atan2(toPlayer.dy, toPlayer.dx);
    boss.astrolabeLearnedAngle = boss.astrolabeLearningStrength <= 0
        ? playerAngle
        : _lerpAngle(
            boss.astrolabeLearnedAngle,
            playerAngle,
            min(1.0, dt * 0.5),
          );
    boss.astrolabeLearnedDistance +=
        (toPlayer.distance - boss.astrolabeLearnedDistance) *
        min(1.0, dt * 0.35);
    boss.astrolabeLearningStrength = min(
      1.0,
      boss.astrolabeLearningStrength + dt * 0.04,
    );
  }

  static ({double radius, int teeth, double spin, double length, double width})
  _astrolabeRingConfig(Boss boss, int ring) {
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

  static double _astrolabeToothAngle(Boss boss, int ring, int tooth) {
    final config = _astrolabeRingConfig(boss, ring);
    final learnedPull =
        _angleDelta(boss.astrolabeLearnedAngle, boss.patternAngle) *
        boss.astrolabeLearningStrength.clamp(0.0, 1.0).toDouble() *
        0.16;
    return boss.patternAngle * config.spin +
        learnedPull +
        tooth * 2 * pi / config.teeth +
        ring * pi / config.teeth;
  }

  static void _damageFromAstrolabeTeeth(GameEngine engine, Boss boss) {
    if (boss.contactCooldown > 0) return;
    final player = engine.player;
    for (var ring = 0; ring < 2; ring++) {
      final config = _astrolabeRingConfig(boss, ring);
      for (var tooth = 0; tooth < config.teeth; tooth++) {
        final angle = _astrolabeToothAngle(boss, ring, tooth);
        final axis = Offset(cos(angle), sin(angle));
        final start = boss.position + axis * (config.radius - 34.0);
        final end = boss.position + axis * (config.radius + config.length);
        if (_distanceToSegment(player.position, start, end) <
            player.animatedSize + config.width) {
          boss.contactCooldown = 0.30;
          _damagePlayerFromBoss(engine, 11.0, start, knockback: 32.0);
          return;
        }
      }
    }
  }

  static void _startAstrolabeTimeBreak(GameEngine engine, Boss boss) {
    var captured = 0;
    const captureLimit = 60;
    for (
      var i = engine.projectiles.length - 1;
      i >= 0 && captured < captureLimit;
      i--
    ) {
      final projectile = engine.projectiles[i];
      if (projectile.isDead) continue;
      final speed = projectile.velocity.distance;
      final fallback = engine.player.position - projectile.position;
      final fallbackDistance = fallback.distance;
      final direction = speed > 1.0
          ? Offset(-projectile.velocity.dx, -projectile.velocity.dy) / speed
          : fallbackDistance > 1.0
          ? fallback / fallbackDistance
          : Offset(cos(boss.patternAngle), sin(boss.patternAngle));
      final returnedSpeed = speed > 1.0
          ? speed.clamp(300.0, 620.0).toDouble()
          : 420.0;
      boss.astrolabeFrozenProjectiles.add(
        AstrolabeFrozenProjectile(
          position: projectile.position,
          returnVelocity: direction * returnedSpeed,
          color: projectile.color,
          radius: max(7.0, projectile.radius),
          damage: 9.5,
        ),
      );
      engine.projectiles.removeAt(i);
      captured++;
    }

    if (captured == 0) {
      boss.astrolabeTimeBreakCooldown = 1.35;
      return;
    }

    boss.astrolabeTimeBreakCooldown = 6.2;
    boss.attackSequence++;
    boss.animState = BossAnimState.attack;
    engine.bossPhaseBannerText = 'Р’Р Р•РњРЇ РЎР›РћРњРђРќРћ: РџРЈР›Р РќРђР—РђР”';
    engine.bossPhaseBannerTimer = 1.35;
    engine.shakeIntensity = max(engine.shakeIntensity, 11.0);
    engine.emitAudioCue('boss_shift', boss.archetype.index);
  }

  static void _updateAstrolabeFrozenProjectiles(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    var released = 0;
    for (var i = boss.astrolabeFrozenProjectiles.length - 1; i >= 0; i--) {
      final frozen = boss.astrolabeFrozenProjectiles[i];
      frozen.timer += dt;
      if (frozen.timer < frozen.releaseTime) continue;

      final speed = frozen.returnVelocity.distance;
      final direction = speed > 1.0
          ? frozen.returnVelocity / speed
          : const Offset(1, 0);
      engine.bossProjectiles.add(
        Projectile(
          position: frozen.position,
          velocity: direction * max(320.0, min(620.0, speed)),
          color: frozen.color,
          damage: frozen.damage,
          pierce: true,
          radius: frozen.radius + 2.0,
        ),
      );
      boss.astrolabeFrozenProjectiles.removeAt(i);
      released++;
    }
    if (released > 0) {
      boss.animState = BossAnimState.attack;
      engine.emitAudioCue('boss_shot', boss.archetype.index);
      engine.shakeIntensity = max(engine.shakeIntensity, 7.0);
    }
  }

  static void _fireAstrolabeRewindFan(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
  ) {
    if (engine.bossProjectiles.length > 90) return;

    final toPlayer = playerPosition - boss.position;
    final baseAngle = toPlayer.distance > 1.0
        ? atan2(toPlayer.dy, toPlayer.dx)
        : boss.astrolabeLearnedAngle;
    final learnedAngle =
        baseAngle +
        _angleDelta(boss.astrolabeLearnedAngle, baseAngle) *
            boss.astrolabeLearningStrength.clamp(0.0, 1.0).toDouble() *
            0.30;
    final sequence = boss.attackSequence++;
    final count = sequence.isEven ? 5 : 4;
    final spread = sequence.isEven ? 0.13 : 0.18;
    for (var i = 0; i < count; i++) {
      final centered = i - (count - 1) / 2.0;
      final angle =
          learnedAngle + centered * spread + sin(sequence * 1.7 + i) * 0.035;
      final muzzleAngle = boss.patternAngle + i * 2 * pi / count;
      final position =
          boss.position + Offset(cos(muzzleAngle), sin(muzzleAngle)) * 62.0;
      final speed = 345.0 + (i.isEven ? 42.0 : 0.0);
      engine.bossProjectiles.add(
        Projectile(
          position: position,
          velocity: Offset(cos(angle), sin(angle)) * speed,
          color: i.isEven ? const Color(0xFF80D8FF) : const Color(0xFFFFD54F),
          damage: 10.5,
          pierce: true,
          radius: 11.0,
        ),
      );
    }
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_shot', boss.archetype.index + sequence);
  }

  static void _seedAstrolabeTimeSnares(GameEngine engine, Boss boss) {
    final player = engine.player;
    final moveVector = engine.targetPos - player.position;
    final fallback = player.position - boss.position;
    final forward = moveVector.distance > 20.0
        ? moveVector / moveVector.distance
        : fallback.distance > 1.0
        ? fallback / fallback.distance
        : Offset(cos(boss.patternAngle), sin(boss.patternAngle));
    final side = Offset(-forward.dy, forward.dx);
    final base = player.position + forward * 130.0;
    final sequence = boss.attackSequence + boss.astrolabeTimeSnares.length;
    final offsets = [-150.0, 0.0, 150.0];
    for (var i = 0; i < offsets.length; i++) {
      final wobble =
          Offset(
            cos(sequence * 1.23 + i * 2.1),
            sin(sequence * 0.91 + i * 1.4),
          ) *
          34.0;
      boss.astrolabeTimeSnares.add(
        AstrolabeTimeSnare(
          position: base + side * offsets[i] + wobble,
          radius: 78.0 + i * 8.0,
          seed: sequence + i * 0.37,
        ),
      );
    }
    engine.bossPhaseBannerText = 'РџР•РўР›Р Р’Р Р•РњР•РќР';
    engine.bossPhaseBannerTimer = 0.95;
    engine.emitAudioCue('boss_shift', boss.archetype.index + 17);
  }

  static void _updateAstrolabeTimeSnares(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    for (var i = boss.astrolabeTimeSnares.length - 1; i >= 0; i--) {
      final snare = boss.astrolabeTimeSnares[i];
      snare.timer += dt;
      if (!snare.detonated && snare.timer >= 1.05) {
        snare.detonated = true;
        final player = engine.player;
        final delta = snare.position - player.position;
        final distance = delta.distance;
        if (distance < snare.radius + player.animatedSize) {
          _damagePlayerFromBoss(engine, 15.0, snare.position, knockback: 0.0);
          if (distance > 1.0) {
            player.position += delta / distance * min(92.0, distance * 0.55);
            engine.targetPos = player.position;
          }
        }
        engine.createExplosion(snare.position, const Color(0xFF80D8FF));
        engine.shakeIntensity = max(engine.shakeIntensity, 9.0);
      }
      if (snare.timer >= 1.82) {
        boss.astrolabeTimeSnares.removeAt(i);
      }
    }
  }

  static ({Offset start, Offset end, double width}) _astrolabePendulumSegment(
    Boss boss,
    int index,
  ) {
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

  static void _damageFromAstrolabePendulums(GameEngine engine, Boss boss) {
    if (boss.contactCooldown > 0) return;
    final player = engine.player;
    for (var i = 0; i < 4; i++) {
      final segment = _astrolabePendulumSegment(boss, i);
      if (_distanceToSegment(player.position, segment.start, segment.end) <
          player.animatedSize + segment.width) {
        boss.contactCooldown = 0.34;
        _damagePlayerFromBoss(engine, 13.0, segment.start, knockback: 42.0);
        return;
      }
    }
  }

  static void _updateResonance(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;

    _updateResonanceLearning(boss, toPlayer, dt);
    _updateResonanceChladniPlates(engine, boss, dt);
    _updateResonanceShockwaves(engine, boss, dt);

    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 86.0 + sin(engine.totalGameTime * 7.0) * 3.0,
      BossPhase.fracture => 76.0 + sin(engine.totalGameTime * 8.0) * 2.0,
      BossPhase.overload => 90.0 + sin(engine.totalGameTime * 6.2) * 4.0,
    };
    boss.patternAngle +=
        dt *
        switch (boss.phase) {
          BossPhase.sentinel => 0.52,
          BossPhase.fracture => 0.72,
          BossPhase.overload => 0.58,
        };

    if (boss.phaseTransitionTimer > 0) {
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    boss.shootTimer += dt;
    boss.summonTimer += dt;

    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.resonanceShockwaves.clear();
        boss.resonanceBpmTimer = 0.0;
        boss.resonanceBarrierRadius = 0.0;
        final orbitAngle =
            boss.patternAngle * 0.58 + sin(engine.totalGameTime * 0.36) * 0.46;
        final orbitRadius =
            310.0 +
            sin(engine.totalGameTime * 0.82 + boss.attackSequence) * 42.0;
        final target =
            player.position +
            Offset(cos(orbitAngle), sin(orbitAngle)) * orbitRadius;
        boss.position += (target - boss.position) * min(1.0, dt * 0.86);
        if (boss.summonTimer >= 2.05) {
          boss.summonTimer = 0.0;
          _seedResonanceChladniPlates(engine, boss);
        }

      case BossPhase.fracture:
        boss.resonanceBarrierRadius = 0.0;
        boss.resonanceShockwaves.clear();
        final side = direction == Offset.zero
            ? Offset(cos(boss.patternAngle), sin(boss.patternAngle))
            : Offset(-direction.dy, direction.dx);
        final fallback = Offset(cos(boss.patternAngle), sin(boss.patternAngle));
        final learnedSide =
            Offset(
              cos(boss.resonanceLearnedAngle + pi / 2),
              sin(boss.resonanceLearnedAngle + pi / 2),
            ) *
            (boss.resonanceLearningStrength * 76.0);
        final target =
            player.position -
            (direction == Offset.zero ? fallback : direction) * 330.0 +
            side * sin(boss.patternAngle * 1.55) * 118.0 +
            learnedSide;
        boss.position += (target - boss.position) * min(1.0, dt * 0.76);
        if (_resonanceScissorsActive(boss)) {
          _damageFromResonanceScissors(engine, boss);
        }
        if (boss.shootTimer >= 1.58) {
          boss.shootTimer = 0.0;
          boss.attackSequence++;
          boss.animState = BossAnimState.attack;
          engine.emitAudioCue('boss_shot', boss.archetype.index);
        }

      case BossPhase.overload:
        boss.resonanceChladniPlates.clear();
        final anchor =
            Offset(
              cos(boss.resonanceLearnedAngle + pi),
              sin(boss.resonanceLearnedAngle + pi),
            ) *
            118.0;
        final drift =
            Offset(cos(boss.patternAngle * 0.7), sin(boss.patternAngle * 0.7)) *
            48.0;
        boss.position +=
            (player.position + anchor + drift - boss.position) *
            min(1.0, dt * 0.50);
        boss.resonanceBarrierRadius =
            222.0 + sin(engine.totalGameTime * 4.8) * 18.0;
        boss.resonanceBpmTimer += dt;
        final interval =
            1.08 -
            boss.resonanceLearningStrength.clamp(0.0, 1.0).toDouble() * 0.10;
        if (boss.resonanceBpmTimer >= interval) {
          boss.resonanceBpmTimer = 0.0;
          _spawnResonanceShockwave(engine, boss);
        }
        final centerDistance = (player.position - boss.position).distance;
        if (centerDistance < boss.resonanceBarrierRadius * 0.72) {
          boss.vulnerabilityTimer = max(boss.vulnerabilityTimer, 0.36);
        }
    }

    _updateBossHazards(engine, dt);
    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _updateResonanceLearning(Boss boss, Offset toPlayer, double dt) {
    if (toPlayer.distanceSquared <= 1.0) return;
    final playerAngle = atan2(toPlayer.dy, toPlayer.dx);
    boss.resonanceLearnedAngle = boss.resonanceLearningStrength <= 0
        ? playerAngle
        : _lerpAngle(
            boss.resonanceLearnedAngle,
            playerAngle,
            min(1.0, dt * 0.44),
          );
    boss.resonanceLearnedDistance +=
        (toPlayer.distance - boss.resonanceLearnedDistance) *
        min(1.0, dt * 0.32);
    boss.resonanceLearningStrength = min(
      1.0,
      boss.resonanceLearningStrength + dt * 0.045,
    );
  }

  static void _seedResonanceChladniPlates(GameEngine engine, Boss boss) {
    if (boss.resonanceChladniPlates.length > 7) return;
    final player = engine.player;
    final moveVector = engine.targetPos - player.position;
    final fallback = player.position - boss.position;
    final forward = moveVector.distance > 18.0
        ? moveVector / moveVector.distance
        : fallback.distance > 1.0
        ? fallback / fallback.distance
        : Offset(cos(boss.patternAngle), sin(boss.patternAngle));
    final side = Offset(-forward.dy, forward.dx);
    final learned =
        Offset(
          cos(boss.resonanceLearnedAngle),
          sin(boss.resonanceLearnedAngle),
        ) *
        (boss.resonanceLearningStrength * 62.0);
    final base = player.position + forward * 92.0 + learned;
    final sequence = boss.attackSequence++;
    final offsets = [-125.0, 0.0, 125.0];
    for (var i = 0; i < offsets.length; i++) {
      final wobble =
          Offset(
            cos(sequence * 1.19 + i * 2.3),
            sin(sequence * 0.83 + i * 1.7),
          ) *
          30.0;
      boss.resonanceChladniPlates.add(
        ResonanceChladniPlate(
          position: base + side * offsets[i] + wobble,
          radius: 92.0 + i * 7.0,
          seed: sequence * 0.73 + i * 1.41,
        ),
      );
    }
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_shift', boss.archetype.index + sequence);
  }

  static void _updateResonanceChladniPlates(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    for (var i = boss.resonanceChladniPlates.length - 1; i >= 0; i--) {
      final plate = boss.resonanceChladniPlates[i];
      plate.timer += dt;
      if (!plate.detonated && plate.timer >= 1.18) {
        plate.detonated = true;
        final player = engine.player;
        final distance = (player.position - plate.position).distance;
        if (distance < plate.radius + player.animatedSize &&
            !_resonanceIsInSafeNode(plate, player.position)) {
          _damagePlayerFromBoss(engine, 15.0, plate.position, knockback: 54.0);
        }
        engine.createExplosion(plate.position, const Color(0xFFCCFF00));
        engine.shakeIntensity = max(engine.shakeIntensity, 8.0);
      }
      if (plate.timer >= 1.86) {
        boss.resonanceChladniPlates.removeAt(i);
      }
    }
  }

  static List<Offset> _resonanceSafeNodes(ResonanceChladniPlate plate) {
    final nodes = <Offset>[plate.position];
    for (var i = 0; i < 6; i++) {
      final angle = plate.seed + i * 2 * pi / 6;
      final radius = plate.radius * (i.isEven ? 0.46 : 0.62);
      nodes.add(plate.position + Offset(cos(angle), sin(angle)) * radius);
    }
    return nodes;
  }

  static bool _resonanceIsInSafeNode(
    ResonanceChladniPlate plate,
    Offset point,
  ) {
    for (final node in _resonanceSafeNodes(plate)) {
      if ((point - node).distance < 27.0) return true;
    }
    return false;
  }

  static Offset _resonanceSinePoint(Boss boss, int wave, double t) {
    final spread = 0.34 + sin(boss.patternAngle * 0.7) * 0.08;
    final axisAngle =
        boss.patternAngle * 0.42 +
        (wave == 0 ? -spread : spread) +
        _angleDelta(boss.resonanceLearnedAngle, boss.patternAngle) *
            boss.resonanceLearningStrength.clamp(0.0, 1.0).toDouble() *
            0.08;
    final axis = Offset(cos(axisAngle), sin(axisAngle));
    final normal = Offset(-axis.dy, axis.dx);
    final amplitude = 74.0 + boss.resonanceLearningStrength * 18.0;
    final phase =
        boss.patternAngle * 2.55 + wave * pi + boss.attackSequence * 0.12;
    return boss.position +
        axis * t +
        normal * sin(t / 142.0 + phase) * amplitude;
  }

  static double _resonanceSineDistance(Offset point, Boss boss, int wave) {
    const halfLength = 610.0;
    const steps = 36;
    var previous = _resonanceSinePoint(boss, wave, -halfLength);
    var best = double.infinity;
    for (var i = 1; i <= steps; i++) {
      final t = -halfLength + halfLength * 2 * i / steps;
      final next = _resonanceSinePoint(boss, wave, t);
      best = min(best, _distanceToSegment(point, previous, next));
      previous = next;
    }
    return best;
  }

  static void _damageFromResonanceScissors(GameEngine engine, Boss boss) {
    if (boss.contactCooldown > 0) return;
    final player = engine.player;
    for (var wave = 0; wave < 2; wave++) {
      final distance = _resonanceSineDistance(player.position, boss, wave);
      if (distance < player.animatedSize + 13.0) {
        boss.contactCooldown = 0.32;
        _damagePlayerFromBoss(engine, 12.5, boss.position, knockback: 48.0);
        return;
      }
    }
  }

  static bool _resonanceScissorsActive(Boss boss) =>
      boss.shootTimer >= 0.82 && boss.shootTimer <= 1.16;

  static void _spawnResonanceShockwave(GameEngine engine, Boss boss) {
    if (boss.resonanceShockwaves.length > 7) {
      boss.resonanceShockwaves.removeAt(0);
    }
    final sequence = boss.attackSequence++;
    boss.resonanceShockwaves.add(
      ResonanceShockwave(
        center: boss.position,
        radius: 42.0,
        speed: 390.0 + (sequence % 3) * 34.0,
        width: 30.0 + (sequence.isEven ? 4.0 : 0.0),
        damage: 12.0,
      ),
    );
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_slam', boss.archetype.index + sequence);
  }

  static void _updateResonanceShockwaves(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final player = engine.player;
    for (var i = boss.resonanceShockwaves.length - 1; i >= 0; i--) {
      final wave = boss.resonanceShockwaves[i];
      wave.radius += wave.speed * dt;
      final distance = (player.position - wave.center).distance;
      if (!wave.hasHit &&
          (distance - wave.radius).abs() <
              wave.width + player.animatedSize * 0.72) {
        wave.hasHit = true;
        _damagePlayerFromBoss(
          engine,
          wave.damage,
          wave.center,
          knockback: 78.0,
        );
      }
      if (wave.radius > 980.0) {
        boss.resonanceShockwaves.removeAt(i);
      }
    }
  }

  static void _updateAlgorithm(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;

    _updateAlgorithmLearning(engine, boss, dt);
    _updateAlgorithmBlocks(engine, boss, dt);
    _updateAlgorithmQrTiles(engine, boss, dt);
    _updateAlgorithmTraps(engine, boss, dt);

    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 74.0 + sin(engine.totalGameTime * 8.0) * 3.0,
      BossPhase.fracture => 92.0 + sin(engine.totalGameTime * 5.0) * 2.0,
      BossPhase.overload => 82.0 + sin(engine.totalGameTime * 4.2) * 4.0,
    };
    boss.patternAngle +=
        dt *
        switch (boss.phase) {
          BossPhase.sentinel => 1.20,
          BossPhase.fracture => 0.42,
          BossPhase.overload => 0.34,
        };

    if (boss.phaseTransitionTimer > 0) {
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    boss.shootTimer += dt;
    boss.summonTimer += dt;

    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.algorithmQrTiles.clear();
        boss.algorithmMazeWalls.clear();
        boss.algorithmTraps.clear();
        final learned =
            Offset(
              cos(boss.algorithmLearnedAngle),
              sin(boss.algorithmLearnedAngle),
            ) *
            (boss.algorithmLearningStrength * 120.0);
        final orbit =
            Offset(
              cos(boss.patternAngle * 0.9),
              sin(boss.patternAngle * 1.12),
            ) *
            (292.0 + sin(engine.totalGameTime * 0.8) * 34.0);
        final target = player.position + orbit + learned;
        boss.position += (target - boss.position) * min(1.0, dt * 0.95);
        if (boss.shootTimer >= 0.52) {
          boss.shootTimer = 0.0;
          _spawnAlgorithmGliderBlocks(engine, boss);
        }

      case BossPhase.fracture:
        boss.algorithmBlocks.clear();
        boss.algorithmMazeWalls.clear();
        boss.algorithmTraps.clear();
        final fallback = direction == Offset.zero
            ? Offset(cos(boss.patternAngle), sin(boss.patternAngle))
            : direction;
        final side = Offset(-fallback.dy, fallback.dx);
        final target =
            player.position -
            fallback * 330.0 +
            side * sin(boss.patternAngle * 1.6) * 92.0;
        boss.position += (target - boss.position) * min(1.0, dt * 0.72);
        if (boss.algorithmQrTiles.isEmpty && boss.shootTimer >= 0.82) {
          boss.shootTimer = 0.0;
          _seedAlgorithmQrField(engine, boss);
        }

      case BossPhase.overload:
        boss.algorithmBlocks.clear();
        boss.algorithmQrTiles.clear();
        _updateAlgorithmMaze(engine, boss, dt);
    }

    _updateBossHazards(engine, dt);
    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _updateAlgorithmLearning(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final move = engine.targetPos - engine.player.position;
    if (move.distanceSquared <= 16.0) {
      boss.algorithmLearningStrength = max(
        0.18,
        boss.algorithmLearningStrength - dt * 0.018,
      );
      return;
    }
    final angle = atan2(move.dy, move.dx);
    boss.algorithmLearnedAngle = boss.algorithmLearningStrength <= 0
        ? angle
        : _lerpAngle(
            boss.algorithmLearnedAngle,
            angle,
            min(1.0, dt * 0.68),
          );
    boss.algorithmLearnedDistance +=
        (move.distance.clamp(72.0, 260.0).toDouble() -
            boss.algorithmLearnedDistance) *
        min(1.0, dt * 0.45);
    boss.algorithmLearningStrength = min(
      1.0,
      boss.algorithmLearningStrength + dt * 0.07,
    );
  }

  static Offset _algorithmPredictedPlayer(
    GameEngine engine,
    Boss boss, {
    double seconds = 0.75,
  }) {
    final strength = boss.algorithmLearningStrength.clamp(0.0, 1.0).toDouble();
    final lead =
        Offset(cos(boss.algorithmLearnedAngle), sin(boss.algorithmLearnedAngle)) *
        boss.algorithmLearnedDistance *
        seconds *
        strength;
    return engine.player.position + lead;
  }

  static void _spawnAlgorithmGliderBlocks(GameEngine engine, Boss boss) {
    if (boss.algorithmBlocks.length > 48) {
      boss.algorithmBlocks.removeRange(0, boss.algorithmBlocks.length - 48);
    }
    const cell = 30.0;
    final sequence = boss.attackSequence++;
    final angle = boss.patternAngle + sequence * 0.12;
    final forward = Offset(cos(angle), sin(angle));
    final side = Offset(-forward.dy, forward.dx);
    final pattern = switch (sequence % 4) {
      0 => const [(1, 0), (2, 1), (0, 2), (1, 2), (2, 2)],
      1 => const [(0, 1), (2, 1), (1, 2), (2, 2), (1, 3)],
      2 => const [(2, 1), (0, 2), (2, 2), (1, 3), (2, 3)],
      _ => const [(1, 1), (2, 2), (3, 2), (1, 3), (2, 3)],
    };
    for (var i = 0; i < pattern.length; i++) {
      if (i.isOdd && boss.algorithmBlocks.length > 34) continue;
      final (gx, gy) = pattern[i];
      final pos =
          boss.position -
          forward * 52.0 +
          side * ((gx - 1.5) * cell) +
          forward * ((gy - 1.5) * cell);
      boss.algorithmBlocks.add(
        AlgorithmBlock(
          position: pos,
          velocity: Offset.zero,
          size: 20.0 + (i % 2) * 4.0,
          seed: sequence * 0.37 + i,
        ),
      );
    }
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_shift', boss.archetype.index + sequence);
  }

  static void _updateAlgorithmBlocks(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final player = engine.player;
    for (var i = boss.algorithmBlocks.length - 1; i >= 0; i--) {
      final block = boss.algorithmBlocks[i];
      block.timer += dt;
      if (!block.launched && block.timer >= 1.05 + (block.seed % 0.28)) {
        final target = _algorithmPredictedPlayer(engine, boss, seconds: 0.92);
        final aim = (target - block.position).normalize();
        block.velocity =
            (aim == Offset.zero ? const Offset(1, 0) : aim) *
            (255.0 + (block.seed % 1.0) * 70.0);
        block.launched = true;
        engine.emitAudioCue('boss_shot', boss.archetype.index);
      }
      if (block.launched) {
        block.position += block.velocity * dt;
        block.velocity *= 1.0 + dt * 0.18;
      }
      final hitDistance = block.launched ? block.size * 0.80 : block.size * 0.95;
      if (!block.hasHit &&
          (player.position - block.position).distance <
              player.animatedSize + hitDistance) {
        block.hasHit = true;
        _damagePlayerFromBoss(
          engine,
          block.launched ? 12.5 : 7.5,
          block.position,
          knockback: block.launched ? 46.0 : 22.0,
        );
      }
      if (block.timer > 5.2 ||
          (block.position - player.position).distance > 1800.0) {
        boss.algorithmBlocks.removeAt(i);
      }
    }
  }

  static void _seedAlgorithmQrField(GameEngine engine, Boss boss) {
    boss.algorithmQrTiles.clear();
    final sequence = boss.attackSequence++;
    final predicted = _algorithmPredictedPlayer(engine, boss, seconds: 0.58);
    const cols = 7;
    const rows = 7;
    final tile = 82.0 + (sequence % 2) * 8.0;
    final origin =
        predicted - Offset((cols - 1) * tile * 0.5, (rows - 1) * tile * 0.5);
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final finder =
            (x <= 1 && y <= 1) ||
            (x >= cols - 2 && y <= 1) ||
            (x <= 1 && y >= rows - 2);
        final dark =
            finder || ((x * 11 + y * 7 + x * y + sequence) % 5 < 2);
        final checkerSafe = (x + y + sequence).isEven;
        boss.algorithmQrTiles.add(
          AlgorithmQrTile(
            center: origin + Offset(x * tile, y * tile),
            size: tile * 0.92,
            dark: finder ? true : (checkerSafe ? dark : !dark),
            delay: (x + y) * 0.018,
          ),
        );
      }
    }
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_transform', boss.archetype.index + sequence);
  }

  static void _updateAlgorithmQrTiles(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final player = engine.player;
    final hadTiles = boss.algorithmQrTiles.isNotEmpty;
    for (var i = boss.algorithmQrTiles.length - 1; i >= 0; i--) {
      final tile = boss.algorithmQrTiles[i];
      tile.timer += dt;
      if (tile.dark && tile.isActive && !tile.hasHit) {
        final half = tile.size * 0.5;
        final inside =
            (player.position.dx - tile.center.dx).abs() < half &&
            (player.position.dy - tile.center.dy).abs() < half;
        if (inside) {
          tile.hasHit = true;
          _damagePlayerFromBoss(
            engine,
            17.0,
            tile.center,
            knockback: 50.0,
          );
        }
      }
      if (tile.isDead) boss.algorithmQrTiles.removeAt(i);
    }
    if (hadTiles && boss.algorithmQrTiles.isEmpty) {
      boss.shootTimer = 0.0;
    }
  }

  static void _updateAlgorithmMaze(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    if (boss.algorithmMazeTimer < 0) {
      boss.algorithmMazeTimer += dt;
      return;
    }

    boss.algorithmMazeTimer += dt;
    boss.algorithmMazeScroll = 0.0;
    boss.algorithmTrapTimer += dt;

    if (boss.algorithmMazeWalls.isEmpty ||
        boss.algorithmMazeTimer > 32.0) {
      _buildAlgorithmMaze(engine, boss);
    }

    for (final wall in boss.algorithmMazeWalls) {
      wall.timer += dt;
    }

    final exit = boss.algorithmMazeExit;
    final drift =
        Offset(cos(boss.patternAngle * 1.7), sin(boss.patternAngle * 1.2)) *
        24.0;
    boss.position += (exit + drift - boss.position) * min(1.0, dt * 0.82);

    if ((player.position - exit).distance < player.animatedSize + 118.0) {
      boss.health = max(0.0, boss.health - boss.maxHealth * 0.10);
      boss.algorithmMazeWalls.clear();
      boss.algorithmTraps.clear();
      boss.algorithmMazeTimer = -2.0;
      boss.algorithmTrapTimer = 0.0;
      boss.vulnerabilityTimer = max(boss.vulnerabilityTimer, 0.8);
      engine.createExplosion(exit, const Color(0xFF69F0AE));
      engine.shakeIntensity = max(engine.shakeIntensity, 9.0);
      engine.emitAudioCue(
        'boss_slam',
        boss.archetype.index + boss.algorithmMazeSeed,
      );
      return;
    }

    if (boss.contactCooldown <= 0) {
      for (final wall in boss.algorithmMazeWalls) {
        if (!wall.isSolid) continue;
        final start = wall.start;
        final end = wall.end;
        if (_distanceToSegment(player.position, start, end) <
            player.animatedSize + 11.0) {
          boss.contactCooldown = 0.28;
          _damagePlayerFromBoss(engine, 10.5, start, knockback: 40.0);
          break;
        }
      }
    }

    if (boss.algorithmTrapTimer >= 0.92 &&
        _playerInsideAlgorithmMaze(boss, player.position)) {
      boss.algorithmTrapTimer = 0.0;
      _seedAlgorithmMazeTrap(engine, boss);
    }
  }

  static void _buildAlgorithmMaze(GameEngine engine, Boss boss) {
    const cols = 21;
    const rows = 23;
    const cell = 276.0;
    boss.algorithmMazeWalls.clear();
    boss.algorithmTraps.clear();
    boss.algorithmMazeTimer = 0.0;
    boss.algorithmMazeScroll = 0.0;
    boss.algorithmMazeSeed++;

    final player = engine.player;
    final startCol = cols ~/ 2;
    final rng = Random(7000 + boss.algorithmMazeSeed * 97);
    final exitCol = (boss.algorithmMazeSeed * 5 + rng.nextInt(cols)) % cols;
    boss.algorithmMazeOrigin =
        player.position - Offset((startCol + 0.5) * cell, cell * 0.5);
    final parent = List<int>.generate(cols * rows, (i) => i);

    int find(int value) {
      var v = value;
      while (parent[v] != v) {
        parent[v] = parent[parent[v]];
        v = parent[v];
      }
      return v;
    }

    bool unite(int a, int b) {
      final pa = find(a);
      final pb = find(b);
      if (pa == pb) return false;
      parent[pb] = pa;
      return true;
    }

    final vertical = List.generate(
      rows,
      (_) => List<bool>.filled(cols + 1, true),
    );
    final horizontal = List.generate(
      rows + 1,
      (_) => List<bool>.filled(cols, true),
    );
    final edges = <({int a, int b, bool verticalWall, int x, int y})>[];
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final id = y * cols + x;
        if (x + 1 < cols) {
          edges.add((a: id, b: id + 1, verticalWall: true, x: x + 1, y: y));
        }
        if (y + 1 < rows) {
          edges.add((a: id, b: id + cols, verticalWall: false, x: x, y: y + 1));
        }
      }
    }
    edges.shuffle(rng);
    for (final edge in edges) {
      if (!unite(edge.a, edge.b)) continue;
      if (edge.verticalWall) {
        vertical[edge.y][edge.x] = false;
      } else {
        horizontal[edge.y][edge.x] = false;
      }
    }
    horizontal[0][startCol] = false;
    horizontal[rows][exitCol] = false;

    var wallIndex = 0;
    final growthOrigin =
        boss.algorithmMazeOrigin + Offset((startCol + 0.5) * cell, cell * 0.5);
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x <= cols; x++) {
        if (!vertical[y][x]) continue;
        final start = boss.algorithmMazeOrigin + Offset(x * cell, y * cell);
        final end = start + Offset(0, cell);
        final midpoint = (start + end) * 0.5;
        boss.algorithmMazeWalls.add(
          AlgorithmMazeWall(
            start: start,
            end: end,
            delay:
                (midpoint - growthOrigin).distance / 1350.0 +
                (wallIndex++ % 9) * 0.018,
          ),
        );
      }
    }
    for (var y = 0; y <= rows; y++) {
      for (var x = 0; x < cols; x++) {
        if (!horizontal[y][x]) continue;
        final start = boss.algorithmMazeOrigin + Offset(x * cell, y * cell);
        final end = start + Offset(cell, 0);
        final midpoint = (start + end) * 0.5;
        boss.algorithmMazeWalls.add(
          AlgorithmMazeWall(
            start: start,
            end: end,
            delay:
                (midpoint - growthOrigin).distance / 1350.0 +
                (wallIndex++ % 9) * 0.018,
          ),
        );
      }
    }

    boss.algorithmMazeExit =
        boss.algorithmMazeOrigin +
        Offset((exitCol + 0.5) * cell, rows * cell + 46.0);
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue(
      'boss_transform',
      boss.archetype.index + boss.algorithmMazeSeed,
    );
  }

  static void _seedAlgorithmMazeTrap(GameEngine engine, Boss boss) {
    if (boss.algorithmTraps.length > 16) boss.algorithmTraps.removeAt(0);
    final predicted = _algorithmPredictedPlayer(engine, boss, seconds: 0.62);
    const cell = 276.0;
    const cols = 21;
    const rows = 23;
    final local =
        predicted -
        boss.algorithmMazeOrigin;
    final cx = (local.dx / cell).round().clamp(1, cols - 2).toInt();
    final cy = (local.dy / cell).round().clamp(1, rows - 2).toInt();
    final sideStep = boss.attackSequence.isEven ? 1 : -1;
    final x = (cx + sideStep * (boss.attackSequence % 2))
        .clamp(1, cols - 2)
        .toInt();
    final y = (cy + (boss.attackSequence % 3) - 1)
        .clamp(1, rows - 2)
        .toInt();
    final center =
        boss.algorithmMazeOrigin +
        Offset((x + 0.5) * cell, (y + 0.5) * cell);
    boss.algorithmTraps.add(
      AlgorithmTrap(
        position: center,
        radius: 54.0 + boss.algorithmLearningStrength * 10.0,
        seed: boss.attackSequence * 0.71,
      ),
    );
    boss.attackSequence++;
    engine.emitAudioCue(
      'boss_shift',
      boss.archetype.index + boss.attackSequence,
    );
  }

  static bool _playerInsideAlgorithmMaze(Boss boss, Offset position) {
    const cell = 276.0;
    const cols = 21;
    const rows = 23;
    final rect = Rect.fromLTWH(
      boss.algorithmMazeOrigin.dx,
      boss.algorithmMazeOrigin.dy,
      cols * cell,
      rows * cell,
    ).inflate(80.0);
    return rect.contains(position);
  }

  static void _updateAlgorithmTraps(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final player = engine.player;
    for (var i = boss.algorithmTraps.length - 1; i >= 0; i--) {
      final trap = boss.algorithmTraps[i];
      trap.timer += dt;
      if (trap.active &&
          !trap.hasHit &&
          (player.position - trap.position).distance <
              player.animatedSize + trap.radius) {
        trap.hasHit = true;
        _damagePlayerFromBoss(engine, 16.0, trap.position, knockback: 58.0);
      }
      if (trap.isDead) boss.algorithmTraps.removeAt(i);
    }
  }

  static void _updateKochFractal(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;

    _updateKochLearning(engine, boss, dt);
    _updateKochColdBeams(engine, boss, dt);
    _updateKochIcePatches(engine, boss, dt);

    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 76.0 + sin(engine.totalGameTime * 4.8) * 3.0,
      BossPhase.fracture => 118.0 + sin(engine.totalGameTime * 3.2) * 4.0,
      BossPhase.overload => 86.0 + sin(engine.totalGameTime * 5.6) * 5.0,
    };
    boss.patternAngle +=
        dt *
        switch (boss.phase) {
          BossPhase.sentinel => 0.54,
          BossPhase.fracture => 0.92,
          BossPhase.overload => 0.66,
        };

    if (boss.phaseTransitionTimer > 0) {
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    boss.shootTimer += dt;
    boss.summonTimer += dt;

    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.kochShards.clear();
        boss.kochAvalanches.clear();
        _moveKochFractal(
          boss,
          player.position,
          distance,
          direction,
          dt,
          desiredDistance: 315.0,
          drift: 46.0,
        );
        if (boss.shootTimer >= 1.34) {
          boss.shootTimer = 0.0;
          _queueKochColdBurst(engine, boss);
        }

      case BossPhase.fracture:
        boss.kochColdBeams.clear();
        boss.kochShards.clear();
        boss.kochAvalanches.clear();
        _moveKochFractal(
          boss,
          player.position,
          distance,
          direction,
          dt,
          desiredDistance: 155.0,
          drift: 82.0,
        );
        _damageFromKochSaw(engine, boss);

      case BossPhase.overload:
        boss.kochColdBeams.clear();
        _updateKochBlizzard(engine, boss, dt);
        _updateKochAvalanches(engine, boss, dt);
        final center =
            player.position +
            Offset(cos(boss.patternAngle * 1.4), sin(boss.patternAngle)) *
                142.0;
        boss.position += (center - boss.position) * min(1.0, dt * 0.7);
    }

    _updateBossHazards(engine, dt);
    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _moveKochFractal(
    Boss boss,
    Offset playerPosition,
    double distance,
    Offset direction,
    double dt, {
    required double desiredDistance,
    required double drift,
  }) {
    final fallback = direction == Offset.zero
        ? Offset(cos(boss.patternAngle), sin(boss.patternAngle))
        : direction;
    final side = Offset(-fallback.dy, fallback.dx);
    final target =
        playerPosition -
        fallback * desiredDistance +
        side * sin(boss.patternAngle * 1.35) * drift;
    boss.position += (target - boss.position) * min(1.0, dt * 0.62);
  }

  static void _updateKochLearning(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final move = engine.targetPos - engine.player.position;
    if (move.distanceSquared <= 16.0) {
      boss.kochLearningStrength = max(
        0.15,
        boss.kochLearningStrength - dt * 0.024,
      );
      return;
    }
    final angle = atan2(move.dy, move.dx);
    boss.kochLearnedAngle = boss.kochLearningStrength <= 0
        ? angle
        : _lerpAngle(boss.kochLearnedAngle, angle, min(1.0, dt * 0.62));
    boss.kochLearnedDistance +=
        (move.distance.clamp(70.0, 280.0).toDouble() -
            boss.kochLearnedDistance) *
        min(1.0, dt * 0.38);
    boss.kochLearningStrength = min(
      1.0,
      boss.kochLearningStrength + dt * 0.065,
    );
  }

  static Offset _kochPredictedPlayer(
    GameEngine engine,
    Boss boss, {
    double seconds = 0.7,
  }) {
    final strength = boss.kochLearningStrength.clamp(0.0, 1.0).toDouble();
    final lead =
        Offset(cos(boss.kochLearnedAngle), sin(boss.kochLearnedAngle)) *
        boss.kochLearnedDistance *
        seconds *
        strength;
    return engine.player.position + lead;
  }

  static void _queueKochColdBurst(GameEngine engine, Boss boss) {
    boss.animState = BossAnimState.attack;
    final predicted = _kochPredictedPlayer(engine, boss, seconds: 0.56);
    final toPredicted = predicted - boss.position;
    final aimedAngle = toPredicted.distanceSquared <= 1.0
        ? boss.patternAngle
        : atan2(toPredicted.dy, toPredicted.dx);
    final sequence = boss.attackSequence++;
    final baseAngle = aimedAngle + (sequence.isEven ? 0.0 : pi / 6.0);
    for (var i = 0; i < 6; i++) {
      boss.kochColdBeams.add(
        KochColdBeam(
          origin: boss.position,
          angle: baseAngle + i * pi / 3.0,
          length: 1350.0,
          width: 20.0,
          seed: sequence * 0.41 + i,
          slowDuration: 2.25,
        ),
      );
    }
    engine.emitAudioCue('boss_shot', boss.archetype.index + sequence);
  }

  static void _updateKochColdBeams(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final player = engine.player;
    for (var i = boss.kochColdBeams.length - 1; i >= 0; i--) {
      final beam = boss.kochColdBeams[i];
      beam.timer += dt;
      final axis = Offset(cos(beam.angle), sin(beam.angle));
      final start = beam.origin - axis * beam.length;
      final end = beam.origin + axis * beam.length;
      if (beam.isActive &&
          !beam.hasHit &&
          _distanceToSegment(player.position, start, end) <
              player.animatedSize + beam.width) {
        beam.hasHit = true;
        _damagePlayerFromBoss(engine, 11.0, beam.origin, knockback: 18.0);
        _applyPlayerSlow(
          engine,
          duration: beam.slowDuration,
          multiplier: 0.46,
        );
      }
      if (beam.isDead) boss.kochColdBeams.removeAt(i);
    }
  }

  static void _damageFromKochSaw(GameEngine engine, Boss boss) {
    if (boss.contactCooldown > 0) return;
    final player = engine.player;
    final radius = boss.size * 1.33;
    if ((player.position - boss.position).distance >
        player.animatedSize + radius) {
      return;
    }
    boss.contactCooldown = 0.55;
    _damagePlayerFromBoss(engine, 18.0, boss.position, knockback: 72.0);
    _applyPlayerSlow(engine, duration: 2.0, multiplier: 0.42);
    _spawnKochSnowflakeSpray(engine, boss, player.position);
  }

  static void _spawnKochSnowflakeSpray(
    GameEngine engine,
    Boss boss,
    Offset center,
  ) {
    final sequence = boss.attackSequence++;
    for (var i = 0; i < 7; i++) {
      final angle = boss.patternAngle + i * 2 * pi / 7.0 + sequence * 0.11;
      final radius = 44.0 + (i % 3) * 22.0;
      boss.kochIcePatches.add(
        KochIcePatch(
          position: center + Offset(cos(angle), sin(angle)) * radius,
          radius: 52.0 + (i % 2) * 12.0,
          seed: sequence * 0.37 + i,
          lifeTime: 4.7 + (i % 3) * 0.45,
        ),
      );
    }
    if (boss.kochIcePatches.length > 22) {
      boss.kochIcePatches.removeRange(0, boss.kochIcePatches.length - 22);
    }
    engine.emitAudioCue('boss_shift', boss.archetype.index + sequence);
  }

  static void _updateKochIcePatches(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final player = engine.player;
    for (var i = boss.kochIcePatches.length - 1; i >= 0; i--) {
      final patch = boss.kochIcePatches[i];
      patch.timer += dt;
      final fadeRadius = patch.radius * (1.0 - patch.progress * 0.18);
      if ((player.position - patch.position).distance <
          player.animatedSize + fadeRadius) {
        _applyPlayerSlow(
          engine,
          duration: 0.24,
          multiplier: 0.55,
          respectShield: false,
        );
      }
      if (patch.isDead) boss.kochIcePatches.removeAt(i);
    }
  }

  static void _updateKochBlizzard(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    if (boss.kochShards.length < 165) {
      _seedKochBlizzard(engine, boss);
    }

    final player = engine.player;
    final halfWidth = max(
      620.0,
      engine.screenSize.width / GameEngine.cameraZoom * 0.62,
    );
    final halfHeight = max(
      820.0,
      engine.screenSize.height / GameEngine.cameraZoom * 0.62,
    );

    for (final shard in boss.kochShards) {
      shard.timer += dt;
      final noiseAngle =
          _kochNoise(shard.seed, shard.timer * 0.82) * pi +
          boss.patternAngle * 0.35;
      final desiredVelocity =
          Offset(cos(noiseAngle), sin(noiseAngle)) *
              (92.0 + (shard.seed % 1.0) * 74.0) +
          Offset(-sin(noiseAngle * 0.7), cos(noiseAngle * 0.7)) * 36.0;
      shard.velocity = shard.velocity * 0.88 + desiredVelocity * 0.12;
      shard.position += shard.velocity * dt;
      shard.position +=
          Offset(
            sin(shard.seed * 19.7 + engine.totalGameTime * 1.4),
            cos(shard.seed * 13.1 + engine.totalGameTime * 1.1),
          ) *
          dt *
          34.0;

      final relative = shard.position - player.position;
      if (relative.dx.abs() > halfWidth || relative.dy.abs() > halfHeight) {
        _resetKochShardNearEdge(engine, boss, shard);
      }
      if (boss.contactCooldown <= 0 &&
          (player.position - shard.position).distance <
              player.animatedSize + shard.size * 0.9) {
        boss.contactCooldown = 0.12;
        _damagePlayerFromBoss(engine, 7.5, shard.position, knockback: 14.0);
        _applyPlayerSlow(engine, duration: 0.9, multiplier: 0.68);
      }
    }
  }

  static void _seedKochBlizzard(GameEngine engine, Boss boss) {
    boss.kochShards.clear();
    boss.kochBlizzardSeed++;
    final rng = Random(9100 + boss.kochBlizzardSeed * 101);
    for (var i = 0; i < 180; i++) {
      final angle = rng.nextDouble() * 2 * pi;
      final radius = 250.0 + rng.nextDouble() * 720.0;
      final position =
          engine.player.position + Offset(cos(angle), sin(angle)) * radius;
      final velocity =
          Offset(cos(angle + pi / 2), sin(angle + pi / 2)) *
          (70.0 + rng.nextDouble() * 115.0);
      boss.kochShards.add(
        KochShard(
          position: position,
          velocity: velocity,
          size: 7.0 + rng.nextDouble() * 10.0,
          seed: rng.nextDouble() * 1000.0 + i,
        ),
      );
    }
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_transform', boss.archetype.index);
  }

  static void _resetKochShardNearEdge(
    GameEngine engine,
    Boss boss,
    KochShard shard,
  ) {
    final rng = Random((shard.seed * 997).floor() + boss.kochBlizzardSeed);
    final side = rng.nextInt(4);
    final halfWidth = max(
      650.0,
      engine.screenSize.width / GameEngine.cameraZoom * 0.66,
    );
    final halfHeight = max(
      860.0,
      engine.screenSize.height / GameEngine.cameraZoom * 0.66,
    );
    final x = (rng.nextDouble() * 2 - 1) * halfWidth;
    final y = (rng.nextDouble() * 2 - 1) * halfHeight;
    final edge = switch (side) {
      0 => Offset(-halfWidth, y),
      1 => Offset(halfWidth, y),
      2 => Offset(x, -halfHeight),
      _ => Offset(x, halfHeight),
    };
    shard.position = engine.player.position + edge;
    final toCenter = (engine.player.position - shard.position).normalize();
    shard.velocity =
        (toCenter == Offset.zero ? const Offset(1, 0) : toCenter) *
        (85.0 + rng.nextDouble() * 115.0);
    shard.timer = 0.0;
  }

  static void _updateKochAvalanches(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    boss.kochAvalancheTimer += dt;
    if (boss.kochAvalancheTimer >= 3.45 && boss.kochAvalanches.length < 2) {
      boss.kochAvalancheTimer = 0.0;
      _spawnKochAvalanche(engine, boss);
    }

    final player = engine.player;
    for (var i = boss.kochAvalanches.length - 1; i >= 0; i--) {
      final avalanche = boss.kochAvalanches[i];
      avalanche.timer += dt;
      if (avalanche.isActive && !avalanche.hasHit) {
        final hit = _isPointInsideKochAvalanche(
          player.position,
          avalanche,
          playerRadius: player.animatedSize,
        );
        if (hit) {
          avalanche.hasHit = true;
          _damagePlayerFromBoss(engine, 23.0, avalanche.anchor, knockback: 62.0);
          _applyPlayerSlow(engine, duration: 1.6, multiplier: 0.44);
        }
      }
      if (avalanche.isDead) boss.kochAvalanches.removeAt(i);
    }
  }

  static void _spawnKochAvalanche(GameEngine engine, Boss boss) {
    final sequence = boss.attackSequence++;
    final predicted = _kochPredictedPlayer(engine, boss, seconds: 0.64);
    final movement = Offset(cos(boss.kochLearnedAngle), sin(boss.kochLearnedAngle));
    final side = movement.dx.abs() > movement.dy.abs()
        ? (movement.dx >= 0 ? 0 : 1)
        : (movement.dy >= 0 ? 2 : 3);
    final basis = _kochAvalancheBasis(side);
    final relative = predicted - engine.player.position;
    final normalCoord =
        relative.dx * basis.normal.dx + relative.dy * basis.normal.dy;
    final length = max(
      980.0,
      max(engine.screenSize.width, engine.screenSize.height) /
          GameEngine.cameraZoom *
          0.72,
    );
    final gapCenter = (normalCoord + sin(sequence * 1.7) * 116.0)
        .clamp(-length * 0.36, length * 0.36)
        .toDouble();
    boss.kochAvalanches.add(
      KochAvalanche(
        side: side,
        anchor: engine.player.position,
        gapCenter: gapCenter,
        gapHalf: 72.0,
        width: 176.0,
        length: length,
        seed: sequence * 0.63,
      ),
    );
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_slam', boss.archetype.index + sequence);
  }

  static ({Offset axis, Offset normal}) _kochAvalancheBasis(int side) {
    return switch (side) {
      0 => (axis: const Offset(1, 0), normal: const Offset(0, 1)),
      1 => (axis: const Offset(-1, 0), normal: const Offset(0, 1)),
      2 => (axis: const Offset(0, 1), normal: const Offset(1, 0)),
      _ => (axis: const Offset(0, -1), normal: const Offset(1, 0)),
    };
  }

  static bool _isPointInsideKochAvalanche(
    Offset point,
    KochAvalanche avalanche, {
    required double playerRadius,
  }) {
    final basis = _kochAvalancheBasis(avalanche.side);
    final progress = _easeOutCubic(avalanche.sweepProgress);
    final travel = avalanche.length + avalanche.width;
    final centerAlong = -travel + progress * travel * 2.0;
    final relative = point - avalanche.anchor;
    final along = relative.dx * basis.axis.dx + relative.dy * basis.axis.dy;
    final across =
        relative.dx * basis.normal.dx + relative.dy * basis.normal.dy;
    final inBand =
        (along - centerAlong).abs() < avalanche.width * 0.5 + playerRadius;
    final inGap = (across - avalanche.gapCenter).abs() <
        avalanche.gapHalf + playerRadius * 0.25;
    return inBand && !inGap;
  }

  static double _kochNoise(double seed, double time) {
    return sin(seed * 0.071 + time * 1.37) * 0.58 +
        sin(seed * 0.137 - time * 0.91) * 0.29 +
        sin(seed * 0.031 + time * 2.11) * 0.13;
  }

  static void _applyPlayerSlow(
    GameEngine engine, {
    required double duration,
    required double multiplier,
    bool respectShield = true,
  }) {
    if (respectShield && engine.shieldTimer > 0) return;
    engine.playerSlowTimer = max(engine.playerSlowTimer, duration);
    engine.playerSlowMultiplier = min(engine.playerSlowMultiplier, multiplier);
  }

  static void _updatePrimeArchitect(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;

    _updatePrimeLearning(engine, boss, dt);
    _updatePrimeTriangleTrial(engine, boss, dt);
    _updatePrimeErasureFields(engine, boss, dt);

    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 92.0 + sin(engine.totalGameTime * 3.8) * 3.0,
      BossPhase.fracture => 106.0 + sin(engine.totalGameTime * 3.0) * 2.5,
      BossPhase.overload => 74.0 + sin(engine.totalGameTime * 5.0) * 3.0,
    };
    boss.patternAngle +=
        dt *
        switch (boss.phase) {
          BossPhase.sentinel => 0.72,
          BossPhase.fracture => 0.48,
          BossPhase.overload => 0.24,
        };

    if (boss.phaseTransitionTimer > 0) {
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    boss.shootTimer += dt;
    boss.primeSpiralPulseTimer += dt;

    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.primeTriangleTrial = null;
        boss.primeErasureFields.clear();
        _movePrimeArchitect(
          boss,
          player.position,
          distance,
          direction,
          dt,
          desiredDistance: 335.0,
          drift: 62.0,
        );
        if (boss.shootTimer >= 0.16) {
          boss.shootTimer = 0.0;
          _spawnPrimeGoldenSpiral(engine, boss);
        }

      case BossPhase.fracture:
        engine.bossProjectiles.clear();
        boss.primeErasureFields.clear();
        _movePrimeArchitect(
          boss,
          player.position,
          distance,
          direction,
          dt,
          desiredDistance: 260.0,
          drift: 44.0,
        );
        boss.primeTriangleCooldown += dt;
        if (boss.primeTriangleTrial == null &&
            boss.primeTriangleCooldown >= 1.0) {
          boss.primeTriangleCooldown = 0.0;
          _startPrimeTriangleTrial(engine, boss);
        }

      case BossPhase.overload:
        engine.bossProjectiles.clear();
        boss.primeTriangleTrial = null;
        final orbit =
            Offset(cos(boss.patternAngle * 0.72), sin(boss.patternAngle)) *
            104.0;
        boss.position +=
            (player.position + orbit - boss.position) * min(1.0, dt * 0.62);
        boss.primeErasureTimer += dt;
        if (boss.primeErasureTimer >= 4.05 || boss.primeErasureFields.isEmpty) {
          boss.primeErasureTimer = 0.0;
          _spawnPrimeErasure(engine, boss);
        }
    }

    _updateBossHazards(engine, dt);
    if (boss.phase == BossPhase.sentinel &&
        _tryStartBossMathOverride(engine, boss, dt)) {
      return;
    }
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _movePrimeArchitect(
    Boss boss,
    Offset playerPosition,
    double distance,
    Offset direction,
    double dt, {
    required double desiredDistance,
    required double drift,
  }) {
    final fallback = direction == Offset.zero
        ? Offset(cos(boss.patternAngle), sin(boss.patternAngle))
        : direction;
    final side = Offset(-fallback.dy, fallback.dx);
    final target =
        playerPosition -
        fallback * desiredDistance +
        side * sin(boss.patternAngle * 1.1) * drift;
    boss.position += (target - boss.position) * min(1.0, dt * 0.58);
  }

  static void _updatePrimeLearning(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final move = engine.targetPos - engine.player.position;
    if (move.distanceSquared <= 16.0) {
      boss.primeLearningStrength = max(
        0.12,
        boss.primeLearningStrength - dt * 0.016,
      );
      return;
    }
    final angle = atan2(move.dy, move.dx);
    boss.primeLearnedAngle = boss.primeLearningStrength <= 0
        ? angle
        : _lerpAngle(boss.primeLearnedAngle, angle, min(1.0, dt * 0.58));
    boss.primeLearningStrength = min(
      1.0,
      boss.primeLearningStrength + dt * 0.052,
    );
  }

  static void _spawnPrimeGoldenSpiral(GameEngine engine, Boss boss) {
    const goldenAngle = pi * (3.0 - 2.23606797749979);
    boss.animState = BossAnimState.attack;
    final sequence = boss.attackSequence++;
    final learnedPull =
        _angleDelta(boss.primeLearnedAngle, boss.patternAngle) *
        boss.primeLearningStrength.clamp(0.0, 1.0).toDouble() *
        0.22;
    for (var i = 0; i < 3; i++) {
      final n = sequence * 3 + i;
      final radiusBias = sqrt((n % 34) + 1) * 2.2;
      final angle =
          boss.patternAngle +
          learnedPull +
          n * goldenAngle +
          sin(sequence * 0.13) * 0.08;
      final speed = 250.0 + (n % 9) * 18.0 + radiusBias * 4.0;
      engine.bossProjectiles.add(
        Projectile(
          position:
              boss.position + Offset(cos(angle), sin(angle)) * (34 + radiusBias),
          velocity: Offset(cos(angle), sin(angle)) * speed,
          color: const Color(0xFFFFD740),
          damage: 10.0 + (i == 2 ? 2.0 : 0.0),
          pierce: true,
          radius: 10.0,
        ),
      );
    }
    if (sequence % 3 == 0) {
      engine.emitAudioCue('boss_shot', boss.archetype.index + sequence);
    }
  }

  static void _startPrimeTriangleTrial(GameEngine engine, Boss boss) {
    final rotation = boss.patternAngle + boss.attackSequence * 0.19;
    final trial = PrimeTriangleTrial(
      center: engine.player.position,
      startRadius: 430.0,
      endRadius: 132.0,
      glyphRadius: 136.0,
      rotation: rotation,
      duration: 11.5,
    );
    trial.path.add(engine.player.position);
    boss.primeTriangleTrial = trial;
    boss.attackSequence++;
    boss.animState = BossAnimState.attack;
    engine.bossPhaseBannerText = 'РќРђР§Р•Р РўР РўР Р•РЈР“РћР›Р¬РќРРљ';
    engine.bossPhaseBannerTimer = max(engine.bossPhaseBannerTimer, 1.9);
    engine.emitAudioCue('boss_transform', boss.archetype.index);
  }

  static void _updatePrimeTriangleTrial(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final trial = boss.primeTriangleTrial;
    if (trial == null) return;

    trial.timer += dt;
    trial.resetFlash = max(0.0, trial.resetFlash - dt * 2.5);
    if (trial.solved) {
      trial.solvedTimer += dt;
      if (trial.isDead) {
        boss.primeTriangleTrial = null;
        boss.primeTriangleCooldown = -2.2;
      }
      return;
    }

    final player = engine.player;
    final glyphs = trial.glyphs;
    final targetGlyph = glyphs[trial.glyphIndex % glyphs.length];
    if ((player.position - targetGlyph).distance < 48.0) {
      trial.path.add(targetGlyph);
      trial.glyphIndex++;
      engine.emitAudioCue('boss_shift', boss.archetype.index + trial.glyphIndex);
      if (trial.glyphIndex >= 4) {
        trial.solved = true;
        trial.solvedTimer = 0.0;
        boss.vulnerabilityTimer = max(boss.vulnerabilityTimer, 2.4);
        engine.shakeIntensity = max(engine.shakeIntensity, 10.0);
        engine.emitAudioCue('boss_slam', boss.archetype.index);
        return;
      }
    }

    if (trial.path.isEmpty ||
        (player.position - trial.path.last).distance > 18.0) {
      trial.path.add(player.position);
      if (trial.path.length > 180) trial.path.removeAt(0);
      if (_primeTrailSelfIntersects(trial.path)) {
        trial.path
          ..clear()
          ..add(player.position);
        trial.glyphIndex = 0;
        trial.resetFlash = 1.0;
        engine.shakeIntensity = max(engine.shakeIntensity, 6.0);
        engine.emitAudioCue('boss_shift', boss.archetype.index + 7);
      }
    }

    if (!_isPointInsideTriangle(player.position, trial.boundaryVertices) &&
        trial.timer > 0.86) {
      trial.lethalTriggered = true;
      _primeErasePlayer(engine, trial.center);
      return;
    }

    if (trial.timer > trial.duration + 1.2 && !trial.lethalTriggered) {
      trial.lethalTriggered = true;
      _primeErasePlayer(engine, trial.center);
    }
  }

  static bool _primeTrailSelfIntersects(List<Offset> path) {
    if (path.length < 6) return false;
    final a = path[path.length - 2];
    final b = path.last;
    for (var i = 1; i < path.length - 4; i++) {
      final c = path[i - 1];
      final d = path[i];
      if ((a - c).distance < 6.0 ||
          (a - d).distance < 6.0 ||
          (b - c).distance < 6.0 ||
          (b - d).distance < 6.0) {
        continue;
      }
      if (_segmentsIntersect(a, b, c, d)) return true;
    }
    return false;
  }

  static void _spawnPrimeErasure(GameEngine engine, Boss boss) {
    boss.animState = BossAnimState.attack;
    final player = engine.player;
    final forward = Offset(cos(boss.primeLearnedAngle), sin(boss.primeLearnedAngle));
    final safeForward = forward == Offset.zero ? const Offset(1, 0) : forward;
    final side = Offset(-safeForward.dy, safeForward.dx);
    final sequence = boss.attackSequence++;
    final base = player.position + safeForward * (92.0 + (sequence % 2) * 34.0);
    final safeZones = [
      base + side * (sequence.isEven ? 76.0 : -76.0),
      player.position - safeForward * 150.0 + side * 122.0,
      player.position - safeForward * 132.0 - side * 126.0,
    ];
    boss.primeErasureFields.add(
      PrimeErasureField(
        center: player.position,
        safeZones: safeZones,
        safeRadius: 66.0,
        radius: 1150.0,
        seed: sequence * 0.43,
      ),
    );
    if (boss.primeErasureFields.length > 2) {
      boss.primeErasureFields.removeAt(0);
    }
    engine.emitAudioCue('boss_transform', boss.archetype.index + sequence);
  }

  static void _updatePrimeErasureFields(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    final player = engine.player;
    for (var i = boss.primeErasureFields.length - 1; i >= 0; i--) {
      final field = boss.primeErasureFields[i];
      field.timer += dt;
      if (field.isActive && !field.hasHit) {
        var safe = false;
        for (final zone in field.safeZones) {
          if ((player.position - zone).distance <
              field.safeRadius + player.animatedSize * 0.35) {
            safe = true;
            break;
          }
        }
        if (!safe) {
          field.hasHit = true;
          _primeErasePlayer(engine, field.center);
        }
      }
      if (field.isDead) boss.primeErasureFields.removeAt(i);
    }
  }

  static bool _isPointInsideTriangle(Offset point, List<Offset> triangle) {
    final a = triangle[0];
    final b = triangle[1];
    final c = triangle[2];
    final d1 = _triangleSign(point, a, b);
    final d2 = _triangleSign(point, b, c);
    final d3 = _triangleSign(point, c, a);
    final hasNegative = d1 < 0 || d2 < 0 || d3 < 0;
    final hasPositive = d1 > 0 || d2 > 0 || d3 > 0;
    return !(hasNegative && hasPositive);
  }

  static void _primeErasePlayer(GameEngine engine, Offset source) {
    if (engine.isGameOver) return;
    engine.player.health = 0.0;
    engine.isGameOver = true;
    engine.damageFlashTimer = 0.6;
    engine.shakeIntensity = 28.0;
    engine.emitAudioCue('boss_slam', engine.boss?.archetype.index ?? 0);
  }

  static void _updatePulsar(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    final toPlayer = player.position - boss.position;
    final distance = toPlayer.distance;
    final direction = distance > 0 ? toPlayer / distance : Offset.zero;

    _updatePulsarLearning(boss, toPlayer, dt);
    _updatePulsarRings(engine, boss, dt);

    boss.size = switch (boss.phase) {
      BossPhase.sentinel => 62.0 + sin(engine.totalGameTime * 5.0) * 11.0,
      BossPhase.fracture => 18.0,
      BossPhase.overload => 72.0 + sin(engine.totalGameTime * 8.0) * 6.0,
    };

    if (boss.phaseTransitionTimer > 0) {
      boss.patternAngle += dt * 0.75;
      _updateBossProjectiles(engine, boss, dt);
      return;
    }

    boss.shootTimer += dt;
    switch (boss.phase) {
      case BossPhase.sentinel:
        boss.pulsarRings.clear();
        boss.patternAngle += dt * (0.46 + boss.pulsarLearningStrength * 0.16);
        _movePulsarCore(boss, dt, distance, direction, desiredDistance: 305.0);
        _damageFromPulsarSpirals(engine, boss);

      case BossPhase.fracture:
        boss.patternAngle += dt * 0.86;
        _movePulsarCore(
          boss,
          dt,
          distance,
          direction,
          desiredDistance: 340.0,
          driftSpeed: 18.0,
        );
        final ringInterval = max(
          0.85,
          1.28 - boss.pulsarLearningStrength * 0.16,
        );
        if (boss.shootTimer >= ringInterval) {
          boss.shootTimer = 0.0;
          boss.attackSequence++;
          _spawnPulsarRing(engine, boss);
        }

      case BossPhase.overload:
        boss.pulsarRings.clear();
        boss.patternAngle += dt * 0.4;
        _movePulsarCore(
          boss,
          dt,
          distance,
          direction,
          desiredDistance: 370.0,
          driftSpeed: 14.0,
        );
        if (boss.pulsarSupernovaTimer <= 0 && boss.shootTimer >= 6.8) {
          _startPulsarSupernova(engine, boss, player.position);
        }
        _updatePulsarSupernova(engine, boss, dt);
    }

    _updateBossHazards(engine, dt);
    if (_tryStartBossMathOverride(engine, boss, dt)) return;
    _updateBossProjectiles(engine, boss, dt);
  }

  static void _updatePulsarLearning(Boss boss, Offset toPlayer, double dt) {
    if (toPlayer.distanceSquared <= 1) return;
    final playerAngle = atan2(toPlayer.dy, toPlayer.dx);
    if (boss.pulsarLearningStrength <= 0) {
      boss.pulsarLearnedAngle = playerAngle;
    } else {
      boss.pulsarLearnedAngle = _lerpAngle(
        boss.pulsarLearnedAngle,
        playerAngle,
        min(1.0, dt * 0.55),
      );
    }
    boss.pulsarLearnedDistance +=
        (toPlayer.distance - boss.pulsarLearnedDistance) * min(1.0, dt * 0.42);
    boss.pulsarLearningStrength = min(
      1.0,
      boss.pulsarLearningStrength + dt * 0.035,
    );
  }

  static double _lerpAngle(double from, double to, double amount) {
    return from + _angleDelta(to, from) * amount;
  }

  static double _angleDelta(double a, double b) {
    return atan2(sin(a - b), cos(a - b));
  }

  static void _movePulsarCore(
    Boss boss,
    double dt,
    double distance,
    Offset direction, {
    required double desiredDistance,
    double driftSpeed = 24.0,
  }) {
    final tangent = direction == Offset.zero
        ? Offset(cos(boss.patternAngle), sin(boss.patternAngle))
        : Offset(-direction.dy, direction.dx);
    if (distance > desiredDistance + 42.0) {
      boss.position += direction * 48.0 * dt;
    } else if (distance < desiredDistance - 90.0 && direction != Offset.zero) {
      boss.position -= direction * 36.0 * dt;
    } else {
      boss.position += tangent * driftSpeed * dt;
    }
  }

  static double _pulsarSpiralBaseAngle(Boss boss) {
    final strength = boss.pulsarLearningStrength.clamp(0.0, 1.0).toDouble();
    return boss.patternAngle +
        _angleDelta(boss.pulsarLearnedAngle, boss.patternAngle) *
            strength *
            0.42;
  }

  static bool _isPulsarSpiralGap(int index, int sequence) {
    final gap = (index + sequence * 2) % 15;
    return gap == 5 || gap == 6 || gap == 12;
  }

  static Offset _pulsarSpiralPoint(Boss boss, int arm, int index) {
    const pointCount = 58;
    final t = index / (pointCount - 1);
    final radius = 64.0 + t * 760.0;
    final angle = _pulsarSpiralBaseAngle(boss) + arm * pi + t * pi * 4.85;
    return boss.position + Offset(cos(angle), sin(angle)) * radius;
  }

  static void _damageFromPulsarSpirals(GameEngine engine, Boss boss) {
    if (boss.contactCooldown > 0) return;
    final player = engine.player;
    const pointCount = 58;
    for (var arm = 0; arm < 2; arm++) {
      for (var i = 0; i < pointCount; i++) {
        if (_isPulsarSpiralGap(i, boss.attackSequence)) continue;
        final point = _pulsarSpiralPoint(boss, arm, i);
        final t = i / (pointCount - 1);
        final radius = 8.0 + t * 5.0;
        if ((player.position - point).distance < player.animatedSize + radius) {
          _damagePlayerFromBoss(engine, 8.5, point, knockback: 16.0);
          boss.contactCooldown = 0.24;
          return;
        }
      }
    }
  }

  static void _spawnPulsarRing(GameEngine engine, Boss boss) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_shot', boss.archetype.index);
    final farHabit = boss.pulsarLearnedDistance > 410.0;
    final collapsing =
        boss.attackSequence % 3 == 0 || (farHabit && boss.attackSequence.isOdd);
    final speed = collapsing
        ? 250.0 + (boss.attackSequence % 4) * 24.0
        : 185.0 + (boss.attackSequence % 5) * 22.0;
    final startRadius = collapsing
        ? (boss.pulsarLearnedDistance + 210.0).clamp(520.0, 820.0).toDouble()
        : 28.0;
    boss.pulsarRings.add(
      PulsarRing(
        center: boss.position,
        radius: startRadius,
        speed: speed,
        width: collapsing ? 18.0 : 15.0,
        damage: collapsing ? 15.0 : 12.0,
        collapsing: collapsing,
        color: collapsing ? const Color(0xFF80D8FF) : const Color(0xFFFFEA00),
      ),
    );

    if (boss.attackSequence % 4 == 2) {
      boss.pulsarRings.add(
        PulsarRing(
          center: boss.position,
          radius: collapsing ? startRadius + 96.0 : 76.0,
          speed: max(150.0, speed - 52.0),
          width: 13.0,
          damage: 10.0,
          collapsing: collapsing,
          color: Colors.white,
        ),
      );
    }
  }

  static void _updatePulsarRings(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    for (var i = boss.pulsarRings.length - 1; i >= 0; i--) {
      final ring = boss.pulsarRings[i];
      ring.radius += ring.speed * dt * (ring.collapsing ? -1.0 : 1.0);
      if (ring.radius < 18.0 || ring.radius > 930.0) {
        boss.pulsarRings.removeAt(i);
        continue;
      }
      if (ring.hasHit) continue;
      final distance = (player.position - ring.center).distance;
      if ((distance - ring.radius).abs() < ring.width + player.animatedSize) {
        ring.hasHit = true;
        _damagePlayerFromBoss(
          engine,
          ring.damage,
          ring.center,
          knockback: ring.collapsing ? 18.0 : 26.0,
        );
      }
    }
  }

  static void _startPulsarSupernova(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
  ) {
    final toPlayer = playerPosition - boss.position;
    final currentAngle = toPlayer.distanceSquared <= 1
        ? boss.pulsarLearnedAngle
        : atan2(toPlayer.dy, toPlayer.dx);
    final dodgeDirection = boss.attackSequence.isEven ? 1.0 : -1.0;
    final learnedPressure =
        _angleDelta(boss.pulsarLearnedAngle, currentAngle) *
        boss.pulsarLearningStrength *
        0.28;
    boss.attackSequence++;
    boss.shootTimer = 0.0;
    boss.pulsarSupernovaTimer = 3.15;
    boss.pulsarSupernovaDetonated = false;
    boss.pulsarSafeAngle =
        currentAngle + dodgeDirection * 0.82 + learnedPressure;
    boss.pulsarSafeRadius = toPlayer.distance.clamp(260.0, 520.0).toDouble();
    engine.bossPhaseBannerText = 'РЎР’Р•Р РҐРќРћР’РђРЇ: РР©Р РўР Р•РЈР“РћР›Р¬РќРРљ';
    engine.bossPhaseBannerTimer = 1.5;
    engine.emitAudioCue('boss_transform', boss.archetype.index * 3 + 2);
  }

  static void _updatePulsarSupernova(GameEngine engine, Boss boss, double dt) {
    if (boss.pulsarSupernovaTimer <= 0) return;
    final previous = boss.pulsarSupernovaTimer;
    boss.pulsarSupernovaTimer = max(0.0, boss.pulsarSupernovaTimer - dt);
    if (!boss.pulsarSupernovaDetonated &&
        previous > 0.68 &&
        boss.pulsarSupernovaTimer <= 0.68) {
      boss.pulsarSupernovaDetonated = true;
      engine.shakeIntensity = 26.0;
      engine.emitAudioCue('boss_slam', boss.archetype.index);
      if (!_isPointInPulsarSafeTriangle(engine.player.position, boss)) {
        _damagePlayerFromBoss(engine, 46.0, boss.position, knockback: 64.0);
      }
    }
    if (boss.pulsarSupernovaTimer <= 0) {
      boss.pulsarSupernovaDetonated = false;
    }
  }

  static List<Offset> _pulsarSafeTriangleVertices(Boss boss) {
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

  static bool _isPointInPulsarSafeTriangle(Offset point, Boss boss) {
    final triangle = _pulsarSafeTriangleVertices(boss);
    final a = triangle[0];
    final b = triangle[1];
    final c = triangle[2];
    final d1 = _triangleSign(point, a, b);
    final d2 = _triangleSign(point, b, c);
    final d3 = _triangleSign(point, c, a);
    final hasNegative = d1 < 0 || d2 < 0 || d3 < 0;
    final hasPositive = d1 > 0 || d2 > 0 || d3 > 0;
    return !(hasNegative && hasPositive);
  }

  static double _triangleSign(Offset p1, Offset p2, Offset p3) {
    return (p1.dx - p3.dx) * (p2.dy - p3.dy) -
        (p2.dx - p3.dx) * (p1.dy - p3.dy);
  }

  static void _queueTesseractAxisLasers(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
  ) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_shot', boss.archetype.index);
    final edge = boss.size * (boss.attackSequence.isEven ? 0.72 : 1.08);
    const length = 980.0;
    const telegraph = 0.62;
    const active = 0.34;
    const gapHalf = 46.0;
    final escapeSign = boss.attackSequence.isEven ? 1.0 : -1.0;
    final escapeX = playerPosition.dx + escapeSign * 96.0;
    final escapeY = playerPosition.dy - escapeSign * 96.0;
    final colors = [const Color(0xFF00E5FF), const Color(0xFFFF2BD6)];
    _addTesseractLaserWithGap(
      engine,
      start: Offset(boss.position.dx - length, playerPosition.dy),
      end: Offset(boss.position.dx + length, playerPosition.dy),
      gapCenter: Offset(escapeX, playerPosition.dy),
      gapHalf: gapHalf,
      telegraphTime: telegraph,
      activeTime: active,
      damage: 14.0,
      color: colors[boss.attackSequence.isEven ? 0 : 1],
    );
    _addTesseractLaserWithGap(
      engine,
      start: Offset(playerPosition.dx, boss.position.dy - length),
      end: Offset(playerPosition.dx, boss.position.dy + length),
      gapCenter: Offset(playerPosition.dx, escapeY),
      gapHalf: gapHalf,
      telegraphTime: telegraph,
      activeTime: active,
      damage: 14.0,
      color: colors[boss.attackSequence.isEven ? 1 : 0],
    );

    if (boss.attackSequence.isEven) {
      for (final offset in [-edge, edge]) {
        _addTesseractLaserWithGap(
          engine,
          start: boss.position + Offset(-length, offset),
          end: boss.position + Offset(length, offset),
          gapCenter: Offset(playerPosition.dx, boss.position.dy + offset),
          gapHalf: gapHalf,
          telegraphTime: telegraph,
          activeTime: active,
          damage: 15.0,
          color: colors[(offset > 0 ? 1 : 0)],
        );
      }
    } else {
      for (final offset in [-edge, edge]) {
        _addTesseractLaserWithGap(
          engine,
          start: boss.position + Offset(offset, -length),
          end: boss.position + Offset(offset, length),
          gapCenter: Offset(boss.position.dx + offset, playerPosition.dy),
          gapHalf: gapHalf,
          telegraphTime: telegraph,
          activeTime: active,
          damage: 15.0,
          color: colors[(offset > 0 ? 0 : 1)],
        );
      }
    }
  }

  static void _addTesseractLaserWithGap(
    GameEngine engine, {
    required Offset start,
    required Offset end,
    required Offset gapCenter,
    required double gapHalf,
    required double telegraphTime,
    required double activeTime,
    required double damage,
    required Color color,
  }) {
    final line = end - start;
    final length = line.distance;
    if (length <= 0) return;
    final direction = line / length;
    final relativeGap = gapCenter - start;
    final gapDistance =
        (relativeGap.dx * direction.dx + relativeGap.dy * direction.dy)
            .clamp(gapHalf + 18.0, length - gapHalf - 18.0)
            .toDouble();
    final firstEnd = start + direction * (gapDistance - gapHalf);
    final secondStart = start + direction * (gapDistance + gapHalf);

    void addSegment(Offset segmentStart, Offset segmentEnd) {
      if ((segmentEnd - segmentStart).distance < 32.0) return;
      engine.bossHazards.add(
        BossHazard(
          type: BossHazardType.tesseractAxisLaser,
          start: segmentStart,
          end: segmentEnd,
          width: 17.0,
          telegraphTime: telegraphTime,
          activeTime: activeTime,
          damage: damage,
          color: color,
        ),
      );
    }

    addSegment(start, firstEnd);
    addSegment(secondStart, end);
  }

  static void _damageFromTesseractCross(GameEngine engine, Boss boss) {
    if (boss.contactCooldown > 0) return;
    final player = engine.player;
    final direction = Offset(cos(boss.patternAngle), sin(boss.patternAngle));
    final perpendicular = Offset(-direction.dy, direction.dx);
    const halfLength = 1080.0;
    final firstHit = _isPointInTesseractCrossBeam(
      player.position,
      boss.position,
      direction,
      halfLength,
      player.animatedSize,
    );
    final secondHit = _isPointInTesseractCrossBeam(
      player.position,
      boss.position,
      perpendicular,
      halfLength,
      player.animatedSize,
    );
    if (!firstHit && !secondHit) return;
    _damagePlayerFromBoss(engine, 13.0, boss.position, knockback: 22.0);
    boss.contactCooldown = 0.22;
  }

  static bool _isPointInTesseractCrossBeam(
    Offset point,
    Offset center,
    Offset axis,
    double halfLength,
    double playerRadius,
  ) {
    const gapHalf = 58.0;
    const gapCenters = [-540.0, -300.0, 300.0, 540.0];
    final relative = point - center;
    final along = relative.dx * axis.dx + relative.dy * axis.dy;
    if (along.abs() > halfLength) return false;
    for (final gapCenter in gapCenters) {
      if ((along - gapCenter).abs() < gapHalf) return false;
    }
    final perpendicularDistance =
        (relative.dx * -axis.dy + relative.dy * axis.dx).abs();
    return perpendicularDistance < playerRadius + 18.0;
  }

  static void _seedTesseractShards(GameEngine engine, Boss boss) {
    boss.tesseractShards.clear();
    final origin = boss.position;
    for (var i = 0; i < 8; i++) {
      final angle = boss.patternAngle * 0.17 + i * pi / 4;
      final speed = 250.0 + (i % 3) * 42.0;
      boss.tesseractShards.add(
        TesseractShard(
          position: origin + Offset(cos(angle), sin(angle)) * (44.0 + i * 3),
          velocity: Offset(cos(angle), sin(angle)) * speed,
          phaseOffset: i * pi / 4,
        ),
      );
    }
  }

  static void _updateTesseractShards(
    GameEngine engine,
    Boss boss,
    double dt, {
    bool allowDamage = true,
  }) {
    if (boss.tesseractShards.length != 8) {
      _seedTesseractShards(engine, boss);
    }
    final player = engine.player;
    final halfWidth = max(
      520.0,
      engine.screenSize.width / GameEngine.cameraZoom * 0.72,
    );
    final halfHeight = max(
      720.0,
      engine.screenSize.height / GameEngine.cameraZoom * 0.72,
    );
    final minX = player.position.dx - halfWidth;
    final maxX = player.position.dx + halfWidth;
    final minY = player.position.dy - halfHeight;
    final maxY = player.position.dy + halfHeight;
    var center = Offset.zero;

    for (final shard in boss.tesseractShards) {
      shard.trailTimer += dt;
      if (shard.trail.isEmpty || shard.trailTimer >= 0.045) {
        shard.trailTimer = 0.0;
        shard.trail.add(shard.position);
        if (shard.trail.length > 10) shard.trail.removeAt(0);
      }
      shard.position += shard.velocity * dt;
      var bounced = false;
      if (shard.position.dx < minX || shard.position.dx > maxX) {
        shard.position = Offset(
          shard.position.dx.clamp(minX, maxX).toDouble(),
          shard.position.dy,
        );
        shard.velocity = Offset(-shard.velocity.dx, shard.velocity.dy);
        bounced = true;
      }
      if (shard.position.dy < minY || shard.position.dy > maxY) {
        shard.position = Offset(
          shard.position.dx,
          shard.position.dy.clamp(minY, maxY).toDouble(),
        );
        shard.velocity = Offset(shard.velocity.dx, -shard.velocity.dy);
        bounced = true;
      }
      if (bounced) {
        engine.shakeIntensity = max(engine.shakeIntensity, 5.5);
      }

      if (allowDamage && boss.contactCooldown <= 0) {
        final directHit =
            (player.position - shard.position).distance <
            player.animatedSize + 18.0;
        var trailHit = false;
        for (var i = 1; i < shard.trail.length; i++) {
          if (_distanceToSegment(
                player.position,
                shard.trail[i - 1],
                shard.trail[i],
              ) <
              player.animatedSize + 13.0) {
            trailHit = true;
            break;
          }
        }
        if (directHit || trailHit) {
          _damagePlayerFromBoss(
            engine,
            directHit ? 12.0 : 9.0,
            shard.position,
            knockback: directHit ? 26.0 : 10.0,
          );
          boss.contactCooldown = 0.18;
        }
      }
      center += shard.position;
    }

    boss.position = center / boss.tesseractShards.length.toDouble();
  }

  static bool _tryStartBossMathOverride(
    GameEngine engine,
    Boss boss,
    double dt,
  ) {
    boss.mathAttackTimer += dt;
    final overrideInterval = switch (boss.phase) {
      BossPhase.sentinel => 22.0,
      BossPhase.fracture => 20.0,
      BossPhase.overload => 18.0,
    };
    if (boss.phaseTransitionTimer <= 0 &&
        boss.mathAttackTimer >= overrideInterval) {
      boss.mathAttackTimer = 0.0;
      engine.currentQuestion = boss.generateMathQuestion();
      engine.isMathTime = true;
      engine.emitAudioCue('boss_voice', boss.archetype.index * 3 + 2);
      return true;
    }
    return false;
  }

  static void _updateBossProjectiles(GameEngine engine, Boss boss, double dt) {
    final player = engine.player;
    for (var i = engine.bossProjectiles.length - 1; i >= 0; i--) {
      final projectile = engine.bossProjectiles[i];
      projectile.trail.add(projectile.position);
      if (projectile.trail.length > 8) projectile.trail.removeAt(0);
      projectile.position += projectile.velocity * dt;
      if ((projectile.position - boss.position).distance > 1900) {
        engine.bossProjectiles.removeAt(i);
        continue;
      }
      if ((projectile.position - player.position).distance <
          player.animatedSize + 10.0) {
        final blocked = engine.tryBlockIncomingProjectile(projectile);
        if (!blocked && engine.shieldTimer <= 0) {
          player.takeDamage(projectile.damage);
          engine.damageFlashTimer = 0.3;
          engine.emitAudioCue('boss_impact', boss.archetype.index);
        }
        engine.bossProjectiles.removeAt(i);
        if (player.health <= 0) engine.isGameOver = true;
      }
    }
  }

  static void _updateCoreWarden(
    GameEngine engine,
    Boss boss,
    double dt,
    Offset playerPosition,
  ) {
    switch (boss.phase) {
      case BossPhase.sentinel:
        if (boss.shootTimer >= 2.7) {
          boss.shootTimer = 0.0;
          _fireRingWithGaps(engine, boss, playerPosition);
        }
      case BossPhase.fracture:
        if (boss.shootTimer >= 1.7) {
          boss.shootTimer = 0.0;
          _fireSpiral(engine, boss);
        }
        boss.summonTimer += dt;
        if (boss.summonTimer >= 9.0) {
          boss.summonTimer = 0.0;
          _summonGuards(engine, boss);
        }
      case BossPhase.overload:
        if (boss.shootTimer >= 1.15) {
          boss.shootTimer = 0.0;
          boss.attackSequence++;
          _fireAimedFan(engine, boss, playerPosition);
          if (boss.attackSequence % 3 == 0) {
            _fireSpiral(engine, boss, count: 10, speed: 330.0);
          }
        }
    }
  }

  static void _updateForgeArchitect(
    GameEngine engine,
    Boss boss,
    double dt,
    double distance,
    Offset direction,
  ) {
    boss.summonTimer += dt;
    final interval = switch (boss.phase) {
      BossPhase.sentinel => 2.9,
      BossPhase.fracture => 2.35,
      BossPhase.overload => 1.65,
    };
    if (boss.shootTimer >= interval) {
      boss.shootTimer = 0.0;
      boss.attackSequence++;
      final playerPosition = engine.player.position;
      if (boss.phase == BossPhase.overload && boss.attackSequence.isEven) {
        if (distance > 70 && direction != Offset.zero) {
          boss.position += direction * min(210.0, max(0.0, distance - 70));
        }
        _queueForgeSlam(engine, boss, boss.position, titan: true);
      } else if (boss.attackSequence % 3 == 0) {
        _queueForgePress(engine, boss, playerPosition);
      } else {
        _queueForgeSlam(
          engine,
          boss,
          playerPosition,
          titan: boss.phase != BossPhase.sentinel,
        );
      }
    }

    final guardInterval = boss.phase == BossPhase.overload ? 8.0 : 11.5;
    if (boss.phase != BossPhase.sentinel && boss.summonTimer >= guardInterval) {
      boss.summonTimer = 0.0;
      _summonGuards(
        engine,
        boss,
        extra: boss.phase == BossPhase.overload ? 2 : 1,
      );
    }
  }

  static void _updateNullSovereign(
    GameEngine engine,
    Boss boss,
    double dt,
    Offset playerPosition,
  ) {
    boss.summonTimer += dt;
    final interval = switch (boss.phase) {
      BossPhase.sentinel => 2.85,
      BossPhase.fracture => 2.25,
      BossPhase.overload => 1.65,
    };
    if (boss.shootTimer >= interval) {
      boss.shootTimer = 0.0;
      boss.attackSequence++;
      final sequence = boss.attackSequence % 3;
      if (sequence == 0) {
        _nullShift(engine, boss, playerPosition, cutAfter: true);
      } else if (sequence == 1) {
        _queueNullCut(engine, boss, playerPosition, boss.patternAngle + pi / 2);
      } else {
        _queueNullRift(engine, boss, playerPosition);
      }
    }

    final shiftInterval = boss.phase == BossPhase.overload ? 5.2 : 7.0;
    if (boss.summonTimer >= shiftInterval) {
      boss.summonTimer = 0.0;
      _nullShift(engine, boss, playerPosition);
      if (boss.phase != BossPhase.sentinel) {
        _queueNullRift(
          engine,
          boss,
          playerPosition +
              Offset(cos(boss.patternAngle), sin(boss.patternAngle)) * 90,
        );
      }
    }
  }

  static void _queueForgeSlam(
    GameEngine engine,
    Boss boss,
    Offset target, {
    bool titan = false,
  }) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_slam', boss.archetype.index);
    engine.bossHazards.add(
      BossHazard(
        type: BossHazardType.forgeSlam,
        start: target,
        radius: titan ? 145.0 : 112.0,
        telegraphTime: titan ? 0.78 : 0.95,
        activeTime: 0.28,
        damage: titan ? 34.0 : 24.0,
        color: titan ? Colors.redAccent : Colors.deepOrangeAccent,
      ),
    );
  }

  static void _queueForgePress(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
  ) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_transform', boss.archetype.index);
    final toPlayer = (playerPosition - boss.position).normalize();
    final axis = toPlayer == Offset.zero ? const Offset(1, 0) : toPlayer;
    final perp = Offset(-axis.dy, axis.dx);
    final center = playerPosition + axis * 36;
    engine.bossHazards.add(
      BossHazard(
        type: BossHazardType.forgePress,
        start: center - perp * 620,
        end: center + perp * 620,
        width: boss.phase == BossPhase.overload ? 64.0 : 48.0,
        telegraphTime: boss.phase == BossPhase.overload ? 0.85 : 1.05,
        activeTime: 0.35,
        damage: boss.phase == BossPhase.overload ? 30.0 : 22.0,
        color: Colors.amberAccent,
      ),
    );
  }

  static void _queueNullCut(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
    double angle,
  ) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_shift', boss.archetype.index);
    final direction = Offset(cos(angle), sin(angle));
    engine.bossHazards.add(
      BossHazard(
        type: BossHazardType.nullCut,
        start: playerPosition - direction * 720,
        end: playerPosition + direction * 720,
        width: boss.phase == BossPhase.overload ? 46.0 : 34.0,
        telegraphTime: boss.phase == BossPhase.overload ? 0.48 : 0.68,
        activeTime: 0.22,
        damage: boss.phase == BossPhase.overload ? 28.0 : 20.0,
        color: boss.phase == BossPhase.fracture
            ? const Color(0xFF18FFFF)
            : const Color(0xFF7C4DFF),
      ),
    );
    if (boss.phase == BossPhase.overload) {
      final second = angle + pi / 2;
      final secondDirection = Offset(cos(second), sin(second));
      engine.bossHazards.add(
        BossHazard(
          type: BossHazardType.nullCut,
          start: playerPosition - secondDirection * 640,
          end: playerPosition + secondDirection * 640,
          width: 34.0,
          telegraphTime: 0.72,
          activeTime: 0.20,
          damage: 22.0,
          color: const Color(0xFF18FFFF),
        ),
      );
    }
  }

  static void _queueNullRift(GameEngine engine, Boss boss, Offset target) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_voice', boss.archetype.index);
    engine.bossHazards.add(
      BossHazard(
        type: BossHazardType.nullRift,
        start: target,
        radius: switch (boss.phase) {
          BossPhase.sentinel => 105.0,
          BossPhase.fracture => 135.0,
          BossPhase.overload => 165.0,
        },
        telegraphTime: boss.phase == BossPhase.overload ? 0.58 : 0.82,
        activeTime: boss.phase == BossPhase.sentinel ? 1.55 : 2.25,
        damage: boss.phase == BossPhase.overload ? 11.0 : 7.5,
        color: const Color(0xFF18FFFF),
      ),
    );
  }

  static void _updateBossHazards(GameEngine engine, double dt) {
    final player = engine.player;
    for (var i = engine.bossHazards.length - 1; i >= 0; i--) {
      final hazard = engine.bossHazards[i];
      hazard.elapsed += dt;
      if (hazard.elapsed >= hazard.totalTime) {
        engine.bossHazards.removeAt(i);
        continue;
      }
      if (!hazard.isActive) continue;

      if (hazard.type == BossHazardType.nullRift) {
        final distance = (player.position - hazard.start).distance;
        if (distance < hazard.radius) {
          final pull = (hazard.start - player.position).normalize();
          player.position += pull * 70.0 * dt;
          engine.targetPos = player.position;
          _damagePlayerFromBoss(
            engine,
            hazard.damage * dt,
            hazard.start,
            knockback: 0,
            audio: false,
          );
        }
        continue;
      }

      if (hazard.hasHit) continue;
      final hit = switch (hazard.type) {
        BossHazardType.forgeSlam =>
          (player.position - hazard.start).distance <
              hazard.radius + player.animatedSize,
        BossHazardType.forgePress ||
        BossHazardType.nullCut ||
        BossHazardType.tesseractAxisLaser =>
          _distanceToSegment(player.position, hazard.start, hazard.end) <
              hazard.width + player.animatedSize,
        BossHazardType.nullRift => false,
      };
      if (hit) {
        hazard.hasHit = true;
        final knockback = switch (hazard.type) {
          BossHazardType.forgeSlam => 72.0,
          BossHazardType.tesseractAxisLaser => 24.0,
          _ => 38.0,
        };
        _damagePlayerFromBoss(
          engine,
          hazard.damage,
          hazard.type == BossHazardType.forgeSlam ? hazard.start : hazard.end,
          knockback: knockback,
        );
      }
    }
  }

  static void _damagePlayerFromBoss(
    GameEngine engine,
    double damage,
    Offset source, {
    double knockback = 42.0,
    bool audio = true,
  }) {
    final player = engine.player;
    if (engine.shieldTimer <= 0) {
      player.takeDamage(damage);
      if (knockback > 0) {
        final direction = (player.position - source).normalize();
        player.position += direction * knockback;
        engine.targetPos = player.position;
      }
      engine.damageFlashTimer = 0.3;
      engine.shakeIntensity = max(engine.shakeIntensity, min(18.0, damage));
      if (audio) {
        engine.emitAudioCue('boss_impact', engine.boss?.archetype.index ?? 0);
      }
      if (player.health <= 0) engine.isGameOver = true;
    }
  }

  static double _distanceToSegment(Offset point, Offset start, Offset end) {
    final line = end - start;
    final lengthSquared = line.distanceSquared;
    if (lengthSquared == 0) return (point - start).distance;
    final relative = point - start;
    final t = ((relative.dx * line.dx + relative.dy * line.dy) / lengthSquared)
        .clamp(0.0, 1.0)
        .toDouble();
    return (point - (start + line * t)).distance;
  }

  static void _fireRingWithGaps(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
  ) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_shot', boss.archetype.index * 3);
    boss.patternAngle += 0.17;
    final playerAngle = atan2(
      playerPosition.dy - boss.position.dy,
      playerPosition.dx - boss.position.dx,
    );
    for (var i = 0; i < 16; i++) {
      final angle = boss.patternAngle + i * 2 * pi / 16;
      final difference = atan2(
        sin(angle - playerAngle),
        cos(angle - playerAngle),
      ).abs();
      if (difference < 0.32 || (pi - difference).abs() < 0.22) continue;
      _spawnProjectile(
        engine,
        boss.position,
        angle,
        300.0,
        12.0,
        Colors.purpleAccent,
      );
    }
  }

  static void _fireSpiral(
    GameEngine engine,
    Boss boss, {
    int count = 7,
    double speed = 285.0,
    Color color = Colors.deepOrangeAccent,
  }) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_shot', boss.archetype.index * 3 + 1);
    boss.patternAngle += 0.58;
    for (var i = 0; i < count; i++) {
      final angle = boss.patternAngle + i * 2 * pi / count;
      _spawnProjectile(engine, boss.position, angle, speed, 11.0, color);
    }
  }

  static void _nullShift(
    GameEngine engine,
    Boss boss,
    Offset playerPosition, {
    bool cutAfter = false,
  }) {
    final oldPosition = boss.position;
    engine.emitAudioCue('boss_shift', boss.archetype.index);
    boss.patternAngle += 1.37;
    boss.position =
        playerPosition +
        Offset(cos(boss.patternAngle), sin(boss.patternAngle)) * 300;
    engine.lasers.add(
      LaserBeam(
        start: oldPosition,
        end: boss.position,
        color: const Color(0xFF7C4DFF),
        width: 7,
      )..life = 0.45,
    );
    if (cutAfter) {
      final cutAngle = atan2(
        playerPosition.dy - oldPosition.dy,
        playerPosition.dx - oldPosition.dx,
      );
      _queueNullCut(engine, boss, playerPosition, cutAngle);
    }
  }

  static void _fireAimedFan(
    GameEngine engine,
    Boss boss,
    Offset playerPosition,
  ) {
    boss.animState = BossAnimState.attack;
    engine.emitAudioCue('boss_shot', boss.archetype.index * 3 + 2);
    final baseAngle = atan2(
      playerPosition.dy - boss.position.dy,
      playerPosition.dx - boss.position.dx,
    );
    for (var i = -2; i <= 2; i++) {
      _spawnProjectile(
        engine,
        boss.position,
        baseAngle + i * 0.15,
        430.0,
        13.0,
        Colors.redAccent,
      );
    }
  }

  static void _spawnProjectile(
    GameEngine engine,
    Offset position,
    double angle,
    double speed,
    double damage,
    Color color,
  ) {
    engine.bossProjectiles.add(
      Projectile(
        position: position,
        velocity: Offset(cos(angle), sin(angle)) * speed,
        color: color,
        damage: damage,
        pierce: true,
      ),
    );
  }

  static void _summonGuards(GameEngine engine, Boss boss, {int extra = 0}) {
    const maximumGuards = 10;
    if (engine.enemies.length >= maximumGuards) return;
    final count = min(3 + extra, maximumGuards - engine.enemies.length);
    for (var i = 0; i < count; i++) {
      final angle = boss.patternAngle + i * 2 * pi / count;
      engine.enemies.add(
        Enemy(
          position:
              boss.position + Offset(cos(angle), sin(angle)) * (boss.size + 55),
          size: 18,
          speed: 120,
          type: i.isEven ? EnemyType.fast : EnemyType.dasher,
          maxHealth: 420,
          damage: 8,
        ),
      );
    }
  }
}

