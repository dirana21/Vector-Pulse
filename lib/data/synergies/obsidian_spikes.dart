import 'package:flutter/material.dart';

import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

final obsidianSpikesSynergy = SynergyDefinition(
  name: 'Обсидиановые Баррикады',
  description: 'Частые широкие шипы создают смертоносный след за героем.',
  combatRole: 'Защита маршрута / преследователи',
  baseWeapon: WeaponType.spikeTrail,
  evolvedWeapon: WeaponType.obsidianSpikes,
  requiredPassive: UpgradeType.maxHealth,
  evolutionUpgrade: UpgradeType.evoObsidianSpikes,
  color: Colors.brown,
  icon: Icons.gavel,
  additionalRequirement: (player) => player.hasSpikeTrail,
  activate: (player, drones) {
    player
      ..hasObsidianSpikes = true
      ..hasSpikeTrail = false;
  },
);
