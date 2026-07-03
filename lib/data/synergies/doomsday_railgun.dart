import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final doomsdayRailgunSynergy = SynergyDefinition(
  name: 'Луч Рока',
  description: 'Широкий сверхлуч пробивает всю линию врагов до края экрана.',
  combatRole: 'Линейное пробивание / босс',
  baseWeapon: WeaponType.railgun,
  evolvedWeapon: WeaponType.doomsdayRailgun,
  requiredPassive: UpgradeType.damageBoost,
  evolutionUpgrade: UpgradeType.evoDoomsdayRailgun,
  color: Colors.blueGrey,
  icon: Icons.reorder,
  additionalRequirement: (player) => player.hasRailgun,
  activate: (player, drones) {
    player
      ..hasDoomsdayRailgun = true
      ..hasRailgun = false;
  },
);
