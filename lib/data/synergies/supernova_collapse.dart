import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final supernovaCollapseSynergy = SynergyDefinition(
  name: 'Коллапс Вселенной',
  description: 'Черная дыра удерживает толпу и взрывается при схлопывании.',
  combatRole: 'Стяжка / большой финальный взрыв',
  baseWeapon: WeaponType.blackHole,
  evolvedWeapon: WeaponType.supernovaCollapse,
  requiredPassive: UpgradeType.damageBoost,
  evolutionUpgrade: UpgradeType.evoSupernovaCollapse,
  color: Colors.deepPurple,
  icon: Icons.blur_circular,
  additionalRequirement: (player) => player.hasBlackHole,
  activate: (player, drones) {
    player
      ..hasSupernovaCollapse = true
      ..hasBlackHole = false;
  },
);
