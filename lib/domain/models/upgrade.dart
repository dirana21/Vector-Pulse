import 'package:flutter/material.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

enum UpgradeType {
  
  moveSpeed,
  heal,
  maxHealth,
  magnetRange,
  expBoost,
  damageBoost,
  evasion,

  
  orbitalUnlock,
  plasmaUnlock,
  mineUnlock,
  laserUnlock,
  shrapnelUnlock,
  auraUnlock,
  lightningUnlock,
  boomerangUnlock,
  blackHoleUnlock,
  flamethrowerUnlock,
  meteorUnlock,
  railgunUnlock,
  bounceDiscUnlock,
  spikeTrailUnlock,
  bladeSweepUnlock,
  droneSummonUnlock,
  vectorCannonUnlock,

  
  pulseSpeed,
  pulseSize,
  pulseDamage,
  orbitalCount,
  orbitalSpeed,
  orbitalDamage,
  plasmaCount,
  plasmaSpeed,
  plasmaPierce,
  mineCount,
  mineRadius,
  mineDamage,
  laserCount,
  laserWidth,
  laserDamage,
  shrapnelCount,
  shrapnelCooldown,
  shrapnelDamage,
  auraRadius,
  auraTickRate,
  auraDamage,
  lightningChains,
  lightningCooldown,
  lightningDamage,
  boomerangCount,
  boomerangSpeed,
  boomerangDamage,
  blackHoleRadius,
  blackHoleDuration,
  blackHoleCooldown,
  flameRange,
  flameDuration,
  flameDamage,
  meteorCount,
  meteorRadius,
  meteorDamage,
  railgunCooldown,
  railgunWidth,
  railgunDamage,
  discBounces,
  discSpeed,
  discDamage,
  spikeDropRate,
  spikeRadius,
  spikeDamage,
  bladeSpeed,
  bladeRange,
  bladeDamage,
  droneCount,
  droneFireRate,
  droneDamage,
  vectorCannonCount,
  vectorCannonCooldown,
  vectorCannonDamage,

  
  evoSuperPulse,
  evoPlasmaSaw,
  evoQuantumRockets,
  evoVoidMines,
  evoHyperLaser,
  evoFlakCannon,
  evoZeroAura,
  evoTeslaStorm,
  evoChronosBlades,
  evoSupernovaCollapse,
  evoHellfireJet,
  evoStarfall,
  evoDoomsdayRailgun,
  evoGlitchDisc,
  evoObsidianSpikes,
  evoPhantomReaper,
  evoCarrierCore,
  evoVectorLance,
}

class Upgrade {
  final UpgradeType type;
  final String title;
  final String description;
  final Color color;
  final IconData icon;
  final bool isWeaponUnlock;
  final WeaponType? weaponRequirement;
  final bool isEvolution;

  Upgrade({
    required this.type,
    required this.title,
    required this.description,
    required this.color,
    required this.icon,
    this.isWeaponUnlock = false,
    this.weaponRequirement,
    this.isEvolution = false,
  });
}
