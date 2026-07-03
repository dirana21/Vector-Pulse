import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/domain/models/projectile.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/systems.dart';

void main() {
  test('astrolabe boss rotates gears, rewinds shots, and swings pendulums', () {
    final map = gameMaps.firstWhere((map) => map.id == 6);
    final engine = GameEngine(
      selectedCharacter: gameCharacters.first,
      selectedMap: map,
    );
    engine.screenSize = const Size(1080, 1920);
    engine.player.position = Offset.zero;
    engine.player.maxHealth = 500.0;
    engine.player.health = 500.0;
    engine.targetPos = engine.player.position;
    engine.boss = Boss(
      position: const Offset(340, -80),
      maxHealth: 100000,
      archetype: BossArchetype.astrolabe,
    );

    void tick(double seconds) {
      const dt = 1 / 60.0;
      final frames = (seconds / dt).ceil();
      for (var i = 0; i < frames; i++) {
        BossSystem.update(engine, dt);
      }
    }

    tick(0.5);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.sentinel);
    expect(engine.boss!.astrolabeLearningStrength > 0, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.5;
    for (var i = 0; i < 8; i++) {
      engine.projectiles.add(
        Projectile(
          position: Offset(120.0 + i * 14.0, -40.0 + i * 10.0),
          velocity: const Offset(360.0, 18.0),
          color: Colors.amberAccent,
          damage: 90.0,
          radius: 8.0,
        ),
      );
    }
    tick(2.7);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.fracture);
    expect(engine.boss!.astrolabeFrozenProjectiles.isNotEmpty, true);
    expect(engine.projectiles.length < 8, true);

    tick(3.15);
    expect(engine.boss!.astrolabeFrozenProjectiles.isEmpty, true);
    expect(engine.bossProjectiles.isNotEmpty, true);
    expect(engine.boss!.astrolabeTimeSnares.isNotEmpty, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.3;
    tick(3.0);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.overload);
    expect(engine.boss!.astrolabePendulumTimer > 0, true);
  });
}
