import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/systems.dart';

void main() {
  test('koch boss fires cold beams, saws into ice patches, and storms', () {
    final map = gameMaps.firstWhere((map) => map.id == 9);
    final engine = GameEngine(
      selectedCharacter: gameCharacters.first,
      selectedMap: map,
    );
    engine.screenSize = const Size(1080, 1920);
    engine.player.position = Offset.zero;
    engine.player.maxHealth = 1200.0;
    engine.player.health = 1200.0;
    engine.targetPos = const Offset(220, -80);
    engine.boss = Boss(
      position: const Offset(340, -90),
      maxHealth: 100000,
      archetype: BossArchetype.kochFractal,
    );

    void tick(double seconds) {
      const dt = 1 / 60.0;
      final frames = (seconds / dt).ceil();
      for (var i = 0; i < frames; i++) {
        BossSystem.update(engine, dt);
      }
    }

    tick(1.55);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.sentinel);
    expect(engine.boss!.kochLearningStrength > 0, true);
    expect(engine.boss!.kochColdBeams.isNotEmpty, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.5;
    tick(2.55);
    engine.boss!.position = engine.player.position + const Offset(70, 0);
    engine.boss!.contactCooldown = 0.0;
    tick(0.25);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.fracture);
    expect(engine.boss!.kochIcePatches.isNotEmpty, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.3;
    tick(2.65);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.overload);
    expect(engine.boss!.kochShards.length >= 165, true);
    tick(3.7);
    expect(engine.boss!.kochAvalanches.isNotEmpty, true);
  });
}
