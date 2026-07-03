import 'package:flutter/material.dart';

class Projectile {
  Offset position;
  Offset velocity;
  bool isDead = false;
  final Color color;
  double damage;
  bool pierce;
  final bool isExplosive;
  final double radius;
  final Set<Object> modifiedBy = {};
  final Set<Object> hitTargets = {};

  List<Offset> trail = [];
  double timeAlive = 0.0;

  Projectile({
    required this.position,
    required this.velocity,
    this.color = Colors.yellowAccent,
    this.damage = 35.0,
    this.pierce = false,
    this.isExplosive = false,
    this.radius = 9.0,
  });
}

class Mine {
  Offset position;
  double life;
  bool isDead = false;
  final bool isVoid;
  Mine({required this.position, this.life = 8.0, this.isVoid = false});
}


class LaserBeam {
  final Offset start;
  final Offset end;
  double life = 0.15;
  bool isDead = false;
  final Color color;
  final bool isLightning;
  final double width;

  LaserBeam({
    required this.start,
    required this.end,
    this.color = Colors.blueAccent,
    this.isLightning = false,
    this.width = 3.0,
  });
}

class BoomerangObj {
  Offset position;
  Offset velocity;
  bool returning = false;
  bool isDead = false;
  BoomerangObj({required this.position, required this.velocity});
}

class BlackHoleObj {
  Offset position;
  double radius = 10.0;
  double life = 4.0;
  bool isDead = false;
  BlackHoleObj({required this.position});
}

class MeteorObj {
  Offset position;
  double targetRadius = 60.0;
  double timer = 1.0;
  bool exploded = false;
  bool isDead = false;
  MeteorObj({required this.position});
}

class BounceDiscObj {
  Offset position;
  Offset velocity;
  int bounces = 5;
  double life = 12.0;
  double damageMult = 1.0;
  bool pierce = false;
  bool isMega = false;
  bool isDead = false;
  BounceDiscObj({required this.position, required this.velocity});
}

class SpikeObj {
  Offset position;
  double life = 5.0;
  bool isDead = false;
  SpikeObj({required this.position});
}

class SummonedDrone {
  Offset position;
  Offset targetPos;
  double shootTimer = 0.0;
  SummonedDrone({required this.position, required this.targetPos});
}

enum BossHazardType {
  forgeSlam,
  forgePress,
  nullRift,
  nullCut,
  tesseractAxisLaser,
}

class BossHazard {
  final BossHazardType type;
  final Offset start;
  final Offset end;
  final double radius;
  final double width;
  final double telegraphTime;
  final double activeTime;
  final double damage;
  final Color color;
  double elapsed = 0.0;
  bool hasHit = false;
  bool isDead = false;

  BossHazard({
    required this.type,
    required this.start,
    this.end = Offset.zero,
    this.radius = 90.0,
    this.width = 36.0,
    this.telegraphTime = 0.8,
    this.activeTime = 0.25,
    this.damage = 18.0,
    required this.color,
  });

  bool get isActive => elapsed >= telegraphTime;
  double get totalTime => telegraphTime + activeTime;
  double get telegraphProgress =>
      (elapsed / telegraphTime).clamp(0.0, 1.0).toDouble();
  double get activeProgress => activeTime <= 0
      ? 1.0
      : ((elapsed - telegraphTime) / activeTime).clamp(0.0, 1.0).toDouble();
}
