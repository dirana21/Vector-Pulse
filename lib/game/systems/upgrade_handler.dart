import 'dart:math';
import 'package:vector_pulse/data/synergies/synergy_registry.dart';
import 'package:vector_pulse/domain/models/player.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/domain/models/projectile.dart';
import 'package:vector_pulse/data/upgrades_db.dart';

class UpgradeHandler {
  static List<Upgrade> getChoices(Player player) {
    List<Upgrade> availableUpgrades = List.from(allUpgradesDatabase);
    List<Upgrade> evos = synergyRegistry
        .where((synergy) => synergy.canEvolve(player))
        .map((synergy) => synergy.toUpgrade())
        .toList();

    availableUpgrades.removeWhere((u) {
      if (u.type == UpgradeType.heal && player.health >= player.maxHealth) {
        return true;
      }
      if (u.isWeaponUnlock &&
          player.equippedWeapons.length >= player.maxWeaponSlots) {
        return true;
      }
      if (u.isWeaponUnlock &&
          player.equippedWeapons.contains(u.weaponRequirement)) {
        return true;
      }
      if (u.isWeaponUnlock &&
          player.evolvedBaseWeapons.contains(u.weaponRequirement)) {
        return true;
      }
      if (!u.isWeaponUnlock &&
          u.weaponRequirement != null &&
          !player.equippedWeapons.contains(u.weaponRequirement)) {
        return true;
      }
      if (!u.isWeaponUnlock &&
          u.weaponRequirement != null &&
          player.weaponLevel(u.weaponRequirement!) >= Player.maxWeaponLevel) {
        return true;
      }
      return false;
    });

    List<Upgrade> choices = [];
    if (evos.isNotEmpty) {
      evos.shuffle();
      choices.addAll(evos.take(3));
    }

    if (choices.length < 3) {
      if (player.equippedWeapons.length < player.maxWeaponSlots) {
        List<Upgrade> unlocks = availableUpgrades
            .where((u) => u.isWeaponUnlock)
            .toList();
        List<Upgrade> others = availableUpgrades
            .where((u) => !u.isWeaponUnlock)
            .toList();
        unlocks.shuffle();
        others.shuffle();
        choices.addAll(unlocks.take(1));
        choices.addAll(others.take(3 - choices.length));
      } else {
        availableUpgrades.shuffle();
        choices.addAll(availableUpgrades.take(3 - choices.length));
      }
    }
    choices.shuffle();
    return choices;
  }

  static List<Upgrade> pickChestWeaponUpgrades(
    Player player,
    int count,
    Random random,
  ) {
    final simulatedLevels = Map<WeaponType, int>.from(player.weaponLevels);
    final picked = <Upgrade>[];
    final usedTypes = <UpgradeType>{};

    for (var i = 0; i < count; i++) {
      final available = allUpgradesDatabase.where((upgrade) {
        final weapon = upgrade.weaponRequirement;
        if (weapon == null ||
            upgrade.isWeaponUnlock ||
            upgrade.isEvolution ||
            !player.equippedWeapons.contains(weapon) ||
            player.evolvedBaseWeapons.contains(weapon)) {
          return false;
        }
        return (simulatedLevels[weapon] ?? 0) < Player.maxWeaponLevel;
      }).toList();
      if (available.isEmpty) break;

      final freshTypes = available
          .where((upgrade) => !usedTypes.contains(upgrade.type))
          .toList();
      final pool = freshTypes.isEmpty ? available : freshTypes;
      final upgrade = pool[random.nextInt(pool.length)];
      picked.add(upgrade);
      usedTypes.add(upgrade.type);

      final weapon = upgrade.weaponRequirement!;
      simulatedLevels[weapon] = min(
        Player.maxWeaponLevel,
        (simulatedLevels[weapon] ?? 0) + 1,
      );
    }

    return picked;
  }

