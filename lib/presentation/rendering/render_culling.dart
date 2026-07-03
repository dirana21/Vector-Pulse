import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';

class RenderCulling {
  static Rect visibleWorldRect(GameEngine engine, {double padding = 0}) {
    if (engine.screenSize == Size.zero) return Rect.largest;
    final halfWidth = engine.screenSize.width / (2 * GameEngine.cameraZoom);
    final halfHeight = engine.screenSize.height / (2 * GameEngine.cameraZoom);
    return Rect.fromCenter(
      center: engine.player.position,
      width: halfWidth * 2 + padding * 2,
      height: halfHeight * 2 + padding * 2,
    );
  }

  static bool circleIsVisible(Rect view, Offset center, double radius) {
    return view.overlaps(Rect.fromCircle(center: center, radius: radius));
  }

  static bool lineIsVisible(
    Rect view,
    Offset start,
    Offset end, {
    double padding = 0,
  }) {
    final bounds = Rect.fromLTRB(
      math.min(start.dx, end.dx) - padding,
      math.min(start.dy, end.dy) - padding,
      math.max(start.dx, end.dx) + padding,
      math.max(start.dy, end.dy) + padding,
    );
    return view.overlaps(bounds);
  }
}
