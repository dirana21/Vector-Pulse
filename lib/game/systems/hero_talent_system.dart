import 'dart:math';

import 'package:vector_pulse/domain/models/active_skill.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/hero_talent.dart';
import 'package:vector_pulse/domain/models/player.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/core/services/save_system.dart';

class HeroTalentSystem {
  static void apply(CharacterDef character, Player player) {
    final heroKey = character.activeSkill.name;
    player.heroTalentPrefix = talentPrefixFor(character.activeSkill);
    player.heroTalents = Set<String>.from(
      SaveSystem.heroTalents[heroKey] ?? const <String>{},
    );

    for (final talentId in player.heroTalents) {
      final parts = talentId.split('_');
      if (parts.length != 3 || parts.first != player.heroTalentPrefix) {
        continue;
      }
      final tier = int.tryParse(parts[2]) ?? 0;
      switch (parts[1]) {
        case 'skill':
          _applySkillTalent(character.activeSkill, tier, player);
        case 'weapon':
          _applyWeaponTalent(character.startingWeapon, tier, player);
        case 'style':
          _applyStyleTalent(character.activeSkill, tier, player);
        case 'guard':
          _applyGuardTalent(character.activeSkill, tier, player);
        case 'arsenal':
          _applyArsenalTalent(character.activeSkill, tier, player);
      }
    }
  }

  static void _applySkillTalent(
    ActiveSkillType skill,
    int tier,
    Player player,
  ) {
    switch (tier) {
      case 1:
        player.activeSkillLevel += 1;
        player.activeSkillPowerMult *= 1.10;
      case 2:
        player.activeSkillLevel += 1;
        player.activeSkillDurationMult *= 1.22;
        player.activeSkillCooldownMult *= 0.96;
      case 3:
        player.activeSkillLevel += 1;
        player.activeSkillPowerMult *= 1.18;
        player.activeSkillCooldownMult *= 0.88;
      case 4:
        player.activeSkillLevel += 1;
        player.activeSkillPowerMult *= 1.12;
      case 5:
        player.activeSkillLevel += 2;
        player.activeSkillPowerMult *= 1.25;
        player.activeSkillDurationMult *= 1.18;
        player.activeSkillCooldownMult *= 0.90;
    }

    switch (skill) {
      case ActiveSkillType.phantomShift:
        if (tier >= 3) player.activeSkillCooldownMult *= 0.92;
      case ActiveSkillType.vectorBurst:
        if (tier >= 2) player.activeSkillDurationMult *= 1.18;
      case ActiveSkillType.valkyrieSalvo:
        if (tier >= 3) player.maxEnergyShield += 50;
      default:
        break;
    }
  }

  static void _applyWeaponTalent(WeaponType weapon, int tier, Player player) {
    if (tier <= 0) return;
    switch (tier) {
      case 1:
        _applySignatureForm(weapon, player);
      case 2:
        _applySignatureDamage(weapon, player, 1.35);
      case 3:
        _applySignatureTempo(weapon, player, 0.78);
        _applySignatureVisualGrowth(weapon, player);
      case 4:
        _applySignatureDamage(weapon, player, 1.16);
        _applySignatureVisualGrowth(weapon, player);
      case 5:
        _applySignatureDamage(weapon, player, 1.22);
        _applySignatureForm(weapon, player);
        _applySignatureVisualGrowth(weapon, player);
    }
  }

