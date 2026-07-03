import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/player.dart';
import 'package:vector_pulse/domain/models/projectile.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

typedef SynergyActivation =
    void Function(Player player, List<SummonedDrone> drones);
typedef SynergyRequirement = bool Function(Player player);

class SynergyDefinition {
  final String name;
  final String description;
  final String combatRole;
  final WeaponType baseWeapon;
  final WeaponType evolvedWeapon;
  final UpgradeType requiredPassive;
  final UpgradeType evolutionUpgrade;
  final Color color;
  final IconData icon;
  final SynergyActivation activate;
  final SynergyRequirement? additionalRequirement;

  const SynergyDefinition({
    required this.name,
    required this.description,
    required this.combatRole,
    required this.baseWeapon,
    required this.evolvedWeapon,
    required this.requiredPassive,
    required this.evolutionUpgrade,
    required this.color,
    required this.icon,
    required this.activate,
    this.additionalRequirement,
  });

  WeaponInfo get baseInfo => weaponDatabase[baseWeapon]!;
  WeaponInfo get evolvedInfo => weaponDatabase[evolvedWeapon]!;

  String get passiveName {
    switch (requiredPassive) {
      case UpgradeType.moveSpeed:
        return 'Форсаж';
      case UpgradeType.maxHealth:
        return 'Титан';
      case UpgradeType.magnetRange:
        return 'Магнит';
      case UpgradeType.expBoost:
        return 'Анализатор';
      case UpgradeType.damageBoost:
        return 'Реактор Урона';
      case UpgradeType.evasion:
        return 'Голограмма';
      default:
        return 'Пассивный модуль';
    }
  }

  IconData get passiveIcon {
    switch (requiredPassive) {
      case UpgradeType.moveSpeed:
        return Icons.speed;
      case UpgradeType.maxHealth:
        return Icons.favorite_border;
      case UpgradeType.magnetRange:
        return Icons.all_out;
      case UpgradeType.expBoost:
        return Icons.school;
      case UpgradeType.damageBoost:
        return Icons.whatshot;
      case UpgradeType.evasion:
        return Icons.blur_on;
      default:
        return Icons.extension;
    }
  }

  Color get passiveColor {
    switch (requiredPassive) {
      case UpgradeType.moveSpeed:
        return Colors.cyanAccent;
      case UpgradeType.maxHealth:
        return Colors.redAccent;
      case UpgradeType.magnetRange:
        return Colors.blueAccent;
      case UpgradeType.expBoost:
        return Colors.white;
      case UpgradeType.damageBoost:
        return Colors.deepOrange;
      case UpgradeType.evasion:
        return Colors.indigoAccent;
      default:
        return Colors.white70;
    }
  }

  bool canEvolve(Player player) {
    return player.equippedWeapons.contains(baseWeapon) &&
        player.weaponLevel(baseWeapon) >= Player.maxWeaponLevel &&
        _hasRequiredPassive(player) &&
        !player.evolvedBaseWeapons.contains(baseWeapon) &&
        (additionalRequirement?.call(player) ?? true);
  }

  Upgrade toUpgrade() {
    return Upgrade(
      type: evolutionUpgrade,
      title: evolvedInfo.name,
      description:
          '$description\nОружие ур. ${Player.maxWeaponLevel} + $passiveName',
      color: color,
      icon: icon,
      isEvolution: true,
      weaponRequirement: baseWeapon,
    );
  }

  void apply(Player player, List<SummonedDrone> drones) {
    player.equippedWeapons.remove(baseWeapon);
    if (!player.equippedWeapons.contains(evolvedWeapon)) {
      player.equippedWeapons.add(evolvedWeapon);
    }
    player.weaponLevels[evolvedWeapon] = Player.maxWeaponLevel;
    if (!player.evolvedBaseWeapons.contains(baseWeapon)) {
      player.evolvedBaseWeapons.add(baseWeapon);
    }
    if (!player.discoveredSynergies.contains(name)) {
      player.discoveredSynergies.add(name);
    }
    activate(player, drones);
  }

  bool _hasRequiredPassive(Player player) {
    switch (requiredPassive) {
      case UpgradeType.moveSpeed:
        return player.hasMoveSpeed;
      case UpgradeType.maxHealth:
        return player.hasMaxHealthPassive;
      case UpgradeType.magnetRange:
        return player.hasMagnet;
      case UpgradeType.expBoost:
        return player.hasExpBoost;
      case UpgradeType.damageBoost:
        return player.hasDamageBoost;
      case UpgradeType.evasion:
        return player.hasEvasionPassive;
      default:
        return false;
    }
  }
}
