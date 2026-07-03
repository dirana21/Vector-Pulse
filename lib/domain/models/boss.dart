import 'package:flutter/material.dart';
import 'dart:math';

class MathQuestion {
  final String question;
  final List<String> answers;
  final int correctAnswerIndex;
  MathQuestion(this.question, this.answers, this.correctAnswerIndex);
}

enum BossAnimState { idle, attack }

enum BossPhase { sentinel, fracture, overload }

enum BossBehaviorFamily { core, forge, nullfield }

enum BossArchetype {
  coreWarden,
  forgeArchitect,
  nullSovereign,
  tesseract,
  pulsar,
  ferroSwarm,
  ouroboros,
  prism,
  astrolabe,
  resonance,
  algorithm,
  kochFractal,
  primeArchitect,
}

extension BossArchetypeProfile on BossArchetype {
  BossBehaviorFamily get behaviorFamily {
    return switch (this) {
      BossArchetype.coreWarden => BossBehaviorFamily.core,
      BossArchetype.forgeArchitect => BossBehaviorFamily.forge,
      BossArchetype.nullSovereign => BossBehaviorFamily.nullfield,
      BossArchetype.tesseract => BossBehaviorFamily.core,
      BossArchetype.pulsar => BossBehaviorFamily.core,
      BossArchetype.ferroSwarm => BossBehaviorFamily.forge,
      BossArchetype.ouroboros => BossBehaviorFamily.nullfield,
      BossArchetype.prism => BossBehaviorFamily.nullfield,
      BossArchetype.astrolabe => BossBehaviorFamily.core,
      BossArchetype.resonance => BossBehaviorFamily.core,
      BossArchetype.algorithm => BossBehaviorFamily.forge,
      BossArchetype.kochFractal => BossBehaviorFamily.forge,
      BossArchetype.primeArchitect => BossBehaviorFamily.nullfield,
    };
  }
}

class TesseractShard {
  Offset position;
  Offset velocity;
  final double phaseOffset;
  double trailTimer = 0.0;
  final List<Offset> trail = [];

  TesseractShard({
    required this.position,
    required this.velocity,
    required this.phaseOffset,
  });
}

class PulsarRing {
  Offset center;
  double radius;
  final double speed;
  final double width;
  final double damage;
  final bool collapsing;
  final Color color;
  bool hasHit = false;
  bool isDead = false;

  PulsarRing({
    required this.center,
    required this.radius,
    required this.speed,
    required this.width,
    required this.damage,
    required this.collapsing,
    required this.color,
  });
}

class FerroTriangle {
  Offset position;
  Offset velocity;
  final double seed;

  FerroTriangle({
    required this.position,
    required this.velocity,
    required this.seed,
  });
}

class FerroNetLine {
  Offset start;
  Offset end;
  double health;
  double growTimer;
  final double growDelay;
  final double growDuration;
  bool cut = false;

  FerroNetLine({
    required this.start,
    required this.end,
    this.health = 1.0,
    this.growTimer = 0.0,
    this.growDelay = 0.0,
    this.growDuration = 1.2,
  });

  double get growProgress {
    if (growDuration <= 0) return 1.0;
    return ((growTimer - growDelay) / growDuration).clamp(0.0, 1.0);
  }

  bool get isActive => growProgress >= 1.0;
}

class OuroborosMine {
  Offset position;
  double timer;
  final double armTime;
  final double lifeTime;
  final double radius;
  bool hasHit = false;
  bool isDead = false;

  OuroborosMine({
    required this.position,
    this.timer = 0.0,
    this.armTime = 0.82,
    this.lifeTime = 5.2,
    this.radius = 58.0,
  });

  bool get isActive => timer >= armTime;
  double get armProgress => (timer / armTime).clamp(0.0, 1.0).toDouble();
  double get lifeProgress => lifeTime <= 0
      ? 1.0
      : ((timer - armTime) / lifeTime).clamp(0.0, 1.0).toDouble();
}

