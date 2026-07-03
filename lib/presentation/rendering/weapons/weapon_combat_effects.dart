part of 'weapon_painter.dart';

void _paintHeroSkillStates(
  Canvas canvas,
  GameEngine engine,
  double time,
) {
  final player = engine.player;
  final color = engine.activeSkillDef.color;

  final shield = engine.vanguardShield;
  if (shield != null) {
    final rect = Rect.fromCircle(
      center: player.position,
      radius: shield.radius,
    );
    canvas.drawArc(
      rect,
      shield.direction - shield.arc / 2,
      shield.arc,
      false,
      Paint()
        ..color = color.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawArc(
      rect,
      shield.direction - shield.arc / 2,
      shield.arc,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  final hive = engine.droneHive;
  if (hive != null) {
    canvas.drawCircle(
      hive.anchor,
      56 + sin(time * 8) * 5,
      Paint()
        ..color = Colors.lightGreenAccent.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  final circuit = engine.livingCircuit;
  if (circuit != null && circuit.points.length > 1) {
    final path = Path()
      ..moveTo(circuit.points.first.dx, circuit.points.first.dy);
    for (final point in circuit.points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = circuit.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.86)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(3.0, circuit.width * 0.22)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  final beam = engine.heliosBeam;
  if (beam != null) {
    final dir = Offset(cos(beam.angle), sin(beam.angle));
    canvas.drawLine(
      player.position - dir * 820,
      player.position + dir * 820,
      Paint()
        ..color = Colors.orangeAccent.withValues(alpha: 0.5)
        ..strokeWidth = beam.width
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawLine(
      player.position - dir * 820,
      player.position + dir * 820,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.82)
        ..strokeWidth = max(4.0, beam.width * 0.18)
        ..strokeCap = StrokeCap.round,
    );
  }

  final megaDisc = engine.megaDisc;
  if (megaDisc != null) {
    canvas.drawCircle(
      megaDisc.position,
      32 + sin(time * 18) * 4,
      Paint()
        ..color = Colors.pinkAccent.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(
      megaDisc.position,
      19,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  final dome = engine.counterforceDome;
  if (dome != null) {
    final pulse = 1.0 + min(1.0, dome.charge / 10) * 0.15;
    canvas.drawCircle(
      player.position,
      dome.radius * pulse,
      Paint()
        ..color = Colors.blueAccent.withValues(alpha: 0.17)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      player.position,
      dome.radius * pulse,
      Paint()
        ..color = Colors.lightBlueAccent.withValues(alpha: 0.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
  }

  final judgement = engine.oracleJudgement;
  if (judgement != null) {
    final progress = (1.0 - judgement.timer / 1.5).clamp(0.0, 1.0).toDouble();
    final radius = 92 + progress * 52;
    canvas.drawCircle(
      judgement.position,
      radius,
      Paint()
        ..color = Colors.amberAccent.withValues(alpha: 0.16)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      judgement.position,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.86)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 + progress * 5,
    );
  }

  final gate = engine.vectorGate;
  if (gate != null) {
    canvas.drawLine(
      gate.start,
      gate.end,
      Paint()
        ..color = Colors.cyanAccent.withValues(alpha: 0.62)
        ..strokeWidth = 28
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawLine(
      gate.start,
      gate.end,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  final tether = engine.orbitalTether;
  if (tether != null) {
    for (var i = 0; i < tether.nodes.length; i++) {
      final a = tether.nodes[i];
      final b = tether.nodes[(i + 1) % tether.nodes.length];
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = Colors.greenAccent.withValues(alpha: 0.42)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        a,
        player.position,
        Paint()
          ..color = Colors.greenAccent.withValues(alpha: 0.24)
          ..strokeWidth = 3,
      );
      canvas.drawCircle(a, 10, Paint()..color = Colors.white);
    }
  }

  final jet = engine.quasarJet;
  if (jet != null) {
    final dir = Offset(cos(jet.angle), sin(jet.angle));
    if (jet.isCharging) {
      canvas.drawCircle(
        player.position + dir * 54,
        30 + sin(time * 20) * 6,
        Paint()
          ..color = Colors.yellowAccent.withValues(alpha: 0.65)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    } else if (jet.isBeaming) {
      canvas.drawLine(
        player.position + dir * 28,
        player.position + dir * 980,
        Paint()
          ..color = Colors.yellowAccent.withValues(alpha: 0.58)
          ..strokeWidth = jet.width
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
      canvas.drawLine(
        player.position + dir * 28,
        player.position + dir * 980,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.86)
          ..strokeWidth = max(5.0, jet.width * 0.16)
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  final net = engine.sapperNet;
  if (net != null) {
    for (var i = 0; i < net.nodes.length; i++) {
      final a = net.nodes[i];
      final b = net.nodes[(i + 1) % net.nodes.length];
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = Colors.redAccent.withValues(alpha: 0.55)
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(
        a,
        net.triggerRadius * 0.35,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }
  }

  final loop = engine.temporalLoop;
  if (loop != null) {
    var drawn = 0;
    for (final entry in loop.history.entries) {
      if (drawn >= 18 || entry.value.isEmpty) break;
      final index = max(
        0,
        entry.value.length - (loop.shadowDelay * 20).round() - 1,
      );
      final shadow = entry.value[index];
      canvas.drawCircle(
        shadow,
        max(8.0, entry.key.size * 0.45),
        Paint()
          ..color = Colors.lightBlueAccent.withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      drawn++;
    }
  }

  final tectonic = engine.tectonicSkill;
  if (tectonic != null) {
    for (final line in tectonic.lines) {
      canvas.drawLine(
        line.start,
        line.end,
        Paint()
          ..color = Colors.deepOrangeAccent.withValues(alpha: 0.5)
          ..strokeWidth = 26
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      canvas.drawLine(
        line.start,
        line.end,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  final turret = engine.valkyrieTurret;
  if (turret != null) {
    canvas.drawCircle(
      player.position,
      64 + sin(time * 12) * 6,
      Paint()
        ..color = Colors.purpleAccent.withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  final citadel = engine.obsidianCitadel;
  if (citadel != null) {
    canvas.drawCircle(
      citadel.center,
      citadel.radius,
      Paint()
        ..color = Colors.deepOrangeAccent.withValues(alpha: 0.16)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      citadel.center,
      citadel.radius,
      Paint()
        ..color = Colors.deepOrangeAccent.withValues(alpha: 0.68)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }
}

void _paintBossHazards(Canvas canvas, GameEngine engine) {
  for (final hazard in engine.bossHazards) {
    final active = hazard.isActive;
    final color = active ? Colors.white : hazard.color;
    final progress = active
        ? hazard.activeProgress
        : hazard.telegraphProgress;
    final pulse = 0.45 + sin(engine.totalGameTime * 16) * 0.18;
    final alpha = active
        ? 0.58 * (1 - progress * 0.45)
        : 0.18 + progress * 0.22;

    if (hazard.type == BossHazardType.forgeSlam ||
        hazard.type == BossHazardType.nullRift) {
      final radius =
          hazard.radius * (active ? 1.0 + progress * 0.12 : progress);
      final fill = Paint()
        ..color = hazard.color.withValues(alpha: alpha * 0.35)
        ..style = PaintingStyle.fill;
      final stroke = Paint()
        ..color = color.withValues(alpha: active ? 0.95 : 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 6 : 3 + progress * 3;
      canvas.drawCircle(hazard.start, max(8.0, radius), fill);
      canvas.drawCircle(hazard.start, max(8.0, radius), stroke);

      if (hazard.type == BossHazardType.nullRift) {
        for (var i = 0; i < 3; i++) {
          canvas.drawArc(
            Rect.fromCircle(
              center: hazard.start,
              radius: hazard.radius * (0.42 + i * 0.22),
            ),
            engine.totalGameTime * (i.isEven ? 1.7 : -1.4) + i,
            pi * (0.55 + pulse * 0.25),
            false,
            Paint()
              ..color = const Color(
                0xFF18FFFF,
              ).withValues(alpha: active ? 0.55 : 0.35)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.2,
          );
        }
      } else {
        final cross = hazard.radius * 0.72;
        canvas.drawLine(
          hazard.start - Offset(cross, 0),
          hazard.start + Offset(cross, 0),
          stroke,
        );
        canvas.drawLine(
          hazard.start - Offset(0, cross),
          hazard.start + Offset(0, cross),
          stroke,
        );
      }
      continue;
    }

    if ((hazard.end - hazard.start).distance == 0) continue;
    final lineCap = hazard.type == BossHazardType.tesseractAxisLaser
        ? StrokeCap.square
        : StrokeCap.round;
    final linePaint = Paint()
      ..color = hazard.color.withValues(alpha: active ? 0.75 : alpha)
      ..strokeWidth = active
          ? hazard.width * 1.8
          : hazard.width * (0.55 + progress * 0.45)
      ..strokeCap = lineCap;
    if (hazard.type != BossHazardType.tesseractAxisLaser) {
      linePaint.maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        active ? 10 : 5,
      );
    }
    final corePaint = Paint()
      ..color = color.withValues(alpha: active ? 0.92 : 0.78)
      ..strokeWidth = active
          ? max(8.0, hazard.width * 0.35)
          : 2 + progress * 4
      ..strokeCap = lineCap;
    canvas.drawLine(hazard.start, hazard.end, linePaint);
    canvas.drawLine(hazard.start, hazard.end, corePaint);
  }
}
