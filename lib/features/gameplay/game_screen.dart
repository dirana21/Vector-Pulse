import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/core/assets/sprite_cache.dart';
import 'package:vector_pulse/presentation/rendering/game_painter.dart';
import 'package:vector_pulse/presentation/rendering/entity_painter.dart';
import 'package:vector_pulse/presentation/dialogs/ui_dialogs.dart';
import 'package:vector_pulse/presentation/overlays/game_overlays.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/data/upgrades_db.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/core/services/audio_system.dart';
import 'package:vector_pulse/core/services/rewarded_ad_service.dart';

class GameScreen extends StatefulWidget {
  final CharacterDef character;
  final GameMapDef map;
  const GameScreen({super.key, required this.character, required this.map});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  late final GameEngine engine;
  bool isLoading = true;
  bool isExiting = false;
  bool isPauseMenuOpen = false;
  bool isReviveAdLoading = false;
  bool _gameplayAudioPaused = false;
  Offset _joystickVector = Offset.zero;

  static const double _joystickSize = 126.0;
  static const double _joystickKnobSize = 48.0;
  static const double _joystickTargetDistance = 340.0;

  
  @override
  void initState() {
    super.initState();
    engine = GameEngine(
      selectedCharacter: widget.character,
      selectedMap: widget.map,
    );
    _initGameAssets();
  }

  Future<void> _initGameAssets() async {
    await SpriteCache.loadAll();
    EntityPainter.warmEnemyModelCacheForMap(widget.map.id);
    if (!mounted) return;
    await AudioSystem.startMusic(widget.map);
    if (!mounted) {
      await AudioSystem.stopMusic();
      return;
    }
    if (mounted) {
      setState(() {
        isLoading = false;
      });
      _ticker = createTicker((elapsed) {
        if (engine.lastTime == Duration.zero) engine.lastTime = elapsed;
        final dt = (elapsed - engine.lastTime).inMicroseconds / 1000000.0;
        engine.lastTime = elapsed;
        _applyJoystickTarget();
        engine.update(dt);
        for (final cue in engine.drainWeaponSounds()) {
          AudioSystem.playWeapon(cue.weapon, durationMs: cue.durationMs);
        }
        for (final cue in engine.drainAudioCues()) {
          AudioSystem.playEffect(cue.family, cue.variant);
        }
        _syncGameplayAudioPause();
        setState(() {});
      });
      _ticker!.start();
    }
  }

  void _forceUpdate() {
    setState(() {});
    _syncGameplayAudioPause();
  }

  bool get _shouldPauseGameplayAudio =>
      engine.isLevelUp ||
      engine.isChestOpening ||
      engine.isMathTime ||
      engine.isMerchantOpen ||
      isPauseMenuOpen ||
      engine.isPaused ||
      engine.isGameOver ||
      engine.bossDefeated;

  void _syncGameplayAudioPause() {
    final shouldPause = _shouldPauseGameplayAudio;
    if (shouldPause == _gameplayAudioPaused) return;
    _gameplayAudioPaused = shouldPause;
    if (shouldPause) {
      AudioSystem.pauseGameplay();
    } else {
      AudioSystem.resumeGameplay();
    }
  }

  bool get _gameInputEnabled =>
      !engine.isGameOver &&
      !engine.bossDefeated &&
      !engine.isLevelUp &&
      !engine.isChestOpening &&
      !engine.isMathTime &&
      !isPauseMenuOpen &&
      !engine.isPaused;

  void _applyJoystickTarget() {
    if (!_gameInputEnabled) return;
    if (_joystickVector.distanceSquared <= 0.0025) return;
    engine.targetPos =
        engine.player.position + _joystickVector * _joystickTargetDistance;
  }

  void _updateJoystickFromLocal(Offset localPosition) {
    final center = const Offset(_joystickSize / 2, _joystickSize / 2);
    final radius = (_joystickSize - _joystickKnobSize) * 0.5;
    final delta = localPosition - center;
    final distance = delta.distance;
    final clamped = distance > radius && distance > 0
        ? delta / distance * radius
        : delta;
    final nextVector = distance < 8.0 ? Offset.zero : clamped / radius;
    setState(() => _joystickVector = nextVector);
    _applyJoystickTarget();
  }

  void _resetJoystick() {
    setState(() => _joystickVector = Offset.zero);
    engine.targetPos = engine.player.position;
  }

