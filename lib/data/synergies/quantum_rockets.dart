import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final quantumRocketsSynergy = SynergyDefinition(
  name: 'Квантовая Ракетница',
  description: 'Выпускает веер быстрых ракет со взрывом по площади.',
  combatRole: 'Залп / урон по группе',
  baseWeapon: WeaponType.plasma,
  evolvedWeapon: WeaponType.quantumRockets,
  requiredPassive: UpgradeType.moveSpeed,
  evolutionUpgrade: UpgradeType.evoQuantumRockets,
  color: Colors.redAccent,
  icon: Icons.rocket_launch,
  additionalRequirement: (player) => player.plasmaCount > 0,
  activate: (player, drones) {
    player
      ..hasQuantumRockets = true
      ..plasmaCount = 0;
  },
);
