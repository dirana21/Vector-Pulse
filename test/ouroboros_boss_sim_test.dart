import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/systems.dart';

void main() {
  test('ouroboros boss phases stay playable and expose the DPS break', () {
    final map = gameMaps.firstWhere((map) => map.id == 4);
    final engine = GameEngine(
      selectedCharacter: gameCharacters.first,
      selectedMap: map,
    );
    engine.screenSize = const Size(1080, 1920);
    engine.player.position = Offset.zero;
    engine.targetPos = engine.player.position;
    engine.boss = Boss(
      position: const Offset(360, 0),
      maxHealth: 100000,
      archetype: BossArchetype.ouroboros,
    );

    void tick(double seconds) {
      const dt = 1 / 60.0;
      final frames = (seconds / dt).ceil();
      for (var i = 0; i < frames; i++) {
        BossSystem.update(engine, dt);
      }
    }

    tick(4.5);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.sentinel);
    expect(engine.boss!.ouroborosMines.isNotEmpty, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.5;
    tick(3.2);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.fracture);
    expect(engine.boss!.ouroborosWhipTimer >= 0, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.3;
    tick(3.0);
    expect(engine.isGameOver, false);
    expect(engine.boss!.phase, BossPhase.overload);
    expect(engine.boss!.ouroborosCircleTimer > 0, true);
    expect(engine.boss!.ouroborosCircleRequiredDamage > 0, true);

    engine.debugDamageBossPercent(0.05);
    tick(0.2);
    expect(engine.boss!.ouroborosCircleTimer, 0);
    expect(engine.boss!.ouroborosCircleCooldown > 0, true);
    expect(engine.boss!.vulnerabilityTimer > 0, true);
  });
}
