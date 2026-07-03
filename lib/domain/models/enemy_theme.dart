import 'package:flutter/material.dart';
import 'package:vector_pulse/domain/models/enemy.dart';

class EnemyVariantDef {
  final String name;
  final Color primaryColor;
  final Color secondaryColor;

  const EnemyVariantDef({
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
  });
}

class MapEnemyTheme {
  final int mapId;
  final String title;
  final List<EnemyType> spawnSequence;
  final Map<EnemyType, EnemyVariantDef> variants;

  const MapEnemyTheme({
    required this.mapId,
    required this.title,
    required this.spawnSequence,
    required this.variants,
  });

  EnemyVariantDef variantFor(EnemyType type) => variants[type]!;
}

const _fallbackVariant = EnemyVariantDef(
  name: 'Vector Strain',
  primaryColor: Colors.redAccent,
  secondaryColor: Colors.white,
);

const enemyThemes = <MapEnemyTheme>[
  MapEnemyTheme(
    mapId: 1,
    title: 'Matrix Intrusion',
    spawnSequence: [
      EnemyType.standard,
      EnemyType.fast,
      EnemyType.dasher,
      EnemyType.swarmer,
      EnemyType.zigzag,
      EnemyType.tank,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Grid Warden',
        primaryColor: Color(0xFF00E5FF),
        secondaryColor: Color(0xFFFF2BD6),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Packet Runner',
        primaryColor: Color(0xFFFFEA00),
        secondaryColor: Color(0xFF00E5FF),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Axis Cutter',
        primaryColor: Color(0xFFFF2BD6),
        secondaryColor: Color(0xFF00E5FF),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Bit Swarm',
        primaryColor: Color(0xFF7CFF6B),
        secondaryColor: Color(0xFF00E5FF),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'Glitch Prism',
        primaryColor: Color(0xFFFF2BD6),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Firewall Bulwark',
        primaryColor: Color(0xFF7B61FF),
        secondaryColor: Color(0xFF00E5FF),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'Protocol Ram',
        primaryColor: Color(0xFFFF7A18),
        secondaryColor: Color(0xFFFFEA00),
      ),
    },
  ),
  MapEnemyTheme(
    mapId: 2,
    title: 'Reactor Particles',
    spawnSequence: [
      EnemyType.standard,
      EnemyType.zigzag,
      EnemyType.fast,
      EnemyType.dasher,
      EnemyType.tank,
      EnemyType.swarmer,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Ion Husk',
        primaryColor: Color(0xFFFFEA00),
        secondaryColor: Color(0xFF80D8FF),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Muon Skater',
        primaryColor: Color(0xFF80D8FF),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Collider Spear',
        primaryColor: Color(0xFFFFFFFF),
        secondaryColor: Color(0xFFFFEA00),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Neutrino Cloud',
        primaryColor: Color(0xFFB2FF59),
        secondaryColor: Color(0xFF80D8FF),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'Spiral Lepton',
        primaryColor: Color(0xFFFFD740),
        secondaryColor: Color(0xFF40C4FF),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Neutron Shell',
        primaryColor: Color(0xFFFFAB40),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'Pulse Ram',
        primaryColor: Color(0xFFFF5252),
        secondaryColor: Color(0xFFFFEA00),
      ),
    },
  ),
  MapEnemyTheme(
    mapId: 3,
    title: 'Ferro Debris',
    spawnSequence: [
      EnemyType.swarmer,
      EnemyType.standard,
      EnemyType.tank,
      EnemyType.zigzag,
      EnemyType.fast,
      EnemyType.dasher,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Rust Gnawer',
        primaryColor: Color(0xFFFF6D00),
        secondaryColor: Color(0xFF9E9E9E),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Shard Flechette',
        primaryColor: Color(0xFFFFAB40),
        secondaryColor: Color(0xFFCFD8DC),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Magnet Lance',
        primaryColor: Color(0xFF90A4AE),
        secondaryColor: Color(0xFFFF6D00),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Iron Filing',
        primaryColor: Color(0xFFB0BEC5),
        secondaryColor: Color(0xFFFF6D00),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'Polarity Needle',
        primaryColor: Color(0xFFFF8A65),
        secondaryColor: Color(0xFF78909C),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Scrap Anvil',
        primaryColor: Color(0xFF5D4037),
        secondaryColor: Color(0xFFFF6D00),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'Rail Crusher',
        primaryColor: Color(0xFFFF3D00),
        secondaryColor: Color(0xFFCFD8DC),
      ),
    },
  ),
  MapEnemyTheme(
    mapId: 4,
    title: 'Fractal Echoes',
    spawnSequence: [
      EnemyType.standard,
      EnemyType.swarmer,
      EnemyType.zigzag,
      EnemyType.fast,
      EnemyType.dasher,
      EnemyType.tank,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Mandel Seed',
        primaryColor: Color(0xFFB388FF),
        secondaryColor: Color(0xFFFF4081),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Julia Sliver',
        primaryColor: Color(0xFFFF80AB),
        secondaryColor: Color(0xFFB388FF),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Loop Cutter',
        primaryColor: Color(0xFFE040FB),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Recursive Mite',
        primaryColor: Color(0xFFEA80FC),
        secondaryColor: Color(0xFF69F0AE),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'Spiral Knot',
        primaryColor: Color(0xFFFF4081),
        secondaryColor: Color(0xFFB388FF),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Abyss Bulb',
        primaryColor: Color(0xFF7E57C2),
        secondaryColor: Color(0xFFFF4081),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'Infinity Ram',
        primaryColor: Color(0xFFFF1744),
        secondaryColor: Color(0xFFB388FF),
      ),
    },
  ),
  MapEnemyTheme(
    mapId: 5,
    title: 'Glass Reflections',
    spawnSequence: [
      EnemyType.fast,
      EnemyType.standard,
      EnemyType.zigzag,
      EnemyType.dasher,
      EnemyType.swarmer,
      EnemyType.tank,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Mirror Husk',
        primaryColor: Color(0xFFE1F5FE),
        secondaryColor: Color(0xFF00B0FF),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Glass Needle',
        primaryColor: Color(0xFFFFFFFF),
        secondaryColor: Color(0xFF40C4FF),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Refraction Blade',
        primaryColor: Color(0xFF00B0FF),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Splinter Dust',
        primaryColor: Color(0xFFB3E5FC),
        secondaryColor: Color(0xFFFF80AB),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'Prism Flicker',
        primaryColor: Color(0xFF80D8FF),
        secondaryColor: Color(0xFFFFF176),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Crystal Bastion',
        primaryColor: Color(0xFF4FC3F7),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'Shard Ram',
        primaryColor: Color(0xFFFF4081),
        secondaryColor: Color(0xFFE1F5FE),
      ),
    },
  ),
  MapEnemyTheme(
    mapId: 6,
    title: 'Clockwork Faults',
    spawnSequence: [
      EnemyType.tank,
      EnemyType.standard,
      EnemyType.dasher,
      EnemyType.fast,
      EnemyType.zigzag,
      EnemyType.swarmer,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Cog Walker',
        primaryColor: Color(0xFFFFD54F),
        secondaryColor: Color(0xFFBCAAA4),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Second Hand',
        primaryColor: Color(0xFFFFF176),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Pendulum Fang',
        primaryColor: Color(0xFFFFAB40),
        secondaryColor: Color(0xFFBCAAA4),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Spring Shard',
        primaryColor: Color(0xFFD7CCC8),
        secondaryColor: Color(0xFFFFD54F),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'Hour Drift',
        primaryColor: Color(0xFFFFECB3),
        secondaryColor: Color(0xFFFF7043),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Gear Golem',
        primaryColor: Color(0xFF8D6E63),
        secondaryColor: Color(0xFFFFD54F),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'Chrono Ram',
        primaryColor: Color(0xFFFF6F00),
        secondaryColor: Color(0xFFFFFFFF),
      ),
    },
  ),
  MapEnemyTheme(
    mapId: 7,
    title: 'Acoustic Distortion',
    spawnSequence: [
      EnemyType.standard,
      EnemyType.zigzag,
      EnemyType.swarmer,
      EnemyType.fast,
      EnemyType.tank,
      EnemyType.dasher,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Bass Node',
        primaryColor: Color(0xFF76FF03),
        secondaryColor: Color(0xFFFFF176),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Treble Dart',
        primaryColor: Color(0xFFFFFF00),
        secondaryColor: Color(0xFF76FF03),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Resonance Knife',
        primaryColor: Color(0xFFAEEA00),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Static Grain',
        primaryColor: Color(0xFFB2FF59),
        secondaryColor: Color(0xFF18FFFF),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'Sine Wraith',
        primaryColor: Color(0xFFCCFF90),
        secondaryColor: Color(0xFFFFF176),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Subwoofer Core',
        primaryColor: Color(0xFF64DD17),
        secondaryColor: Color(0xFFFFF176),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'BPM Breaker',
        primaryColor: Color(0xFFFFEA00),
        secondaryColor: Color(0xFF76FF03),
      ),
    },
  ),
  MapEnemyTheme(
    mapId: 8,
    title: 'Data Corruption',
    spawnSequence: [
      EnemyType.swarmer,
      EnemyType.fast,
      EnemyType.standard,
      EnemyType.zigzag,
      EnemyType.dasher,
      EnemyType.tank,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Byte Husk',
        primaryColor: Color(0xFF00E676),
        secondaryColor: Color(0xFF69F0AE),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Cache Runner',
        primaryColor: Color(0xFF69F0AE),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Script Cutter',
        primaryColor: Color(0xFF00C853),
        secondaryColor: Color(0xFFB9F6CA),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Binary Tick',
        primaryColor: Color(0xFF64FFDA),
        secondaryColor: Color(0xFF00E676),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'QR Phantom',
        primaryColor: Color(0xFFB9F6CA),
        secondaryColor: Color(0xFF00E676),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Server Block',
        primaryColor: Color(0xFF1B5E20),
        secondaryColor: Color(0xFF00E676),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'Kernel Ram',
        primaryColor: Color(0xFF00E5FF),
        secondaryColor: Color(0xFF00E676),
      ),
    },
  ),
  MapEnemyTheme(
    mapId: 9,
    title: 'Absolute Frost',
    spawnSequence: [
      EnemyType.standard,
      EnemyType.tank,
      EnemyType.swarmer,
      EnemyType.zigzag,
      EnemyType.fast,
      EnemyType.dasher,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Frost Cell',
        primaryColor: Color(0xFFB3E5FC),
        secondaryColor: Color(0xFF40C4FF),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Ice Needle',
        primaryColor: Color(0xFFE1F5FE),
        secondaryColor: Color(0xFF40C4FF),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Koch Razor',
        primaryColor: Color(0xFF40C4FF),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Snow Pixel',
        primaryColor: Color(0xFFFFFFFF),
        secondaryColor: Color(0xFFB3E5FC),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'Hex Drift',
        primaryColor: Color(0xFF80D8FF),
        secondaryColor: Color(0xFFE1F5FE),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Permafrost Plate',
        primaryColor: Color(0xFF81D4FA),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'Avalanche Horn',
        primaryColor: Color(0xFF18FFFF),
        secondaryColor: Color(0xFFFFFFFF),
      ),
    },
  ),
  MapEnemyTheme(
    mapId: 10,
    title: 'Prime Geometry',
    spawnSequence: [
      EnemyType.tank,
      EnemyType.dasher,
      EnemyType.zigzag,
      EnemyType.fast,
      EnemyType.standard,
      EnemyType.swarmer,
      EnemyType.charger,
    ],
    variants: {
      EnemyType.standard: EnemyVariantDef(
        name: 'Golden Witness',
        primaryColor: Color(0xFFFFD740),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.fast: EnemyVariantDef(
        name: 'Apex Ray',
        primaryColor: Color(0xFFFFFFFF),
        secondaryColor: Color(0xFFFFD740),
      ),
      EnemyType.dasher: EnemyVariantDef(
        name: 'Seraph Edge',
        primaryColor: Color(0xFFFFF8E1),
        secondaryColor: Color(0xFFFFD740),
      ),
      EnemyType.swarmer: EnemyVariantDef(
        name: 'Halo Fragment',
        primaryColor: Color(0xFFFFECB3),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.zigzag: EnemyVariantDef(
        name: 'Fibonacci Shade',
        primaryColor: Color(0xFFFFD740),
        secondaryColor: Color(0xFFFF4081),
      ),
      EnemyType.tank: EnemyVariantDef(
        name: 'Orbital Throne',
        primaryColor: Color(0xFFFFB300),
        secondaryColor: Color(0xFFFFFFFF),
      ),
      EnemyType.charger: EnemyVariantDef(
        name: 'Judgement Ram',
        primaryColor: Color(0xFFFFFFFF),
        secondaryColor: Color(0xFFFF1744),
      ),
    },
  ),
];

MapEnemyTheme enemyThemeForMap(int mapId) => enemyThemes.firstWhere(
  (theme) => theme.mapId == mapId,
  orElse: () => enemyThemes.first,
);

EnemyVariantDef enemyVariantFor(int mapId, EnemyType type) {
  return enemyThemeForMap(mapId).variants[type] ?? _fallbackVariant;
}
