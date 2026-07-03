import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final phantomReaperSynergy = SynergyDefinition(
  name: 'Призрачный Жнец',
  description: 'Две огромные глефы синхронно вращаются по обе стороны героя.',
  combatRole: 'Ближний бой / двойной сектор',
  baseWeapon: WeaponType.bladeSweep,
  evolvedWeapon: WeaponType.phantomReaper,
  requiredPassive: UpgradeType.evasion,
  evolutionUpgrade: UpgradeType.evoPhantomReaper,
  color: Colors.lightBlue,
  icon: Icons.vignette,
  additionalRequirement: (player) => player.hasBladeSweep,
  activate: (player, drones) {
    player
      ..hasPhantomReaper = true
      ..hasBladeSweep = false;
  },
);
