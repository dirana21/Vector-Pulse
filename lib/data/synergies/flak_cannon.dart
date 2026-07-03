import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final flakCannonSynergy = SynergyDefinition(
  name: 'Зенитная Картечь',
  description: 'Плотный залп пробивает строй и взрывается при попадании.',
  combatRole: 'Конусный залп / пробивание',
  baseWeapon: WeaponType.shrapnel,
  evolvedWeapon: WeaponType.flakCannon,
  requiredPassive: UpgradeType.evasion,
  evolutionUpgrade: UpgradeType.evoFlakCannon,
  color: Colors.white,
  icon: Icons.grain,
  additionalRequirement: (player) => player.shrapnelCount > 0,
  activate: (player, drones) {
    player
      ..hasFlakCannon = true
      ..shrapnelCount = 0;
  },
);
