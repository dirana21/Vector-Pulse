import 'package:vector_pulse/domain/models/player.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

class WeaponLoadout {
  static void equipOnly(Player player, WeaponType type) {
    _resetWeaponState(player);
    player.equippedWeapons
      ..clear()
      ..add(type);
    player.weaponLevels
      ..clear()
      ..[type] = 1;
    _enable(player, type);
    _primeTimers(player);
  }

  static void _resetWeaponState(Player player) {
    player
      ..shootInterval = double.infinity
      ..shrapnelCount = 0
      ..orbitalCount = 0
      ..plasmaCount = 0
      ..mineDropCount = 0
      ..laserCount = 0
      ..droneCount = 0
      ..vectorCannonCount = 0
      ..hasAura = false
      ..hasLightning = false
      ..hasBoomerang = false
      ..hasBlackHole = false
      ..hasFlamethrower = false
      ..hasMeteor = false
      ..hasRailgun = false
      ..hasBounceDisc = false
      ..hasSpikeTrail = false
      ..hasBladeSweep = false
      ..hasSuperPulse = false
      ..hasPlasmaSaw = false
      ..hasQuantumRockets = false
      ..hasVoidMines = false
      ..hasHyperLaser = false
      ..hasFlakCannon = false
      ..hasZeroAura = false
      ..hasTeslaStorm = false
      ..hasChronosBlades = false
      ..hasSupernovaCollapse = false
      ..hasHellfireJet = false
      ..hasStarfall = false
      ..hasDoomsdayRailgun = false
      ..hasGlitchDisc = false
      ..hasObsidianSpikes = false
      ..hasPhantomReaper = false
      ..hasCarrierCore = false;
    player.hasVectorLance = false;
  }

  static void _enable(Player player, WeaponType type) {
    switch (type) {
      case WeaponType.pulse:
        player.shootInterval = 1.2;
      case WeaponType.orbital:
        player.orbitalCount = 1;
      case WeaponType.plasma:
        player.plasmaCount = 1;
      case WeaponType.mine:
        player.mineDropCount = 1;
      case WeaponType.laser:
        player.laserCount = 1;
      case WeaponType.shrapnel:
        player.shrapnelCount = 1;
      case WeaponType.aura:
        player.hasAura = true;
      case WeaponType.lightning:
        player.hasLightning = true;
      case WeaponType.boomerang:
        player.hasBoomerang = true;
      case WeaponType.blackHole:
        player.hasBlackHole = true;
      case WeaponType.flamethrower:
        player.hasFlamethrower = true;
      case WeaponType.meteor:
        player.hasMeteor = true;
      case WeaponType.railgun:
        player.hasRailgun = true;
      case WeaponType.bounceDisc:
        player.hasBounceDisc = true;
      case WeaponType.spikeTrail:
        player.hasSpikeTrail = true;
      case WeaponType.bladeSweep:
        player.hasBladeSweep = true;
      case WeaponType.droneSummon:
        player.droneCount = 1;
      case WeaponType.vectorCannon:
        player.vectorCannonCount = 1;
      case WeaponType.superPulse:
        player
          ..hasSuperPulse = true
          ..shootInterval = 1.2;
      case WeaponType.plasmaSaw:
        player.hasPlasmaSaw = true;
      case WeaponType.quantumRockets:
        player.hasQuantumRockets = true;
      case WeaponType.voidMines:
        player.hasVoidMines = true;
      case WeaponType.hyperLaser:
        player.hasHyperLaser = true;
      case WeaponType.flakCannon:
        player.hasFlakCannon = true;
      case WeaponType.zeroAura:
        player.hasZeroAura = true;
      case WeaponType.teslaStorm:
        player.hasTeslaStorm = true;
      case WeaponType.chronosBlades:
        player.hasChronosBlades = true;
      case WeaponType.supernovaCollapse:
        player.hasSupernovaCollapse = true;
      case WeaponType.hellfireJet:
        player.hasHellfireJet = true;
      case WeaponType.starfall:
        player.hasStarfall = true;
      case WeaponType.doomsdayRailgun:
        player.hasDoomsdayRailgun = true;
      case WeaponType.glitchDisc:
        player.hasGlitchDisc = true;
      case WeaponType.obsidianSpikes:
        player.hasObsidianSpikes = true;
      case WeaponType.phantomReaper:
        player.hasPhantomReaper = true;
      case WeaponType.carrierCore:
        player.hasCarrierCore = true;
      case WeaponType.vectorLance:
        player.hasVectorLance = true;
    }
  }

  static void _primeTimers(Player player) {
    player
      ..plasmaTimer = 10
      ..mineTimer = 10
      ..laserTimer = 10
      ..shrapnelTimer = 10
      ..lightningTimer = 10
      ..boomerangTimer = 10
      ..blackHoleTimer = 10
      ..meteorTimer = 10
      ..railgunTimer = 10
      ..discTimer = 10
      ..spikeTimer = 10;
    player.vectorCannonTimer = 10;
  }
}
