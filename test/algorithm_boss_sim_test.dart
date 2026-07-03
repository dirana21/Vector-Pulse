import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/systems.dart';

void main() {
  test('algorithm boss keeps white QR tiles safe and rewards maze escape', () {
    final map = gameMaps.firstWhere((map) => map.id == 8);
    final engine = GameEngine(
      selectedCharacter: gameCharacters.first,
      selectedMap: map,
    );
    engine.screenSize = const Size(1080, 1920);
    engine.player.position = Offset.zero;
    engine.player.maxHealth = 900.0;
    engine.player.health = 900.0;
    engine.targetPos = const Offset(120, 20);
    engine.boss = Boss(
      position: const Offset(360, -120),
      maxHealth: 100000,
      archetype: BossArchetype.algorithm,
    );

    void tick(double seconds) {
      const dt = 1 / 60.0;
      final frames = (seconds / dt).ceil();
      for (var i = 0; i < frames; i++) {
        BossSystem.update(engine, dt);
      }
    }

    engine.boss!.health = engine.boss!.maxHealth * 0.5;
    engine.boss!.previousPhase = BossPhase.fracture;
    tick(1.0);
    expect(engine.boss!.phase, BossPhase.fracture);
    expect(engine.boss!.algorithmQrTiles.isNotEmpty, true);

    final whiteTile = engine.boss!.algorithmQrTiles.firstWhere(
      (tile) => !tile.dark,
    );
    final darkTile = engine.boss!.algorithmQrTiles.firstWhere(
      (tile) => tile.dark,
    );

    for (final tile in engine.boss!.algorithmQrTiles) {
      tile.timer = 0.0;
      tile.hasHit = false;
    }
    engine.player.health = 900.0;
    engine.player.position = whiteTile.center;
    whiteTile.timer = whiteTile.delay + 2.02;
    BossSystem.update(engine, 1 / 60.0);
    expect(engine.player.health, 900.0);

    for (final tile in engine.boss!.algorithmQrTiles) {
      tile.timer = 0.0;
      tile.hasHit = false;
    }
    engine.player.position = darkTile.center;
    darkTile.timer = darkTile.delay + 1.12;
    BossSystem.update(engine, 1 / 60.0);
    expect(engine.player.health < 900.0, true);

    engine.boss!.health = engine.boss!.maxHealth * 0.3;
    engine.boss!.previousPhase = BossPhase.overload;
    engine.player.health = 900.0;
    engine.player.position = Offset.zero;
    engine.targetPos = engine.player.position;
    tick(0.2);
    expect(engine.boss!.phase, BossPhase.overload);
    expect(engine.boss!.algorithmMazeWalls.length > 400, true);
    final firstWallLength =
        (engine.boss!.algorithmMazeWalls.first.end -
                engine.boss!.algorithmMazeWalls.first.start)
            .distance;
    expect(firstWallLength, greaterThanOrEqualTo(270.0));

    final beforeEscape = engine.boss!.health;
    engine.player.position = engine.boss!.algorithmMazeExit;
    BossSystem.update(engine, 1 / 60.0);
    expect(engine.boss!.health, beforeEscape - engine.boss!.maxHealth * 0.10);
    expect(engine.boss!.algorithmMazeWalls.isEmpty, true);
  });
}