  static void _applyStyleTalent(
    ActiveSkillType skill,
    int tier,
    Player player,
  ) {
    switch (tier) {
      case 1:
        player.moveSpeed += 38;
        player.magnetRadius += 20;
      case 2:
        player.magnetRadius += 80;
        player.projectileSpeedMult *= 1.12;
      case 3:
        player.damageMult += 0.16;
        player.critChance += 0.06;
      case 4:
        player.eliteBossDamageMult *= 1.14;
        player.allWeaponCooldownMult *= 0.92;
      case 5:
        player.damageMult += 0.18;
        player.critChance += 0.08;
        player.activeSkillCooldownRefundOnKill += 0.05;
    }

    switch (skill) {
      case ActiveSkillType.quasarVolley:
        if (tier == 3) {
          player.damageMult += 0.55;
          player.regenPerSecond -= 1.0;
        }
        if (tier == 4) player.hasVampirism = true;
      case ActiveSkillType.meteorCommand:
        if (tier >= 3) player.moveSpeed -= 24;
      case ActiveSkillType.obsidianFortress:
        if (tier == 2) {
          player.moveSpeed -= 30;
          player.damageMult += 0.18;
        }
      default:
        break;
    }
  }

  static void _applyGuardTalent(
    ActiveSkillType skill,
    int tier,
    Player player,
  ) {
    switch (tier) {
      case 1:
        player.maxHealth += _heavyHero(skill) ? 100 : 55;
        player.health = player.maxHealth;
        player.damageReduction += 0.04;
      case 2:
        player.damageReduction += 0.12;
        player.evasionChance += _nimbleHero(skill) ? 0.10 : 0.03;
      case 3:
        player.regenPerSecond += _heavyHero(skill) ? 3.0 : 1.6;
        if (skill == ActiveSkillType.droneSwarm) {
          player.maxEnergyShield += 100;
          player.energyShield = max(
            player.energyShield,
            player.maxEnergyShield,
          );
        }
      case 4:
        player.lowHealthRegenPerSecond += 7.0;
        player.talentEmergencyShieldDuration += 2.5;
        player.talentEmergencyShieldCooldown = 55.0;
      case 5:
        player.deathSaveAvailable = true;
        player.talentEmergencyShieldDuration += 3.5;
        player.talentEmergencyShieldCooldown = 35.0;
    }

    if (skill == ActiveSkillType.droneSwarm && tier >= 1) {
      player.maxEnergyShield += tier == 1 ? 50 : 0;
      player.energyShield = player.maxEnergyShield;
      if (tier >= 2) player.energyShieldRegenPerSecond += 10.0;
    }
    if (skill == ActiveSkillType.obsidianFortress && tier >= 2) {
      player.flatDamageReduction += 5.0;
    }
  }

  static void _applyArsenalTalent(
    ActiveSkillType skill,
    int tier,
    Player player,
  ) {
    final weapons = _arsenalWeaponsFor(skill);
    for (final weapon in weapons) {
      if (tier >= 1) _applySignatureDamage(weapon, player, 1.16);
      if (tier >= 2) _applySignatureTempo(weapon, player, 0.84);
      if (tier >= 3) _applySignatureVisualGrowth(weapon, player);
      if (tier >= 5) _applySignatureForm(weapon, player);
    }
    if (tier >= 4) {
      player.talentBossDamageMult *= 1.12;
      player.activeSkillCooldownRefundOnKill += 0.04;
    }
    if (tier >= 5) {
      player.talentShockwaveInterval = player.talentShockwaveInterval <= 0
          ? 6.0
          : min(player.talentShockwaveInterval, 6.0);
      player.talentShockwaveRadius = max(player.talentShockwaveRadius, 210.0);
    }
  }

  static bool _heavyHero(ActiveSkillType skill) => {
    ActiveSkillType.vanguardProtocol,
    ActiveSkillType.bastionWall,
    ActiveSkillType.meteorCommand,
    ActiveSkillType.obsidianFortress,
    ActiveSkillType.minefield,
  }.contains(skill);

  static bool _nimbleHero(ActiveSkillType skill) => {
    ActiveSkillType.phantomShift,
    ActiveSkillType.discStorm,
    ActiveSkillType.chronosField,
    ActiveSkillType.oracleMark,
  }.contains(skill);

