import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final teslaStormSynergy = SynergyDefinition(
  name: 'Шторм Теслы',
  description: 'Быстрый разряд перескакивает по большой цепочке противников.',
  combatRole: 'Массовый цепной урон',
  baseWeapon: WeaponType.lightning,
  evolvedWeapon: WeaponType.teslaStorm,
  requiredPassive: UpgradeType.expBoost,
  evolutionUpgrade: UpgradeType.evoTeslaStorm,
  color: Colors.amberAccent,
  icon: Icons.bolt,
  additionalRequirement: (player) => player.hasLightning,
  activate: (player, drones) {
    player
      ..hasTeslaStorm = true
      ..hasLightning = false;
  },
);
