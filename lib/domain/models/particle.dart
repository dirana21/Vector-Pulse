import 'package:flutter/material.dart';

class Particle {
  Offset position;
  Offset velocity; 
  double life; 
  final double
  maxLife; 
  final Color color;

  Particle({
    required this.position,
    required this.velocity,
    required this.color,
    this.life = 0.6, 
    this.maxLife = 0.6,
  });
}
