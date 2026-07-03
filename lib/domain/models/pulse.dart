import 'package:flutter/material.dart';

class Pulse {
  final Offset center;
  double radius;
  double maxRadius;

  Set<Object> hitTargets = {};

  Pulse({required this.center, this.radius = 10.0, this.maxRadius = 180.0});
}
