import 'package:flutter/material.dart';

class SpikeTrailRender {
  static void drawEffect(
    Canvas canvas,
    Offset center,
    double time,
    Color color, {
    bool evolved = false,
    double radiusScale = 1.0,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);

    
    void drawCrystal(
      double offsetX,
      double offsetY,
      double scale,
      double angle,
    ) {
      canvas.save();
      canvas.translate(offsetX, offsetY);
      canvas.rotate(angle);
      canvas.scale(scale);

      Path crystal = Path();
      crystal.moveTo(0, -20); 
      crystal.lineTo(8, 0); 
      crystal.lineTo(0, 5); 
      crystal.lineTo(-8, 0); 
      crystal.close();

      
      canvas.drawPath(crystal, Paint()..color = Colors.deepPurple[900]!);
      
      canvas.drawPath(
        crystal,
        Paint()
          ..color = color.withValues(alpha: 0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      
      canvas.drawCircle(
        const Offset(0, -18),
        3,
        Paint()
          ..color = color.withValues(alpha: 0.6)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );

      canvas.restore();
    }

    
    final scale = visualScale(evolved: evolved, radiusScale: radiusScale);
    drawCrystal(-8, 5, 0.7 * scale, -0.3);
    drawCrystal(8, 2, 0.9 * scale, 0.4);
    drawCrystal(0, 0, 1.2 * scale, 0.0);
    if (evolved) {
      drawCrystal(-20, 8, 0.9 * scale, -0.5);
      drawCrystal(20, 8, 0.9 * scale, 0.5);
    }

    canvas.restore();
  }

  static double visualScale({
    required bool evolved,
    required double radiusScale,
  }) {
    final safeRadiusScale = radiusScale < 0.6 ? 0.6 : radiusScale;
    return (evolved ? 1.55 : 1.0) * safeRadiusScale;
  }
}
