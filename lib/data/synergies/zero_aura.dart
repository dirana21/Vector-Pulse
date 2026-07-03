import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final zeroAuraSynergy = SynergyDefinition(
  name: 'Абсолютный Ноль',
  description: 'Ледяная зона постоянно повреждает и резко замедляет врагов.',
  combatRole: 'Контроль зоны / ближний бой',
  baseWeapon: WeaponType.aura,
  evolvedWeapon: WeaponType.zeroAura,
  requiredPassive: UpgradeType.maxHealth,
  evolutionUpgrade: UpgradeType.evoZeroAura,
  color: Colors.lightBlueAccent,
  icon: Icons.ac_unit,
  additionalRequirement: (player) => player.hasAura,
  activate: (player, drones) {
    player
      ..hasZeroAura = true
      ..hasAura = false;
  },
);
