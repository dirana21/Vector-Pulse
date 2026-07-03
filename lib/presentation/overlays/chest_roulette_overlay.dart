part of 'game_overlays.dart';

class ChestRouletteOverlay extends StatefulWidget {
  final GameEngine engine;
  final VoidCallback onUpdate;

  const ChestRouletteOverlay({
    super.key,
    required this.engine,
    required this.onUpdate,
  });

  @override
  State<ChestRouletteOverlay> createState() => _ChestRouletteOverlayState();
}

class _ChestRouletteOverlayState extends State<ChestRouletteOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int? _openingSeed;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) setState(() {});
      });
    _syncOpening();
  }

  @override
  void didUpdateWidget(covariant ChestRouletteOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncOpening();
  }

  void _syncOpening() {
    final opening = widget.engine.chestOpening;
    if (opening == null) {
      _openingSeed = null;
      if (_controller.isAnimating) _controller.stop();
      return;
    }
    if (_openingSeed == opening.seed) return;
    _openingSeed = opening.seed;
    _controller
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opening = widget.engine.chestOpening;
    if (opening == null) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final rarity = t < 0.48
            ? ChestRarity.values[
                ((t * 42).floor() + opening.seed) % ChestRarity.values.length
              ]
            : opening.rarity;
        final done = _controller.status == AnimationStatus.completed;
        final color = _rarityColor(rarity);

        return Container(
          color: Colors.black.withValues(alpha: 0.88),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF080A12),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: color, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.28),
                          blurRadius: 32,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.tr('chest_opening'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: color,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _ChestRarityRoulette(
                          rarity: rarity,
                          finalRarity: opening.rarity,
                          locked: t >= 0.48,
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: [
                            for (var i = 0; i < opening.rewards.length; i++)
                              _ChestRewardSlot(
                                reward: opening.rewards[i],
                                fakeIndex:
                                    ((t * 54).floor() + opening.seed + i * 7) %
                                    4,
                                revealed: done || t > 0.58 + i * 0.075,
                                accent: _rarityColor(opening.rarity),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: done
                                ? () {
                                    widget.engine.claimChestOpening();
                                    widget.onUpdate();
                                  }
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: _rarityColor(opening.rarity),
                              foregroundColor: Colors.black,
                              disabledBackgroundColor: Colors.white12,
                              disabledForegroundColor: Colors.white38,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: Icon(done ? Icons.inventory_2 : Icons.casino),
                            label: Text(
                              done ? context.tr('claim_rewards') : context.tr('rolling'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _rarityColor(ChestRarity rarity) {
    switch (rarity) {
      case ChestRarity.common:
        return Colors.cyanAccent;
      case ChestRarity.epic:
        return Colors.purpleAccent;
      case ChestRarity.legendary:
        return Colors.amberAccent;
    }
  }
}

class _ChestRarityRoulette extends StatelessWidget {
  final ChestRarity rarity;
  final ChestRarity finalRarity;
  final bool locked;

  const _ChestRarityRoulette({
    required this.rarity,
    required this.finalRarity,
    required this.locked,
  });

  @override
  Widget build(BuildContext context) {
    final color = _rarityColor(rarity);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 110),
      width: 190,
      height: 116,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: locked ? 0.42 : 0.25),
            color.withValues(alpha: 0.08),
            Colors.black.withValues(alpha: 0.35),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color, width: locked ? 3 : 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            locked ? Icons.lock_open_rounded : Icons.casino,
            color: color,
            size: locked ? 40 : 34,
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 90),
            child: Text(
              context.lt(rarity.title).toUpperCase(),
              key: ValueKey('${rarity.name}-$locked'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
          ),
          if (locked && rarity == finalRarity)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                context.tr('rarity_chosen'),
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _rarityColor(ChestRarity rarity) {
    switch (rarity) {
      case ChestRarity.common:
        return Colors.cyanAccent;
      case ChestRarity.epic:
        return Colors.purpleAccent;
      case ChestRarity.legendary:
        return Colors.amberAccent;
    }
  }
}

class _ChestRewardSlot extends StatelessWidget {
  final ChestReward reward;
  final int fakeIndex;
  final bool revealed;
  final Color accent;

  const _ChestRewardSlot({
    required this.reward,
    required this.fakeIndex,
    required this.revealed,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final visual = revealed ? _RewardVisual.fromReward(reward) : _fakeVisual();
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 112,
      height: 128,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: visual.color.withValues(alpha: revealed ? 0.14 : 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: revealed ? visual.color : Colors.white24,
          width: revealed ? 2 : 1,
        ),
        boxShadow: revealed
            ? [
                BoxShadow(
                  color: visual.color.withValues(alpha: 0.22),
                  blurRadius: 16,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 90),
            child: Icon(
              visual.icon,
              key: ValueKey('${visual.title}-$revealed-$fakeIndex'),
              color: revealed ? visual.color : accent,
              size: 31,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            visual.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: revealed ? visual.color : Colors.white60,
              fontSize: 11,
              height: 1.05,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            visual.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 9,
              height: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  _RewardVisual _fakeVisual() {
    switch (fakeIndex) {
      case 0:
        return _RewardVisual(
          icon: Icons.upgrade,
          color: Colors.cyanAccent,
          title: AppLocalizations.tr('upgrade'),
          subtitle: AppLocalizations.tr('weapon').toLowerCase(),
        );
      case 1:
        return _RewardVisual(
          icon: Icons.monetization_on,
          color: Colors.yellowAccent,
          title: AppLocalizations.tr('gold'),
          subtitle: AppLocalizations.tr('resource'),
        );
      case 2:
        return _RewardVisual(
          icon: Icons.diamond,
          color: Colors.purpleAccent,
          title: AppLocalizations.tr('crystals'),
          subtitle: AppLocalizations.tr('rare'),
        );
      default:
        return _RewardVisual(
          icon: Icons.auto_awesome,
          color: Colors.amberAccent,
          title: AppLocalizations.tr('bonus'),
          subtitle: AppLocalizations.tr('chance'),
        );
    }
  }
}

class _RewardVisual {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _RewardVisual({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  factory _RewardVisual.fromReward(ChestReward reward) {
    switch (reward.kind) {
      case ChestRewardKind.upgrade:
        final upgrade = reward.upgrade!;
        final weapon = upgrade.weaponRequirement == null
            ? null
            : weaponDatabase[upgrade.weaponRequirement];
        return _RewardVisual(
          icon: upgrade.icon,
          color: upgrade.color,
          title: AppLocalizations.text(upgrade.title),
          subtitle: weapon == null
              ? AppLocalizations.tr('upgrade')
              : AppLocalizations.text(weapon.name),
        );
      case ChestRewardKind.gold:
        return _RewardVisual(
          icon: Icons.monetization_on,
          color: Colors.yellowAccent,
          title: '+${reward.amount}',
          subtitle: AppLocalizations.tr('gold'),
        );
      case ChestRewardKind.crystals:
        return _RewardVisual(
          icon: Icons.diamond,
          color: Colors.purpleAccent,
          title: '+${reward.amount}',
          subtitle: AppLocalizations.tr('crystals'),
        );
    }
  }
}
