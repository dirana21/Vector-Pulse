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

class WeaponSystem {
  static Random random = Random();

  static void setRandomSeedForTesting(int seed) {
    random = Random(seed);
  }

  static void update(GameEngine engine, double dt) {
    var player = engine.player;
    dt *=
        (1 / player.allWeaponCooldownMult) *
        (engine.overclockTimer > 0 ? 3.0 : 1.0);
    double dMod = engine.doubleDamageTimer > 0 ? 2.0 : 1.0;
    engine.shootTimer += dt;
    if (player.talentShockwaveInterval > 0) {
      player.talentShockwaveTimer += dt;
      if (player.talentShockwaveTimer >= player.talentShockwaveInterval) {
        player.talentShockwaveTimer = 0.0;
        engine.pulses.add(
          Pulse(center: player.position)
            ..maxRadius = player.talentShockwaveRadius <= 0
                ? 170.0
                : player.talentShockwaveRadius,
        );
        engine.emitWeaponSound(WeaponType.superPulse);
      }
    }
    if (engine.weaponsSuppressed) return;
    if (engine.shootTimer >= player.shootInterval) {
      engine.shootTimer = 0.0;
      double rMult = player.hasSuperPulse ? 2.5 : player.pulseSizeMult;
      engine.pulses.add(
        Pulse(center: player.position)..maxRadius = 150.0 * rMult,
      );
      engine.emitWeaponSound(
        player.hasSuperPulse ? WeaponType.superPulse : WeaponType.pulse,
      );
    }

    dynamic getClosestTarget(Offset pos) {
      dynamic target = engine.boss;
      double minDist = engine.boss != null
          ? (engine.boss!.position - pos).distanceSquared
          : double.infinity;
      for (var e in engine.enemies) {
        if (e.isDead) continue;
        double d = (e.position - pos).distanceSquared;
        if (d < minDist) {
          minDist = d;
          target = e;
        }
      }
      return target;
    }

    
    if (player.hasAura || player.hasZeroAura) {
      player.auraTimer += dt;
      if (player.auraTimer >=
          (player.hasZeroAura ? 0.3 : player.auraTickRate)) {
        player.auraTimer = 0.0;
        var auraHit = false;
        double r = player.hasZeroAura ? 160.0 : player.auraRadius;
        double dmg =
            (player.hasZeroAura ? 32.0 : 18.0) *
            player.damageMult *
            player.auraDamageMult *
            dMod;
        if (engine.boss != null &&
            (engine.boss!.position - player.position).distance <
                r + engine.boss!.size) {
          auraHit = true;
          engine.damageBoss(dmg);
        }
        for (var e in engine.enemies) {
          if (!e.isDead &&
              (e.position - player.position).distance < r + e.size / 2) {
            auraHit = true;
            e.health -= dmg;
            if (player.hasZeroAura) e.health -= 8;
            engine.addDamagePopUp(e.position, dmg, Colors.tealAccent);
            if (e.health <= 0) engine.killEnemy(e, Colors.tealAccent);
          }
        }
        if (auraHit) {
          engine.emitWeaponSound(
            player.hasZeroAura ? WeaponType.zeroAura : WeaponType.aura,
          );
        }
      }
    }
    
    if (player.hasMeteor || player.hasStarfall) {
      player.meteorTimer += dt;
      if (player.meteorTimer >=
              (player.hasStarfall ? 0.8 : player.meteorInterval) &&
          (engine.enemies.isNotEmpty || engine.boss != null)) {
        player.meteorTimer = 0.0;
        engine.emitWeaponSound(
          player.hasStarfall ? WeaponType.starfall : WeaponType.meteor,
          durationSeconds: 1.0,
        );
        int count = player.hasStarfall ? 2 : player.meteorCount;
        for (int j = 0; j < count; j++) {
          Offset t = player.hasStarfall
              ? engine.enemies[random.nextInt(engine.enemies.length)].position +
                    Offset(
                      (random.nextDouble() - 0.5) * 100.0,
                      (random.nextDouble() - 0.5) * 100.0,
                    )
              : (engine.enemies.isNotEmpty
                    ? engine
                          .enemies[random.nextInt(engine.enemies.length)]
                          .position
                    : engine.boss!.position);
          engine.meteors.add(
            MeteorObj(position: t)
              ..targetRadius =
                  (player.hasStarfall ? 130.0 : 90.0) * player.meteorRadiusMult,
          );
        }
      }
    }
    for (var i = engine.meteors.length - 1; i >= 0; i--) {
      var m = engine.meteors[i];
      if (!m.exploded) {
        m.timer -= dt;
        if (m.timer <= 0) {
          m.exploded = true;
          m.timer = 0.2;
          engine.emitAudioCue('meteor_impact');
          engine.createExplosion(m.position, Colors.red);
          double dmg =
              (player.hasStarfall ? 130.0 : 140.0) *
              player.damageMult *
              player.meteorDamageMult *
              dMod;
          if (engine.boss != null &&
              (engine.boss!.position - m.position).distance <
                  m.targetRadius * 1.6) {
            engine.damageBoss(dmg);
          }
          for (var e in engine.enemies) {
            if ((e.position - m.position).distance < m.targetRadius * 1.6) {
              e.health -= dmg;
              engine.addDamagePopUp(e.position, dmg, Colors.redAccent);
              if (e.health <= 0) engine.killEnemy(e, Colors.red);
            }
          }
        }
      } else {
        m.timer -= dt;
        if (m.timer <= 0) engine.meteors.removeAt(i);
      }
    }
    
    if (player.hasLightning || player.hasTeslaStorm) {
      player.lightningTimer += dt;
      if (player.lightningTimer >=
          (player.hasTeslaStorm ? 0.8 : player.lightningInterval)) {
        player.lightningTimer = 0.0;
        dynamic cTarget = getClosestTarget(player.position);
        if (cTarget != null) {
          engine.emitWeaponSound(
            player.hasTeslaStorm ? WeaponType.teslaStorm : WeaponType.lightning,
          );
          int chains = player.hasTeslaStorm ? 8 : player.lightningChains;
          Offset currentStartPos = player.position;
          List<dynamic> hitTargets = [];
          for (int step = 0; step < chains; step++) {
            Offset currentEndPos = cTarget.position;
            Color boltColor = player.hasTeslaStorm
                ? Colors.cyanAccent
                : Colors.yellowAccent;
            engine.lasers.add(
              LaserBeam(
                start: currentStartPos,
                end: currentEndPos,
                color: boltColor,
                isLightning: true,
                width: player.hasTeslaStorm ? 4.5 : 2.5,
              ),
            );
            double dmg =
                (player.hasTeslaStorm ? 43.0 : 35.0) *
                player.damageMult *
                player.lightningDamageMult *
                dMod;
            if (cTarget is Enemy) {
              cTarget.health -= dmg;
              engine.addDamagePopUp(cTarget.position, dmg, boltColor);
              if (cTarget.health <= 0) {
                engine.killEnemy(cTarget, Colors.amberAccent);
              }
            } else {
              engine.damageBoss(dmg);
            }
            hitTargets.add(cTarget);
            currentStartPos = currentEndPos;
            dynamic nTarget;
            double mDist = double.infinity;
            for (var e in engine.enemies) {
              if (e.isDead || hitTargets.contains(e)) continue;
              double d = (e.position - currentEndPos).distanceSquared;
              if (d < mDist) {
                mDist = d;
                nTarget = e;
              }
            }
            if (nTarget == null) break;
            cTarget = nTarget;
          }
        }
      }
    }
    
    if (player.laserCount > 0 || player.hasHyperLaser) {
      player.laserTimer += dt;
      if (player.laserTimer >=
          (player.hasHyperLaser ? 0.55 : player.laserInterval)) {
        player.laserTimer = 0.0;
        engine.emitWeaponSound(
          player.hasHyperLaser ? WeaponType.hyperLaser : WeaponType.laser,
        );
        var sorted = List<Enemy>.from(engine.enemies)
          ..sort(
            (a, b) => (a.position - player.position).distanceSquared.compareTo(
              (b.position - player.position).distanceSquared,
            ),
          );
        int cnt = player.hasHyperLaser ? 3 : player.laserCount;
        for (int i = 0; i < min(cnt, sorted.length); i++) {
          Color lColor = player.hasHyperLaser
              ? Colors.lightBlueAccent
              : Colors.blueAccent;
          double dmg =
              (player.hasHyperLaser ? 60.0 : 60.0) *
              player.damageMult *
              player.laserDamageMult *
              dMod;
          engine.lasers.add(
            LaserBeam(
              start: player.position,
              end: sorted[i].position,
              color: lColor,
              width: (player.hasHyperLaser ? 6.0 : 3.5) * player.laserWidthMult,
            ),
          );
          sorted[i].health -= dmg;
          engine.addDamagePopUp(sorted[i].position, dmg, lColor);
          if (sorted[i].health <= 0) {
            engine.killEnemy(sorted[i], Colors.blueAccent);
          }
        }
        if (engine.boss != null && sorted.isEmpty) {
          engine.lasers.add(
            LaserBeam(
              start: player.position,
              end: engine.boss!.position,
              color: player.hasHyperLaser
                  ? Colors.lightBlueAccent
                  : Colors.blueAccent,
              width: (player.hasHyperLaser ? 6.0 : 3.5) * player.laserWidthMult,
            ),
          );
          engine.damageBoss(
            (player.hasHyperLaser ? 60.0 : 60.0) *
                player.damageMult *
                player.laserDamageMult *
                dMod,
          );
        }
      }
    }
    
    if (player.shrapnelCount > 0 || player.hasFlakCannon) {
      player.shrapnelTimer += dt;
      if (player.shrapnelTimer >=
          (player.hasFlakCannon ? 1.0 : player.shrapnelInterval)) {
        player.shrapnelTimer = 0.0;
        dynamic target = getClosestTarget(player.position);
        if (target != null) {
          engine.emitWeaponSound(
            player.hasFlakCannon ? WeaponType.flakCannon : WeaponType.shrapnel,
          );
          Offset tPos = target.position;
          Offset dir = tPos - player.position;
          double aBase = atan2(dir.dy, dir.dx);
          int cnt = player.hasFlakCannon ? 8 : 4 + player.shrapnelCount;
          final spreadStep = player.hasTalentId('vanguard_weapon_3')
              ? 0.112
              : 0.14;
          for (int i = 0; i < cnt; i++) {
            double a = aBase + (i * spreadStep) - (cnt * spreadStep * 0.5);
            engine.projectiles.add(
              Projectile(
                position: player.position,
                velocity: Offset(cos(a), sin(a)) * 750.0,
                color: Colors.white,
                damage:
                    (player.hasFlakCannon ? 18.0 : 22.0) *
                    player.damageMult *
                    player.shrapnelDamageMult *
                    dMod,
                pierce:
                    player.hasFlakCannon ||
                    player.hasTalentId('vanguard_weapon_4'),
                isExplosive:
                    player.hasFlakCannon ||
                    player.hasTalentId('vanguard_weapon_5'),
              ),
            );
          }
        }
      }
    }
    
    if (player.plasmaCount > 0 || player.hasQuantumRockets) {
      player.plasmaTimer += dt;
      if (player.plasmaTimer >=
          (player.hasQuantumRockets ? 0.8 : player.plasmaInterval)) {
        player.plasmaTimer = 0.0;
        dynamic target = getClosestTarget(player.position);
        if (target != null) {
          engine.emitWeaponSound(
            player.hasQuantumRockets
                ? WeaponType.quantumRockets
                : WeaponType.plasma,
          );
          Offset tPos = target.position;
          Offset dir = tPos - player.position;
          double angle = atan2(dir.dy, dir.dx);
          int cnt = player.hasQuantumRockets ? 4 : player.plasmaCount;
          for (int i = 0; i < cnt; i++) {
            double a = player.hasQuantumRockets
                ? angle + (i * 0.25) - (cnt * 0.12)
                : angle + (i * 0.2) - (cnt * 0.1);
            engine.projectiles.add(
              Projectile(
                position: player.position,
                velocity:
                    Offset(cos(a), sin(a)) *
                    (player.hasQuantumRockets ? 650.0 : player.plasmaSpeed),
                color: player.hasQuantumRockets
                    ? Colors.redAccent
                    : Colors.yellowAccent,
                damage:
                    (player.hasQuantumRockets ? 29.0 : 40.0) *
                    player.damageMult *
                    dMod,
                pierce: player.hasQuantumRockets
                    ? false
                    : player.hasPlasmaPierce,
                isExplosive: player.hasQuantumRockets,
              ),
            );
          }
        }
      }
    }
    
    if (player.vectorCannonCount > 0 || player.hasVectorLance) {
      player.vectorCannonTimer += dt;
      final interval = player.hasVectorLance
          ? 0.55
          : player.vectorCannonInterval;
      if (player.vectorCannonTimer >= interval) {
        player.vectorCannonTimer = 0.0;
        final target = getClosestTarget(player.position);
        if (target != null) {
          engine.emitWeaponSound(
            player.hasVectorLance
                ? WeaponType.vectorLance
                : WeaponType.vectorCannon,
          );
          final Offset targetPosition = target.position;
          final direction = targetPosition - player.position;
          final baseAngle = atan2(direction.dy, direction.dx);
          final count = player.hasVectorLance ? 3 : player.vectorCannonCount;
          for (var i = 0; i < count; i++) {
            final angle = baseAngle + (i - (count - 1) / 2) * 0.09;
            engine.projectiles.add(
              Projectile(
                position: player.position,
                velocity:
                    Offset(cos(angle), sin(angle)) *
                    (player.hasVectorLance ? 1200.0 : 900.0),
                color: const Color(0xFF00E5FF),
                damage:
                    (player.hasVectorLance ? 50.0 : 52.0) *
                    player.damageMult *
                    player.vectorCannonDamageMult *
                    dMod,
                pierce: player.hasVectorLance,
              ),
            );
          }
        }
      }
    }
    
    if (player.hasFlamethrower || player.hasHellfireJet) {
      double activeDuration = 2.2 * player.flameDurationMult;
      final wasFlameCoolingDown = player.flameTimer > activeDuration;
      player.flameTimer += dt;
      double totalCycle = activeDuration + 1.8;
      if (player.flameTimer >= totalCycle) player.flameTimer = 0.0;
      if (player.flameTimer <= activeDuration) {
        final flameJustStarted = player.flameTimer <= dt || wasFlameCoolingDown;
        if (flameJustStarted) {
          engine.emitWeaponSound(
            player.hasHellfireJet
                ? WeaponType.hellfireJet
                : WeaponType.flamethrower,
            durationSeconds: activeDuration,
          );
        }
        dynamic target = getClosestTarget(player.position);
        if (target != null) {
          Offset tPos = target.position;
          player.flameAngle = atan2(
            tPos.dy - player.position.dy,
            tPos.dx - player.position.dx,
          );
        }
        final attackAngles = player.hasTalentId('helios_weapon_5')
            ? [player.flameAngle - 0.28, player.flameAngle + 0.28]
            : [player.flameAngle];
        double range =
            (player.hasHellfireJet ? 280.0 : 190.0) * player.flameRangeMult;
        double dmg =
            (player.hasHellfireJet ? 160.0 : 70.0) *
            player.damageMult *
            player.flameDamageMult *
            dMod *
            dt;
        if (engine.boss != null) {
          double dist = (engine.boss!.position - player.position).distance;
          if (dist <= range) {
            double angleToBoss = atan2(
              engine.boss!.position.dy - player.position.dy,
              engine.boss!.position.dx - player.position.dx,
            );
            for (final attackAngle in attackAngles) {
              double diff = atan2(
                sin(angleToBoss - attackAngle),
                cos(angleToBoss - attackAngle),
              ).abs();
              if (diff < (pi / 2.8)) engine.damageBoss(dmg);
            }
          }
        }
        for (var e in engine.enemies) {
          if (e.isDead) continue;
          double dist = (e.position - player.position).distance;
          if (dist <= range) {
            double angleToEnemy = atan2(
              e.position.dy - player.position.dy,
              e.position.dx - player.position.dx,
            );
            for (final attackAngle in attackAngles) {
              double diff = atan2(
                sin(angleToEnemy - attackAngle),
                cos(angleToEnemy - attackAngle),
              ).abs();
              if (diff < (pi / 2.8)) {
                e.health -= dmg;
                if (player.hasTalentId('helios_weapon_2')) {
                  engine.applyBurn(e, 2.0, 28 * player.flameDamageMult);
                }
                engine.addDamagePopUp(
                  e.position,
                  dmg,
                  Colors.orangeAccent,
                  isTick: true,
                );
                if (e.health <= 0) engine.killEnemy(e, Colors.orangeAccent);
                break;
              }
            }
          }
        }
      }
    }
    
    if (player.droneCount > 0 || player.hasCarrierCore) {
      int cnt = player.hasCarrierCore ? 4 : player.droneCount;
      while (engine.drones.length < cnt) {
        engine.drones.add(
          SummonedDrone(position: player.position, targetPos: player.position),
        );
      }
      if (engine.drones.length > cnt) {
        engine.drones.removeRange(cnt, engine.drones.length);
      }
      for (var di = 0; di < engine.drones.length; di++) {
        final dr = engine.drones[di];
        final hive = engine.droneHive;
        if (hive != null) {
          final count = max(1, engine.drones.length);
          final angle = di * 2 * pi / count + engine.totalGameTime * 2.4;
          dr.position = hive.anchor + Offset(cos(angle), sin(angle)) * 92;
        }
        dynamic target = getClosestTarget(hive?.anchor ?? dr.position);
        if (target != null) {
          Offset tPos = target.position;
          Offset cDir = tPos - dr.position;
          if (hive == null && cDir.distance > 80) {
            dr.position += cDir.normalize() * 140.0 * dt;
          }
          dr.shootTimer += dt;
          double fireInterval =
              (player.hasCarrierCore ? 0.55 : 0.7) /
              player.droneFireRateMult /
              (hive?.fireRateMult ?? 1.0);
          if (dr.shootTimer >= fireInterval) {
            dr.shootTimer = 0.0;
            engine.emitWeaponSound(
              player.hasCarrierCore
                  ? WeaponType.carrierCore
                  : WeaponType.droneSummon,
            );
            engine.projectiles.add(
              Projectile(
                position: dr.position,
                velocity: cDir.normalize() * 450.0,
                color: Colors.lightGreen,
                damage:
                    (player.hasCarrierCore ? 9.5 : 18.0) *
                    player.damageMult *
                    player.droneDamageMult *
                    dMod,
                isExplosive: player.hasCarrierCore,
              ),
            );
            if (player.hasTalentId('technomancer_weapon_3')) {
              engine.projectiles.add(
                Projectile(
                  position: dr.position,
                  velocity:
                      (cDir.normalize() + const Offset(0.08, 0)).normalize() *
                      450.0,
                  color: Colors.lightGreen,
                  damage:
                      (player.hasCarrierCore ? 8.0 : 15.0) *
                      player.damageMult *
                      player.droneDamageMult *
                      dMod,
                  isExplosive: player.hasCarrierCore,
                ),
              );
            }
          }
        } else {
          dr.position += (player.position - dr.position) * dt * 2;
        }
      }
    }

    
    for (var i = engine.projectiles.length - 1; i >= 0; i--) {
      var proj = engine.projectiles[i];
      proj.timeAlive += dt;
      proj.trail.add(proj.position);
      if (proj.trail.length > 8) proj.trail.removeAt(0);
      proj.position += proj.velocity * player.projectileSpeedMult * dt;
      engine.applyVectorGateToProjectile(proj);
      if (engine.tryHitTemporalShadow(proj)) {
        if (!proj.pierce) proj.isDead = true;
      }
      if ((proj.position - player.position).distance > 1800) {
        engine.projectiles.removeAt(i);
        continue;
      }
      if (proj.isDead) {
        engine.projectiles.removeAt(i);
        continue;
      }
      bool hitObstacle = false;
      for (var obs in engine.obstacles) {
        if ((proj.position - obs.position).distance < obs.radius) {
          if (obs.isDestroyable) obs.health -= proj.damage;
          hitObstacle = true;
          for (int k = 0; k < 6; k++) {
            double rAngle = random.nextDouble() * 2 * pi;
            engine.particles.add(
              Particle(
                position: proj.position,
                velocity: Offset(cos(rAngle) * 180.0, sin(rAngle) * 180.0),
                color: proj.color,
              ),
            );
          }
          break;
        }
      }
      if (hitObstacle) {
        if (!proj.pierce) proj.isDead = true;
      }
      bool hit = false;
      if (!proj.isDead &&
          engine.boss != null &&
          (engine.boss!.position - proj.position).distance <
              engine.boss!.size &&
          proj.hitTargets.add(engine.boss!)) {
        engine.damageBoss(proj.damage);
        hit = true;
      } else if (!proj.isDead) {
        for (var e in engine.enemies) {
          if (!e.isDead &&
              (e.position - proj.position).distance < 25 + e.size / 2 &&
              proj.hitTargets.add(e)) {
            e.health -= proj.damage;
            hit = true;
            for (int k = 0; k < 4; k++) {
              double rAngle = random.nextDouble() * 2 * pi;
              engine.particles.add(
                Particle(
                  position: proj.position,
                  velocity: Offset(cos(rAngle) * 200.0, sin(rAngle) * 200.0),
                  color: proj.color,
                ),
              );
            }
            engine.addDamagePopUp(e.position, proj.damage, proj.color);
            if (e.health <= 0) engine.killEnemy(e, proj.color);
            break;
          }
        }
      }
      if (hit) {
        if (proj.isExplosive) {
          engine.createExplosion(proj.position, proj.color);
          for (var e in engine.enemies) {
            if ((e.position - proj.position).distance < 110) {
              double splashDmg = proj.damage * 0.6;
              e.health -= splashDmg;
              engine.addDamagePopUp(e.position, splashDmg, proj.color);
              if (e.health <= 0) engine.killEnemy(e, proj.color);
            }
          }
          if (engine.boss != null &&
              (engine.boss!.position - proj.position).distance < 110) {
            engine.damageBoss(proj.damage * 0.6);
          }
        }
        if (!proj.pierce) proj.isDead = true;
      }
      if (proj.isDead) engine.projectiles.removeAt(i);
    }

    engine.obstacles.removeWhere((obs) => obs.isDestroyable && obs.health <= 0);
    
    if (player.mineDropCount > 0 || player.hasVoidMines) {
      player.mineTimer += dt;
      if (player.mineTimer >=
          (player.hasVoidMines ? 1.8 : player.mineInterval)) {
        player.mineTimer = 0.0;
        engine.emitWeaponSound(
          player.hasVoidMines ? WeaponType.voidMines : WeaponType.mine,
        );
        int cnt = player.hasVoidMines ? 1 : player.mineDropCount;
        for (int i = 0; i < cnt; i++) {
          double ox = (random.nextDouble() - 0.5) * 50.0;
          double oy = (random.nextDouble() - 0.5) * 50.0;
          engine.mines.add(
            Mine(
              position: player.position + Offset(ox, oy),
              life: player.hasVoidMines ? 3.2 : player.mineLife,
              isVoid: player.hasVoidMines,
            ),
          );
        }
      }
    }
    for (var i = engine.mines.length - 1; i >= 0; i--) {
      var mine = engine.mines[i];
      mine.life -= dt;
      if (player.hasTalentId('sapper_weapon_5')) {
        dynamic target = getClosestTarget(mine.position);
        if (target != null &&
            (target.position - mine.position).distance < 280) {
          mine.position +=
              (target.position - mine.position).normalize() * 170 * dt;
        }
      }
      if (mine.isVoid) {
        for (var e in engine.enemies) {
          if ((e.position - mine.position).distance < 160) {
            e.position += (mine.position - e.position).normalize() * 120.0 * dt;
          }
        }
      }
      if (mine.life <= 0) {
        if (mine.isVoid) {
          engine.emitAudioCue('mine_explode');
          engine.createExplosion(mine.position, Colors.purpleAccent);
          for (var e in engine.enemies) {
            if ((e.position - mine.position).distance < 220) {
              double mDmg =
                  85.0 * player.damageMult * player.mineDamageMult * dMod;
              e.health -= mDmg;
              engine.addDamagePopUp(e.position, mDmg, Colors.purpleAccent);
              if (e.health <= 0) engine.killEnemy(e, Colors.purpleAccent);
            }
          }
          if (engine.boss != null &&
              (engine.boss!.position - mine.position).distance < 220) {
            engine.damageBoss(
              85 * player.damageMult * player.mineDamageMult * dMod,
            );
          }
        }
        engine.mines.removeAt(i);
        continue;
      }
      if (!mine.isVoid) {
        for (var e in engine.enemies) {
          if (mine.isDead) break;
          final triggerRadius = player.hasTalentId('sapper_weapon_4')
              ? 50.0 * player.mineRadiusMult
              : 20.0 * player.mineRadiusMult;
          if (!e.isDead &&
              (e.position - mine.position).distance <
                  triggerRadius + e.size / 2) {
            mine.isDead = true;
            engine.emitAudioCue('mine_explode');
            engine.createExplosion(mine.position, Colors.redAccent);
            double mDmg =
                60.0 * player.damageMult * player.mineDamageMult * dMod;
            e.health -= mDmg;
            engine.addDamagePopUp(e.position, mDmg, Colors.redAccent);
            if (e.health <= 0) engine.killEnemy(e, Colors.redAccent);
          }
        }
        if (!mine.isDead &&
            engine.boss != null &&
            (engine.boss!.position - mine.position).distance <
                (player.hasTalentId('sapper_weapon_4') ? 50.0 : 20.0) *
                        player.mineRadiusMult +
                    engine.boss!.size) {
          mine.isDead = true;
          engine.emitAudioCue('mine_explode');
          engine.createExplosion(mine.position, Colors.redAccent);
          engine.damageBoss(
            60 * player.damageMult * player.mineDamageMult * dMod,
          );
        }
        if (mine.isDead) engine.mines.removeAt(i);
      }
    }
    
    var orbitalHit = false;
    if (player.orbitalCount > 0 || player.hasPlasmaSaw) {
      int cnt = player.hasPlasmaSaw ? 2 : player.orbitalCount;
      for (int i = 0; i < cnt; i++) {
        double angle = player.orbitalAngle + (i * (2 * pi / cnt));
        Offset orbPos =
            player.position +
            Offset(
              cos(angle) * player.orbitalRadius,
              sin(angle) * player.orbitalRadius,
            );
        double dmg =
            (player.hasPlasmaSaw ? 65.0 : 70.0) *
            player.damageMult *
            player.orbitalDamageMult *
            dMod *
            dt;
        Color orbColor = player.hasPlasmaSaw
            ? Colors.deepOrange
            : Colors.greenAccent;
        if (engine.boss != null &&
            (engine.boss!.position - orbPos).distance <
                (player.hasPlasmaSaw ? 45.0 : 12.0) + engine.boss!.size) {
          orbitalHit = true;
          engine.damageBoss(dmg);
        }
        for (var e in engine.enemies) {
          if (!e.isDead &&
              (e.position - orbPos).distance <
                  (player.hasPlasmaSaw ? 45.0 : 12.0) + (e.size / 2)) {
            orbitalHit = true;
            e.health -= dmg;
            engine.addDamagePopUp(e.position, dmg, orbColor, isTick: true);
            if (e.health <= 0) engine.killEnemy(e, orbColor);
          }
        }
      }
    }
    
    if (orbitalHit) {
      engine.emitWeaponSound(
        player.hasPlasmaSaw ? WeaponType.plasmaSaw : WeaponType.orbital,
      );
    }
    if (player.hasRailgun || player.hasDoomsdayRailgun) {
      player.railgunTimer += dt;
      final railInterval =
          (player.hasDoomsdayRailgun ? 1.4 : player.railgunInterval) /
          engine.valkyrieFireRateMult;
      if (player.railgunTimer >= railInterval) {
        player.railgunTimer = 0.0;
        dynamic target = getClosestTarget(player.position);
        if (target != null) {
          engine.emitWeaponSound(
            player.hasDoomsdayRailgun
                ? WeaponType.doomsdayRailgun
                : WeaponType.railgun,
          );
          Offset tPos = target.position;
          Offset endPoint =
              player.position +
              (tPos - player.position).normalize() *
                  (engine.isValkyrieTurretActive &&
                          player.hasTalentId('valkyrie_skill_5')
                      ? 2600.0
                      : 1600.0);
          double beamWidth =
              (player.hasDoomsdayRailgun ? 45.0 : 25.0) *
              player.railgunWidthMult *
              engine.valkyrieWidthMult;
          engine.lasers.add(
            LaserBeam(
              start: player.position,
              end: endPoint,
              color: Colors.white,
              width: beamWidth,
            )..life = player.hasDoomsdayRailgun ? 0.65 : 0.35,
          );
          double dmg =
              (player.hasDoomsdayRailgun ? 160.0 : 90.0) *
              player.damageMult *
              player.railgunDamageMult *
              dMod;
          double width =
              (player.hasDoomsdayRailgun ? 65.0 : 30.0) *
              player.railgunWidthMult *
              engine.valkyrieWidthMult;
          if (engine.boss != null) {
            double dist =
                ((engine.boss!.position.dx - player.position.dx) *
                            (endPoint.dy - player.position.dy) -
                        (engine.boss!.position.dy - player.position.dy) *
                            (endPoint.dx - player.position.dx))
                    .abs() /
                1600.0;
            if (dist < width + engine.boss!.size) engine.damageBoss(dmg);
          }
          for (var e in engine.enemies) {
            double dist =
                ((e.position.dx - player.position.dx) *
                            (endPoint.dy - player.position.dy) -
                        (e.position.dy - player.position.dy) *
                            (endPoint.dx - player.position.dx))
                    .abs() /
                1600.0;
            if (dist < width + e.size / 2) {
              e.health -= dmg;
              engine.addDamagePopUp(e.position, dmg, Colors.white);
              if (e.health <= 0) engine.killEnemy(e, Colors.white);
            }
          }
        }
      }
    }
    
    if (player.hasBoomerang || player.hasChronosBlades) {
      player.boomerangTimer += dt;
      if (player.boomerangTimer >=
          (player.hasChronosBlades ? 0.45 : player.boomerangInterval)) {
        player.boomerangTimer = 0.0;
        final boomerangSpeed = max(0.4, player.boomerangSpeedMult);
        final boomerangSoundDuration = player.hasChronosBlades
            ? (2.35 / boomerangSpeed).clamp(0.65, 1.45).toDouble()
            : (1.65 / boomerangSpeed).clamp(0.85, 2.2).toDouble();
        engine.emitWeaponSound(
          player.hasChronosBlades
              ? WeaponType.chronosBlades
              : WeaponType.boomerang,
          durationSeconds: boomerangSoundDuration,
        );
        if (player.hasChronosBlades) {
          for (int i = 0; i < 4; i++) {
            double a = (i * pi / 2) + player.bladeAngle / 4;
            engine.boomerangs.add(
              BoomerangObj(
                position: player.position,
                velocity:
                    Offset(cos(a), sin(a)) * 320.0 * player.boomerangSpeedMult,
              ),
            );
          }
        } else {
          dynamic target = getClosestTarget(player.position);
          if (target != null) {
            Offset tPos = target.position;
            Offset baseDir = (tPos - player.position).normalize();
            double baseAngle = atan2(baseDir.dy, baseDir.dx);
            for (int i = 0; i < player.boomerangCount; i++) {
              double spread = (i - (player.boomerangCount - 1) / 2) * 0.18;
              engine.boomerangs.add(
                BoomerangObj(
                  position: player.position,
                  velocity:
                      Offset(cos(baseAngle + spread), sin(baseAngle + spread)) *
                      450.0 *
                      player.boomerangSpeedMult,
                ),
              );
            }
          }
        }
      }
    }
    for (var i = engine.boomerangs.length - 1; i >= 0; i--) {
      var b = engine.boomerangs[i];
      b.position += b.velocity * dt;
      if ((b.position - player.position).distance >
          (player.hasChronosBlades ? 500 : 400)) {
        b.returning = true;
      }
      if (b.returning) {
        b.velocity =
            (player.position - b.position).normalize() *
            (player.hasChronosBlades ? 600.0 : 500.0) *
            player.boomerangSpeedMult;
      }
      if (b.returning && (b.position - player.position).distance < 25) {
        engine.boomerangs.removeAt(i);
        continue;
      }
      double dmg =
          (player.hasChronosBlades ? 26.0 : 30.0) *
          player.damageMult *
          player.boomerangDamageMult *
          dMod *
          dt *
          5.0;
      if (engine.boss != null &&
          (engine.boss!.position - b.position).distance <
              35 + engine.boss!.size) {
        engine.damageBoss(dmg * 2);
      }
      for (var e in engine.enemies) {
        if (!e.isDead && (e.position - b.position).distance < 30 + e.size / 2) {
          e.health -= dmg;
          engine.addDamagePopUp(
            e.position,
            dmg,
            Colors.lightGreenAccent,
            isTick: true,
          );
          if (e.health <= 0) engine.killEnemy(e, Colors.lightGreenAccent);
        }
      }
    }
    
    if (player.hasBlackHole || player.hasSupernovaCollapse) {
      player.blackHoleTimer += dt;
      if (player.blackHoleTimer >=
          (player.hasSupernovaCollapse ? 2.8 : player.blackHoleInterval)) {
        player.blackHoleTimer = 0.0;
        final blackHoleLife = 4.0 * player.blackHoleDurationMult;
        engine.emitWeaponSound(
          player.hasSupernovaCollapse
              ? WeaponType.supernovaCollapse
              : WeaponType.blackHole,
          durationSeconds: blackHoleLife,
        );
        final target = getClosestTarget(player.position);
        final targetPosition = target?.position ?? player.position;
        double rx = targetPosition.dx + (random.nextDouble() - 0.5) * 80.0;
        double ry = targetPosition.dy + (random.nextDouble() - 0.5) * 80.0;
        engine.blackHoles.add(
          BlackHoleObj(position: Offset(rx, ry))..life = blackHoleLife,
        );
      }
    }
    for (var i = engine.blackHoles.length - 1; i >= 0; i--) {
      var bh = engine.blackHoles[i];
      bh.life -= dt;
      double maxRadius = 100.0 * player.blackHoleRadiusMult;
      if (bh.radius < maxRadius) {
        bh.radius = min(
          maxRadius,
          bh.radius + dt * 45 * player.blackHoleRadiusMult,
        );
      }
      if (bh.life <= 0) {
        if (player.hasSupernovaCollapse) {
          engine.createExplosion(bh.position, Colors.deepPurpleAccent);
          for (var e in engine.enemies) {
            if ((e.position - bh.position).distance <
                280 * player.blackHoleRadiusMult) {
              double collapseDmg =
                  110.0 * player.damageMult * player.blackHoleDamageMult * dMod;
              e.health -= collapseDmg;
              engine.addDamagePopUp(
                e.position,
                collapseDmg,
                Colors.deepPurpleAccent,
              );
              if (e.health <= 0) engine.killEnemy(e, Colors.deepPurpleAccent);
            }
          }
          if (engine.boss != null &&
              (engine.boss!.position - bh.position).distance <
                  280 * player.blackHoleRadiusMult) {
            engine.damageBoss(
              110 * player.damageMult * player.blackHoleDamageMult * dMod,
            );
          }
        }
        engine.blackHoles.removeAt(i);
        continue;
      }
      for (var e in engine.enemies) {
        if ((e.position - bh.position).distance < bh.radius * 1.1) {
          e.position += (bh.position - e.position).normalize() * 160.0 * dt;
          double bhDmg =
              (player.hasSupernovaCollapse ? 34 : 28) *
              dt *
              player.damageMult *
              player.blackHoleDamageMult *
              dMod;
          e.health -= bhDmg;
          engine.addDamagePopUp(
            e.position,
            bhDmg,
            Colors.deepPurple,
            isTick: true,
          );
          if (e.health <= 0) engine.killEnemy(e, Colors.deepPurple);
        }
      }
    }
    
    if (player.hasBounceDisc || player.hasGlitchDisc) {
      player.discTimer += dt;
      if (player.discTimer >= (player.hasGlitchDisc ? 1.4 : 3.0)) {
        player.discTimer = 0.0;
        engine.emitWeaponSound(
          player.hasGlitchDisc ? WeaponType.glitchDisc : WeaponType.bounceDisc,
        );
        double angle = random.nextDouble() * 2 * pi;
        int bCount = player.hasGlitchDisc
            ? player.discBounces + 10
            : player.discBounces;
        engine.discs.add(
          BounceDiscObj(
            position: player.position,
            velocity:
                Offset(cos(angle), sin(angle)) * 380.0 * player.discSpeedMult,
          )..bounces = bCount,
        );
      }
    }
    for (var i = engine.discs.length - 1; i >= 0; i--) {
      var d = engine.discs[i];
      d.position += d.velocity * dt;
      if (d.position.dx < player.position.dx - 600 ||
          d.position.dx > player.position.dx + 600) {
        d.velocity = Offset(-d.velocity.dx, d.velocity.dy);
        d.bounces--;
        engine.createExplosion(d.position, Colors.pinkAccent);
      }
      if (d.position.dy < player.position.dy - 600 ||
          d.position.dy > player.position.dy + 600) {
        d.velocity = Offset(d.velocity.dx, -d.velocity.dy);
        d.bounces--;
        engine.createExplosion(d.position, Colors.pinkAccent);
      }
      if (d.bounces <= 0) {
        engine.discs.removeAt(i);
        continue;
      }
      double dmg =
          (player.hasGlitchDisc ? 70.0 : 35.0) *
          player.damageMult *
          player.discDamageMult *
          dMod;
      if (engine.boss != null &&
          (engine.boss!.position - d.position).distance <
              35 + engine.boss!.size) {
        engine.damageBoss(dmg);
        d.velocity = Offset(-d.velocity.dx, -d.velocity.dy);
        d.bounces--;
      }
      for (var e in engine.enemies) {
        if (!e.isDead && (e.position - d.position).distance < 35 + e.size / 2) {
          e.health -= dmg;
          d.velocity = Offset(-d.velocity.dx, -d.velocity.dy);
          engine.addDamagePopUp(e.position, dmg, Colors.pinkAccent);
          if (e.health <= 0) engine.killEnemy(e, Colors.pinkAccent);
          d.bounces--;
          break;
        }
      }
    }
    
    if (player.hasSpikeTrail || player.hasObsidianSpikes) {
      player.spikeTimer += dt;
      if (player.spikeTimer >=
          (player.hasObsidianSpikes ? 0.18 : player.spikeInterval)) {
        player.spikeTimer = 0.0;
        engine.emitWeaponSound(
          player.hasObsidianSpikes
              ? WeaponType.obsidianSpikes
              : WeaponType.spikeTrail,
        );
        engine.spikes.add(SpikeObj(position: player.position));
      }
    }
    for (var i = engine.spikes.length - 1; i >= 0; i--) {
      engine.spikes[i].life -= dt;
      if (engine.spikes[i].life <= 0) {
        engine.spikes.removeAt(i);
        continue;
      }
      double r =
          (player.hasObsidianSpikes ? 35.0 : 18.0) * player.spikeRadiusMult;
      double dmg =
          (player.hasObsidianSpikes ? 28.0 : 25.0) *
          dt *
          player.damageMult *
          player.spikeDamageMult *
          dMod;
      if (engine.boss != null &&
          (engine.boss!.position - engine.spikes[i].position).distance <
              r + engine.boss!.size) {
        engine.damageBoss(dmg);
      }
      for (var e in engine.enemies) {
        if (!e.isDead &&
            (e.position - engine.spikes[i].position).distance <
                r + e.size / 2) {
          e.health -= dmg;
          engine.addDamagePopUp(e.position, dmg, Colors.brown, isTick: true);
          if (e.health <= 0) engine.killEnemy(e, Colors.orange);
        }
      }
    }
    
    if (player.hasBladeSweep || player.hasPhantomReaper) {
      final bladeCount = player.hasPhantomReaper ? 2 : 1;
      final bladeReach =
          (player.hasPhantomReaper ? 150.0 : 126.0) * player.bladeRangeMult;
      final bladeWidth =
          (player.hasPhantomReaper ? 64.0 : 52.0) * player.bladeRangeMult;
      final bladeRoot = 18.0 * player.bladeRangeMult;
      final speedDamage = sqrt(
        player.bladeSpeedMult,
      ).clamp(1.0, 2.1).toDouble();
      final dmg =
          (player.hasPhantomReaper ? 142.0 : 76.0) *
          dt *
          speedDamage *
          player.damageMult *
          player.bladeDamageMult *
          dMod;
      final hitEnemies = <Enemy>{};
      var bossHit = false;

      double distanceToSegment(Offset point, Offset start, Offset end) {
        final line = end - start;
        final lengthSquared = line.distanceSquared;
        if (lengthSquared == 0) return (point - start).distance;
        final relative = point - start;
        final t =
            ((relative.dx * line.dx + relative.dy * line.dy) / lengthSquared)
                .clamp(0.0, 1.0)
                .toDouble();
        return (point - (start + line * t)).distance;
      }

      void checkBlade(double angle) {
        final direction = Offset(cos(angle), sin(angle));
        final bladeStart = player.position + direction * bladeRoot;
        final bladeEnd = player.position + direction * bladeReach;
        if (engine.boss != null &&
            !bossHit &&
            distanceToSegment(engine.boss!.position, bladeStart, bladeEnd) <
                bladeWidth + engine.boss!.size) {
          bossHit = true;
          engine.damageBoss(dmg);
        }
        for (var e in engine.enemies) {
          if (!e.isDead &&
              !hitEnemies.contains(e) &&
              distanceToSegment(e.position, bladeStart, bladeEnd) <
                  bladeWidth + e.size / 2) {
            hitEnemies.add(e);
            e.health -= dmg;
            engine.addDamagePopUp(
              e.position,
              dmg,
              Colors.lightBlue,
              isTick: true,
            );
            if (e.health <= 0) engine.killEnemy(e, Colors.lightBlue);
          }
        }
      }

      for (var i = 0; i < bladeCount; i++) {
        checkBlade(player.bladeAngle + i * pi);
      }
      if (bossHit || hitEnemies.isNotEmpty) {
        engine.emitWeaponSound(
          player.hasPhantomReaper
              ? WeaponType.phantomReaper
              : WeaponType.bladeSweep,
        );
      }
    }
    
    for (var i = engine.pulses.length - 1; i >= 0; i--) {
      engine.pulses[i].radius += 250.0 * dt;
      double dmg =
          (player.hasSuperPulse ? 120.0 : 30.0) *
          player.damageMult *
          player.pulseDamageMult *
          dMod;
      if (player.hasSuperPulse) dmg += player.maxHealth * 0.55;
      if (engine.boss != null &&
          (engine.boss!.position - engine.pulses[i].center).distance <
              engine.pulses[i].radius + engine.boss!.size) {
        if (engine.pulses[i].hitTargets.add(engine.boss!)) {
          engine.damageBoss(dmg);
        }
      }
      for (var e in engine.enemies) {
        if (!e.isDead &&
            (e.position - engine.pulses[i].center).distance <
                engine.pulses[i].radius + e.size / 2) {
          if (engine.pulses[i].hitTargets.add(e)) {
            e.health -= dmg;
            engine.addDamagePopUp(e.position, dmg, Colors.purpleAccent);
            if (e.health <= 0) engine.killEnemy(e, Colors.purpleAccent);
          }
        }
      }
      if (engine.pulses[i].radius >= engine.pulses[i].maxRadius) {
        engine.pulses.removeAt(i);
      }
    }
    for (var i = engine.lasers.length - 1; i >= 0; i--) {
      engine.lasers[i].life -= dt;
      if (engine.lasers[i].life <= 0) engine.lasers.removeAt(i);
    }
  }
}

