import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:math'; 
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/projectile.dart';
import 'package:vector_pulse/core/assets/sprite_cache.dart';

import 'package:vector_pulse/presentation/rendering/weapons/pulse_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/orbital_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/mine_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/laser_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/flamethrower_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/meteor_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/spike_trail_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/blade_sweep_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/drone_summon_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/lightning_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/aura_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/black_hole_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/ui_effects_painter.dart';
import 'package:vector_pulse/presentation/rendering/weapons/shrapnel_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/plasma_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/boomerang_render.dart';
import 'package:vector_pulse/presentation/rendering/weapons/bounce_disc_render.dart';
import 'package:vector_pulse/presentation/rendering/render_culling.dart';

part 'weapon_boss_patterns.dart';
part 'weapon_combat_effects.dart';

class WeaponPainter {
  static void paint(Canvas canvas, GameEngine engine) {
    final double time = engine.totalGameTime;
    final player = engine.player;
    final view = RenderCulling.visibleWorldRect(engine, padding: 760);

    if (player.hasAura || player.hasZeroAura) {
      double r = player.hasZeroAura ? 160.0 : player.auraRadius;
      Color aColor = player.hasZeroAura
          ? Colors.lightBlueAccent
          : Colors.tealAccent;
      AuraRender.drawEffect(
        canvas,
        player.position,
        time,
        r,
        player.hasZeroAura,
        aColor,
      );
    }

    if (player.orbitalCount > 0 || player.hasPlasmaSaw) {
      Color orbColor = player.hasPlasmaSaw
          ? Colors.deepOrange
          : Colors.greenAccent;
      OrbitalRender.drawEffect(
        canvas,
        player.position,
        time * player.orbitalSpeed,
        orbColor,
        count: player.hasPlasmaSaw ? 2 : player.orbitalCount,
        evolved: player.hasPlasmaSaw,
      );
    }

    if (player.hasBladeSweep || player.hasPhantomReaper) {
      BladeSweepRender.drawEffect(
        canvas,
        player.position,
        time,
        Colors.lightBlue,
        speedMult: player.bladeSpeedMult,
        rangeMult: player.bladeRangeMult,
        evolved: player.hasPhantomReaper,
      );
    }

    if (player.hasFlamethrower || player.hasHellfireJet) {
      final activeDuration = 2.2 * player.flameDurationMult;
      if (player.flameTimer <= activeDuration) {
        FlamethrowerRender.drawEffect(
          canvas,
          player.position,
          time,
          Colors.orange,
          rangeMult: player.flameRangeMult,
          evolved: player.hasHellfireJet,
          angle: player.flameAngle,
        );
      }
    }

    for (var pulse in engine.pulses) {
      if (!RenderCulling.circleIsVisible(
        view,
        pulse.center,
        pulse.radius + 90,
      )) {
        continue;
      }
      PulseRender.drawEffect(
        canvas,
        pulse.center,
        pulse.radius,
        pulse.maxRadius,
        player.hasSuperPulse,
        const Color(0xFFFF00FF),
      );
    }

    for (var bh in engine.blackHoles) {
      if (!RenderCulling.circleIsVisible(view, bh.position, bh.radius + 120)) {
        continue;
      }
      BlackHoleRender.drawEffect(
        canvas,
        bh.position,
        time,
        bh.radius,
        player.hasSupernovaCollapse,
      );
    }

    _paintHeroSkillStates(canvas, engine, time);

    for (var laser in engine.lasers) {
      if (!RenderCulling.lineIsVisible(
        view,
        laser.start,
        laser.end,
        padding: laser.width + 90,
      )) {
        continue;
      }
      double lifePct = laser.life / 0.15;
      if (laser.isLightning) {
        LightningRender.drawEffect(
          canvas,
          laser.start,
          laser.end,
          time,
          laser.color,
          laser.width,
          lifePct,
        );
      } else {
        LaserRender.drawEffect(
          canvas,
          laser.start,
          laser.end,
          lifePct,
          laser.color,
          width: laser.width,
        );
      }
    }

    for (var drone in engine.drones) {
      if (!RenderCulling.circleIsVisible(view, drone.position, 90)) continue;
      DroneSummonRender.drawEffect(
        canvas,
        drone.position,
        time,
        player.hasCarrierCore ? Colors.greenAccent : Colors.lightGreen,
        evolved: player.hasCarrierCore,
      );
    }

    for (var mine in engine.mines) {
      if (!RenderCulling.circleIsVisible(view, mine.position, 120)) continue;
      MineRender.drawEffect(
        canvas,
        mine.position,
        time,
        mine.isVoid ? Colors.purpleAccent : Colors.redAccent,
        evolved: mine.isVoid,
      );
    }

    for (var spike in engine.spikes) {
      if (!RenderCulling.circleIsVisible(view, spike.position, 110)) continue;
      SpikeTrailRender.drawEffect(
        canvas,
        spike.position,
        time,
        player.hasObsidianSpikes ? Colors.deepOrangeAccent : Colors.brown,
        evolved: player.hasObsidianSpikes,
        radiusScale: player.spikeRadiusMult,
      );
    }

    for (var meteor in engine.meteors) {
      if (!RenderCulling.circleIsVisible(view, meteor.position, 120)) continue;
      MeteorRender.drawEffect(
        canvas,
        meteor.position,
        time,
        player.hasStarfall ? Colors.amberAccent : Colors.redAccent,
        evolved: player.hasStarfall,
      );
    }

    
    for (var disc in engine.discs) {
      if (!RenderCulling.circleIsVisible(view, disc.position, 100)) continue;
      BounceDiscRender.drawEffect(
        canvas,
        disc.position,
        time,
        player.hasGlitchDisc ? Colors.cyanAccent : Colors.pinkAccent,
        evolved: player.hasGlitchDisc,
      );
    }

    
    for (var boom in engine.boomerangs) {
      
      if (!RenderCulling.circleIsVisible(view, boom.position, 100)) continue;
      BoomerangRender.drawEffect(
        canvas,
        boom.position,
        player.hasChronosBlades ? Colors.cyanAccent : Colors.lightGreenAccent,
        time * 20.0,
        evolved: player.hasChronosBlades,
      );
    }

    
    for (var proj in engine.projectiles) {
      if (!RenderCulling.circleIsVisible(view, proj.position, 90)) continue;
      if (proj.color == Colors.white) {
        ShrapnelRender.drawPellet(
          canvas,
          proj.position,
          proj.velocity,
          proj.color,
          proj.isExplosive,
        );
      } else if (proj.color == Colors.yellowAccent ||
          (proj.color == Colors.redAccent && proj.isExplosive)) {
        PlasmaRender.drawEffect(
          canvas,
          proj.position,
          atan2(proj.velocity.dy, proj.velocity.dx),
          proj.color,
        );
      } else if (proj.color == const Color(0xFF00E5FF)) {
        final direction = proj.velocity.distance == 0
            ? Offset.zero
            : proj.velocity / proj.velocity.distance;
        canvas.drawLine(
          proj.position - direction * 18,
          proj.position + direction * 8,
          Paint()
            ..color = proj.color.withValues(alpha: 0.8)
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        canvas.drawLine(
          proj.position - direction * 14,
          proj.position + direction * 7,
          Paint()
            ..color = Colors.white
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round,
        );
      } else {
        canvas.drawCircle(
          proj.position,
          6.0,
          Paint()
            ..color = proj.color.withValues(alpha: 0.8)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
        canvas.drawCircle(proj.position, 3.0, Paint()..color = Colors.white);
      }
    }

    for (var proj in engine.enemyProjectiles) {
      if (!RenderCulling.circleIsVisible(view, proj.position, 110)) continue;
      for (var i = 0; i < proj.trail.length; i++) {
        final alpha = (i + 1) / proj.trail.length;
        canvas.drawCircle(
          proj.trail[i],
          1.5 + alpha * 2.5,
          Paint()..color = proj.color.withValues(alpha: alpha * 0.3),
        );
      }
      final direction = proj.velocity.distance == 0
          ? const Offset(1, 0)
          : proj.velocity / proj.velocity.distance;
      canvas.drawLine(
        proj.position - direction * 13,
        proj.position + direction * 6,
        Paint()
          ..color = proj.color
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawLine(
        proj.position - direction * 10,
        proj.position + direction * 5,
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }

    _paintBossHazards(canvas, engine);
    _paintTesseractPatterns(canvas, engine);
    _paintPulsarPatterns(canvas, engine);
    _paintFerroPatterns(canvas, engine);
    _paintOuroborosPatterns(canvas, engine);
    _paintPrismPatterns(canvas, engine);
    _paintAstrolabePatterns(canvas, engine);
    _paintResonancePatterns(canvas, engine);
    _paintAlgorithmPatterns(canvas, engine);
    _paintKochPatterns(canvas, engine);
    _paintPrimePatterns(canvas, engine);

    final astrolabeBossProjectilesUseSprites =
        engine.boss?.archetype == BossArchetype.astrolabe &&
        SpriteCache.bossAstrolabeAttackRewind != null;
    final primeBossProjectilesUseSprites =
        engine.boss?.archetype == BossArchetype.primeArchitect &&
        SpriteCache.bossPrimeSpiralBullet != null;
    for (var proj in engine.bossProjectiles) {
      if (astrolabeBossProjectilesUseSprites || primeBossProjectilesUseSprites) {
        continue;
      }
      if (!RenderCulling.circleIsVisible(view, proj.position, 130)) continue;
      for (var i = 0; i < proj.trail.length; i++) {
        final alpha = (i + 1) / proj.trail.length;
        canvas.drawCircle(
          proj.trail[i],
          2.0 + alpha * 3,
          Paint()..color = proj.color.withValues(alpha: alpha * 0.22),
        );
      }
      canvas.drawCircle(
        proj.position,
        10.0,
        Paint()
          ..color = proj.color.withValues(alpha: 0.75)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(proj.position, 5.0, Paint()..color = Colors.white);
    }

    UiEffectsPainter.paint(canvas, engine);
  }
}
