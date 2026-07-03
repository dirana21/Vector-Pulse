import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final plasmaSawSynergy = SynergyDefinition(
  name: 'Плазменная Пила',
  description: 'Две широкие плазменные пилы режут врагов вокруг героя.',
  combatRole: 'Ближний бой / стабильный DPS',
  baseWeapon: WeaponType.orbital,
  evolvedWeapon: WeaponType.plasmaSaw,
  requiredPassive: UpgradeType.damageBoost,
  evolutionUpgrade: UpgradeType.evoPlasmaSaw,
  color: Colors.deepOrange,
  icon: Icons.settings,
  additionalRequirement: (player) => player.orbitalCount > 0,
  activate: (player, drones) {
    player
      ..hasPlasmaSaw = true
      ..orbitalCount = 0;
  },
);
