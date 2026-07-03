import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final hyperLaserSynergy = SynergyDefinition(
  name: 'Спутник-Гиперлуч',
  description: 'Частые усиленные лучи одновременно прожигают несколько целей.',
  combatRole: 'Точный урон / приоритетные цели',
  baseWeapon: WeaponType.laser,
  evolvedWeapon: WeaponType.hyperLaser,
  requiredPassive: UpgradeType.expBoost,
  evolutionUpgrade: UpgradeType.evoHyperLaser,
  color: Colors.blueAccent,
  icon: Icons.biotech,
  additionalRequirement: (player) => player.laserCount > 0,
  activate: (player, drones) {
    player
      ..hasHyperLaser = true
      ..laserCount = 0;
  },
);