class PrismLaserSegment {
  final Offset start;
  final Offset end;

  PrismLaserSegment({required this.start, required this.end});
}

class PrismClone {
  Offset position;
  bool real;
  final double phaseOffset;
  double contactCooldown = 0.0;

  PrismClone({
    required this.position,
    required this.real,
    required this.phaseOffset,
  });
}

class PrismShard {
  Offset position;
  Offset velocity;
  double angle;
  final double angularVelocity;
  final double size;
  final double seed;
  double contactCooldown = 0.0;

  PrismShard({
    required this.position,
    required this.velocity,
    required this.angle,
    required this.angularVelocity,
    required this.size,
    required this.seed,
  });
}

class AstrolabeFrozenProjectile {
  Offset position;
  Offset returnVelocity;
  final Color color;
  final double radius;
  final double damage;
  double timer = 0.0;
  final double releaseTime;

  AstrolabeFrozenProjectile({
    required this.position,
    required this.returnVelocity,
    required this.color,
    required this.radius,
    this.damage = 9.5,
    this.releaseTime = 3.0,
  });

  double get progress => (timer / releaseTime).clamp(0.0, 1.0).toDouble();
}

class AstrolabeTimeSnare {
  Offset position;
  final double radius;
  final double seed;
  double timer = 0.0;
  bool detonated = false;

  AstrolabeTimeSnare({
    required this.position,
    required this.radius,
    required this.seed,
  });
}

class ResonanceChladniPlate {
  Offset position;
  final double radius;
  final double seed;
  double timer;
  bool detonated = false;

  ResonanceChladniPlate({
    required this.position,
    required this.radius,
    required this.seed,
    this.timer = 0.0,
  });

  double get chargeProgress => (timer / 1.18).clamp(0.0, 1.0).toDouble();
}

class ResonanceShockwave {
  Offset center;
  double radius;
  final double speed;
  final double width;
  final double damage;
  bool hasHit = false;
  bool isDead = false;

  ResonanceShockwave({
    required this.center,
    required this.radius,
    required this.speed,
    required this.width,
    required this.damage,
  });
}

class AlgorithmBlock {
  Offset position;
  Offset velocity;
  final double size;
  final double seed;
  double timer = 0.0;
  bool launched = false;
  bool hasHit = false;

  AlgorithmBlock({
    required this.position,
    required this.velocity,
    required this.size,
    required this.seed,
  });
}

class AlgorithmQrTile {
  Offset center;
  final double size;
  final bool dark;
  final double delay;
  double timer = 0.0;
  bool hasHit = false;

  AlgorithmQrTile({
    required this.center,
    required this.size,
    required this.dark,
    required this.delay,
  });

  double get localTime => timer - delay;
  bool get isActive =>
      dark
      ? localTime >= 1.0 && localTime <= 1.48
      : localTime >= 1.92 && localTime <= 2.40;
  bool get isDead => localTime > 2.72;
}

class AlgorithmMazeWall {
  final Offset start;
  final Offset end;
  final double delay;
  double timer = 0.0;

  AlgorithmMazeWall({
    required this.start,
    required this.end,
    required this.delay,
  });

  double get growProgress =>
      ((timer - delay) / 0.82).clamp(0.0, 1.0).toDouble();
  bool get isSolid => growProgress >= 1.0;
}

class AlgorithmTrap {
  Offset position;
  final double radius;
  final double seed;
  double timer = 0.0;
  bool hasHit = false;

  AlgorithmTrap({
    required this.position,
    required this.radius,
    required this.seed,
  });

  bool get armed => timer >= 0.82;
  bool get active => timer >= 0.82 && timer <= 1.24;
  bool get isDead => timer > 1.55;
}

class KochColdBeam {
  Offset origin;
  final double angle;
  final double length;
  final double width;
  final double telegraphTime;
  final double activeTime;
  final double slowDuration;
  final double seed;
  double timer = 0.0;
  bool hasHit = false;

