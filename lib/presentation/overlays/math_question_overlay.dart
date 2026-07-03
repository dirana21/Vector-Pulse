part of 'game_overlays.dart';

class MathQuestionOverlay extends StatelessWidget {
  final GameEngine engine;
  final VoidCallback onUpdate;
  const MathQuestionOverlay({
    super.key,
    required this.engine,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    if (!engine.isMathTime || engine.currentQuestion == null) {
      return const SizedBox.shrink();
    }
    return Container(
      color: Colors.black.withValues(alpha: 0.88),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    context.tr('core_intercept'),
                    style: const TextStyle(
                      color: Colors.cyanAccent,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      shadows: [
                        Shadow(color: Colors.cyanAccent, blurRadius: 14),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  context.tr('math_hint'),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 26),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.cyanAccent.withValues(alpha: 0.08),
                    border: Border.all(color: Colors.cyanAccent, width: 2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.lt(engine.currentQuestion!.question),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 15.0,
                  runSpacing: 15.0,
                  children: List.generate(
                    engine.currentQuestion!.answers.length,
                    (index) {
                      return GestureDetector(
                        onTap: () {
                          engine.answerMathQuestion(index);
                          onUpdate();
                        },
                        child: Container(
                          width: 120,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            color: Colors.cyanAccent.withValues(alpha: 0.08),
                            border: Border.all(
                              color: Colors.cyanAccent,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              engine.currentQuestion!.answers[index],
                              style: const TextStyle(
                                color: Colors.cyanAccent,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  context.tr('math_fail_hint'),
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