  static void apply(
    Upgrade upgrade,
    Player player,
    List<SummonedDrone> drones,
  ) {
    if (upgrade.isWeaponUnlock && upgrade.weaponRequirement != null) {
      player.unlockWeapon(upgrade.weaponRequirement!);
    }

    final synergy = synergyByUpgrade[upgrade.type];
    if (synergy != null) {
      synergy.apply(player, drones);
      return;
    }

    switch (upgrade.type) {
      
      case UpgradeType.moveSpeed:
        player.moveSpeed += 100.0;
        player.hasMoveSpeed = true;
        break;
      case UpgradeType.damageBoost:
        player.damageMult += 0.40;
        player.hasDamageBoost = true;
        break;
      case UpgradeType.magnetRange:
        player.magnetRadius += 120.0;
        player.hasMagnet = true;
        break;
      case UpgradeType.expBoost:
        player.expMultiplier++;
        player.hasExpBoost = true;
        break;
      case UpgradeType.maxHealth:
        player.maxHealth += 50.0;
        player.health += 50.0;
        player.hasMaxHealthPassive = true;
        break;
      case UpgradeType.evasion:
        player.evasionChance += 0.15;
        player.hasEvasionPassive = true;
        break;
      case UpgradeType.heal:
        player.health = min(player.maxHealth, player.health + 50.0);
        break;

      
      case UpgradeType.orbitalUnlock:
        player.orbitalCount = 1;
        break;
      case UpgradeType.plasmaUnlock:
        player.plasmaCount = 1;
        break;
      case UpgradeType.mineUnlock:
        player.mineDropCount = 1;
        break;
      case UpgradeType.laserUnlock:
        player.laserCount = 1;
        break;
      case UpgradeType.shrapnelUnlock:
        player.shrapnelCount = 1;
        break;
      case UpgradeType.auraUnlock:
        player.hasAura = true;
        break;
      case UpgradeType.lightningUnlock:
        player.hasLightning = true;
        break;
      case UpgradeType.boomerangUnlock:
        player.hasBoomerang = true;
        break;
      case UpgradeType.blackHoleUnlock:
        player.hasBlackHole = true;
        break;
      case UpgradeType.flamethrowerUnlock:
        player.hasFlamethrower = true;
        break;
      case UpgradeType.meteorUnlock:
        player.hasMeteor = true;
        break;
      case UpgradeType.railgunUnlock:
        player.hasRailgun = true;
        break;
      case UpgradeType.bounceDiscUnlock:
        player.hasBounceDisc = true;
        break;
      case UpgradeType.spikeTrailUnlock:
        player.hasSpikeTrail = true;
        break;
      case UpgradeType.bladeSweepUnlock:
        player.hasBladeSweep = true;
        break;
      case UpgradeType.droneSummonUnlock:
        player.droneCount = 1;
        break; 
      case UpgradeType.vectorCannonUnlock:
        player.vectorCannonCount = 1;
        break;

      
      case UpgradeType.pulseSpeed:
        player.shootInterval = max(0.15, player.shootInterval * 0.75);
        break;
      case UpgradeType.pulseSize:
        player.pulseSizeMult += 0.6;
        break;
      case UpgradeType.pulseDamage:
        player.pulseDamageMult += 1.0;
        break;
      case UpgradeType.orbitalCount:
        player.orbitalCount++;
        break;
      case UpgradeType.orbitalSpeed:
        player.orbitalSpeed += 1.5;
        break;
      case UpgradeType.orbitalDamage:
        player.orbitalDamageMult += 0.5;
        break;
      case UpgradeType.plasmaCount:
        player.plasmaCount++;
        break;
      case UpgradeType.plasmaSpeed:
        player.plasmaSpeed += 200.0;
        break;
      case UpgradeType.plasmaPierce:
        player.hasPlasmaPierce = true;
        break;

      case UpgradeType.mineCount:
        player.mineDropCount++;
        break;
      case UpgradeType.mineRadius:
        player.mineRadiusMult += 0.5;
        break;
      case UpgradeType.mineDamage:
        player.mineDamageMult += 0.5;
        break; 

      case UpgradeType.laserCount:
        player.laserCount++;
        break;
      case UpgradeType.laserWidth:
        player.laserWidthMult += 0.5;
        break; 
      case UpgradeType.laserDamage:
        player.laserDamageMult += 0.6;
        break; 

      case UpgradeType.shrapnelCount:
        player.shrapnelCount += 2;
        break;
      case UpgradeType.shrapnelCooldown:
        player.shrapnelInterval = max(0.5, player.shrapnelInterval - 0.4);
        break; 
      case UpgradeType.shrapnelDamage:
        player.shrapnelDamageMult += 0.4;
        break;

      case UpgradeType.auraRadius:
        player.auraRadius += 30.0;
        break;
      case UpgradeType.auraTickRate:
        player.auraTickRate = max(0.1, player.auraTickRate - 0.1);
        break;
      case UpgradeType.auraDamage:
        player.auraDamageMult += 0.5;
        break;

      case UpgradeType.lightningChains:
        player.lightningChains += 2;
        break;
      case UpgradeType.lightningCooldown:
        player.lightningInterval = max(0.5, player.lightningInterval - 0.4);
        break;
      case UpgradeType.lightningDamage:
        player.lightningDamageMult += 0.5;
        break;

      case UpgradeType.boomerangCount:
        player.boomerangCount += 1;
        break;
      case UpgradeType.boomerangSpeed:
        player.boomerangSpeedMult += 0.5;
        break;
      case UpgradeType.boomerangDamage:
        player.boomerangDamageMult += 0.5;
        break;

      case UpgradeType.blackHoleRadius:
        player.blackHoleRadiusMult += 0.5;
        break;
      case UpgradeType.blackHoleDuration:
        player.blackHoleDurationMult += 0.5;
        break;
      case UpgradeType.blackHoleCooldown:
        player.blackHoleInterval = max(1.0, player.blackHoleInterval - 0.8);
        break;

      case UpgradeType.flameRange:
        player.flameRangeMult += 0.4;
        break;
      case UpgradeType.flameDuration:
        player.flameDurationMult += 0.5;
        break;
      case UpgradeType.flameDamage:
        player.flameDamageMult += 0.5;
        break;

      case UpgradeType.meteorCount:
        player.meteorCount += 1;
        break;
      case UpgradeType.meteorRadius:
        player.meteorRadiusMult += 0.4;
        break;
      case UpgradeType.meteorDamage:
        player.meteorDamageMult += 0.6;
        break;

      case UpgradeType.railgunWidth:
        player.railgunWidthMult += 0.5;
        break;
      case UpgradeType.railgunCooldown:
        player.railgunInterval = max(0.5, player.railgunInterval - 0.5);
        break;
      case UpgradeType.railgunDamage:
        player.railgunDamageMult += 0.6;
        break;

      case UpgradeType.discBounces:
        player.discBounces += 3;
        break;
      case UpgradeType.discSpeed:
        player.discSpeedMult += 0.3;
        break;
      case UpgradeType.discDamage:
        player.discDamageMult += 0.5;
        break;

      case UpgradeType.spikeDropRate:
        player.spikeInterval = max(0.1, player.spikeInterval - 0.1);
        break;
      case UpgradeType.spikeRadius:
        player.spikeRadiusMult += 0.5;
        break;
      case UpgradeType.spikeDamage:
        player.spikeDamageMult += 0.5;
        break;

      case UpgradeType.bladeSpeed:
        player.bladeSpeedMult += 0.4;
        break;
      case UpgradeType.bladeRange:
        player.bladeRangeMult += 0.3;
        break;
      case UpgradeType.bladeDamage:
        player.bladeDamageMult += 0.5;
        break;

      case UpgradeType.droneCount:
        player.droneCount++;
        break; 
      case UpgradeType.droneFireRate:
        player.droneFireRateMult += 0.4;
        break;
      case UpgradeType.droneDamage:
        player.droneDamageMult += 0.5;
        break;
      case UpgradeType.vectorCannonCount:
        player.vectorCannonCount++;
        break;
      case UpgradeType.vectorCannonCooldown:
        player.vectorCannonInterval = max(
          0.35,
          player.vectorCannonInterval - 0.16,
        );
        break;
      case UpgradeType.vectorCannonDamage:
        player.vectorCannonDamageMult += 0.55;
        break;

      default:
        break;
    }

    if (_isPersistentPassive(upgrade.type)) {
      player.addPassiveLevel(upgrade.type);
    }
    if (!upgrade.isWeaponUnlock && upgrade.weaponRequirement != null) {
      player.levelUpWeapon(upgrade.weaponRequirement!);
    }
  }

  static bool _isPersistentPassive(UpgradeType type) {
    return {
      UpgradeType.moveSpeed,
      UpgradeType.maxHealth,
      UpgradeType.magnetRange,
      UpgradeType.expBoost,
      UpgradeType.damageBoost,
      UpgradeType.evasion,
    }.contains(type);
  }
}
