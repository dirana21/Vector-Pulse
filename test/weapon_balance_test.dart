import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/data/synergies/synergy_registry.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/systems.dart';
import 'package:vector_pulse/game/systems/weapon_loadout.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

void main() {
  test('every weapon deals measurable damage in its intended scenario', () {
    for (final weapon in WeaponType.values) {
      final dps = _measureCrowdDps(weapon);
      expect(
        dps > 4,
        true,
        reason: '${weapon.name} produced only ${dps.toStringAsFixed(1)} DPS',
      );
    }
  });

  test('every evolution is stronger but remains inside the balance corridor', () {
    for (final synergy in synergyRegistry) {
      final baseDps = _measureCrowdDps(synergy.baseWeapon);
      final evolvedDps = _measureCrowdDps(synergy.evolvedWeapon);
      final ratio = evolvedDps / baseDps;

      expect(
        ratio >= 1.15,
        true,
        reason:
            '${synergy.name} is not profitable: '
            '${baseDps.toStringAsFixed(1)} -> ${evolvedDps.toStringAsFixed(1)}',
      );
      expect(
        ratio <= 8,
        true,
        reason:
            '${synergy.name} is overtuned: '
            '${baseDps.toStringAsFixed(1)} -> ${evolvedDps.toStringAsFixed(1)}',
      );
    }
  });

  test('synergy registry covers every evolved weapon exactly once', () {
    expect(synergyRegistry.length, 18);
    expect(synergyByEvolvedWeapon.length, synergyRegistry.length);
    expect(synergyByBaseWeapon.length, synergyRegistry.length);
    expect(synergyByUpgrade.length, synergyRegistry.length);
  });
}

double _measureCrowdDps(WeaponType weapon) {
  WeaponSystem.setRandomSeedForTesting(1700 + weapon.index);
  final engine = GameEngine(selectedCharacter: gameCharacters.first)
    ..screenSize = const Size(420, 800)
    ..merchant = null
    ..currentSpawnInterval = double.infinity;
  engine
    ..obstacles.clear()
    ..crystalDrops.clear()
    ..goldDrops.clear()
    ..expDrops.clear()
    ..powerUps.clear();

  WeaponLoadout.equipOnly(engine.player, weapon);
  engine.enemies = _targetsFor(weapon);

  const duration = 18.0;
  const dt = 0.02;
  var totalDamage = 0.0;
  for (var elapsed = 0.0; elapsed < duration; elapsed += dt) {
    final before = engine.enemies.fold<double>(
      0,
      (sum, enemy) => sum + enemy.health,
    );
    engine.totalGameTime += dt;
    engine.player.update(dt);
    WeaponSystem.update(engine, dt);
    final after = engine.enemies.fold<double>(
      0,
      (sum, enemy) => sum + enemy.health,
    );
    totalDamage += before - after;
  }
  return totalDamage / duration;
}

List<Enemy> _targetsFor(WeaponType weapon) {
  final closeRange = {
    WeaponType.orbital,
    WeaponType.plasmaSaw,
    WeaponType.aura,
    WeaponType.zeroAura,
    WeaponType.bladeSweep,
    WeaponType.phantomReaper,
    WeaponType.mine,
    WeaponType.voidMines,
    WeaponType.spikeTrail,
    WeaponType.obsidianSpikes,
  }.contains(weapon);

  final positions = closeRange
      ? const [
          Offset(0, 0),
          Offset(48, 0),
          Offset(-48, 0),
          Offset(0, 62),
          Offset(0, -62),
          Offset(105, 0),
        ]
      : const [
          Offset(75, 0),
          Offset(115, 0),
          Offset(95, 55),
          Offset(95, -55),
          Offset(-85, 20),
          Offset(-100, -45),
          Offset(30, 105),
          Offset(-25, -110),
        ];

  return positions
      .map(
        (position) => Enemy(
          position: position,
          size: 28,
          speed: 0,
          type: EnemyType.standard,
          maxHealth: 1000000000,
          damage: 0,
        ),
      )
      .toList();
}
