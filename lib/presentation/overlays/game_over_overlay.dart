part of 'game_overlays.dart';

class GameOverOverlay extends StatelessWidget {
  final GameEngine engine;
  final Future<void> Function() onExit;
  final Future<void> Function()? onReviveWithAd;
  final bool isReviveLoading;
  const GameOverOverlay({
    super.key,
    required this.engine,
    required this.onExit,
    this.onReviveWithAd,
    this.isReviveLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    
    if (!engine.isGameOver && !engine.bossDefeated) {
      return const SizedBox.shrink();
    }

    bool isVictory = engine.bossDefeated;
    Color glowColor = isVictory ? Colors.greenAccent : Colors.redAccent;

    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    isVictory
                        ? context.tr('victory_title')
                        : context.tr('defeat_title'),
                    style: TextStyle(
                      color: glowColor,
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(color: glowColor, blurRadius: 15)],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  context.trf('time', {'time': engine.timerText}),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 20,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  context.trf('score_level', {
                    'score': engine.score,
                    'level': engine.player.level,
                  }),
                  style: const TextStyle(color: Colors.white, fontSize: 24),
                ),
                const SizedBox(height: 5),
                Text(
                  '${context.lt(engine.selectedMap.subtitle)} · ${context.lt(engine.selectedMap.name)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: engine.selectedMap.primaryColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: engine.selectedCharacter.color.withValues(
                      alpha: 0.1,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: engine.selectedCharacter.color.withValues(
                        alpha: 0.55,
                      ),
                    ),
                  ),
                  child: Text(
                    context.trf('mastery_xp_gain', {
                      'xp': engine.masteryXpEarned,
                      'hero': context.lt(engine.selectedCharacter.name),
                    }),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: engine.selectedCharacter.color,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (isVictory && engine.selectedMap.id < 10) ...[
                  const SizedBox(height: 10),
                  Text(
                    context.tr('next_sector_unlocked'),
                    style: TextStyle(
                      color: engine.selectedMap.secondaryColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 30),

                
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.monetization_on,
                      color: Colors.yellowAccent,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '+${engine.player.gold}',
                      style: const TextStyle(
                        color: Colors.yellowAccent,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 30),
                    const Icon(
                      Icons.diamond,
                      color: Colors.purpleAccent,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '+${engine.player.crystals}',
                      style: const TextStyle(
                        color: Colors.purpleAccent,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 50),

                if (!isVictory &&
                    engine.canReviveByAd &&
                    onReviveWithAd != null) ...[
                  GestureDetector(
                    onTap: isReviveLoading ? null : onReviveWithAd,
                    child: Container(
                      width: 280,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.cyanAccent.withValues(alpha: 0.85),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.cyanAccent.withValues(alpha: 0.35),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          isReviveLoading
                              ? context.tr('ad_loading')
                              : context.tr('revive_ad'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                GestureDetector(
                  onTap: onExit,
                  child: Container(
                    width: 280,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: glowColor.withValues(alpha: 0.8),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: glowColor.withValues(alpha: 0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        context.tr('return_to_base'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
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
