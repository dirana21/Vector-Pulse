import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final starfallSynergy = SynergyDefinition(
  name: 'Судный День',
  description: 'Серия метеоров выбирает скопления врагов и накрывает область.',
  combatRole: 'Артиллерия / массовый урон',
  baseWeapon: WeaponType.meteor,
  evolvedWeapon: WeaponType.starfall,
  requiredPassive: UpgradeType.magnetRange,
  evolutionUpgrade: UpgradeType.evoStarfall,
  color: Colors.red,
  icon: Icons.public_off,
  additionalRequirement: (player) => player.hasMeteor,
  activate: (player, drones) {
    player
      ..hasStarfall = true
      ..hasMeteor = false;
  },
);
