part of 'game_overlays.dart';

class BossWarningOverlay extends StatelessWidget {
  final GameEngine engine;

  const BossWarningOverlay({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    final incoming = engine.isBossWarningActive;
    final systemAlert = engine.bossSystemAlertTimer > 0;
    final arrived = engine.bossArrivalBannerTimer > 0;
    final phaseChanged = engine.bossPhaseBannerTimer > 0;
    if ((!incoming && !systemAlert && !arrived && !phaseChanged) ||
        engine.isGameOver ||
        engine.bossDefeated) {
      return const SizedBox.shrink();
    }

    final accent = phaseChanged
        ? engine.selectedMap.secondaryColor
        : systemAlert
        ? Colors.redAccent
        : engine.selectedMap.primaryColor;
    final pulse = 0.55 + (engine.totalGameTime * 5 % 1) * 0.35;
    final bannerIcon = phaseChanged
        ? Icons.change_circle
        : arrived
        ? Icons.warning
        : systemAlert
        ? Icons.report_problem
        : Icons.radar;
    final bannerTitle = phaseChanged
        ? context.lt(engine.bossPhaseBannerText)
        : arrived
        ? context.tr('boss_arrived')
        : systemAlert
        ? context.tr('system_alert')
        : context.tr('anomaly_detected');
    final bannerSubtitle = phaseChanged
        ? context.tr('combat_protocol_changed')
        : arrived
        ? context.tr('survival_protocol_active')
        : systemAlert
        ? '${context.lt(engine.selectedMap.bossName)} | ${context.trf('contact_in_seconds', {'seconds': engine.bossCountdownSeconds})}'
        : context.trf('contact_in_seconds', {
            'seconds': engine.bossCountdownSeconds,
          });
    return IgnorePointer(
      child: SafeArea(
        child: Align(
          alignment: const Alignment(0, -0.36),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 390),
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.08),
                  Colors.black.withValues(alpha: 0.92),
                  accent.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: accent.withValues(alpha: pulse),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: pulse * 0.45),
                  blurRadius: 24,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(bannerIcon, color: accent, size: 30),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    bannerTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    bannerSubtitle,
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BossIntroOverlay extends StatelessWidget {
  final GameEngine engine;

  const BossIntroOverlay({super.key, required this.engine});

  @override
  Widget build(BuildContext context) {
    if (!engine.isBossIntroActive ||
        engine.isGameOver ||
        engine.isLevelUp ||
        engine.isMathTime) {
      return const SizedBox.shrink();
    }

    final lines = engine.selectedMap.bossIntroLines.isEmpty
        ? [engine.selectedMap.bossName]
        : engine.selectedMap.bossIntroLines;
    var activeLine = (engine.bossIntroProgress * lines.length).floor();
    if (activeLine >= lines.length) activeLine = lines.length - 1;
    final phrase = lines[activeLine];
    final accent = engine.selectedMap.primaryColor;
    final enemyAccent = engine.selectedMap.secondaryColor;

    return IgnorePointer(
      child: Container(
        color: Colors.black.withValues(alpha: 0.96),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 620;
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        context.tr('sector_fight'),
                        style: TextStyle(
                          color: accent,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: _BossIntroScene(
                        engine: engine,
                        phrase: phrase,
                        compact: compact,
                        heroColor: engine.selectedCharacter.color,
                        bossColor: enemyAccent,
                        accent: accent,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _BossIntroLineRail(
                      lines: lines,
                      activeLine: activeLine,
                      color: enemyAccent,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BossIntroScene extends StatelessWidget {
  final GameEngine engine;
  final String phrase;
  final bool compact;
  final Color heroColor;
  final Color bossColor;
  final Color accent;

  const _BossIntroScene({
    required this.engine,
    required this.phrase,
    required this.compact,
    required this.heroColor,
    required this.bossColor,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: _BossIntroScenePainter(engine: engine, compact: compact),
        ),
        Align(
          alignment: Alignment.center,
          child: _VsMark(accent: accent),
        ),
        Positioned(
          left: compact ? 10 : 28,
          top: compact ? 18 : 30,
          child: _IntroNamePlate(
            title: context.tr('hero_label'),
            name: context.lt(engine.selectedCharacter.name),
            color: heroColor,
          ),
        ),
        Positioned(
          right: compact ? 10 : 28,
          bottom: compact ? 18 : 30,
          child: _IntroNamePlate(
            title: context.tr('boss_label'),
            name: context.lt(engine.selectedMap.bossName),
            color: bossColor,
            alignRight: true,
          ),
        ),
        Positioned(
          right: compact ? 8 : 34,
          top: compact ? 72 : 44,
          child: _BossSpeechBubble(
            text: phrase,
            color: bossColor,
            maxWidth: compact ? 230 : 330,
          ),
        ),
      ],
    );
  }
}

class _IntroNamePlate extends StatelessWidget {
  final String title;
  final String name;
  final Color color;
  final bool alignRight;

  const _IntroNamePlate({
    required this.title,
    required this.name,
    required this.color,
    this.alignRight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.68),
        border: Border.all(color: color.withValues(alpha: 0.76), width: 1.6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alignRight
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: alignRight
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Text(
              name,
              textAlign: alignRight ? TextAlign.right : TextAlign.left,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BossSpeechBubble extends StatelessWidget {
  final String text;
  final Color color;
  final double maxWidth;

  const _BossSpeechBubble({
    required this.text,
    required this.color,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SpeechBubblePainter(color: color),
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
        child: Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}

class _SpeechBubblePainter extends CustomPainter {
  final Color color;

  const _SpeechBubblePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height - 10),
      const Radius.circular(18),
    );
    final tail = Path()
      ..moveTo(size.width * 0.62, size.height - 12)
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height + 4,
        size.width,
        size.height,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height - 4,
        size.width * 0.78,
        size.height - 12,
      )
      ..close();
    final shadow = Paint()
      ..color = color.withValues(alpha: 0.42)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawRRect(rect.shift(const Offset(0, 3)), shadow);
    canvas.drawPath(tail.shift(const Offset(0, 3)), shadow);
    canvas.drawRRect(rect, Paint()..color = Colors.white);
    canvas.drawPath(tail, Paint()..color = Colors.white);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawRRect(rect, stroke);
    canvas.drawPath(tail, stroke);
  }

  @override
  bool shouldRepaint(covariant _SpeechBubblePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _BossIntroLineRail extends StatelessWidget {
  final List<String> lines;
  final int activeLine;
  final Color color;

  const _BossIntroLineRail({
    required this.lines,
    required this.activeLine,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 760),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        border: Border.all(color: color.withValues(alpha: 0.58), width: 1.4),
      ),
      child: Row(
        children: [
          for (var i = 0; i < lines.length; i++) ...[
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: i == activeLine ? 5 : 3,
                decoration: BoxDecoration(
                  color: i == activeLine
                      ? Colors.white
                      : color.withValues(alpha: 0.38),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            if (i != lines.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _BossIntroScenePainter extends CustomPainter {
  final GameEngine engine;
  final bool compact;

  _BossIntroScenePainter({required this.engine, required this.compact});

  @override
  void paint(Canvas canvas, Size size) {
    final time = engine.totalGameTime;
    final progress = engine.bossIntroProgress;
    final heroColor = engine.selectedCharacter.color;
    final bossColor = engine.selectedMap.secondaryColor;
    final split = compact ? size.height * 0.5 : size.width * 0.5;

    final heroPanel = Path()
      ..moveTo(0, 0)
      ..lineTo(compact ? size.width : split + 56, 0)
      ..lineTo(compact ? 0 : split - 44, compact ? split - 42 : size.height)
      ..lineTo(0, size.height)
      ..close();
    final bossPanel = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(compact ? 0 : split - 44, size.height)
      ..lineTo(compact ? size.width : split + 56, 0)
      ..close();

    canvas.drawPath(
      heroPanel,
      Paint()..color = heroColor.withValues(alpha: 0.10),
    );
    canvas.drawPath(
      bossPanel,
      Paint()..color = bossColor.withValues(alpha: 0.12),
    );
    _paintSpeedLines(canvas, size, heroColor, fromLeft: true);
    _paintSpeedLines(canvas, size, bossColor, fromLeft: false);

    canvas.drawLine(
      compact ? Offset(0, size.height * 0.5) : Offset(split, 0),
      compact
          ? Offset(size.width, size.height * 0.5)
          : Offset(split, size.height),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.24)
        ..strokeWidth = 2,
    );

    final heroCenter = compact
        ? Offset(size.width * 0.34, size.height * 0.30)
        : Offset(size.width * 0.26, size.height * 0.58);
    final bossCenter = compact
        ? Offset(size.width * 0.66, size.height * 0.70)
        : Offset(size.width * 0.74, size.height * 0.52);

    _paintArrivalRing(canvas, heroCenter, heroColor, time, progress);
    _paintArrivalRing(canvas, bossCenter, bossColor, time + 0.8, progress);

    canvas.save();
    canvas.translate(heroCenter.dx, heroCenter.dy);
    canvas.scale(compact ? 1.35 : 1.95);
    CharacterDemoDispatcher.draw(canvas, time, engine.selectedCharacter);
    canvas.restore();

    final boss = Boss(
      position: Offset.zero,
      maxHealth:
          GameEngine.balancedBossHealth *
          engine.selectedMap.bossHealthMultiplier,
      archetype: engine.selectedMap.bossArchetype,
    )..animState = BossAnimState.attack;
    canvas.save();
    canvas.translate(bossCenter.dx, bossCenter.dy);
    canvas.scale(compact ? 0.92 : 1.18);
    EntityPainter.drawProceduralBoss(canvas, boss, time);
    canvas.restore();
  }

  void _paintSpeedLines(
    Canvas canvas,
    Size size,
    Color color, {
    required bool fromLeft,
  }) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final y = size.height * (i + 1) / 13;
      final startX = fromLeft ? size.width * 0.04 : size.width * 0.96;
      final endX = fromLeft
          ? size.width * (0.32 + i * 0.012)
          : size.width * (0.68 - i * 0.012);
      canvas.drawLine(
        Offset(startX, y),
        Offset(endX, y + (fromLeft ? -24 : 24)),
        paint,
      );
    }
  }

  void _paintArrivalRing(
    Canvas canvas,
    Offset center,
    Color color,
    double time,
    double progress,
  ) {
    final pulse = 1.0 + math.sin(time * 8.0) * 0.05 + progress * 0.08;
    canvas.drawCircle(
      center,
      94 * pulse,
      Paint()
        ..color = color.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawCircle(
      center,
      74 * pulse,
      Paint()
        ..color = color.withValues(alpha: 0.46)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _BossIntroScenePainter oldDelegate) => true;
}

class _VsMark extends StatelessWidget {
  final Color accent;

  const _VsMark({required this.accent});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        width: 82,
        height: 82,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black,
          border: Border.all(color: accent, width: 3),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.42),
              blurRadius: 24,
              spreadRadius: 3,
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'VS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
