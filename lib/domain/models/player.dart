import 'package:flutter/material.dart';
import 'dart:math';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

class TrailPoint {
  final Offset position;
  double life;
  TrailPoint(this.position, this.life);
}

class Player {
  static const int maxWeaponLevel = 10;

  Offset position;
  double breath = 0.0;
  List<TrailPoint> trail = [];
  double maxHealth = 100.0;
  late double health;
  double invulnerabilityTimer = 0.0;
  int level = 1;
  int exp = 0;
  int expToNextLevel = 5;
  double sectorExpMultiplier = 1.0;
  double expRemainder = 0.0;

  int gold = 0;
  int crystals = 0;

  final int maxWeaponSlots = 8;
  List<WeaponType> equippedWeapons = [WeaponType.pulse];
  List<String> discoveredSynergies = [];
  List<WeaponType> evolvedBaseWeapons = [];
  final Map<WeaponType, int> weaponLevels = {WeaponType.pulse: 1};
  final Map<UpgradeType, int> passiveLevels = {};

  
  double mineDamageMult = 1.0;
  double laserDamageMult = 1.0;
  double shrapnelDamageMult = 1.0;
  double auraDamageMult = 1.0;
  double lightningDamageMult = 1.0;
  double boomerangDamageMult = 1.0;
  double blackHoleDamageMult = 1.0;
  double flameDamageMult = 1.0;
  double meteorDamageMult = 1.0;
  double railgunDamageMult = 1.0;
  double discDamageMult = 1.0;
  double spikeDamageMult = 1.0;
  double bladeDamageMult = 1.0;
  double droneDamageMult = 1.0;
  double vectorCannonDamageMult = 1.0;

  
  double shrapnelInterval = 2.0;
  double lightningInterval = 2.0;
  double blackHoleInterval = 4.0;
  double railgunInterval = 2.5;
  double auraTickRate = 0.5; 
  double spikeInterval = 0.4; 

  
  double laserWidthMult = 1.0;
  int lightningChains = 3;
  int boomerangCount = 1;
  double boomerangSpeedMult = 1.0;
  double blackHoleRadiusMult = 1.0; 
  double blackHoleDurationMult = 1.0;
  double flameRangeMult = 1.0;
  double flameDurationMult = 1.0;
  int meteorCount = 1;
  double meteorRadiusMult = 1.0; 
  double railgunWidthMult = 1.0;
  int discBounces = 5;
  double discSpeedMult = 1.0;
  double spikeRadiusMult = 1.0;
  double bladeSpeedMult = 1.0;
  double bladeRangeMult = 1.0;
  double droneFireRateMult = 1.0;
  int vectorCannonCount = 0;
  double vectorCannonInterval = 1.15;
  double vectorCannonTimer = 0.0;

  bool hasMoveSpeed = false;
  bool hasDamageBoost = false;
  bool hasMagnet = false;
  bool hasExpBoost = false;
  bool hasMaxHealthPassive = false;
  bool hasEvasionPassive = false;

  double damageMult = 1.0;
  double moveSpeed = 300.0;
  double magnetRadius = 150.0;
  int expMultiplier = 1;
  bool hasVampirism = false;
  double enemySpeedMult = 1.0;
  double evasionChance = 0.0;
  double damageReduction = 0.0;
  double flatDamageReduction = 0.0;
  double regenPerSecond = 0.0;
  double lowHealthRegenPerSecond = 0.0;
  double projectileSpeedMult = 1.0;
  double allWeaponCooldownMult = 1.0;
  double critChance = 0.0;
  double critDamageMult = 1.5;
  double closeRangeDamageMult = 1.0;
  double eliteBossDamageMult = 1.0;
  double energyShield = 0.0;
  double maxEnergyShield = 0.0;
  double energyShieldRegenPerSecond = 0.0;
  double timeSinceDamage = 0.0;
  bool deathSaveAvailable = false;
  String heroTalentPrefix = '';
  Set<String> heroTalents = {};

  
  
  int activeSkillLevel = 1;
  double activeSkillCooldown = 0.0;
  double activeSkillPowerMult = 1.0;
  double activeSkillDurationMult = 1.0;
  double activeSkillCooldownMult = 1.0;
  double activeSkillCooldownRefundOnKill = 0.0;

  double talentShockwaveInterval = 0.0;
  double talentShockwaveTimer = 0.0;
  double talentShockwaveRadius = 0.0;
  double talentBossDamageMult = 1.0;
  double talentEmergencyShieldDuration = 0.0;
  double talentEmergencyShieldCooldown = 0.0;
  double talentEmergencyShieldTimer = 0.0;

  bool hasTalent(String branch, int tier) =>
      heroTalentPrefix.isNotEmpty &&
      heroTalents.contains('${heroTalentPrefix}_${branch}_$tier');

