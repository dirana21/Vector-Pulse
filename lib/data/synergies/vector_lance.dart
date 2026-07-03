import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final vectorLanceSynergy = SynergyDefinition(
  name: 'Векторное Копьё',
  description:
      'Выпускает частые пробивающие залпы по направлению ближайшей цели.',
  combatRole: 'Точное пробивание / одиночная цель',
  baseWeapon: WeaponType.vectorCannon,
  evolvedWeapon: WeaponType.vectorLance,
  requiredPassive: UpgradeType.expBoost,
  evolutionUpgrade: UpgradeType.evoVectorLance,
  color: const Color(0xFF18FFFF),
  icon: Icons.double_arrow,
  additionalRequirement: (player) => player.vectorCannonCount > 0,
  activate: (player, drones) {
    player
      ..hasVectorLance = true
      ..vectorCannonCount = 0;
  },
);
