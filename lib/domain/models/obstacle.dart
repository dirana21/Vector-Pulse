import 'package:flutter/material.dart';

class Obstacle {
  Offset position;
  final double radius;
  double health;
  final double maxHealth;
  final bool isDestroyable;

  Obstacle({
    required this.position,
    this.radius = 50.0,
    this.health = 400.0,
    this.isDestroyable = true,
  }) : maxHealth = health;
}
