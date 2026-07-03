import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/presentation/rendering/entity_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(EntityPainter.clearEnemyModelCache);

  test('enemy model cache reuses identical visual frames', () {
    final engine = GameEngine(
      selectedCharacter: gameCharacters.first,
      selectedMap: gameMaps.first,
    );
    engine.enemies = [
      Enemy(
        position: const Offset(80, 0),
        size: 27,
        speed: 0,
        type: EnemyType.standard,
        mapId: 1,
        maxHealth: 10,
        damage: 1,
        visualSeed: 0.1,
      )..stateTimer = 0.2,
      Enemy(
        position: const Offset(120, 0),
        size: 27,
        speed: 0,
        type: EnemyType.standard,
        mapId: 1,
        maxHealth: 10,
        damage: 1,
        visualSeed: 0.1,
      )..stateTimer = 0.2,
    ];

    _paintEntities(engine);
    expect(EntityPainter.debugEnemyModelCacheSize, 1);

    _paintEntities(engine);
    expect(EntityPainter.debugEnemyModelCacheSize, 1);
  });

  test('enemy model cache can be warmed for a map before gameplay', () {
    EntityPainter.warmEnemyModelCacheForMap(1);

    final expectedFrames =
        EnemyType.values.length * 24 + 2 * 24; 
    expect(EntityPainter.debugEnemyModelCacheSize, expectedFrames);
  });

  test('enemy painter skips model work outside the camera', () {
    final engine = GameEngine(
      selectedCharacter: gameCharacters.first,
      selectedMap: gameMaps.first,
    )..screenSize = const Size(320, 568);
    engine.player.position = Offset.zero;
    engine.enemies = [
      Enemy(
        position: const Offset(20, 0),
        size: 27,
        speed: 0,
        type: EnemyType.standard,
        mapId: 1,
        maxHealth: 10,
        damage: 1,
      ),
      Enemy(
        position: const Offset(12000, 12000),
        size: 52,
        speed: 0,
        type: EnemyType.tank,
        mapId: 1,
        maxHealth: 10,
        damage: 1,
      ),
    ];

    _paintEntities(engine);

    expect(EntityPainter.debugEnemyModelCacheSize, 1);
  });
}

void _paintEntities(GameEngine engine) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  EntityPainter.paint(canvas, engine);
  recorder.endRecording().dispose();
}