  KochColdBeam({
    required this.origin,
    required this.angle,
    required this.length,
    required this.width,
    required this.seed,
    this.telegraphTime = 0.64,
    this.activeTime = 0.46,
    this.slowDuration = 2.2,
  });

  bool get isActive => timer >= telegraphTime;
  bool get isDead => timer > telegraphTime + activeTime;
  double get chargeProgress =>
      (timer / telegraphTime).clamp(0.0, 1.0).toDouble();
  double get activeProgress => activeTime <= 0
      ? 1.0
      : ((timer - telegraphTime) / activeTime).clamp(0.0, 1.0).toDouble();
}

class KochIcePatch {
  Offset position;
  final double radius;
  final double lifeTime;
  final double seed;
  double timer = 0.0;

  KochIcePatch({
    required this.position,
    required this.radius,
    required this.seed,
    this.lifeTime = 5.6,
  });

  double get progress => (timer / lifeTime).clamp(0.0, 1.0).toDouble();
  bool get isDead => timer > lifeTime;
}

class KochShard {
  Offset position;
  Offset velocity;
  final double size;
  final double seed;
  double timer = 0.0;

  KochShard({
    required this.position,
    required this.velocity,
    required this.size,
    required this.seed,
  });
}

class KochAvalanche {
  final int side;
  final Offset anchor;
  final double gapCenter;
  final double gapHalf;
  final double width;
  final double length;
  final double warningTime;
  final double activeTime;
  final double seed;
  double timer = 0.0;
  bool hasHit = false;

  KochAvalanche({
    required this.side,
    required this.anchor,
    required this.gapCenter,
    required this.gapHalf,
    required this.width,
    required this.length,
    required this.seed,
    this.warningTime = 0.78,
    this.activeTime = 2.15,
  });

  bool get isActive => timer >= warningTime;
  bool get isDead => timer > warningTime + activeTime + 0.18;
  double get chargeProgress =>
      (timer / warningTime).clamp(0.0, 1.0).toDouble();
  double get sweepProgress => activeTime <= 0
      ? 1.0
      : ((timer - warningTime) / activeTime).clamp(0.0, 1.0).toDouble();
}

class PrimeTriangleTrial {
  final Offset center;
  final double startRadius;
  final double endRadius;
  final double glyphRadius;
  final double duration;
  final double rotation;
  double timer = 0.0;
  double solvedTimer = 0.0;
  double resetFlash = 0.0;
  int glyphIndex = 0;
  bool solved = false;
  bool lethalTriggered = false;
  final List<Offset> path = [];

  PrimeTriangleTrial({
    required this.center,
    required this.startRadius,
    required this.endRadius,
    required this.glyphRadius,
    required this.rotation,
    this.duration = 11.5,
  });

  double get progress => (timer / duration).clamp(0.0, 1.0).toDouble();
  double get radius =>
      startRadius + (endRadius - startRadius) * progress * progress;
  bool get isDead => solved && solvedTimer > 1.45;

  List<Offset> get boundaryVertices {
    return [
      for (var i = 0; i < 3; i++)
        center +
            Offset(
                  cos(rotation - pi / 2 + i * 2 * pi / 3),
                  sin(rotation - pi / 2 + i * 2 * pi / 3),
                ) *
                radius,
    ];
  }

  List<Offset> get glyphs {
    return [
      for (var i = 0; i < 3; i++)
        center +
            Offset(
                  cos(rotation - pi / 2 + i * 2 * pi / 3),
                  sin(rotation - pi / 2 + i * 2 * pi / 3),
                ) *
                glyphRadius,
    ];
  }
}

class PrimeErasureField {
  final Offset center;
  final List<Offset> safeZones;
  final double safeRadius;
  final double radius;
  final double warningTime;
  final double activeTime;
  final double seed;
  double timer = 0.0;
  bool hasHit = false;

  PrimeErasureField({
    required this.center,
    required this.safeZones,
    required this.safeRadius,
    required this.radius,
    required this.seed,
    this.warningTime = 1.72,
    this.activeTime = 1.05,
  });

