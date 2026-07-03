import 'package:flutter/material.dart';

enum EnemyType { standard, fast, tank, dasher, swarmer, zigzag, charger }

class Enemy {
  Offset position;
  double size;
  double speed;
  EnemyType type;
  int mapId;
  double maxHealth;
  late double health;
  double damage;
  bool isDead = false;
  double hitFlashTimer = 0.0;

  double stateTimer = 0.0;
  int state = 0;
  Offset dashDir = Offset.zero;
  double abilityTimer;
  double contactCooldown = 0.0;
  double visualPulse = 0.0;
  final double visualSeed;
  double stunTimer = 0.0;
  double slowTimer = 0.0;
  double slowMultiplier = 1.0;
  double burnTimer = 0.0;
  double burnDps = 0.0;
  double bleedTimer = 0.0;
  double bleedDps = 0.0;
  double vulnerabilityTimer = 0.0;
  double vulnerabilityMult = 1.0;

  
  int currentFrame = 0;
  double frameTimer = 0.0;

  Enemy({
    required this.position,
    required this.size,
    required this.speed,
    required this.type,
    this.mapId = 1,
    required this.maxHealth,
    required this.damage,
    this.abilityTimer = 0.0,
    this.visualSeed = 0.0,
  }) {
    health = maxHealth;
  }
}
