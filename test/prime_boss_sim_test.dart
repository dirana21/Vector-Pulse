import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/systems.dart';

void main() {
  test('prime architect spirals, triangle puzzle, and erasure zones work', () {
    final map = gameMaps.firstWhere((map) => map.id == 10);
    final engine = GameEngine(
      selectedCharacter: gameCharacters.first,
      selectedMap: map,
    );
    engine.screenSize = const Size(1080, 1920);
    engine.player.position = Offset.zero;
    engine.player.maxHealth = 1500.0;
    engine.player.health = 1500.0;
    engine.targetPos = const Offset(240, -80);
    engine.boss = Boss(
      position: const Offset(340, -90),
      maxHealth: 100000,
      archetype: BossArchetype.primeArchitect,
    );

    void tick(double seconds) {
      const dt = 1 / 60.0;
      final frames = (seconds / dt).ceil();
      for (var i = 0; i < frames; i++) {
        BossSystem.update(engine, dt);
      }
    }

    tick(1.1);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.sentinel);
    expect(engine.bossProjectiles.length >= 9, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.5;
    tick(3.7);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.fracture);
    expect(engine.boss!.primeTriangleTrial != null, true);

    final trial = engine.boss!.primeTriangleTrial!;
    final route = [
      trial.glyphs[0],
      trial.glyphs[1],
      trial.glyphs[2],
      trial.glyphs[0],
    ];
    for (final point in route) {
      engine.player.position = point;
      engine.targetPos = point;
      tick(0.08);
    }
    expect(engine.isGameOver, false);
    expect(engine.boss!.primeTriangleTrial!.solved, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.3;
    tick(2.75);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.overload);
    expect(engine.boss!.primeErasureFields.isNotEmpty, true);

    final field = engine.boss!.primeErasureFields.first;
    engine.player.position = field.safeZones.first;
    engine.targetPos = engine.player.position;
    tick(1.95);
    expect(engine.isGameOver, false);
  });
}
