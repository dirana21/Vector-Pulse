import 'package:flutter/material.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/presentation/rendering/render_culling.dart';

class UiEffectsPainter {
  static void paint(Canvas canvas, GameEngine engine) {
    if (!engine.showDamageNumbers) return;
    final view = RenderCulling.visibleWorldRect(engine, padding: 140);

    
    for (var dmg in engine.damagePopups) {
      
      if (!RenderCulling.circleIsVisible(view, dmg.position, 80)) continue;
      double progress = (dmg.life / 0.5).clamp(0.0, 1.0);
      double floatY = dmg.position.dy - (1.0 - progress) * 30.0;

      final textStyle = TextStyle(
        
        color: dmg.color.withValues(alpha: progress),
        fontSize: 18.0,
        fontWeight: FontWeight.bold,
        shadows: [
          Shadow(
            color: Colors.black.withValues(alpha: progress),
            blurRadius: 3,
            offset: const Offset(1, 1),
          ),
        ],
      );

      final textSpan = TextSpan(
        text: dmg.text, 
        style: textStyle,
      );

      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(
          dmg.position.dx - textPainter.width / 2,
          floatY - textPainter.height / 2,
        ),
      );
    }
  }
}
