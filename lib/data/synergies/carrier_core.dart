import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final carrierCoreSynergy = SynergyDefinition(
  name: 'Авианосец Core',
  description: 'Эскадрилья из четырех дронов ведет ракетный огонь по целям.',
  combatRole: 'Автонаведение / поддержка',
  baseWeapon: WeaponType.droneSummon,
  evolvedWeapon: WeaponType.carrierCore,
  requiredPassive: UpgradeType.magnetRange,
  evolutionUpgrade: UpgradeType.evoCarrierCore,
  color: Colors.green,
  icon: Icons.hub,
  additionalRequirement: (player) => player.droneCount > 0,
  activate: (player, drones) {
    player
      ..hasCarrierCore = true
      ..droneCount = 0;
    drones.clear();
  },
);