  static List<WeaponType> _arsenalWeaponsFor(ActiveSkillType skill) {
    switch (skill) {
      case ActiveSkillType.vanguardProtocol:
        return const [
          WeaponType.bounceDisc,
          WeaponType.boomerang,
          WeaponType.meteor,
        ];
      case ActiveSkillType.phantomShift:
        return const [
          WeaponType.spikeTrail,
          WeaponType.orbital,
          WeaponType.bladeSweep,
        ];
      case ActiveSkillType.droneSwarm:
        return const [
          WeaponType.mine,
          WeaponType.railgun,
          WeaponType.droneSummon,
        ];
      case ActiveSkillType.teslaCrown:
        return const [
          WeaponType.laser,
          WeaponType.plasma,
          WeaponType.lightning,
        ];
      case ActiveSkillType.solarFlare:
        return const [
          WeaponType.meteor,
          WeaponType.aura,
          WeaponType.flamethrower,
        ];
      case ActiveSkillType.gravityLock:
        return const [
          WeaponType.pulse,
          WeaponType.plasma,
          WeaponType.blackHole,
        ];
      case ActiveSkillType.discStorm:
        return const [
          WeaponType.bounceDisc,
          WeaponType.laser,
          WeaponType.lightning,
        ];
      case ActiveSkillType.bastionWall:
        return const [WeaponType.mine, WeaponType.meteor, WeaponType.aura];
      case ActiveSkillType.oracleMark:
        return const [
          WeaponType.laser,
          WeaponType.railgun,
          WeaponType.droneSummon,
        ];
      case ActiveSkillType.vectorBurst:
        return const [
          WeaponType.vectorCannon,
          WeaponType.plasma,
          WeaponType.railgun,
        ];
      case ActiveSkillType.orbitalSurge:
        return const [
          WeaponType.orbital,
          WeaponType.boomerang,
          WeaponType.droneSummon,
        ];
      case ActiveSkillType.quasarVolley:
        return const [
          WeaponType.plasma,
          WeaponType.meteor,
          WeaponType.flamethrower,
        ];
      case ActiveSkillType.minefield:
        return const [WeaponType.mine, WeaponType.meteor, WeaponType.shrapnel];
      case ActiveSkillType.chronosField:
        return const [
          WeaponType.boomerang,
          WeaponType.orbital,
          WeaponType.pulse,
        ];
      case ActiveSkillType.meteorCommand:
        return const [
          WeaponType.meteor,
          WeaponType.laser,
          WeaponType.spikeTrail,
        ];
      case ActiveSkillType.valkyrieSalvo:
        return const [
          WeaponType.railgun,
          WeaponType.laser,
          WeaponType.lightning,
        ];
      case ActiveSkillType.obsidianFortress:
        return const [WeaponType.spikeTrail, WeaponType.mine, WeaponType.aura];
    }
  }

  static void _applySignatureDamage(
    WeaponType weapon,
    Player player,
    double multiplier,
  ) {
    switch (weapon) {
      case WeaponType.pulse:
      case WeaponType.superPulse:
        player.pulseDamageMult *= multiplier;
      case WeaponType.orbital:
      case WeaponType.plasmaSaw:
        player.orbitalDamageMult *= multiplier;
      case WeaponType.plasma:
      case WeaponType.quantumRockets:
        player.damageMult += multiplier - 1;
      case WeaponType.mine:
      case WeaponType.voidMines:
        player.mineDamageMult *= multiplier;
      case WeaponType.laser:
      case WeaponType.hyperLaser:
        player.laserDamageMult *= multiplier;
      case WeaponType.shrapnel:
      case WeaponType.flakCannon:
        player.shrapnelDamageMult *= multiplier;
      case WeaponType.aura:
      case WeaponType.zeroAura:
        player.auraDamageMult *= multiplier;
      case WeaponType.lightning:
      case WeaponType.teslaStorm:
        player.lightningDamageMult *= multiplier;
      case WeaponType.boomerang:
      case WeaponType.chronosBlades:
        player.boomerangDamageMult *= multiplier;
      case WeaponType.blackHole:
      case WeaponType.supernovaCollapse:
        player.blackHoleDamageMult *= multiplier;
      case WeaponType.flamethrower:
      case WeaponType.hellfireJet:
        player.flameDamageMult *= multiplier;
      case WeaponType.meteor:
      case WeaponType.starfall:
        player.meteorDamageMult *= multiplier;
      case WeaponType.railgun:
      case WeaponType.doomsdayRailgun:
        player.railgunDamageMult *= multiplier;
      case WeaponType.bounceDisc:
      case WeaponType.glitchDisc:
        player.discDamageMult *= multiplier;
      case WeaponType.spikeTrail:
      case WeaponType.obsidianSpikes:
        player.spikeDamageMult *= multiplier;
      case WeaponType.bladeSweep:
      case WeaponType.phantomReaper:
        player.bladeDamageMult *= multiplier;
      case WeaponType.droneSummon:
      case WeaponType.carrierCore:
        player.droneDamageMult *= multiplier;
      case WeaponType.vectorCannon:
      case WeaponType.vectorLance:
        player.vectorCannonDamageMult *= multiplier;
    }
  }

