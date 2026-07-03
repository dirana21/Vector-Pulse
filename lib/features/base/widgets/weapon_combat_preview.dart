import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/core/assets/sprite_cache.dart';
import 'package:vector_pulse/game/systems/systems.dart';
import 'package:vector_pulse/game/systems/weapon_loadout.dart';
import 'package:vector_pulse/data/synergies/synergy_registry.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/particle.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/presentation/rendering/game_painter.dart';

class WeaponCombatPreview extends StatefulWidget {
  final WeaponType weaponType;
  final BorderRadius borderRadius;

  const WeaponCombatPreview({
    super.key,
    required this.weaponType,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
  });

  @override
  State<WeaponCombatPreview> createState() => _WeaponCombatPreviewState();
}

class _WeaponCombatPreviewState extends State<WeaponCombatPreview>
    with SingleTickerProviderStateMixin {
  static const List<Offset> _targetPositions = [
    Offset(85, 0),
    Offset(145, -62),
    Offset(145, 62),
  ];

  late Ticker _ticker;
  late GameEngine _engine;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _resetDemo();
    SpriteCache.loadAll().then((_) {
      if (mounted) setState(() {});
    });
    _ticker = createTicker(_tick)..start();
  }

  @override
  void didUpdateWidget(covariant WeaponCombatPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weaponType != widget.weaponType) {
      _lastElapsed = Duration.zero;
      _resetDemo();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _tick(Duration elapsed) {
    if (_lastElapsed == Duration.zero) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = min(0.05, (elapsed - _lastElapsed).inMicroseconds / 1000000.0);
    _lastElapsed = elapsed;
    _advanceDemo(dt);
    if (mounted) setState(() {});
  }

  void _resetDemo() {
    _engine = GameEngine(selectedCharacter: gameCharacters.first);
    _engine
      ..targetPos = Offset.zero
      ..merchant = null
      ..obstacles.clear()
      ..crystalDrops.clear()
      ..goldDrops.clear()
      ..expDrops.clear()
      ..powerUps.clear()
      ..currentSpawnInterval = double.infinity;

    _engine.player.position = Offset.zero;
    WeaponLoadout.equipOnly(_engine.player, widget.weaponType);
    _engine.enemies = _createTargets();
  }

  List<Enemy> _createTargets() {
    return List.generate(_targetPositions.length, (index) {
      return Enemy(
        position: _targetPositions[index],
        size: index == 0 ? 30 : 24,
        speed: 0,
        type: index == 0 ? EnemyType.standard : EnemyType.fast,
        maxHealth: 2500,
        damage: 0,
      );
    });
  }

  void _advanceDemo(double dt) {
    _engine.totalGameTime += dt;
    if (_engine.enemies.isNotEmpty) {
      _engine.enemies.first.position = Offset(
        65 + sin(_engine.totalGameTime * 1.4) * 45,
        sin(_engine.totalGameTime * 2.1) * 12,
      );
    }
    _engine.player.update(dt);
    WeaponSystem.update(_engine, dt);
    _engine
      ..expDrops.clear()
      ..goldDrops.clear()
      ..crystalDrops.clear()
      ..powerUps.clear();

    for (var i = _engine.damagePopups.length - 1; i >= 0; i--) {
      final popup = _engine.damagePopups[i];
      popup.position += const Offset(0, -60) * dt;
      popup.life -= dt;
      if (popup.life <= 0) _engine.damagePopups.removeAt(i);
    }

    for (var i = _engine.particles.length - 1; i >= 0; i--) {
      final Particle particle = _engine.particles[i];
      particle
        ..position += particle.velocity * dt
        ..life -= dt
        ..velocity *= 0.93;
      if (particle.life <= 0) _engine.particles.removeAt(i);
    }

    for (var index = 0; index < _engine.enemies.length; index++) {
      final enemy = _engine.enemies[index];
      enemy.frameTimer += dt;
      if (enemy.frameTimer >= 0.15) {
        enemy
          ..frameTimer = 0
          ..currentFrame = (enemy.currentFrame + 1) % 3;
      }
      if (enemy.isDead || enemy.health <= enemy.maxHealth * 0.1) {
        enemy
          ..isDead = false
          ..health = enemy.maxHealth
          ..position = index == 0
              ? const Offset(65, 0)
              : _targetPositions[index];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final synergy = synergyByEvolvedWeapon[widget.weaponType];
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _engine.screenSize = constraints.biggest;
          return DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black,
              gradient: synergy == null
                  ? null
                  : RadialGradient(
                      center: Alignment.center,
                      radius: 1.05,
                      colors: [
                        synergy.color.withValues(
                          alpha:
                              0.17 +
                              sin(_engine.totalGameTime * 2.4).abs() * 0.08,
                        ),
                        Colors.black,
                      ],
                    ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: GamePainter(_engine),
                  size: constraints.biggest,
                ),
                if (synergy != null)
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _EvolutionAuraPainter(
                        color: synergy.color,
                        time: _engine.totalGameTime,
                      ),
                    ),
                  ),
                if (synergy != null)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            synergy.color.withValues(alpha: 0.9),
                            Colors.white,
                            synergy.color.withValues(alpha: 0.9),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: synergy.color.withValues(alpha: 0.8),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            size: 13,
                            color: Colors.black,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppLocalizations.tr('evolution'),
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EvolutionAuraPainter extends CustomPainter {
  final Color color;
  final double time;

  const _EvolutionAuraPainter({required this.color, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) * 0.42;
    final arcPaint = Paint()
      ..color = color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(time * 0.45);
    for (var i = 0; i < 6; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius + i % 2 * 8),
        i * pi / 3,
        0.42,
        false,
        arcPaint,
      );
    }
    canvas.restore();

    final sparkPaint = Paint()..color = Colors.white.withValues(alpha: 0.8);
    for (var i = 0; i < 8; i++) {
      final angle = time * (0.7 + i * 0.03) + i * pi / 4;
      final orbit = radius + sin(time * 2 + i) * 8;
      canvas.drawCircle(
        center + Offset(cos(angle) * orbit, sin(angle) * orbit),
        1.5 + (i % 3),
        sparkPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EvolutionAuraPainter oldDelegate) => true;
}
