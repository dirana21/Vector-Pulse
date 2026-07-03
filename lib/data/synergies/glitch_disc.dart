import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final glitchDiscSynergy = SynergyDefinition(
  name: 'Фрактальный Диск',
  description: 'Усиленный диск быстрее летает и выдерживает больше рикошетов.',
  combatRole: 'Рикошеты / хаотичная зачистка',
  baseWeapon: WeaponType.bounceDisc,
  evolvedWeapon: WeaponType.glitchDisc,
  requiredPassive: UpgradeType.moveSpeed,
  evolutionUpgrade: UpgradeType.evoGlitchDisc,
  color: Colors.pinkAccent,
  icon: Icons.layers,
  additionalRequirement: (player) => player.hasBounceDisc,
  activate: (player, drones) {
    player
      ..hasGlitchDisc = true
      ..hasBounceDisc = false;
  },
);
