import 'package:flutter/material.dart';
import 'dart:math';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/enemy_theme.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/domain/models/player.dart';
import 'package:vector_pulse/domain/models/boss.dart';

class Spawner {
  static Random random = Random();

  static void setRandomSeedForTesting(int seed) {
    random = Random(seed);
  }

  static void spawnEnemy({
    required Size screenSize,
    required Player player,
    required double totalGameTime,
    required Boss? boss,
    required bool bossDefeated,
    required List<Enemy> enemies,
    GameMapDef? selectedMap,
    double difficultyMultiplier = 1.0,
    double combatDps = 0.0,
    double enemyDensityMultiplier = 1.0,
  }) {
    if (screenSize == Size.zero || (boss != null && !bossDefeated)) return;

    final map = selectedMap ?? gameMaps.first;
    final enemyTheme = enemyThemeForMap(map.id);
    final minutes = totalGameTime / 60.0;
    final dpsTier = combatDps <= 0
        ? 0.0
        : (log(1 + combatDps / 160.0) / ln2).clamp(0.0, 7.0).toDouble();
    final mapPressure = 1.0 + (map.id - 1) * 0.045;
    final density = enemyDensityMultiplier.clamp(0.85, 1.7).toDouble();
    final maximumEnemies = min(
      260,
      ((72 + (minutes * 4).floor() + (dpsTier * 16).floor()) *
              mapPressure *
              density)
          .floor(),
    );
    if (enemies.length >= maximumEnemies) return;

    final desiredVisibleEnemies = min(
      maximumEnemies,
      ((10 + (minutes * 1.35).floor() + (dpsTier * 4).floor()) *
              mapPressure *
              density)
          .floor(),
    );
    var spawnBudget =
        (1.55 + map.id * 0.035 + minutes * 0.05 + dpsTier * 0.78) * density;
    if (enemies.length < desiredVisibleEnemies) {
      spawnBudget += min(4.0, (desiredVisibleEnemies - enemies.length) / 2.2);
    }
    var spawnCount = spawnBudget.floor();
    if (random.nextDouble() < spawnBudget - spawnCount) spawnCount++;
    if (totalGameTime >= 120 && random.nextDouble() < 0.35) spawnCount++;
    if (totalGameTime >= 300 && random.nextDouble() < 0.30) spawnCount++;
    if (totalGameTime >= 600 && random.nextDouble() < 0.25) spawnCount++;
    spawnCount = max(1, spawnCount);
    spawnCount = min(spawnCount, maximumEnemies - enemies.length);

    for (int i = 0; i < spawnCount; i++) {
      final unlockedTypes = min(
        enemyTheme.spawnSequence.length,
        1 + (totalGameTime / 120.0).floor(),
      );
      final available = <EnemyType>[];
      for (var typeIndex = 0; typeIndex < unlockedTypes; typeIndex++) {
        final type = enemyTheme.spawnSequence[typeIndex];
        final weight = max(1, unlockedTypes - typeIndex);
        for (var weightIndex = 0; weightIndex < weight; weightIndex++) {
          available.add(type);
        }
      }
      if (totalGameTime >= 480) {
        available.add(enemyTheme.spawnSequence[unlockedTypes - 1]);
      }
      if (totalGameTime >= 720) {
        available
          ..add(EnemyType.tank)
          ..add(EnemyType.charger);
      }

      EnemyType chosenType = available[random.nextInt(available.length)];
      double angle = random.nextDouble() * 2 * pi;
      final closePressureSpawn = enemies.length < desiredVisibleEnemies && i < 3;
      double spawnRadius =
          max(screenSize.width, screenSize.height) /
          0.56 *
          (closePressureSpawn
              ? 0.34 + random.nextDouble() * 0.06
              : 0.43 + random.nextDouble() * 0.07);
      double x = player.position.dx + cos(angle) * spawnRadius;
      double y = player.position.dy + sin(angle) * spawnRadius;

      void spawnOne(EnemyType type, Offset pos) {
        if (enemies.length >= maximumEnemies) return;
        double size = 27.0;
        double speed = 96.0;
        double hp = 34.0;
        double dmg = 11.0;
        if (type == EnemyType.fast) {
          size = 17;
          speed = 205;
          hp = 18;
          dmg = 6;
        } else if (type == EnemyType.tank) {
          size = 52;
          speed = 48;
          hp = 260;
          dmg = 24;
        } else if (type == EnemyType.dasher) {
          size = 24;
          speed = 108;
          hp = 44;
          dmg = 14;
        } else if (type == EnemyType.swarmer) {
          size = 14;
          speed = 170;
          hp = 12;
          dmg = 4;
        } else if (type == EnemyType.zigzag) {
          size = 25;
          speed = 112;
          hp = 48;
          dmg = 10;
        } else if (type == EnemyType.charger) {
          size = 32;
          speed = 72;
          hp = 86;
          dmg = 22;
        }

        hp *= (1.0 + (totalGameTime / 210.0)) * difficultyMultiplier;
        dmg *= 1.0 + (difficultyMultiplier - 1.0) * 0.7;
        speed *= 1.0 + (difficultyMultiplier - 1.0) * 0.25;
        enemies.add(
          Enemy(
            position: pos,
            size: size,
            speed: speed,
            type: type,
            mapId: map.id,
            maxHealth: hp,
            damage: dmg,
            abilityTimer: random.nextDouble() * 1.4,
            visualSeed: random.nextDouble() * 2 * pi,
          ),
        );
      }

      if (chosenType == EnemyType.swarmer) {
        final swarmSize = 4 + random.nextInt(3);
        for (int j = 0; j < swarmSize; j++) {
          spawnOne(
            chosenType,
            Offset(
              x + (random.nextDouble() - 0.5) * 105,
              y + (random.nextDouble() - 0.5) * 105,
            ),
          );
        }
      } else {
        spawnOne(chosenType, Offset(x, y));
      }
    }
  }
}
