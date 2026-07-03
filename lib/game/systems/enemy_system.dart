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

class EnemySystem {
  static void update(GameEngine engine, double dt) {
    final player = engine.player;
    for (var enemy in engine.enemies) {
      if (enemy.isDead) continue;
      enemy.hitFlashTimer = max(0.0, enemy.hitFlashTimer - dt);
      enemy.contactCooldown = max(0.0, enemy.contactCooldown - dt);
      enemy.visualPulse = max(0.0, enemy.visualPulse - dt * 2.8);
      enemy.frameTimer += dt;
      if (enemy.frameTimer >= 0.15) {
        enemy.frameTimer = 0.0;
        enemy.currentFrame = (enemy.currentFrame + 1) % 3;
      }
      if ((player.position - enemy.position).distance <
              player.animatedSize + (enemy.size / 2) &&
          enemy.contactCooldown <= 0) {
        final blocked = engine.tryBlockEnemyContact(enemy);
        if (!blocked && engine.shieldTimer <= 0) {
          player.takeDamage(enemy.damage);
          engine.damageFlashTimer = 0.3;
          engine.emitAudioCue(
            enemy.type == EnemyType.tank || enemy.type == EnemyType.charger
                ? 'armor_slam'
                : 'enemy_slam',
            enemy.type.index,
          );
        }
        enemy.contactCooldown = 0.65;
        if (player.health <= 0) engine.isGameOver = true;
      }
      double speedFactor =
          player.hasZeroAura &&
              (enemy.position - player.position).distance < 160.0
          ? 0.3
          : player.enemySpeedMult;
      speedFactor *= enemy.slowTimer > 0 ? enemy.slowMultiplier : 1.0;
      if (enemy.stunTimer > 0) speedFactor = 0.0;
      Offset toPlayer = player.position - enemy.position;
      double edist = toPlayer.distance;
      if (edist > 0) {
        Offset dir = toPlayer / edist;
        enemy.stateTimer += dt;
        enemy.abilityTimer += dt;
        Offset nextPos = enemy.position;
        final perp = Offset(-dir.dy, dir.dx);
        switch (enemy.type) {
          case EnemyType.standard:
            final huntBoost = edist < 240 && enemy.abilityTimer > 1.8
                ? 1.65
                : 1.0;
            if (enemy.abilityTimer > 2.65) {
              enemy.abilityTimer = 0.0;
              enemy.visualPulse = 1.0;
            }
            nextPos +=
                (dir * enemy.speed * huntBoost +
                    perp *
                        sin(enemy.stateTimer * 2.8 + enemy.visualSeed) *
                        18) *
                speedFactor *
                dt;
          case EnemyType.fast:
            if (enemy.state == 0) {
              final flank = (dir + perp * sin(enemy.visualSeed).sign * 0.72)
                  .normalize();
              nextPos += flank * enemy.speed * speedFactor * dt;
              if (enemy.abilityTimer > 1.05) {
                enemy.state = 1;
                enemy.abilityTimer = 0.0;
                enemy.dashDir = flank;
                enemy.visualPulse = 1.0;
              }
            } else {
              nextPos += enemy.dashDir * enemy.speed * 2.35 * speedFactor * dt;
              if (enemy.abilityTimer > 0.24) {
                enemy.state = 0;
                enemy.abilityTimer = 0.0;
              }
            }
          case EnemyType.tank:
            if (enemy.state == 0) {
              nextPos += dir * enemy.speed * speedFactor * dt;
              if (enemy.abilityTimer > 3.0 && edist < 280) {
                enemy.state = 1;
                enemy.abilityTimer = 0.0;
                enemy.visualPulse = 1.0;
              }
            } else if (enemy.abilityTimer > 0.78) {
              if (edist < 205 && engine.shieldTimer <= 0) {
                player.takeDamage(enemy.damage * 0.72);
                final knockback = (player.position - enemy.position)
                    .normalize();
                player.position += knockback * 62;
                engine.targetPos = player.position;
                engine.damageFlashTimer = 0.3;
                engine.shakeIntensity = max(engine.shakeIntensity, 11);
              }
              enemy.state = 0;
              enemy.abilityTimer = 0.0;
              enemy.visualPulse = 1.0;
            }
          case EnemyType.dasher:
            if (enemy.state == 0) {
              nextPos += dir * enemy.speed * speedFactor * dt;
              if (enemy.abilityTimer > 1.35) {
                enemy.state = 1;
                enemy.abilityTimer = 0.0;
                enemy.dashDir = dir;
                enemy.visualPulse = 1.0;
              }
            } else if (enemy.state == 1) {
              enemy.dashDir = dir;
              if (enemy.abilityTimer > 0.42) {
                enemy.state = 2;
                enemy.abilityTimer = 0.0;
              }
            } else {
              nextPos += enemy.dashDir * enemy.speed * 5.2 * speedFactor * dt;
              if (enemy.abilityTimer > 0.28) {
                enemy.state = 0;
                enemy.abilityTimer = 0.0;
              }
            }
          case EnemyType.swarmer:
            final twitch =
                perp *
                sin(enemy.stateTimer * 11 + enemy.visualSeed) *
                enemy.speed *
                0.42;
            final lunge = enemy.abilityTimer > 0.85 ? 1.8 : 1.0;
            nextPos += (dir * enemy.speed * lunge + twitch) * speedFactor * dt;
            if (enemy.abilityTimer > 1.08) {
              enemy.abilityTimer = 0.0;
              enemy.visualPulse = 1.0;
            }
          case EnemyType.zigzag:
            final rangeDirection = edist < 235
                ? -dir
                : edist > 390
                ? dir
                : Offset.zero;
            nextPos +=
                (rangeDirection * enemy.speed +
                    perp *
                        sin(enemy.stateTimer * 5.8 + enemy.visualSeed) *
                        125) *
                speedFactor *
                dt;
            if (enemy.abilityTimer > 1.55) {
              enemy.abilityTimer = 0.0;
              enemy.visualPulse = 1.0;
              engine.enemyProjectiles.add(
                Projectile(
                  position: enemy.position,
                  velocity: dir * 330,
                  color: Colors.pinkAccent,
                  damage: enemy.damage,
                ),
              );
            }
          case EnemyType.charger:
            if (enemy.state == 0) {
              nextPos += dir * enemy.speed * speedFactor * dt;
              if (enemy.abilityTimer > 2.35 && edist < 520) {
                enemy.state = 1;
                enemy.abilityTimer = 0.0;
                enemy.dashDir = dir;
                enemy.visualPulse = 1.0;
              }
            } else if (enemy.state == 1) {
              enemy.dashDir = dir;
              if (enemy.abilityTimer > 0.72) {
                enemy.state = 2;
                enemy.abilityTimer = 0.0;
              }
            } else {
              nextPos += enemy.dashDir * enemy.speed * 7.2 * speedFactor * dt;
              if (enemy.abilityTimer > 0.52) {
                enemy.state = 0;
                enemy.abilityTimer = 0.0;
              }
            }
        }
        for (var obs in engine.obstacles) {
          double minDist = (enemy.size / 2) + obs.radius;
          if ((nextPos - obs.position).distance < minDist) {
            Offset pushBack = (nextPos - obs.position).normalize();
            nextPos = obs.position + pushBack * minDist;
          }
        }
        enemy.position = nextPos;
      }
    }

    for (var i = engine.enemyProjectiles.length - 1; i >= 0; i--) {
      final projectile = engine.enemyProjectiles[i];
      projectile.trail.add(projectile.position);
      if (projectile.trail.length > 7) projectile.trail.removeAt(0);
      projectile.position += projectile.velocity * dt;
      if ((projectile.position - player.position).distance > 1500) {
        engine.enemyProjectiles.removeAt(i);
        continue;
      }
      if ((projectile.position - player.position).distance <
          player.animatedSize + 9) {
        final blocked = engine.tryBlockIncomingProjectile(projectile);
        if (!blocked && engine.shieldTimer <= 0) {
          player.takeDamage(projectile.damage);
          engine.damageFlashTimer = 0.3;
          engine.emitAudioCue('enemy_shot', 0);
        }
        engine.enemyProjectiles.removeAt(i);
        if (player.health <= 0) engine.isGameOver = true;
      }
    }

    engine.spawnTimer += dt;
    if (engine.spawnTimer >= engine.currentSpawnInterval) {
      engine.spawnTimer = 0.0;
      Spawner.spawnEnemy(
        screenSize: engine.screenSize,
        player: engine.player,
        totalGameTime: engine.totalGameTime,
        boss: engine.boss,
        bossDefeated: engine.bossDefeated,
        enemies: engine.enemies,
        selectedMap: engine.selectedMap,
        difficultyMultiplier: 1.0 + (engine.selectedMap.id - 1) * 0.18,
        combatDps: engine.recentPlayerDps,
        enemyDensityMultiplier: SaveSystem.globalEnemyDensityMultiplier,
      );
    }
    engine.enemies.removeWhere((enemy) => enemy.isDead);
    for (var i = engine.particles.length - 1; i >= 0; i--) {
      engine.particles[i].position += engine.particles[i].velocity * dt;
      engine.particles[i].life -= dt;
      engine.particles[i].velocity *= 0.93;
      if (engine.particles[i].life <= 0) engine.particles.removeAt(i);
    }
  }
}

