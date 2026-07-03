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

class LootSystem {
  static void update(GameEngine engine, double dt) {
    var p = engine.player;
    engine.lootMergeTimer += dt;
    if (engine.lootMergeTimer >= 0.45) {
      engine.lootMergeTimer = 0.0;
      _mergeExperience(engine.expDrops);
      _mergeGold(engine.goldDrops);
    }

    for (var i = engine.expDrops.length - 1; i >= 0; i--) {
      var drop = engine.expDrops[i];
      drop.life -= dt;
      if (drop.life <= 0) drop.isMagnetic = true;
      double dx = p.position.dx - drop.position.dx;
      double dy = p.position.dy - drop.position.dy;
      double dist = sqrt(dx * dx + dy * dy);
      if (dist < p.magnetRadius) drop.isMagnetic = true;
      if (drop.isMagnetic && dist > 0) {
        drop.position += Offset((dx / dist) * 650 * dt, (dy / dist) * 650 * dt);
      }
      if (dist < p.animatedSize + 5) {
        final levelsGained = p.addExpAmount(drop.value);
        if (p.hasTalentId('quasar_style_4')) {
          p.health = min(p.maxHealth, p.health + 1.5 + drop.value * 0.15);
        }
        if (p.hasTalentId('chronos_style_4')) {
          p.activeSkillCooldown = max(0.0, p.activeSkillCooldown - 0.08);
        }
        if (p.hasTalentId('vector_style_4') &&
            engine.random.nextDouble() < 0.18) {
          engine.pulses.add(
            Pulse(center: drop.position, radius: 8.0, maxRadius: 105.0),
          );
        }
        engine.collectedObjectIds.add(drop.uniqueId);
        engine.expDrops.removeAt(i);
        if (levelsGained > 0) {
          engine.queueLevelUps(levelsGained);
          return;
        }
      }
    }
    for (var i = engine.goldDrops.length - 1; i >= 0; i--) {
      var drop = engine.goldDrops[i];
      drop.life -= dt;
      if (drop.life <= 0) drop.isMagnetic = true;
      if ((p.position - drop.position).distance < p.magnetRadius) {
        drop.isMagnetic = true;
      }
      if (drop.isMagnetic) {
        Offset dir = (p.position - drop.position).normalize();
        drop.position += dir * 700 * dt;
      }
      if ((p.position - drop.position).distance < p.animatedSize + 5) {
        p.gold += drop.value;
        engine.collectedObjectIds.add(drop.uniqueId);
        engine.goldDrops.removeAt(i);
      }
    }
    for (var i = engine.crystalDrops.length - 1; i >= 0; i--) {
      var drop = engine.crystalDrops[i];
      if ((p.position - drop.position).distance < p.magnetRadius) {
        drop.isMagnetic = true;
      }
      if (drop.isMagnetic) {
        Offset dir = (p.position - drop.position).normalize();
        drop.position += dir * 700 * dt;
      }
      if ((p.position - drop.position).distance < p.animatedSize + 5) {
        p.crystals += 1;
        engine.collectedObjectIds.add(drop.uniqueId);
        engine.crystalDrops.removeAt(i);
      }
    }
    for (var i = engine.chestDrops.length - 1; i >= 0; i--) {
      final drop = engine.chestDrops[i];
      drop.life -= dt;
      if (drop.life <= 0) drop.isMagnetic = true;
      if ((p.position - drop.position).distance < p.magnetRadius) {
        drop.isMagnetic = true;
      }
      if (drop.isMagnetic) {
        final dir = (p.position - drop.position).normalize();
        drop.position += dir * 560 * dt;
      }
      if ((p.position - drop.position).distance < p.animatedSize + 12) {
        engine.collectedObjectIds.add(drop.uniqueId);
        engine.chestDrops.removeAt(i);
        engine.openChest(drop);
        return;
      }
    }
    for (var i = engine.powerUps.length - 1; i >= 0; i--) {
      var pu = engine.powerUps[i];
      pu.life -= dt;
      if (pu.life <= 0) {
        engine.powerUps.removeAt(i);
        continue;
      }
      if ((p.position - pu.position).distance < p.animatedSize + 25) {
        if (pu.type == PowerUpType.magnet) {
          for (var d in engine.expDrops) {
            d.isMagnetic = true;
          }
          for (var d in engine.goldDrops) {
            d.isMagnetic = true;
          }
          for (var d in engine.crystalDrops) {
            d.isMagnetic = true;
          }
          for (var d in engine.chestDrops) {
            d.isMagnetic = true;
          }
        } else if (pu.type == PowerUpType.nuke) {
          engine.shakeIntensity = 15.0;
          for (var e in engine.enemies) {
            if (!e.isDead) engine.killEnemy(e, Colors.white);
          }
          if (engine.boss != null) engine.damageBoss(3000);
        } else if (pu.type == PowerUpType.shield) {
          engine.shieldTimer = 8.0;
        } else if (pu.type == PowerUpType.doubleDamage) {
          engine.doubleDamageTimer = 10.0;
        }
        engine.powerUps.removeAt(i);
      }
    }
  }

  static void _mergeExperience(List<ExpDrop> drops) {
    if (drops.length < 2) return;
    final merged = <ExpDrop>[];
    final grid = <String, List<ExpDrop>>{};
    for (final drop in drops) {
      final cellX = (drop.position.dx / 80).floor();
      final cellY = (drop.position.dy / 80).floor();
      ExpDrop? target;
      for (var x = cellX - 1; x <= cellX + 1 && target == null; x++) {
        for (var y = cellY - 1; y <= cellY + 1 && target == null; y++) {
          for (final candidate in grid['$x:$y'] ?? const <ExpDrop>[]) {
            if ((candidate.position - drop.position).distance <= 72) {
              target = candidate;
              break;
            }
          }
        }
      }
      if (target == null) {
        merged.add(drop);
        grid.putIfAbsent('$cellX:$cellY', () => []).add(drop);
      } else {
        final total = target.value + drop.value;
        target.position =
            (target.position * target.value.toDouble() +
                drop.position * drop.value.toDouble()) /
            total.toDouble();
        target.value = total;
        target.isMagnetic = target.isMagnetic || drop.isMagnetic;
        target.life = max(target.life, drop.life);
      }
    }
    drops
      ..clear()
      ..addAll(merged);
  }

  static void _mergeGold(List<GoldDrop> drops) {
    if (drops.length < 2) return;
    final merged = <GoldDrop>[];
    final grid = <String, List<GoldDrop>>{};
    for (final drop in drops) {
      final cellX = (drop.position.dx / 90).floor();
      final cellY = (drop.position.dy / 90).floor();
      GoldDrop? target;
      for (var x = cellX - 1; x <= cellX + 1 && target == null; x++) {
        for (var y = cellY - 1; y <= cellY + 1 && target == null; y++) {
          for (final candidate in grid['$x:$y'] ?? const <GoldDrop>[]) {
            if ((candidate.position - drop.position).distance <= 80) {
              target = candidate;
              break;
            }
          }
        }
      }
      if (target == null) {
        merged.add(drop);
        grid.putIfAbsent('$cellX:$cellY', () => []).add(drop);
      } else {
        final total = target.value + drop.value;
        target.position =
            (target.position * target.value.toDouble() +
                drop.position * drop.value.toDouble()) /
            total.toDouble();
        target.value = total;
        target.isMagnetic = target.isMagnetic || drop.isMagnetic;
        target.life = max(target.life, drop.life);
      }
    }
    drops
      ..clear()
      ..addAll(merged);
  }
}