  bool get isActive => timer >= warningTime;
  bool get isDead => timer > warningTime + activeTime + 0.35;
  double get chargeProgress =>
      (timer / warningTime).clamp(0.0, 1.0).toDouble();
  double get activeProgress => activeTime <= 0
      ? 1.0
      : ((timer - warningTime) / activeTime).clamp(0.0, 1.0).toDouble();
}

class Boss {
  Offset position;
  double maxHealth;
  late double health;
  double size = 80.0;
  double speed = 40.0;
  double mathAttackTimer = 0.0;
  double shootTimer = 0.0;
  double summonTimer = 0.0;
  double patternAngle = 0.0;
  double contactCooldown = 0.0;
  double vulnerabilityTimer = 0.0;
  double hitFlashTimer = 0.0;
  double phaseTransitionTimer = 0.0;
  int attackSequence = 0;
  BossPhase previousPhase = BossPhase.sentinel;
  final BossArchetype archetype;
  final List<TesseractShard> tesseractShards = [];
  final List<PulsarRing> pulsarRings = [];
  double pulsarLearnedAngle = 0.0;
  double pulsarLearnedDistance = 320.0;
  double pulsarLearningStrength = 0.0;
  double pulsarSupernovaTimer = 0.0;
  double pulsarSafeAngle = 0.0;
  double pulsarSafeRadius = 360.0;
  bool pulsarSupernovaDetonated = false;
  final List<FerroTriangle> ferroTriangles = [];
  final List<FerroNetLine> ferroNetLines = [];
  Offset ferroVelocity = Offset.zero;
  Offset ferroNetCenter = Offset.zero;
  double ferroLearnedAngle = 0.0;
  double ferroLearnedDistance = 260.0;
  double ferroLearningStrength = 0.0;
  double ferroNetCollapseTimer = 0.0;
  int ferroNetCycle = 0;
  final List<OuroborosMine> ouroborosMines = [];
  double ouroborosWhipTimer = 0.0;
  double ouroborosWhipAngle = 0.0;
  double ouroborosCircleTimer = 0.0;
  double ouroborosCircleCooldown = 0.0;
  double ouroborosCircleRadius = 0.0;
  double ouroborosCircleStartRadius = 0.0;
  double ouroborosCircleDuration = 0.0;
  double ouroborosCircleStartHealth = 0.0;
  double ouroborosCircleRequiredDamage = 0.0;
  Offset ouroborosCircleCenter = Offset.zero;
  final List<PrismLaserSegment> prismLaserSegments = [];
  double prismLaserElapsed = 99.0;
  double prismLaserTelegraphTime = 0.78;
  double prismLaserActiveTime = 0.58;
  double prismLaserCooldown = 0.0;
  bool prismLaserHasHit = false;
  final List<PrismClone> prismClones = [];
  int prismRealCloneIndex = 0;
  double prismCloneShuffleTimer = 0.0;
  final List<PrismShard> prismShards = [];
  final List<AstrolabeFrozenProjectile> astrolabeFrozenProjectiles = [];
  final List<AstrolabeTimeSnare> astrolabeTimeSnares = [];
  double astrolabeTimeBreakCooldown = 0.0;
  double astrolabePendulumTimer = 0.0;
  double astrolabeLearnedAngle = 0.0;
  double astrolabeLearnedDistance = 300.0;
  double astrolabeLearningStrength = 0.0;
  final List<ResonanceChladniPlate> resonanceChladniPlates = [];
  final List<ResonanceShockwave> resonanceShockwaves = [];
  double resonanceLearnedAngle = 0.0;
  double resonanceLearnedDistance = 300.0;
  double resonanceLearningStrength = 0.0;
  double resonanceBpmTimer = 0.0;
  double resonanceBarrierRadius = 0.0;
  final List<AlgorithmBlock> algorithmBlocks = [];
  final List<AlgorithmQrTile> algorithmQrTiles = [];
  final List<AlgorithmMazeWall> algorithmMazeWalls = [];
  final List<AlgorithmTrap> algorithmTraps = [];
  Offset algorithmMazeOrigin = Offset.zero;
  Offset algorithmMazeExit = Offset.zero;
  double algorithmLearnedAngle = 0.0;
  double algorithmLearnedDistance = 160.0;
  double algorithmLearningStrength = 0.0;
  double algorithmMazeScroll = 0.0;
  double algorithmMazeTimer = 99.0;
  double algorithmTrapTimer = 0.0;
  int algorithmMazeSeed = 0;
  final List<KochColdBeam> kochColdBeams = [];
  final List<KochIcePatch> kochIcePatches = [];
  final List<KochShard> kochShards = [];
  final List<KochAvalanche> kochAvalanches = [];
  double kochLearnedAngle = 0.0;
  double kochLearnedDistance = 180.0;
  double kochLearningStrength = 0.0;
  double kochAvalancheTimer = 0.0;
  int kochBlizzardSeed = 0;
  PrimeTriangleTrial? primeTriangleTrial;
  final List<PrimeErasureField> primeErasureFields = [];
  double primeLearnedAngle = 0.0;
  double primeLearningStrength = 0.0;
  double primeTriangleCooldown = 0.0;
  double primeErasureTimer = 0.0;
  double primeSpiralPulseTimer = 0.0;