  Widget _buildMovementJoystick() {
    final radius = (_joystickSize - _joystickKnobSize) * 0.5;
    final knobOffset = _joystickVector * radius;
    final accent = engine.selectedMap.primaryColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanDown: (details) => _updateJoystickFromLocal(details.localPosition),
      onPanUpdate: (details) => _updateJoystickFromLocal(details.localPosition),
      onPanEnd: (_) => _resetJoystick(),
      onPanCancel: _resetJoystick,
      child: SizedBox(
        width: _joystickSize,
        height: _joystickSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: _joystickSize,
              height: _joystickSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.42),
                border: Border.all(
                  color: accent.withValues(alpha: 0.52),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.22),
                    blurRadius: 22,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            Container(
              width: _joystickSize * 0.68,
              height: _joystickSize * 0.68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.13),
                  width: 1,
                ),
              ),
            ),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.58),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.52),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            Transform.translate(
              offset: knobOffset,
              child: Container(
                width: _joystickKnobSize,
                height: _joystickKnobSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.9),
                  border: Border.all(color: Colors.white70, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.55),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.navigation,
                  color: Colors.black.withValues(alpha: 0.78),
                  size: 26,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reviveWithAd() async {
    if (isReviveAdLoading || !engine.canReviveByAd || !mounted) return;
    setState(() => isReviveAdLoading = true);
    final rewarded = await RewardedAdService.showReviveAd();
    if (!mounted) return;
    if (rewarded && engine.reviveAfterRewardedAd()) {
      engine.lastTime = Duration.zero;
      AudioSystem.playSkill();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('ad_revive_incomplete')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
    setState(() => isReviveAdLoading = false);
  }

  Future<void> _exitGame() async {
    if (isExiting || !mounted) return;
    setState(() {
      isPauseMenuOpen = false;
      isExiting = true;
      engine.isPaused = true;
    });

    if (!engine.isRewardClaimed) {
      engine.isRewardClaimed = true;
      await SaveSystem.saveLoot(
        engine.player.gold,
        engine.player.crystals,
        synergies: engine.player.discoveredSynergies,
      );
      if (engine.bossDefeated) {
        await SaveSystem.completeMap(engine.selectedMap.id);
      }
    }
    if (!engine.isMasteryClaimed) {
      engine.isMasteryClaimed = true;
      await SaveSystem.addHeroMasteryXp(
        engine.selectedCharacter.activeSkill.name,
        engine.masteryXpEarned,
      );
    }

    await AudioSystem.stopMusic();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    AudioSystem.stopMusic();
    super.dispose();
  }

  Widget _buildActiveSkillButton() {
    final skill = engine.activeSkillDef;
    final cooldown = engine.player.activeSkillCooldown;
    final ready = cooldown <= 0;
    final progress = ready
        ? 1.0
        : (1 -
                  cooldown /
                      (skill.cooldown * engine.player.activeSkillCooldownMult))
              .clamp(0.0, 1.0)
              .toDouble();

    return Semantics(
      button: true,
      label: skill.name,
      child: GestureDetector(
        onTap: ready
            ? () {
                if (engine.activateCharacterSkill()) {
                  AudioSystem.playSkill();
                  setState(() {});
                }
              }
            : null,
        child: SizedBox(
          width: 78,
          height: 78,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.82),
                  border: Border.all(
                    color: ready
                        ? skill.color
                        : Colors.white.withValues(alpha: 0.22),
                    width: 2.5,
                  ),
                  boxShadow: ready
                      ? [
                          BoxShadow(
                            color: skill.color.withValues(alpha: 0.5),
                            blurRadius: 14,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  skill.icon,
                  color: ready ? skill.color : Colors.white38,
                  size: 31,
                ),
              ),
              SizedBox(
                width: 76,
                height: 76,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 3,
                  color: skill.color,
                  backgroundColor: Colors.white12,
                ),
              ),
              if (!ready)
                Text(
                  cooldown.ceil().toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    shadows: [Shadow(color: Colors.black, blurRadius: 5)],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBossTestDamageButton() {
    final boss = engine.boss;
    if (boss == null) return const SizedBox.shrink();
    final hpPercent = (boss.health / boss.maxHealth * 100)
        .clamp(0.0, 100.0)
        .toStringAsFixed(0);
    final accent = engine.selectedMap.primaryColor;
    return Semantics(
      button: true,
      label: 'Boss test damage five percent',
      child: GestureDetector(
        onTap: () {
          setState(() {
            engine.debugDamageBossPercent(0.05);
          });
        },
        child: Container(
          width: 116,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: accent.withValues(alpha: 0.82), width: 2),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.26),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt, color: accent, size: 18),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.tr('boss_debug_damage'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$hpPercent% HP',
                  style: TextStyle(
                    color: accent,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuButton(String text, Color glowColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 280,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: glowColor.withValues(alpha: 0.8), width: 2),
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
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRunInventory() {
    const passiveTypes = {
      UpgradeType.moveSpeed,
      UpgradeType.maxHealth,
      UpgradeType.magnetRange,
      UpgradeType.expBoost,
      UpgradeType.damageBoost,
      UpgradeType.evasion,
    };
    final passives = allUpgradesDatabase
        .where(
          (upgrade) =>
              passiveTypes.contains(upgrade.type) &&
              (engine.player.passiveLevels[upgrade.type] ?? 0) > 0,
        )
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: constraints.maxWidth.isFinite
                ? constraints.maxWidth.clamp(0.0, 440.0).toDouble()
                : 440,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.cyanAccent.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
          Row(
            children: [
              const Icon(Icons.inventory_2, color: Colors.cyanAccent, size: 20),
              const SizedBox(width: 8),
              Text(
                context.tr('run_inventory'),
                style: const TextStyle(
                  color: Colors.cyanAccent,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('weapon'),
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: engine.player.equippedWeapons.map((type) {
              final info = weaponDatabase[type]!;
              final level = engine.player.weaponLevel(type);
              return Container(
                constraints: const BoxConstraints(maxWidth: 170),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: info.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: info.color.withValues(alpha: 0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(info.icon, color: info.color, size: 15),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '${context.lt(info.name)} · ${context.trf('level_short', {'level': level})}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Text(
            context.tr('active_skill'),
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: engine.activeSkillDef.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: engine.activeSkillDef.color.withValues(alpha: 0.55),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  engine.activeSkillDef.icon,
                  color: engine.activeSkillDef.color,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${context.lt(engine.activeSkillDef.name)} · ${context.trf('level_short', {'level': engine.player.activeSkillLevel})}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.lt(engine.activeSkillDef.description),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            context.tr('passives'),
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
          const SizedBox(height: 7),
          if (passives.isEmpty)
            Text(
              context.tr('no_passives'),
              style: const TextStyle(color: Colors.white38, fontSize: 12),
            )
          else
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: passives.map((passive) {
                final level = engine.player.passiveLevels[passive.type]!;
                return Container(
                  constraints: const BoxConstraints(maxWidth: 190),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: passive.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: passive.color.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(passive.icon, color: passive.color, size: 18),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          '${context.lt(passive.title)} · ${context.trf('level_short', {'level': level})}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || isExiting) {
      return PopScope(
        canPop: isExiting,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && !isExiting) _exitGame();
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: Colors.cyanAccent),
                const SizedBox(height: 25),
                Text(
                  isExiting ? context.tr('saving') : context.tr('loading'),
                  style: const TextStyle(
                    color: Colors.cyanAccent,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    engine.screenSize = MediaQuery.of(context).size;
    Offset screenCenter = Offset(
      engine.screenSize.width / 2,
      engine.screenSize.height / 2,
    );

    if (engine.merchant != null && !engine.isMerchantOpen) {
      if ((engine.player.position - engine.merchant!.position).distance <
          engine.player.animatedSize + engine.merchant!.size) {
        engine.isMerchantOpen = true;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!mounted || isExiting) return;
          await UIDialogs.showMerchantShop(context, engine, _forceUpdate);
          if (mounted) {
            setState(() {
              engine.merchant = null;
              engine.isMerchantOpen = false;
              engine.lastTime = Duration.zero;
            });
          }
        });
      }
    }

    return PopScope(
      canPop: isExiting,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !isExiting) _exitGame();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            
            GestureDetector(
              onPanUpdate: (details) => engine.targetPos =
                  engine.player.position +
                  ((details.globalPosition - screenCenter) /
                      GameEngine.cameraZoom),
              onPanDown: (details) => engine.targetPos =
                  engine.player.position +
                  ((details.globalPosition - screenCenter) /
                      GameEngine.cameraZoom),
              child: CustomPaint(
                painter: GamePainter(engine),
                child: Container(),
              ),
            ),
            HudOverlay(engine: engine),
            BossWarningOverlay(engine: engine),
            MathQuestionOverlay(engine: engine, onUpdate: _forceUpdate),
            GameOverOverlay(
              engine: engine,
              onExit: _exitGame,
              onReviveWithAd: _reviveWithAd,
              isReviveLoading: isReviveAdLoading,
            ),
            LevelUpOverlay(engine: engine, onUpdate: _forceUpdate),
            ChestRouletteOverlay(engine: engine, onUpdate: _forceUpdate),

            if (!engine.isGameOver &&
                !engine.bossDefeated &&
                !engine.isLevelUp &&
                !engine.isChestOpening &&
                !engine.isMathTime &&
                !isPauseMenuOpen)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 12,
                left: 0,
                right: 0,
                child: Center(child: _buildMovementJoystick()),
              ),

            if (!engine.isGameOver &&
                !engine.bossDefeated &&
                !engine.isLevelUp &&
                !engine.isChestOpening &&
                !engine.isMathTime &&
                !isPauseMenuOpen)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 36,
                right: 18,
                child: _buildActiveSkillButton(),
              ),

            if (!engine.isGameOver &&
                !engine.bossDefeated &&
                !engine.isLevelUp &&
                !engine.isChestOpening &&
                !engine.isMathTime &&
                !isPauseMenuOpen)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 48,
                left: 20,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: engine.showDamageNumbers
                          ? Colors.greenAccent.withValues(alpha: 0.5)
                          : Colors.white24,
                      width: 1.5,
                    ),
                  ),
                  child: IconButton(
                    icon: Icon(
                      engine.showDamageNumbers
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: engine.showDamageNumbers
                          ? Colors.greenAccent
                          : Colors.white38,
                      size: 28,
                    ),
                    onPressed: () => setState(
                      () =>
                          engine.showDamageNumbers = !engine.showDamageNumbers,
                    ),
                  ),
                ),
              ),

            if (!engine.isGameOver &&
                !engine.bossDefeated &&
                !engine.isLevelUp &&
                !engine.isChestOpening &&
                !engine.isMathTime &&
                !isPauseMenuOpen)
              Positioned(
                bottom: MediaQuery.of(context).padding.bottom + 124,
                right: 12,
                child: BossCallButton(
                  engine: engine,
                  onPressed: () {
                    setState(() {
                      engine.callBossEarly();
                    });
                  },
                ),
              ),

            if (engine.boss != null &&
                !engine.isGameOver &&
                !engine.bossDefeated &&
                !engine.isLevelUp &&
                !engine.isChestOpening &&
                !engine.isMathTime &&
                !isPauseMenuOpen)
              Positioned(
                right: 14,
                top: MediaQuery.of(context).padding.top + 154,
                child: _buildBossTestDamageButton(),
              ),

            if (!engine.isGameOver &&
                !engine.bossDefeated &&
                !engine.isLevelUp &&
                !engine.isChestOpening &&
                !engine.isMathTime &&
                !isPauseMenuOpen)
              Positioned(
                top: MediaQuery.of(context).padding.top + 10,
                right: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.58),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.45),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: IconButton(
                    tooltip: 'Pause',
                    icon: const Icon(
                      Icons.pause,
                      color: Colors.white,
                      size: 30,
                    ),
                    onPressed: () {
                      setState(() {
                        isPauseMenuOpen = true;
                        engine.isPaused = true;
                        AudioSystem.pauseMusic();
                      });
                      _syncGameplayAudioPause();
                    },
                  ),
                ),
              ),

            if (isPauseMenuOpen)
              SafeArea(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.9),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 24,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 48,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                context.tr('pause'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 42,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 4,
                                  shadows: [
                                    Shadow(
                                      color: Colors.cyanAccent,
                                      blurRadius: 15,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 22),
                              _buildRunInventory(),
                              const SizedBox(height: 24),
                              _buildMenuButton(
                                context.tr('continue'),
                                Colors.greenAccent,
                                () {
                                  setState(() {
                                    isPauseMenuOpen = false;
                                    engine.isPaused = false;
                                    engine.lastTime = Duration.zero;
                                    AudioSystem.resumeMusic();
                                  });
                                  _syncGameplayAudioPause();
                                },
                              ),
                              const SizedBox(height: 14),
                              _buildMenuButton(
                                context.tr('main_menu'),
                                Colors.redAccent,
                                _exitGame,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

            if (!isPauseMenuOpen) BossIntroOverlay(engine: engine),
          ],
        ),
      ),
    );
  }
}
