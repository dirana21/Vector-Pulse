import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/systems.dart';

void main() {
  test('resonance boss spawns nodes, scissors, and bpm shockwaves', () {
    final map = gameMaps.firstWhere((map) => map.id == 7);
    final engine = GameEngine(
      selectedCharacter: gameCharacters.first,
      selectedMap: map,
    );
    engine.screenSize = const Size(1080, 1920);
    engine.player.position = Offset.zero;
    engine.player.maxHealth = 900.0;
    engine.player.health = 900.0;
    engine.targetPos = const Offset(180, -40);
    engine.boss = Boss(
      position: const Offset(320, -80),
      maxHealth: 100000,
      archetype: BossArchetype.resonance,
    );

    void tick(double seconds) {
      const dt = 1 / 60.0;
      final frames = (seconds / dt).ceil();
      for (var i = 0; i < frames; i++) {
        BossSystem.update(engine, dt);
      }
    }

    tick(2.25);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.sentinel);
    expect(engine.boss!.resonanceLearningStrength > 0, true);
    expect(engine.boss!.resonanceChladniPlates.isNotEmpty, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.5;
    tick(2.8);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.fracture);
    expect(engine.boss!.attackSequence > 0, true);

    engine.player.position = engine.boss!.position + const Offset(80, 0);
    engine.targetPos = engine.player.position;
    engine.boss!.health = engine.boss!.maxHealth * 0.3;
    tick(3.0);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.overload);
    expect(engine.boss!.resonanceBarrierRadius > 0, true);
    expect(engine.boss!.resonanceShockwaves.isNotEmpty, true);
  });
}
