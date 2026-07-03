import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final voidMinesSynergy = SynergyDefinition(
  name: 'Сингулярная Мина',
  description: 'Стягивает врагов, а затем взрывает накопленную сингулярность.',
  combatRole: 'Контроль / отложенный взрыв',
  baseWeapon: WeaponType.mine,
  evolvedWeapon: WeaponType.voidMines,
  requiredPassive: UpgradeType.magnetRange,
  evolutionUpgrade: UpgradeType.evoVoidMines,
  color: Colors.purpleAccent,
  icon: Icons.adjust,
  additionalRequirement: (player) => player.mineDropCount > 0,
  activate: (player, drones) {
    player
      ..hasVoidMines = true
      ..mineDropCount = 0;
  },
);