  BossAnimState animState = BossAnimState.idle;
  int currentFrame = 0;
  double frameTimer = 0.0;

  Boss({
    required this.position,
    this.maxHealth = 220000.0,
    this.archetype = BossArchetype.tesseract,
  }) {
    health = maxHealth;
  }

  BossBehaviorFamily get behaviorFamily => archetype.behaviorFamily;

  double get healthRatio => (health / maxHealth).clamp(0.0, 1.0);

  BossPhase get phase {
    if (archetype == BossArchetype.tesseract) {
      if (healthRatio > 0.5) return BossPhase.sentinel;
      if (healthRatio > 0.1) return BossPhase.fracture;
      return BossPhase.overload;
    }
    if (healthRatio > 0.7) return BossPhase.sentinel;
    if (healthRatio > 0.35) return BossPhase.fracture;
    return BossPhase.overload;
  }

  String get phaseName {
    return switch (archetype) {
      BossArchetype.coreWarden => switch (phase) {
        BossPhase.sentinel => 'СТРАЖ ЯДРА',
        BossPhase.fracture => 'РАСКОЛ КОНТУРА',
        BossPhase.overload => 'ПЕРЕГРУЗКА',
      },
      BossArchetype.forgeArchitect => switch (phase) {
        BossPhase.sentinel => 'КАРКАС КУЗНИЦЫ',
        BossPhase.fracture => 'СБОРКА БРОНИ',
        BossPhase.overload => 'ТИТАН-ФОРМА',
      },
      BossArchetype.nullSovereign => switch (phase) {
        BossPhase.sentinel => 'ОБОЛОЧКА НУЛЯ',
        BossPhase.fracture => 'ЗЕРКАЛЬНЫЙ СДВИГ',
        BossPhase.overload => 'ИСТИННЫЙ НУЛЬ',
      },
      BossArchetype.tesseract => switch (phase) {
        BossPhase.sentinel => 'ГРАНИ ГИПЕРКУБА',
        BossPhase.fracture => 'РАЗВЕРТКА ТЕССЕРАКТА',
        BossPhase.overload => 'ВОСЕМЬ КУБИКОВ',
      },
      BossArchetype.pulsar => switch (phase) {
        BossPhase.sentinel => 'СПИРАЛИ АРХИМЕДА',
        BossPhase.fracture => 'СЖАТИЕ ЯДРА',
        BossPhase.overload => 'СВЕРХНОВАЯ',
      },
      BossArchetype.ferroSwarm => switch (phase) {
        BossPhase.sentinel => 'ЖИДКИЙ ШАР',
        BossPhase.fracture => 'ТРИ МАГНИТНЫЕ ЗМЕИ',
        BossPhase.overload => 'ЗАХЛОПЫВАЮЩАЯСЯ СЕТЬ',
      },
      BossArchetype.ouroboros => switch (phase) {
        BossPhase.sentinel => 'УЗЕЛ БЕСКОНЕЧНОСТИ',
        BossPhase.fracture => 'ЛАЗЕРНАЯ НИТЬ',
        BossPhase.overload => 'СЖИМАЮЩИЙСЯ КРУГ',
      },
      BossArchetype.prism => switch (phase) {
        BossPhase.sentinel => 'РИКОШЕТНЫЙ ЛУЧ',
        BossPhase.fracture => 'ЧЕТЫРЕ ГОЛОГРАММЫ',
        BossPhase.overload => 'СТЕКЛЯННЫЕ ОСКОЛКИ',
      },
      BossArchetype.astrolabe => switch (phase) {
        BossPhase.sentinel => 'ЗУБЧАТЫЕ КОЛЬЦА',
        BossPhase.fracture => 'СЛОМАННОЕ ВРЕМЯ',
        BossPhase.overload => 'МАЯТНИКИ ХРОНОСА',
      },
      BossArchetype.resonance => switch (phase) {
        BossPhase.sentinel => 'ФИГУРЫ ХЛАДНИ',
        BossPhase.fracture => 'СИНУСОИДНЫЕ НОЖНИЦЫ',
        BossPhase.overload => 'BPM-БАРЬЕР',
      },
      BossArchetype.algorithm => switch (phase) {
        BossPhase.sentinel => 'ПАТТЕРН-ПЛАНЕР',
        BossPhase.fracture => 'QR-ДЕТОНАЦИЯ',
        BossPhase.overload => 'ЛАБИРИНТ КРУСКАЛА',
      },
      BossArchetype.kochFractal => switch (phase) {
        BossPhase.sentinel => 'ХОЛОДНЫЙ ГЕКСАГОН',
        BossPhase.fracture => 'ГЛУБИНА ФРАКТАЛА',
        BossPhase.overload => 'СНЕЖНАЯ БУРЯ',
      },
      BossArchetype.primeArchitect => switch (phase) {
        BossPhase.sentinel => 'ЗОЛОТОЕ СЕЧЕНИЕ',
        BossPhase.fracture => 'СЖИМАЮЩИЙСЯ ТРЕУГОЛЬНИК',
        BossPhase.overload => 'БЕЛЫЙ КРУГ',
      },
    };
  }

