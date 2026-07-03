import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/data/upgrades_db.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/player.dart';
import 'package:vector_pulse/domain/models/projectile.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/systems.dart';
import 'package:vector_pulse/game/systems/upgrade_handler.dart';
import 'package:vector_pulse/game/systems/weapon_loadout.dart';
import 'package:vector_pulse/presentation/rendering/weapons/spike_trail_render.dart';

void main() {
  test('every database upgrade has a real gameplay effect', () {
    for (final upgrade in allUpgradesDatabase) {
      final player = _preparedPlayer(upgrade);
      final requiredWeapon = upgrade.weaponRequirement;
      final beforeEffect = _effectSignature(player);
      final beforeLevel =
          requiredWeapon == null ? null : player.weaponLevel(requiredWeapon);

      UpgradeHandler.apply(upgrade, player, <SummonedDrone>[]);

      if (upgrade.isWeaponUnlock && requiredWeapon != null) {
        expect(
          player.equippedWeapons,
          contains(requiredWeapon),
          reason: '${upgrade.type.name} did not equip its weapon',
        );
        expect(
          player.weaponLevel(requiredWeapon),
          1,
          reason: '${upgrade.type.name} did not initialize weapon level',
        );
      } else {
        expect(
          _effectSignature(player),
          isNot(beforeEffect),
          reason: '${upgrade.type.name} changed only bookkeeping or nothing',
        );
      }

      if (!upgrade.isWeaponUnlock && requiredWeapon != null) {
        expect(
          player.weaponLevel(requiredWeapon),
          beforeLevel! + 1,
          reason: '${upgrade.type.name} did not increase weapon level',
        );
      }
    }
  });

  test('spike radius upgrade expands hit zone and visual size', () {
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
    WeaponLoadout.equipOnly(engine.player, WeaponType.spikeTrail);
    engine.player.spikeTimer = 0.0;
    engine.spikes.add(SpikeObj(position: Offset.zero));
    engine.enemies = [
      Enemy(
        position: const Offset(34, 0),
        size: 20,
        speed: 0,
        type: EnemyType.standard,
        maxHealth: 1000,
        damage: 0,
      ),
    ];

    WeaponSystem.update(engine, 0.1);
    expect(engine.enemies.single.health, 1000);

    final radiusUpgrade = allUpgradesDatabase.singleWhere(
      (upgrade) => upgrade.type == UpgradeType.spikeRadius,
    );
    final oldVisualScale = SpikeTrailRender.visualScale(
      evolved: false,
      radiusScale: engine.player.spikeRadiusMult,
    );
    UpgradeHandler.apply(radiusUpgrade, engine.player, <SummonedDrone>[]);
    final newVisualScale = SpikeTrailRender.visualScale(
      evolved: false,
      radiusScale: engine.player.spikeRadiusMult,
    );

    WeaponSystem.update(engine, 0.1);

    expect(engine.enemies.single.health, lessThan(1000));
    expect(newVisualScale, greaterThan(oldVisualScale));
  });
}

Player _preparedPlayer(Upgrade upgrade) {
  final player = Player(position: Offset.zero)..health = 40.0;
  final requiredWeapon = upgrade.weaponRequirement;
  if (requiredWeapon != null && !upgrade.isWeaponUnlock) {
    player.unlockWeapon(requiredWeapon);
  }
  return player;
}

String _effectSignature(Player player) {
  return [
    player.maxHealth,
    player.health,
    player.moveSpeed,
    player.damageMult,
    player.magnetRadius,
    player.expMultiplier,
    player.evasionChance,
    player.hasMoveSpeed,
    player.hasDamageBoost,
    player.hasMagnet,
    player.hasExpBoost,
    player.hasMaxHealthPassive,
    player.hasEvasionPassive,
    player.shootInterval,
    player.pulseSizeMult,
    player.pulseDamageMult,
    player.orbitalCount,
    player.orbitalSpeed,
    player.orbitalDamageMult,
    player.plasmaCount,
    player.plasmaSpeed,
    player.hasPlasmaPierce,
    player.mineDropCount,
    player.mineRadiusMult,
    player.mineDamageMult,
    player.laserCount,
    player.laserWidthMult,
    player.laserDamageMult,
    player.shrapnelCount,
    player.shrapnelInterval,
    player.shrapnelDamageMult,
    player.hasAura,
    player.auraRadius,
    player.auraTickRate,
    player.auraDamageMult,
    player.hasLightning,
    player.lightningChains,
    player.lightningInterval,
    player.lightningDamageMult,
    player.hasBoomerang,
    player.boomerangCount,
    player.boomerangSpeedMult,
    player.boomerangDamageMult,
    player.hasBlackHole,
    player.blackHoleRadiusMult,
    player.blackHoleDurationMult,
    player.blackHoleInterval,
    player.hasFlamethrower,
    player.flameRangeMult,
    player.flameDurationMult,
    player.flameDamageMult,
    player.hasMeteor,
    player.meteorCount,
    player.meteorRadiusMult,
    player.meteorDamageMult,
    player.hasRailgun,
    player.railgunWidthMult,
    player.railgunInterval,
    player.railgunDamageMult,
    player.hasBounceDisc,
    player.discBounces,
    player.discSpeedMult,
    player.discDamageMult,
    player.hasSpikeTrail,
    player.spikeInterval,
    player.spikeRadiusMult,
    player.spikeDamageMult,
    player.hasBladeSweep,
    player.bladeSpeedMult,
    player.bladeRangeMult,
    player.bladeDamageMult,
    player.droneCount,
    player.droneFireRateMult,
    player.droneDamageMult,
    player.vectorCannonCount,
    player.vectorCannonInterval,
    player.vectorCannonDamageMult,
    player.hasSuperPulse,
    player.hasPlasmaSaw,
    player.hasQuantumRockets,
    player.hasVoidMines,
    player.hasHyperLaser,
    player.hasFlakCannon,
    player.hasZeroAura,
    player.hasTeslaStorm,
    player.hasChronosBlades,
    player.hasSupernovaCollapse,
    player.hasHellfireJet,
    player.hasStarfall,
    player.hasDoomsdayRailgun,
    player.hasGlitchDisc,
    player.hasObsidianSpikes,
    player.hasPhantomReaper,
    player.hasCarrierCore,
    player.hasVectorLance,
  ].join('|');
}
