import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/systems.dart';

void main() {
  test('prism boss builds ricochets, clones, and billiard shards', () {
    final map = gameMaps.firstWhere((map) => map.id == 5);
    final engine = GameEngine(
      selectedCharacter: gameCharacters.first,
      selectedMap: map,
    );
    engine.screenSize = const Size(1080, 1920);
    engine.player.position = Offset.zero;
    engine.targetPos = engine.player.position;
    engine.boss = Boss(
      position: const Offset(340, -60),
      maxHealth: 100000,
      archetype: BossArchetype.prism,
    );

    void tick(double seconds) {
      const dt = 1 / 60.0;
      final frames = (seconds / dt).ceil();
      for (var i = 0; i < frames; i++) {
        BossSystem.update(engine, dt);
      }
    }

    tick(0.25);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.sentinel);
    expect(engine.boss!.prismLaserSegments.length >= 10, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.5;
    tick(3.0);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.fracture);
    expect(engine.boss!.prismClones.length, 4);
    expect(engine.boss!.prismClones.where((clone) => clone.real).length, 1);

    engine.boss!.health = engine.boss!.maxHealth * 0.3;
    tick(0.2);
    expect(engine.boss!.phase, BossPhase.overload);
    expect(engine.boss!.prismShards.length, 22);
    final firstPosition = engine.boss!.prismShards.first.position;
    tick(0.5);
    expect(engine.isGameOver, false);
    expect(engine.boss!.prismShards.first.position != firstPosition, true);
  });
}
