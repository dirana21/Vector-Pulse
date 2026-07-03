import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final chronosBladesSynergy = SynergyDefinition(
  name: 'Клинки Хроноса',
  description: 'Четыре временных клинка расходятся и возвращаются к герою.',
  combatRole: 'Мобильный круговой урон',
  baseWeapon: WeaponType.boomerang,
  evolvedWeapon: WeaponType.chronosBlades,
  requiredPassive: UpgradeType.moveSpeed,
  evolutionUpgrade: UpgradeType.evoChronosBlades,
  color: Colors.lightGreenAccent,
  icon: Icons.hourglass_full,
  additionalRequirement: (player) => player.hasBoomerang,
  activate: (player, drones) {
    player
      ..hasChronosBlades = true
      ..hasBoomerang = false;
  },
);