  static void _applySignatureTempo(
    WeaponType weapon,
    Player player,
    double intervalMultiplier,
  ) {
    switch (weapon) {
      case WeaponType.pulse:
      case WeaponType.superPulse:
        player.shootInterval *= intervalMultiplier;
      case WeaponType.orbital:
      case WeaponType.plasmaSaw:
        player.orbitalSpeed *= 1.0 / intervalMultiplier;
      case WeaponType.plasma:
      case WeaponType.quantumRockets:
        player.plasmaInterval *= intervalMultiplier;
      case WeaponType.mine:
      case WeaponType.voidMines:
        player.mineInterval *= intervalMultiplier;
      case WeaponType.laser:
      case WeaponType.hyperLaser:
        player.laserInterval *= intervalMultiplier;
      case WeaponType.shrapnel:
      case WeaponType.flakCannon:
        player.shrapnelInterval *= intervalMultiplier;
      case WeaponType.aura:
      case WeaponType.zeroAura:
        player.auraTickRate *= intervalMultiplier;
      case WeaponType.lightning:
      case WeaponType.teslaStorm:
        player.lightningInterval *= intervalMultiplier;
      case WeaponType.boomerang:
      case WeaponType.chronosBlades:
        player.boomerangInterval *= intervalMultiplier;
      case WeaponType.blackHole:
      case WeaponType.supernovaCollapse:
        player.blackHoleInterval *= intervalMultiplier;
      case WeaponType.flamethrower:
      case WeaponType.hellfireJet:
        player.flameDurationMult *= 1.0 / intervalMultiplier;
      case WeaponType.meteor:
      case WeaponType.starfall:
        player.meteorInterval *= intervalMultiplier;
      case WeaponType.railgun:
      case WeaponType.doomsdayRailgun:
        player.railgunInterval *= intervalMultiplier;
      case WeaponType.bounceDisc:
      case WeaponType.glitchDisc:
        player.discSpeedMult *= 1.0 / intervalMultiplier;
      case WeaponType.spikeTrail:
      case WeaponType.obsidianSpikes:
        player.spikeInterval *= intervalMultiplier;
      case WeaponType.bladeSweep:
      case WeaponType.phantomReaper:
        player.bladeSpeedMult *= 1.0 / intervalMultiplier;
      case WeaponType.droneSummon:
      case WeaponType.carrierCore:
        player.droneFireRateMult *= 1.0 / intervalMultiplier;
      case WeaponType.vectorCannon:
      case WeaponType.vectorLance:
        player.vectorCannonInterval *= intervalMultiplier;
    }
  }

