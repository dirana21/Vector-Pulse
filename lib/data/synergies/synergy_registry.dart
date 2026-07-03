import 'package:vector_pulse/domain/models/synergy_definition.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/data/synergies/carrier_core.dart';
import 'package:vector_pulse/data/synergies/chronos_blades.dart';
import 'package:vector_pulse/data/synergies/doomsday_railgun.dart';
import 'package:vector_pulse/data/synergies/flak_cannon.dart';
import 'package:vector_pulse/data/synergies/glitch_disc.dart';
import 'package:vector_pulse/data/synergies/hellfire_jet.dart';
import 'package:vector_pulse/data/synergies/hyper_laser.dart';
import 'package:vector_pulse/data/synergies/neural_supernova.dart';
import 'package:vector_pulse/data/synergies/obsidian_spikes.dart';
import 'package:vector_pulse/data/synergies/phantom_reaper.dart';
import 'package:vector_pulse/data/synergies/plasma_saw.dart';
import 'package:vector_pulse/data/synergies/quantum_rockets.dart';
import 'package:vector_pulse/data/synergies/starfall.dart';
import 'package:vector_pulse/data/synergies/supernova_collapse.dart';
import 'package:vector_pulse/data/synergies/tesla_storm.dart';
import 'package:vector_pulse/data/synergies/void_mines.dart';
import 'package:vector_pulse/data/synergies/vector_lance.dart';
import 'package:vector_pulse/data/synergies/zero_aura.dart';

final List<SynergyDefinition> synergyRegistry = [
  neuralSupernovaSynergy,
  plasmaSawSynergy,
  quantumRocketsSynergy,
  voidMinesSynergy,
  hyperLaserSynergy,
  flakCannonSynergy,
  zeroAuraSynergy,
  teslaStormSynergy,
  chronosBladesSynergy,
  supernovaCollapseSynergy,
  hellfireJetSynergy,
  starfallSynergy,
  doomsdayRailgunSynergy,
  glitchDiscSynergy,
  obsidianSpikesSynergy,
  phantomReaperSynergy,
  carrierCoreSynergy,
  vectorLanceSynergy,
];

final Map<UpgradeType, SynergyDefinition> synergyByUpgrade = {
  for (final synergy in synergyRegistry) synergy.evolutionUpgrade: synergy,
};

final Map<WeaponType, SynergyDefinition> synergyByEvolvedWeapon = {
  for (final synergy in synergyRegistry) synergy.evolvedWeapon: synergy,
};

final Map<WeaponType, SynergyDefinition> synergyByBaseWeapon = {
  for (final synergy in synergyRegistry) synergy.baseWeapon: synergy,
};
