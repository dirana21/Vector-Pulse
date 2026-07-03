import 'package:flutter/material.dart';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/projectile.dart';

class VanguardShieldSkill {
  double timer;
  final double duration;
  double direction;
  final double arc;
  final double radius;
  double storedDamage = 0.0;

  VanguardShieldSkill({
    required this.timer,
    required this.duration,
    required this.direction,
    required this.arc,
    required this.radius,
  });
}

class DroneHiveSkill {
  final Offset anchor;
  double timer;
  final double duration;
  final double fireRateMult;

  DroneHiveSkill({
    required this.anchor,
    required this.timer,
    required this.duration,
    required this.fireRateMult,
  });
}

class CircuitSkill {
  double timer;
  final double duration;
  final double damage;
  final double width;
  final List<Offset> points = [];
  Offset lastPoint;

  CircuitSkill({
    required this.timer,
    required this.duration,
    required this.damage,
    required this.width,
    required this.lastPoint,
  });
}

class HeliosBeamSkill {
  double timer;
  final double duration;
  double angle;
  final double width;
  final double damagePerSecond;
  final double rotationSpeed;

  HeliosBeamSkill({
    required this.timer,
    required this.duration,
    required this.angle,
    required this.width,
    required this.damagePerSecond,
    required this.rotationSpeed,
  });
}

class SingularitySkill {
  BlackHoleObj left;
  BlackHoleObj right;
  double timer;
  final double speed;
  final double pullRadius;
  final double damagePerSecond;
  bool collapsed = false;

  SingularitySkill({
    required this.left,
    required this.right,
    required this.timer,
    required this.speed,
    required this.pullRadius,
    required this.damagePerSecond,
  });
}

class MegaDiscSkill {
  Offset position;
  Offset velocity;
  double timer;
  final double damage;
  final bool childPierce;

  MegaDiscSkill({
    required this.position,
    required this.velocity,
    required this.timer,
    required this.damage,
    required this.childPierce,
  });
}

class CounterforceSkill {
  double timer;
  final double duration;
  final double radius;
  final double conversion;
  double charge = 1.0;

  CounterforceSkill({
    required this.timer,
    required this.duration,
    required this.radius,
    required this.conversion,
  });
}

class OracleJudgementSkill {
  Object? target;
  Offset position;
  double timer;
  final double damage;
  final double searchRadius;

  OracleJudgementSkill({
    required this.target,
    required this.position,
    required this.timer,
    required this.damage,
    required this.searchRadius,
  });
}

class VectorGateSkill {
  final Offset start;
  final Offset end;
  double timer;
  final double boost;
  final Set<Projectile> boosted = {};
  bool playerUsed = false;

  VectorGateSkill({
    required this.start,
    required this.end,
    required this.timer,
    required this.boost,
  });
}

class OrbitalTetherSkill {
  final List<Offset> nodes;
  double timer;
  final double duration;
  final double damagePerSecond;
  final double reelSpeed;

  OrbitalTetherSkill({
    required this.nodes,
    required this.timer,
    required this.duration,
    required this.damagePerSecond,
    required this.reelSpeed,
  });
}

class QuasarJetSkill {
  double chargeTimer;
  double beamTimer;
  final double damagePerSecond;
  final double width;
  final double duration;
  final double angle;

  QuasarJetSkill({
    required this.chargeTimer,
    required this.beamTimer,
    required this.damagePerSecond,
    required this.width,
    required this.duration,
    required this.angle,
  });

  bool get isCharging => chargeTimer > 0;
  bool get isBeaming => chargeTimer <= 0 && beamTimer > 0;
}

class SapperNetSkill {
  final List<Offset> nodes;
  double timer;
  final double damagePerSecond;
  final double triggerRadius;
  bool detonated = false;

  SapperNetSkill({
    required this.nodes,
    required this.timer,
    required this.damagePerSecond,
    required this.triggerRadius,
  });
}

class TemporalLoopSkill {
  double timer;
  final double shadowDelay;
  final double shadowDamageMult;
  final Map<Enemy, List<Offset>> history = {};

  TemporalLoopSkill({
    required this.timer,
    required this.shadowDelay,
    required this.shadowDamageMult,
  });
}

class FractureLine {
  final Offset start;
  final Offset end;

  const FractureLine(this.start, this.end);
}

class TectonicSkill {
  final List<FractureLine> lines;
  double timer;
  double meteorTimer = 0.0;
  final double damagePerSecond;
  final double slow;

  TectonicSkill({
    required this.lines,
    required this.timer,
    required this.damagePerSecond,
    required this.slow,
  });
}

class ValkyrieTurretSkill {
  double timer;
  final double fireRateMult;
  final double widthMult;

  ValkyrieTurretSkill({
    required this.timer,
    required this.fireRateMult,
    required this.widthMult,
  });
}

class ObsidianCitadelSkill {
  final Offset center;
  final List<SpikeObj> spikes;
  double timer;
  final double radius;
  final double damagePerSecond;

  ObsidianCitadelSkill({
    required this.center,
    required this.spikes,
    required this.timer,
    required this.radius,
    required this.damagePerSecond,
  });
}
