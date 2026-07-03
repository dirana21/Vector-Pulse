import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final neuralSupernovaSynergy = SynergyDefinition(
  name: 'Нейронная Сверхновая',
  description: 'Гигантский импульс получает урон от максимального здоровья.',
  combatRole: 'Круговой взрыв / защита',
  baseWeapon: WeaponType.pulse,
  evolvedWeapon: WeaponType.superPulse,
  requiredPassive: UpgradeType.maxHealth,
  evolutionUpgrade: UpgradeType.evoSuperPulse,
  color: Colors.purpleAccent,
  icon: Icons.brightness_high,
  activate: (player, drones) => player.hasSuperPulse = true,
);
