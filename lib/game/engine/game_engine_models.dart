part of 'game_engine.dart';

extension OffsetExt on Offset {
  Offset normalize() {
    double d = distance;
    return d > 0 ? this / d : Offset.zero;
  }
}

class CoordSystem {
  static const double sectorSize = 150.0;
  static String getUniqueId(Offset pos, String type) {
    int sectorX = (pos.dx / sectorSize).floor();
    int sectorY = (pos.dy / sectorSize).floor();
    return '${type}_${sectorX}_$sectorY';
  }
}

class DamagePopUp {
  Offset position;
  final String text;
  final Color color;
  double life = 0.5;
  DamagePopUp({
    required this.position,
    required this.text,
    required this.color,
  });
}

class AudioCue {
  final String family;
  final int variant;

  const AudioCue(this.family, [this.variant = 0]);
}

class WeaponAudioCue {
  final WeaponType weapon;
  final int? durationMs;

  const WeaponAudioCue(this.weapon, {this.durationMs});
}