  static void _applySignatureVisualGrowth(WeaponType weapon, Player player) {
    switch (weapon) {
      case WeaponType.pulse:
      case WeaponType.superPulse:
        player.pulseSizeMult += 0.22;
      case WeaponType.orbital:
      case WeaponType.plasmaSaw:
        player.orbitalRadius += 15;
      case WeaponType.plasma:
      case WeaponType.quantumRockets:
        player.plasmaSpeed *= 1.16;
      case WeaponType.mine:
      case WeaponType.voidMines:
        player.mineRadiusMult += 0.22;
      case WeaponType.laser:
      case WeaponType.hyperLaser:
        player.laserWidthMult += 0.24;
      case WeaponType.shrapnel:
      case WeaponType.flakCannon:
        player.shrapnelCount += 2;
      case WeaponType.aura:
      case WeaponType.zeroAura:
        player.auraRadius += 18;
      case WeaponType.lightning:
      case WeaponType.teslaStorm:
        player.lightningChains += 2;
      case WeaponType.boomerang:
      case WeaponType.chronosBlades:
        player.boomerangSpeedMult += 0.18;
      case WeaponType.blackHole:
      case WeaponType.supernovaCollapse:
        player.blackHoleRadiusMult += 0.22;
      case WeaponType.flamethrower:
      case WeaponType.hellfireJet:
        player.flameRangeMult += 0.2;
      case WeaponType.meteor:
      case WeaponType.starfall:
        player.meteorRadiusMult += 0.24;
      case WeaponType.railgun:
      case WeaponType.doomsdayRailgun:
        player.railgunWidthMult += 0.26;
      case WeaponType.bounceDisc:
      case WeaponType.glitchDisc:
        player.discBounces += 2;
      case WeaponType.spikeTrail:
      case WeaponType.obsidianSpikes:
        player.spikeRadiusMult += 0.22;
      case WeaponType.bladeSweep:
      case WeaponType.phantomReaper:
        player.bladeRangeMult += 0.18;
      case WeaponType.droneSummon:
      case WeaponType.carrierCore:
        player.droneFireRateMult += 0.14;
      case WeaponType.vectorCannon:
      case WeaponType.vectorLance:
        player.vectorCannonCount++;
    }
  }

  static void _applySignatureForm(WeaponType weapon, Player player) {
    switch (weapon) {
      case WeaponType.pulse:
      case WeaponType.superPulse:
        player.pulseSizeMult += 0.35;
      case WeaponType.orbital:
      case WeaponType.plasmaSaw:
        player.orbitalCount++;
      case WeaponType.plasma:
      case WeaponType.quantumRockets:
        player.plasmaCount++;
      case WeaponType.mine:
      case WeaponType.voidMines:
        player.mineDropCount++;
      case WeaponType.laser:
      case WeaponType.hyperLaser:
        player.laserCount++;
      case WeaponType.shrapnel:
      case WeaponType.flakCannon:
        player.shrapnelCount += 2;
      case WeaponType.aura:
      case WeaponType.zeroAura:
        player.auraRadius += 32;
      case WeaponType.lightning:
      case WeaponType.teslaStorm:
        player.lightningChains += 2;
      case WeaponType.boomerang:
      case WeaponType.chronosBlades:
        player.boomerangCount++;
      case WeaponType.blackHole:
      case WeaponType.supernovaCollapse:
        player.blackHoleRadiusMult += 0.35;
      case WeaponType.flamethrower:
      case WeaponType.hellfireJet:
        player.flameRangeMult += 0.32;
      case WeaponType.meteor:
      case WeaponType.starfall:
        player.meteorCount++;
      case WeaponType.railgun:
      case WeaponType.doomsdayRailgun:
        player.railgunWidthMult += 0.42;
      case WeaponType.bounceDisc:
      case WeaponType.glitchDisc:
        player.discBounces += 4;
      case WeaponType.spikeTrail:
      case WeaponType.obsidianSpikes:
        player.spikeRadiusMult += 0.4;
      case WeaponType.bladeSweep:
      case WeaponType.phantomReaper:
        player.bladeRangeMult += 0.32;
      case WeaponType.droneSummon:
      case WeaponType.carrierCore:
        player.droneCount++;
      case WeaponType.vectorCannon:
      case WeaponType.vectorLance:
        player.vectorCannonCount++;
    }
  }
}
