part of 'game_overlays.dart';

class HudOverlay extends StatelessWidget {
  final GameEngine engine;
  const HudOverlay({super.key, required this.engine});

  Widget _pill({
    required IconData icon,
    required Color color,
    required String text,
    double minWidth = 84,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 132.0;
        final compact = availableWidth < 72;
        final maxWidth = availableWidth.clamp(0.0, 132.0).toDouble();
        final effectiveMinWidth = math.min(minWidth, maxWidth);
        final horizontalPadding = compact ? 5.0 : 9.0;

        return ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: effectiveMinWidth,
            maxWidth: maxWidth,
          ),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.58),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.45)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: compact ? Alignment.center : Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: color, size: 16),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(
                      text,
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _meter({
    required String label,
    required double value,
    required Color color,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 15),
        const SizedBox(width: 6),
        SizedBox(
          width: 58,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0).toDouble(),
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final weaponSlotCount = engine.player.maxWeaponSlots;
            final slotSize = ((constraints.maxWidth - 72) / weaponSlotCount)
                .clamp(23.0, 30.0)
                .toDouble();
            final weaponStripMaxWidth = math.max(0.0, constraints.maxWidth - 24);
            final hpLabel =
                '${engine.player.health.toInt()}/${engine.player.maxHealth.toInt()}';
            final hpValue = engine.player.maxHealth <= 0
                ? 0.0
                : engine.player.health / engine.player.maxHealth;
            final xpValue = engine.player.expToNextLevel <= 0
                ? 0.0
                : engine.player.exp / engine.player.expToNextLevel;
            final weaponStripWidth = math.min(
              weaponStripMaxWidth,
              slotSize * weaponSlotCount + 4 * (weaponSlotCount - 1) + 14,
            );

            return Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.54),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: engine.selectedMap.primaryColor.withValues(
                          alpha: 0.42,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: engine.selectedMap.primaryColor.withValues(
                            alpha: 0.12,
                          ),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: _pill(
                                  icon: Icons.auto_awesome,
                                  color: Colors.cyanAccent,
                                  text: '${engine.score}',
                                ),
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  engine.timerText,
                                  style: TextStyle(
                                    color: engine.boss != null
                                        ? engine.selectedMap.primaryColor
                                        : Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.8,
                                    shadows: [
                                      Shadow(
                                        color: engine.selectedMap.primaryColor,
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  context.lt(engine.selectedMap.subtitle),
                                  style: TextStyle(
                                    color: engine.selectedMap.primaryColor,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: _pill(
                                  icon: Icons.diamond,
                                  color: Colors.purpleAccent,
                                  text:
                                      '${engine.player.gold} / ${engine.player.crystals}',
                                  minWidth: 96,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _meter(
                          label: 'HP $hpLabel',
                          value: hpValue,
                          color: Colors.redAccent,
                          icon: Icons.favorite,
                        ),
                        const SizedBox(height: 5),
                        _meter(
                          label: 'LV ${engine.player.level}',
                          value: xpValue,
                          color: Colors.blueAccent,
                          icon: Icons.bolt,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: weaponStripWidth,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.42),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: List.generate(engine.player.maxWeaponSlots, (
                        index,
                      ) {
                        final hasWeapon =
                            index < engine.player.equippedWeapons.length;
                        final type = hasWeapon
                            ? engine.player.equippedWeapons[index]
                            : null;
                        final info = type == null ? null : weaponDatabase[type];
                        final level = type == null
                            ? 0
                            : engine.player.weaponLevel(type);
                        return SizedBox(
                          width: slotSize,
                          height: slotSize,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color:
                                  info?.color.withValues(alpha: 0.14) ??
                                  Colors.white.withValues(alpha: 0.03),
                              border: Border.all(
                                color:
                                    info?.color ??
                                    Colors.grey.withValues(alpha: 0.28),
                                width: 1.2,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: info == null
                                ? null
                                : Stack(
                                    children: [
                                      Center(
                                        child: Icon(
                                          info.icon,
                                          color: info.color,
                                          size: slotSize * 0.56,
                                        ),
                                      ),
                                      Positioned(
                                        right: 2,
                                        bottom: 0,
                                        child: Text(
                                          '$level',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 8,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class BossCallButton extends StatelessWidget {
  final GameEngine engine;
  final VoidCallback onPressed;

  const BossCallButton({
    super.key,
    required this.engine,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (!engine.canCallBossEarly) return const SizedBox.shrink();

    final accent = engine.selectedMap.primaryColor;
    return Semantics(
      button: true,
      label: context.tr('call_boss'),
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 136,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accent.withValues(alpha: 0.86), width: 2),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.26),
                blurRadius: 18,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.campaign, color: accent, size: 22),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        context.tr('call'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        context.tr('boss_60_sec'),
                        style: TextStyle(
                          color: accent,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
