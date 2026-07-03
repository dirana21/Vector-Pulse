import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final hellfireJetSynergy = SynergyDefinition(
  name: 'Адский Шторм',
  description: 'Усиленная струя огня получает огромную дальность и мощность.',
  combatRole: 'Направленный поток / зачистка',
  baseWeapon: WeaponType.flamethrower,
  evolvedWeapon: WeaponType.hellfireJet,
  requiredPassive: UpgradeType.evasion,
  evolutionUpgrade: UpgradeType.evoHellfireJet,
  color: Colors.orange,
  icon: Icons.fireplace,
  additionalRequirement: (player) => player.hasFlamethrower,
  activate: (player, drones) {
    player
      ..hasHellfireJet = true
      ..hasFlamethrower = false;
  },
);
