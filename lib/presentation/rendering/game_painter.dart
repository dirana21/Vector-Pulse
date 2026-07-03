import 'package:flutter/material.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/presentation/rendering/environment_painter.dart';
import 'package:vector_pulse/presentation/rendering/weapons/weapon_painter.dart';
import 'package:vector_pulse/presentation/rendering/entity_painter.dart';
import 'package:vector_pulse/presentation/rendering/render_culling.dart';

class GamePainter extends CustomPainter {
  final GameEngine engine;

  
  GamePainter(this.engine);

  @override
  void paint(Canvas canvas, Size size) {
    if (engine.screenSize == Size.zero) return;

    
    canvas.translate(size.width / 2, size.height / 2);

    
    canvas.scale(GameEngine.cameraZoom);

    
    canvas.translate(-engine.player.position.dx, -engine.player.position.dy);
    canvas.clipRect(RenderCulling.visibleWorldRect(engine, padding: 180));

    
    EnvironmentPainter.paint(canvas, engine);
    EntityPainter.paint(canvas, engine);
    WeaponPainter.paint(canvas, engine);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