  MathQuestion generateMathQuestion() {
    final rand = Random();
    final type = rand.nextInt(3);
    late String question;
    late int correctAnswer;

    if (type == 0) {
      final a = rand.nextInt(12) + 4;
      final b = rand.nextInt(9) + 2;
      correctAnswer = a + b;
      question = 'КОД ЯДРА: $a + $b = ?';
    } else if (type == 1) {
      final b = rand.nextInt(9) + 3;
      final correct = rand.nextInt(12) + 4;
      final a = correct + b;
      correctAnswer = correct;
      question = 'КОД ЯДРА: $a - $b = ?';
    } else {
      final start = rand.nextInt(5) + 1;
      final step = rand.nextInt(4) + 2;
      final second = start + step;
      final third = second + step;
      correctAnswer = third + step;
      question = 'СИНХРОНИЗАЦИЯ: $start, $second, $third, ?';
    }

    final wrongAnswers = <int>{};
    while (wrongAnswers.length < 2) {
      var deviation = rand.nextInt(7) - 3;
      if (deviation == 0) deviation = 2;
      final answer = correctAnswer + deviation;
      if (answer >= 0 && answer != correctAnswer) wrongAnswers.add(answer);
    }

    final options = [correctAnswer, ...wrongAnswers]..shuffle();
    return MathQuestion(
      question,
      options.map((answer) => answer.toString()).toList(),
      options.indexOf(correctAnswer),
    );
  }
}
