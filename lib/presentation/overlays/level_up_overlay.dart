part of 'game_overlays.dart';

class LevelUpOverlay extends StatelessWidget {
  final GameEngine engine;
  final VoidCallback onUpdate;
  const LevelUpOverlay({
    super.key,
    required this.engine,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    if (!engine.isLevelUp) return const SizedBox.shrink();
    final compactLayout = MediaQuery.sizeOf(context).width < 430;
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: compactLayout ? 14 : 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    context.tr('level_up'),
                    style: TextStyle(
                      color: Colors.yellowAccent,
                      fontSize: compactLayout ? 34 : 48,
                      fontWeight: FontWeight.bold,
                      letterSpacing: compactLayout ? 2.6 : 4.0,
                    ),
                  ),
                ),
                SizedBox(height: compactLayout ? 18 : 40),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final choiceCount = math.max(
                        1,
                        engine.currentChoices.length,
                      );
                      final availableWidth = constraints.maxWidth;
                      final gap = compactLayout ? 6.0 : 8.0;
                      var cardsPerRow = compactLayout
                          ? math.min(choiceCount, 3)
                          : choiceCount;
                      while (cardsPerRow > 1 &&
                          (availableWidth - (cardsPerRow - 1) * gap) /
                                  cardsPerRow <
                              88) {
                        cardsPerRow--;
                      }
                      final rawCardWidth =
                          (availableWidth - (cardsPerRow - 1) * gap) /
                          cardsPerRow;
                      final cardWidth = rawCardWidth
                          .clamp(
                            compactLayout ? 88.0 : 136.0,
                            compactLayout ? 128.0 : 220.0,
                          )
                          .toDouble();
                      final cardHeight = compactLayout ? 166.0 : 224.0;
                      return Wrap(
                        alignment: WrapAlignment.center,
                        runAlignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: gap,
                        runSpacing: gap,
                        children: engine.currentChoices.map((upgrade) {
                        final synergy = synergyByUpgrade[upgrade.type];
                        final iconSize = compactLayout ? 28.0 : 34.0;
                        final titleSize = compactLayout ? 9.5 : 11.0;
                        final descSize = compactLayout ? 8.0 : 9.0;
                        final descLines = compactLayout ? 3 : 5;
                        final badgeTopGap = compactLayout ? 6.0 : 10.0;
                        return SizedBox(
                          key: ValueKey('level_up_choice_${upgrade.type.name}'),
                          width: cardWidth,
                          height: cardHeight,
                          child: GestureDetector(
                            onTap: () {
                              if (!engine.isLevelUp) return;
                              engine.applyUpgrade(upgrade);
                              onUpdate();
                            },
                            child: Container(
                              margin: EdgeInsets.all(compactLayout ? 2.0 : 4.0),
                              padding: EdgeInsets.symmetric(
                                horizontal: compactLayout ? 5 : 7,
                                vertical: compactLayout ? 7 : 9,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: upgrade.isEvolution
                                      ? [
                                          Colors.amberAccent.withValues(
                                            alpha: 0.28,
                                          ),
                                          Colors.deepPurpleAccent.withValues(
                                            alpha: 0.22,
                                          ),
                                          upgrade.color.withValues(alpha: 0.12),
                                        ]
                                      : [
                                          upgrade.color.withValues(alpha: 0.13),
                                          upgrade.color.withValues(alpha: 0.04),
                                        ],
                                ),
                                border: Border.all(
                                  color: upgrade.isEvolution
                                      ? Colors.amberAccent
                                      : upgrade.color,
                                  width: compactLayout
                                      ? (upgrade.isEvolution ? 2.2 : 1.5)
                                      : (upgrade.isEvolution ? 3 : 2),
                                ),
                                borderRadius: BorderRadius.circular(
                                  compactLayout ? 9 : 12,
                                ),
                                boxShadow: upgrade.isEvolution
                                    ? [
                                        BoxShadow(
                                          color: Colors.amberAccent.withValues(
                                            alpha: 0.25,
                                          ),
                                          blurRadius: 14,
                                          spreadRadius: 1,
                                        ),
                                        BoxShadow(
                                          color: upgrade.color.withValues(
                                            alpha: 0.25,
                                          ),
                                          blurRadius: 24,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (upgrade.isEvolution)
                                    Container(
                                      margin: EdgeInsets.only(
                                        bottom: compactLayout ? 4 : 6,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: compactLayout ? 4 : 6,
                                        vertical: compactLayout ? 2 : 3,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [
                                            Colors.amberAccent,
                                            Colors.orangeAccent,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.auto_awesome,
                                              color: Colors.black,
                                              size: compactLayout ? 9 : 11,
                                            ),
                                            SizedBox(width: compactLayout ? 3 : 4),
                                            Text(
                                              'EVOLUTION',
                                              maxLines: 1,
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontSize:
                                                    compactLayout ? 7 : 8,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing:
                                                    compactLayout ? 0.7 : 1.2,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  if (synergy != null)
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            synergy.baseInfo.icon,
                                            color: synergy.baseInfo.color,
                                            size: compactLayout ? 21 : 27,
                                          ),
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                              horizontal:
                                                  compactLayout ? 3 : 5,
                                            ),
                                            child: Icon(
                                              Icons.double_arrow_rounded,
                                              color: Colors.amberAccent,
                                              size: compactLayout ? 14 : 18,
                                            ),
                                          ),
                                          Icon(
                                            synergy.evolvedInfo.icon,
                                            color: synergy.color,
                                            size: compactLayout ? 31 : 39,
                                            shadows: [
                                              Shadow(
                                                color: synergy.color,
                                                blurRadius: 16,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    Icon(
                                      upgrade.icon,
                                      color: upgrade.color,
                                      size: iconSize,
                                    ),
                                  SizedBox(height: compactLayout ? 5 : 8),
                                  Text(
                                    context.lt(upgrade.title),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: upgrade.isEvolution
                                          ? Colors.amberAccent
                                          : upgrade.color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: titleSize,
                                      height: 1.05,
                                    ),
                                  ),
                                  SizedBox(height: compactLayout ? 4 : 6),
                                  Text(
                                    context.lt(upgrade.description),
                                    maxLines: descLines,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: descSize,
                                      height: compactLayout ? 1.12 : 1.22,
                                    ),
                                  ),
                                  if (upgrade.isEvolution)
                                    Padding(
                                      padding: EdgeInsets.only(top: badgeTopGap),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: compactLayout ? 4 : 5,
                                          vertical: compactLayout ? 2 : 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.amberAccent.withValues(
                                            alpha: 0.3,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            context.tr('weapon_evolution'),
                                            style: TextStyle(
                                              color: Colors.amberAccent,
                                              fontSize:
                                                  compactLayout ? 7 : 8,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (upgrade.isWeaponUnlock &&
                                      !upgrade.isEvolution)
                                    Padding(
                                      padding: EdgeInsets.only(top: badgeTopGap),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: compactLayout ? 4 : 6,
                                          vertical: compactLayout ? 2 : 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            context.tr('new_weapon'),
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize:
                                                  compactLayout ? 7.5 : 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (!upgrade.isWeaponUnlock &&
                                      !upgrade.isEvolution &&
                                      upgrade.weaponRequirement != null)
                                    Padding(
                                      padding: EdgeInsets.only(top: badgeTopGap),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: compactLayout ? 4 : 6,
                                          vertical: compactLayout ? 2 : 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              weaponDatabase[upgrade
                                                      .weaponRequirement]!
                                                  .color
                                                  .withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                weaponDatabase[upgrade
                                                        .weaponRequirement]!
                                                    .icon,
                                                size: compactLayout ? 10 : 12,
                                                color:
                                                    weaponDatabase[upgrade
                                                            .weaponRequirement]!
                                                        .color,
                                              ),
                                              SizedBox(
                                                width: compactLayout ? 3 : 4,
                                              ),
                                              Text(
                                                context.trf('for_weapon_level', {
                                                  'weapon': context.lt(
                                                    weaponDatabase[upgrade
                                                            .weaponRequirement]!
                                                        .name,
                                                  ),
                                                  'level': engine.player.weaponLevel(
                                                    upgrade.weaponRequirement!,
                                                  ),
                                                  'next':
                                                      (engine.player.weaponLevel(
                                                                upgrade
                                                                    .weaponRequirement!,
                                                              ) +
                                                              1)
                                                          .clamp(1, 10),
                                                }),
                                                style: TextStyle(
                                                  color:
                                                      weaponDatabase[upgrade
                                                              .weaponRequirement]!
                                                          .color,
                                                  fontSize:
                                                      compactLayout ? 7.5 : 9,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                      );
                    },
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