  bool hasTalentId(String id) => heroTalents.contains(id);

  
  double shootInterval = 1.2;
  double pulseSizeMult = 1.0;
  double pulseDamageMult = 1.0;
  int orbitalCount = 0;
  double orbitalSpeed = 3.0;
  double orbitalRadius = 60.0;
  double orbitalDamageMult = 1.0;
  int plasmaCount = 0;
  double plasmaSpeed = 500.0;
  double plasmaTimer = 0.0;
  double plasmaInterval = 1.0;
  bool hasPlasmaPierce = false;
  int mineDropCount = 0;
  double mineTimer = 0.0;
  double mineInterval = 2.0;
  double mineRadiusMult = 1.0;
  double mineLife = 8.0;
  int laserCount = 0;
  double laserTimer = 0.0;
  double laserInterval = 1.5;
  int shrapnelCount = 0;
  double shrapnelTimer = 0.0;
  bool hasAura = false;
  double auraRadius = 80.0;
  double auraTimer = 0.0;
  bool hasLightning = false;
  double lightningTimer = 0.0;
  bool hasBoomerang = false;
  double boomerangTimer = 0.0;
  double boomerangInterval = 1.5;
  bool hasBlackHole = false;
  double blackHoleTimer = 0.0;
  bool hasFlamethrower = false;
  double flameTimer = 0.0;
  double flameTick = 0.0;
  double flameAngle = 0.0;
  bool hasMeteor = false;
  double meteorTimer = 0.0;
  double meteorInterval = 3.0;
  bool hasRailgun = false;
  double railgunTimer = 0.0;
  bool hasBounceDisc = false;
  double discTimer = 0.0;
  bool hasSpikeTrail = false;
  double spikeTimer = 0.0;
  bool hasBladeSweep = false;
  double bladeTimer = 0.0;
  double bladeAngle = 0.0;
  double orbitalAngle = 0.0;
  int droneCount = 0;
  double droneTimer = 0.0;

  
  bool hasSuperPulse = false;
  bool hasPlasmaSaw = false;
  bool hasQuantumRockets = false;
  bool hasVoidMines = false;
  bool hasHyperLaser = false;
  bool hasFlakCannon = false;
  bool hasZeroAura = false;
  bool hasTeslaStorm = false;
  bool hasChronosBlades = false;
  bool hasSupernovaCollapse = false;
  bool hasHellfireJet = false;
  bool hasStarfall = false;
  bool hasDoomsdayRailgun = false;
  bool hasGlitchDisc = false;
  bool hasObsidianSpikes = false;
  bool hasPhantomReaper = false;
  bool hasCarrierCore = false;
  bool hasVectorLance = false;

  Player({required this.position}) {
    health = maxHealth;
  }

  int weaponLevel(WeaponType type) => weaponLevels[type] ?? 0;

  void unlockWeapon(WeaponType type) {
    if (!equippedWeapons.contains(type)) equippedWeapons.add(type);
    weaponLevels.putIfAbsent(type, () => 1);
  }

  void levelUpWeapon(WeaponType type) {
    final current = weaponLevel(type);
    if (current > 0 && current < maxWeaponLevel) {
      weaponLevels[type] = current + 1;
    }
  }

  void addPassiveLevel(UpgradeType type) {
    passiveLevels[type] = (passiveLevels[type] ?? 0) + 1;
  }

  void takeDamage(double amount) {
    if (invulnerabilityTimer <= 0) {
      if (evasionChance > 0 && Random().nextDouble() < evasionChance) return;
      timeSinceDamage = 0.0;
      var incoming = max(0.0, amount - flatDamageReduction);
      incoming *= (1.0 - damageReduction).clamp(0.0, 0.85).toDouble();
      if (energyShield > 0) {
        final absorbed = min(energyShield, incoming);
        energyShield -= absorbed;
        incoming -= absorbed;
      }
      health -= incoming;
      invulnerabilityTimer = 0.5;
    }
  }

  int addExpAmount(int amount) {
    final scaledExp =
        amount * expMultiplier * sectorExpMultiplier + expRemainder;
    final gainedExp = scaledExp.floor();
    expRemainder = scaledExp - gainedExp;
    exp += gainedExp;
    var levelsGained = 0;
    while (exp >= expToNextLevel) {
      exp -= expToNextLevel;
      level++;
      expToNextLevel += 10;
      levelsGained++;
    }
    return levelsGained;
  }

  void update(double dt) {
    breath += dt * 5.0;
    timeSinceDamage += dt;
    if (regenPerSecond > 0) {
      health = min(maxHealth, health + regenPerSecond * dt);
    }
    if (lowHealthRegenPerSecond > 0 && health <= maxHealth * 0.3) {
      health = min(maxHealth, health + lowHealthRegenPerSecond * dt);
    }
    if (energyShieldRegenPerSecond > 0 && timeSinceDamage >= 5.0) {
      energyShield = min(
        maxEnergyShield,
        energyShield + energyShieldRegenPerSecond * dt,
      );
    }
    bladeAngle += dt * (hasPhantomReaper ? 16.0 : 8.0) * bladeSpeedMult;
    orbitalAngle += orbitalSpeed * dt;
    trail.add(TrailPoint(position, 1.0));
    for (var p in trail) {
      p.life -= dt * 3.0;
    }
    trail.removeWhere((p) => p.life <= 0);
    if (invulnerabilityTimer > 0) invulnerabilityTimer -= dt;
    if (activeSkillCooldown > 0) {
      activeSkillCooldown = max(0.0, activeSkillCooldown - dt);
    }
  }

  double get animatedSize {
    return invulnerabilityTimer > 0
        ? 12.0 + (sin(breath * 5) * 4.0)
        : 12.0 + sin(breath) * 2.0;
  }
}
