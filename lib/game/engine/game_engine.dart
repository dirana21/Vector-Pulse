import 'package:flutter/material.dart';
import 'dart:math';


import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/domain/models/exp_drop.dart';
import 'package:vector_pulse/domain/models/chest_reward.dart';

import 'package:vector_pulse/domain/models/pulse.dart';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/particle.dart';
import 'package:vector_pulse/domain/models/player.dart';
import 'package:vector_pulse/domain/models/projectile.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/merchant.dart';
import 'package:vector_pulse/domain/models/obstacle.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/active_skill.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/game/engine/active_skill_state.dart';
import 'package:vector_pulse/game/systems/systems.dart';
import 'package:vector_pulse/game/systems/upgrade_handler.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/game/systems/hero_talent_system.dart';

part 'game_engine_models.dart';

class GameEngine {
  static const double cameraZoom = 0.56;
  static const double bossSpawnTime = 15 * 60;
  static const double earlyBossLeadTime = 60.0;
  static const double bossWarningDuration = 30.0;
  static const double bossIntroDuration = 6.0;
  
  
  static const double balancedBossHealth = 220000.0;

  final CharacterDef selectedCharacter;
  final GameMapDef selectedMap;

  late Player player;
  Offset targetPos = const Offset(0, 0);
  Size screenSize = Size.zero;
  final Random random = Random();

  List<Pulse> pulses = [];
  List<Enemy> enemies = [];
  List<Particle> particles = [];
  List<ExpDrop> expDrops = [];
  List<GoldDrop> goldDrops = [];
  List<CrystalDrop> crystalDrops = [];
  List<ChestDrop> chestDrops = [];
  List<PowerUpItem> powerUps = [];
  List<Obstacle> obstacles = [];
  MerchantObj? merchant;

  Set<String> collectedObjectIds = {};
  List<Projectile> projectiles = [];
  List<Mine> mines = [];
  List<LaserBeam> lasers = [];
  List<BoomerangObj> boomerangs = [];
  List<BlackHoleObj> blackHoles = [];
  List<MeteorObj> meteors = [];
  List<BounceDiscObj> discs = [];
  List<SpikeObj> spikes = [];
  List<SummonedDrone> drones = [];
  List<DamagePopUp> damagePopups = [];
  final List<WeaponAudioCue> pendingWeaponSounds = [];
  final List<AudioCue> pendingAudioCues = [];
  bool showDamageNumbers = true;
  bool isPaused = false;
  bool isRewardClaimed = false;
  bool isMasteryClaimed = false;
  ChestOpening? chestOpening;

  double shieldTimer = 0.0;
  double doubleDamageTimer = 0.0;
  double damageFlashTimer = 0.0;
  double playerSlowTimer = 0.0;
  double playerSlowMultiplier = 1.0;
  double recentPlayerDps = 0.0;
  double _damageSample = 0.0;
  double _damageSampleTimer = 0.0;
  Boss? boss;
  bool isMathTime = false;
  MathQuestion? currentQuestion;
  bool bossDefeated = false;
  double? earlyBossSpawnTime;
  double bossArrivalBannerTimer = 0.0;
  double bossSystemAlertTimer = 0.0;
  bool bossSystemAlertTriggered = false;
  double bossIntroTimer = 0.0;
  bool bossIntroStarted = false;
  double bossPhaseBannerTimer = 0.0;
  String bossPhaseBannerText = '';
  List<Projectile> bossProjectiles = [];
  List<BossHazard> bossHazards = [];
  List<Projectile> enemyProjectiles = [];
  bool isMerchantOpen = false;
  double shootTimer = 0.0;
  double spawnTimer = 0.0;
  double currentSpawnInterval = 1.15;
  double difficultyTimer = 0.0;
  double lootMergeTimer = 0.0;
  double powerUpDropCooldown = 0.0;
  double chestDropCooldown = 0.0;
  double totalGameTime = 0.0;
  double shakeIntensity = 0.0;
  double activeSkillEffectTimer = 0.0;
  bool chronosSkillActive = false;
  VanguardShieldSkill? vanguardShield;
  DroneHiveSkill? droneHive;
  CircuitSkill? livingCircuit;
  HeliosBeamSkill? heliosBeam;
  SingularitySkill? doubleSingularity;
  MegaDiscSkill? megaDisc;
  CounterforceSkill? counterforceDome;
  OracleJudgementSkill? oracleJudgement;
  VectorGateSkill? vectorGate;
  OrbitalTetherSkill? orbitalTether;
  QuasarJetSkill? quasarJet;
  SapperNetSkill? sapperNet;
  TemporalLoopSkill? temporalLoop;
  TectonicSkill? tectonicSkill;
  ValkyrieTurretSkill? valkyrieTurret;
  ObsidianCitadelSkill? obsidianCitadel;
  double overclockTimer = 0.0;
  double fireTrailTimer = 0.0;
  double factoryTimer = 0.0;
  double radiationTimer = 0.0;
  double deathSaveCooldown = 0.0;
  int score = 0;
  int enemyKills = 0;
  int activeSkillUses = 0;
  bool isGameOver = false;
  bool adReviveUsed = false;
  bool isLevelUp = false;
  int pendingLevelUps = 0;
  List<Upgrade> currentChoices = [];

  Duration lastTime = Duration.zero;
  String get timerText {
    int minutes = totalGameTime ~/ 60;
    int seconds = (totalGameTime % 60).toInt();
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  bool get isBossWarningActive =>
      boss == null &&
      !bossDefeated &&
      totalGameTime >= currentBossSpawnTime - bossWarningDuration &&
      totalGameTime < currentBossSpawnTime;

  bool get isChestOpening => chestOpening != null;

  int get bossCountdownSeconds =>
      max(0, (currentBossSpawnTime - totalGameTime).ceil());

  double get currentBossSpawnTime => earlyBossSpawnTime ?? bossSpawnTime;

  bool get canCallBossEarly =>
      boss == null &&
      !bossDefeated &&
      earlyBossSpawnTime == null &&
      totalGameTime < bossSpawnTime - earlyBossLeadTime;

  bool get canReviveByAd => isGameOver && !bossDefeated && !adReviveUsed;

  bool get isBossIntroActive =>
      bossIntroTimer > 0 && boss == null && !bossDefeated;

  double get bossIntroProgress => bossIntroDuration <= 0
      ? 1.0
      : (1 - bossIntroTimer / bossIntroDuration).clamp(0.0, 1.0).toDouble();

  String get currentBossIntroLine {
    final lines = selectedMap.bossIntroLines;
    if (lines.isEmpty) return selectedMap.bossName;
    final index = min(
      lines.length - 1,
      (bossIntroProgress * lines.length).floor(),
    );
    return lines[index];
  }

  ActiveSkillDef get activeSkillDef =>
      activeSkillDatabase[selectedCharacter.activeSkill]!;

  Map<String, int> get masteryRewardBreakdown => {
    'Время в бою': (totalGameTime / 60).floor() * 24,
    'Уничтожения': min(enemyKills, 500),
    'Уровни забега': max(0, player.level - 1) * 9,
    'Активный навык': min(activeSkillUses * 12, 180),
    'Эволюции': player.evolvedBaseWeapons.length * 120,
    'Сложность сектора':
        (selectedMap.id - 1) * min(80, (totalGameTime / 60).floor() * 8),
    'Победа над боссом': bossDefeated ? 500 : 0,
  };

  int get masteryXpEarned =>
      masteryRewardBreakdown.values.fold(0, (sum, value) => sum + value);

  GameEngine({required this.selectedCharacter, GameMapDef? selectedMap})
    : selectedMap = selectedMap ?? gameMaps.first {
    restart();
  }

  void restart() {
    player = Player(position: const Offset(0, 0));
    targetPos = player.position;

    player.maxHealth += selectedCharacter.bonusHealth;
    player.health = player.maxHealth;
    player.moveSpeed += selectedCharacter.bonusSpeed;
    player.damageMult += selectedCharacter.bonusDamage;
    player.magnetRadius += selectedCharacter.bonusMagnet;
    player.evasionChance += selectedCharacter.evasion;
    player.expMultiplier += selectedCharacter.bonusExpMult;
    player.sectorExpMultiplier =
        selectedMap.experienceMultiplier * SaveSystem.globalExperienceMultiplier;
    player.discoveredSynergies.addAll(SaveSystem.discoveredSynergies);

    player.unlockWeapon(selectedCharacter.startingWeapon);
    switch (selectedCharacter.startingWeapon) {
      case WeaponType.pulse:
        player.shootInterval = 1.2;
        break;
      case WeaponType.orbital:
        player.orbitalCount = 1;
        break;
      case WeaponType.plasma:
        player.plasmaCount = 1;
        break;
      case WeaponType.mine:
        player.mineDropCount = 1;
        break;
      case WeaponType.bladeSweep:
        player.hasBladeSweep = true;
        break;
      case WeaponType.droneSummon:
        player.droneCount = 1;
        drones.add(
          SummonedDrone(position: player.position, targetPos: player.position),
        );
        break;
      case WeaponType.lightning:
        player.hasLightning = true;
        break;
      case WeaponType.shrapnel:
        player.shrapnelCount = 1;
        break;
      case WeaponType.flamethrower:
        player.hasFlamethrower = true;
        break;
      case WeaponType.blackHole:
        player.hasBlackHole = true;
        break;
      case WeaponType.bounceDisc:
        player.hasBounceDisc = true;
        break;
      case WeaponType.aura:
        player.hasAura = true;
        break;
      case WeaponType.laser:
        player.laserCount = 1;
        break;
      case WeaponType.boomerang:
        player.hasBoomerang = true;
        break;
      case WeaponType.meteor:
        player.hasMeteor = true;
        break;
      case WeaponType.railgun:
        player.hasRailgun = true;
        break;
      case WeaponType.spikeTrail:
        player.hasSpikeTrail = true;
        break;
      case WeaponType.vectorCannon:
        player.vectorCannonCount = 1;
        break;
      default:
        break;
    }
    HeroTalentSystem.apply(selectedCharacter, player);
    player.damageMult *= SaveSystem.globalDamageMultiplier;
    player.magnetRadius += SaveSystem.globalMagnetBonus;

    enemies.clear();
    pulses.clear();
    particles.clear();
    projectiles.clear();
    mines.clear();
    lasers.clear();
    boomerangs.clear();
    blackHoles.clear();
    meteors.clear();
    discs.clear();
    spikes.clear();
    drones.clear();
    bossProjectiles.clear();
    bossHazards.clear();
    enemyProjectiles.clear();
    expDrops.clear();
    goldDrops.clear();
    crystalDrops.clear();
    chestDrops.clear();
    powerUps.clear();
    obstacles.clear();
    collectedObjectIds.clear();
    damagePopups.clear();
    shieldTimer = 0.0;
    doubleDamageTimer = 0.0;
    damageFlashTimer = 0.0;
    playerSlowTimer = 0.0;
    playerSlowMultiplier = 1.0;
    recentPlayerDps = 0.0;
    _damageSample = 0.0;
    _damageSampleTimer = 0.0;
    showDamageNumbers = true;
    isPaused = false;
    score = 0;
    enemyKills = 0;
    activeSkillUses = 0;
    isGameOver = false;
    adReviveUsed = false;
    isLevelUp = false;
    pendingLevelUps = 0;
    isRewardClaimed = false;
    isMasteryClaimed = false;
    chestOpening = null;
    currentSpawnInterval = 1.15;
    difficultyTimer = 0.0;
    lootMergeTimer = 0.0;
    powerUpDropCooldown = 0.0;
    chestDropCooldown = 0.0;
    totalGameTime = 0.0;
    shakeIntensity = 0.0;
    boss = null;
    bossDefeated = false;
    earlyBossSpawnTime = null;
    bossArrivalBannerTimer = 0.0;
    bossSystemAlertTimer = 0.0;
    bossSystemAlertTriggered = false;
    bossIntroTimer = 0.0;
    bossIntroStarted = false;
    bossPhaseBannerTimer = 0.0;
    bossPhaseBannerText = '';
    pendingWeaponSounds.clear();
    pendingAudioCues.clear();
    activeSkillEffectTimer = 0.0;
    chronosSkillActive = false;
    vanguardShield = null;
    droneHive = null;
    livingCircuit = null;
    heliosBeam = null;
    doubleSingularity = null;
    megaDisc = null;
    counterforceDome = null;
    oracleJudgement = null;
    vectorGate = null;
    orbitalTether = null;
    quasarJet = null;
    sapperNet = null;
    temporalLoop = null;
    tectonicSkill = null;
    valkyrieTurret = null;
    obsidianCitadel = null;
    overclockTimer = 0.0;
    fireTrailTimer = 0.0;
    factoryTimer = 0.0;
    radiationTimer = 0.0;
    deathSaveCooldown = 0.0;
    isMathTime = false;
    merchant = null;
    isMerchantOpen = false;

    double mapSize = 2500.0;
    for (int i = 0; i < 25; i++) {
      Offset pos = Offset(
        (random.nextDouble() - 0.5) * mapSize * 2,
        (random.nextDouble() - 0.5) * mapSize * 2,
      );
      if (pos.distance < 400) continue;
      obstacles.add(
        Obstacle(
          position: pos,
          radius: 40.0 + random.nextDouble() * 30.0,
          isDestroyable: random.nextBool(),
        ),
      );
    }
    for (
      int spawned = 0, attempts = 0;
      spawned < 5 && attempts < 80;
      attempts++
    ) {
      Offset pos = Offset(
        (random.nextDouble() - 0.5) * mapSize * 2,
        (random.nextDouble() - 0.5) * mapSize * 2,
      );
      if (pos.distance < 200) continue;
      String id = '${CoordSystem.getUniqueId(pos, 'cry')}_$spawned';
      crystalDrops.add(CrystalDrop(position: pos, uniqueId: id));
      spawned++;
    }
    Offset merchPos = Offset(
      (random.nextDouble() - 0.5) * mapSize * 2,
      (random.nextDouble() - 0.5) * mapSize * 2,
    );
    if (merchPos.distance < 500) merchPos = const Offset(800, 800);
    merchant = MerchantObj(position: merchPos);
  }

  void update(double dt) {
    if (screenSize == Size.zero ||
        isGameOver ||
        bossDefeated ||
        isLevelUp ||
        isChestOpening ||
        isMathTime ||
        isMerchantOpen ||
        isPaused) {
      return;
    }

    final realDt = dt;
    final spawnTime = currentBossSpawnTime;
    var freezeForBossIntro = false;

    if (bossIntroTimer > 0 && boss == null && !bossDefeated) {
      bossIntroTimer = max(0.0, bossIntroTimer - realDt);
      if (bossIntroTimer > 0) {
        freezeForBossIntro = true;
      } else {
        totalGameTime = spawnTime;
      }
    } else if (boss == null && !bossDefeated && totalGameTime < spawnTime) {
      final nextGameTime = totalGameTime + realDt;
      if (!bossIntroStarted && nextGameTime >= spawnTime - bossIntroDuration) {
        totalGameTime = spawnTime - bossIntroDuration;
        bossIntroStarted = true;
        bossIntroTimer = bossIntroDuration;
        freezeForBossIntro = true;
        emitAudioCue('boss_transform', selectedMap.bossArchetype.index);
        shakeIntensity = max(shakeIntensity, 12.0);
      } else {
        totalGameTime = nextGameTime;
      }
    } else {
      totalGameTime += realDt;
    }

    if (!bossSystemAlertTriggered &&
        boss == null &&
        !bossDefeated &&
        totalGameTime >= spawnTime - bossWarningDuration) {
      bossSystemAlertTriggered = true;
      bossSystemAlertTimer = 5.0;
      emitAudioCue('boss_alarm', selectedMap.bossArchetype.index);
      shakeIntensity = max(shakeIntensity, 8.0);
    }

    if (freezeForBossIntro) {
      if (shakeIntensity > 0) {
        shakeIntensity = max(0.0, shakeIntensity - realDt * 14.0);
      }
      if (bossSystemAlertTimer > 0) {
        bossSystemAlertTimer = max(0.0, bossSystemAlertTimer - realDt);
      }
      return;
    }

    _updateCombatDps(realDt);
    dt = realDt;
    difficultyTimer += dt;
    if (difficultyTimer >= 20.0) {
      difficultyTimer = 0.0;
      currentSpawnInterval = max(0.38, currentSpawnInterval - 0.035);
    }
    if (shakeIntensity > 0) {
      shakeIntensity = max(0.0, shakeIntensity - dt * 30.0);
    }
    if (damageFlashTimer > 0) {
      damageFlashTimer = max(0.0, damageFlashTimer - realDt);
    }
    if (playerSlowTimer > 0) {
      playerSlowTimer = max(0.0, playerSlowTimer - realDt);
      if (playerSlowTimer <= 0) {
        playerSlowMultiplier = 1.0;
      }
    }
    if (player.talentEmergencyShieldTimer > 0) {
      player.talentEmergencyShieldTimer = max(
        0.0,
        player.talentEmergencyShieldTimer - realDt,
      );
    }
    if (player.talentEmergencyShieldDuration > 0 &&
        player.talentEmergencyShieldTimer <= 0 &&
        shieldTimer <= 0 &&
        player.health <= player.maxHealth * 0.35) {
      shieldTimer = max(shieldTimer, player.talentEmergencyShieldDuration);
      player.talentEmergencyShieldTimer =
          player.talentEmergencyShieldCooldown <= 0
          ? 70.0
          : player.talentEmergencyShieldCooldown;
      emitAudioCue('skill', PowerUpType.shield.index);
      shakeIntensity = max(shakeIntensity, 10.0);
    }
    if (bossArrivalBannerTimer > 0) {
      bossArrivalBannerTimer = max(0.0, bossArrivalBannerTimer - realDt);
    }
    if (bossSystemAlertTimer > 0) {
      bossSystemAlertTimer = max(0.0, bossSystemAlertTimer - realDt);
    }
    if (bossPhaseBannerTimer > 0) {
      bossPhaseBannerTimer = max(0.0, bossPhaseBannerTimer - realDt);
    }
    if (powerUpDropCooldown > 0) {
      powerUpDropCooldown = max(0.0, powerUpDropCooldown - dt);
    }
    if (chestDropCooldown > 0) {
      chestDropCooldown = max(0.0, chestDropCooldown - dt);
    }
    if (activeSkillEffectTimer > 0) {
      activeSkillEffectTimer = max(0.0, activeSkillEffectTimer - dt);
      if (activeSkillEffectTimer == 0 && chronosSkillActive) {
        chronosSkillActive = false;
        player.enemySpeedMult = 1.0;
      }
    }
    _updateEnemyStatuses(dt);
    _updateGlobalTalentTimers(dt);

    for (var i = damagePopups.length - 1; i >= 0; i--) {
      damagePopups[i].position += const Offset(0, -80.0) * dt;
      damagePopups[i].life -= dt;
      if (damagePopups[i].life <= 0) damagePopups.removeAt(i);
    }

    if (shieldTimer > 0) shieldTimer -= dt;
    if (doubleDamageTimer > 0) doubleDamageTimer -= dt;
    if (merchant != null) {
      merchant!.lifeTimer -= dt;
      if (merchant!.lifeTimer <= 0) merchant = null;
    }
    if (totalGameTime >= spawnTime && boss == null && !bossDefeated) {
      final spawnAngle = random.nextDouble() * 2 * pi;
      final spawnDistance = max(screenSize.width, screenSize.height) * 0.75;
      boss = Boss(
        position:
            player.position +
            Offset(cos(spawnAngle), sin(spawnAngle)) * spawnDistance,
        maxHealth: balancedBossHealth * selectedMap.bossHealthMultiplier,
        archetype: selectedMap.bossArchetype,
      );
      bossArrivalBannerTimer = 4.5;
      earlyBossSpawnTime = null;
      bossIntroTimer = 0.0;
      emitAudioCue('boss_voice', selectedMap.bossArchetype.index * 3);
      shakeIntensity = 18.0;
      if (enemies.isNotEmpty) {
        addExperienceDrop(
          player.position + const Offset(90, 0),
          enemies.length,
        );
      }
      enemies.clear();
      bossHazards.clear();
      enemyProjectiles.clear();
    }

    BossSystem.update(this, dt);
    if (isMathTime) return;

    player.update(dt);
    Offset nextPos = player.position;
    if (player.position != targetPos) {
      Offset dir = targetPos - player.position;
      double dist = dir.distance;
      if (dist > 5.0) {
        nextPos += (dir / dist) * player.moveSpeed * _movementSpeedMult * dt;
      }
    }
    for (var obs in obstacles) {
      double minDist = player.animatedSize + obs.radius;
      if ((nextPos - obs.position).distance < minDist) {
        Offset pushDir = (nextPos - obs.position).normalize();
        nextPos = obs.position + pushDir * minDist;
      }
    }
    player.position = nextPos;
    _updateHeroSkillStates(dt);

    WeaponSystem.update(this, dt);
    LootSystem.update(this, dt);
    EnemySystem.update(this, dt);
    _resolveDeathSave();
  }

  bool get weaponsSuppressed =>
      counterforceDome != null || (quasarJet?.isCharging ?? false);

  bool get isValkyrieTurretActive => valkyrieTurret != null;

  double get valkyrieFireRateMult => valkyrieTurret?.fireRateMult ?? 1.0;

  double get valkyrieWidthMult => valkyrieTurret?.widthMult ?? 1.0;

  double get _movementSpeedMult {
    if (valkyrieTurret != null) return 0.0;
    var mult = 1.0;
    if (livingCircuit != null) {
      mult *= player.hasTalent('skill', 2) ? 1.55 : 1.25;
    }
    if (player.hasTalentId('terawatt_style_4')) mult *= 1.12;
    if (overclockTimer > 0) mult *= 1.08;
    if (playerSlowTimer > 0) mult *= playerSlowMultiplier;
    return mult;
  }

  void _updateGlobalTalentTimers(double dt) {
    if (overclockTimer > 0) overclockTimer = max(0.0, overclockTimer - dt);
    if (deathSaveCooldown > 0) {
      deathSaveCooldown = max(0.0, deathSaveCooldown - dt);
    }
    if (player.hasTalentId('quasar_style_3')) {
      player.health -= dt;
      if (player.health <= 0) _resolveDeathSave();
      if (player.health <= 0 && !player.deathSaveAvailable) isGameOver = true;
    }
    if (player.hasTalentId('quasar_guard_4')) {
      radiationTimer += dt;
      if (radiationTimer >= 1.0) {
        radiationTimer = 0.0;
        for (final enemy in enemies) {
          _damageEnemy(enemy, 18 * player.damageMult, Colors.yellowAccent);
        }
        if (boss != null) damageBoss(120 * player.damageMult);
      }
    }
    if (player.hasTalentId('technomancer_arsenal_5')) {
      factoryTimer += dt;
      if (factoryTimer >= 8.0) {
        factoryTimer = 0.0;
        if (random.nextBool()) {
          mines.add(Mine(position: player.position + _randomOffset(80)));
        } else {
          final target = _closestTargetPosition();
          if (target != null) {
            final end =
                player.position + (target - player.position).normalize() * 1500;
            lasers.add(
              LaserBeam(
                start: player.position,
                end: end,
                color: Colors.white,
                width: 18,
              )..life = 0.3,
            );
            _damageAlongLine(player.position, end, 24, 90 * player.damageMult);
          }
        }
      }
    }
  }

  void _updateEnemyStatuses(double dt) {
    for (final enemy in List<Enemy>.from(enemies)) {
      if (enemy.isDead) continue;
      enemy.stunTimer = max(0.0, enemy.stunTimer - dt);
      enemy.slowTimer = max(0.0, enemy.slowTimer - dt);
      enemy.vulnerabilityTimer = max(0.0, enemy.vulnerabilityTimer - dt);
      if (enemy.slowTimer <= 0) enemy.slowMultiplier = 1.0;
      if (enemy.vulnerabilityTimer <= 0) enemy.vulnerabilityMult = 1.0;
      if (enemy.burnTimer > 0) {
        enemy.burnTimer = max(0.0, enemy.burnTimer - dt);
        _damageEnemy(
          enemy,
          enemy.burnDps * dt,
          Colors.deepOrangeAccent,
          isTick: true,
        );
      }
      if (enemy.bleedTimer > 0) {
        enemy.bleedTimer = max(0.0, enemy.bleedTimer - dt);
        _damageEnemy(
          enemy,
          enemy.bleedDps * dt,
          Colors.redAccent,
          isTick: true,
        );
      }
    }
  }

  void _updateHeroSkillStates(double dt) {
    _updateVanguardShield(dt);
    _updateDroneHive(dt);
    _updateLivingCircuit(dt);
    _updateHeliosBeam(dt);
    _updateDoubleSingularity(dt);
    _updateMegaDisc(dt);
    _updateCounterforce(dt);
    _updateOracleJudgement(dt);
    _updateVectorGate(dt);
    _updateOrbitalTethers(dt);
    _updateQuasarJet(dt);
    _updateSapperNet(dt);
    _updateTemporalLoop(dt);
    _updateTectonicSkill(dt);
    _updateValkyrieTurret(dt);
    _updateObsidianCitadel(dt);
  }

  void _updateVanguardShield(double dt) {
    final shield = vanguardShield;
    if (shield == null) return;
    final target = _closestTargetPosition();
    if (target != null) {
      shield.direction = atan2(
        target.dy - player.position.dy,
        target.dx - player.position.dx,
      );
    }
    shield.timer -= dt;
    if (shield.timer <= 0) {
      _releaseVanguardShield(shield);
      vanguardShield = null;
    }
  }

  void _releaseVanguardShield(VanguardShieldSkill shield) {
    final count = player.hasTalent('skill', 5) ? 18 : 12;
    final baseDamage = 35.0 + shield.storedDamage * 0.12;
    for (var i = 0; i < count; i++) {
      final spread = (i - (count - 1) / 2) * (shield.arc / count) * 0.65;
      final angle = shield.direction + spread;
      projectiles.add(
        Projectile(
          position: player.position + Offset(cos(angle), sin(angle)) * 18,
          velocity: Offset(cos(angle), sin(angle)) * 820,
          color: player.hasTalent('skill', 5)
              ? Colors.deepOrangeAccent
              : Colors.white,
          damage: baseDamage * player.shrapnelDamageMult,
          pierce: player.hasTalentId('vanguard_weapon_4'),
          isExplosive: player.hasTalentId('vanguard_weapon_5'),
        ),
      );
    }
    pulses.add(Pulse(center: player.position)..maxRadius = 220);
  }

  void _updateDroneHive(double dt) {
    final hive = droneHive;
    if (hive == null) return;
    hive.timer -= dt;
    if (player.hasTalent('skill', 3)) {
      for (final drop in expDrops) {
        drop.isMagnetic = true;
      }
    }
    if (player.hasTalent('skill', 4) &&
        (player.position - hive.anchor).distance < 180) {
      player.health = min(player.maxHealth, player.health + 5 * dt);
    }
    if (player.hasTalent('skill', 5)) {
      final target = _highestHealthTargetPosition();
      if (target != null) {
        lasers.add(
          LaserBeam(
            start: hive.anchor,
            end: target,
            color: Colors.greenAccent,
            width: 8,
          )..life = 0.08,
        );
        _damageAlongLine(hive.anchor, target, 18, 110 * dt * player.damageMult);
      }
    }
    if (hive.timer <= 0) droneHive = null;
  }

  void _updateLivingCircuit(double dt) {
    final circuit = livingCircuit;
    if (circuit == null) return;
    circuit.timer -= dt;
    if ((player.position - circuit.lastPoint).distance >= 20 ||
        circuit.points.isEmpty) {
      circuit.points.add(player.position);
      circuit.lastPoint = player.position;
    }
    if (circuit.timer <= 0) {
      _detonateLivingCircuit(circuit);
      livingCircuit = null;
    }
  }

  void _detonateLivingCircuit(CircuitSkill circuit) {
    if (circuit.points.length < 2) return;
    for (var i = 0; i < circuit.points.length - 1; i++) {
      final start = circuit.points[i];
      final end = circuit.points[i + 1];
      lasers.add(
        LaserBeam(
          start: start,
          end: end,
          color: Colors.amberAccent,
          isLightning: true,
          width: circuit.width,
        )..life = 0.45,
      );
      _damageAlongLine(start, end, circuit.width + 12, circuit.damage);
      if (player.hasTalent('skill', 4)) {
        _stunAlongLine(start, end, circuit.width + 18, 2.0);
      }
    }
    if (player.hasTalent('skill', 5) &&
        (circuit.points.first - circuit.points.last).distance < 130) {
      final center = _averagePoint(circuit.points);
      _damageArea(center, 260, circuit.damage * 1.8, Colors.amberAccent);
    }
  }

  void _updateHeliosBeam(double dt) {
    final beam = heliosBeam;
    if (beam == null) return;
    beam.timer -= dt;
    beam.angle += beam.rotationSpeed * dt;
    final end =
        player.position + Offset(cos(beam.angle), sin(beam.angle)) * 620;
    lasers.add(
      LaserBeam(
        start: player.position,
        end: end,
        color: Colors.deepOrangeAccent,
        width: beam.width,
      )..life = 0.06,
    );
    _damageAlongLine(
      player.position,
      end,
      beam.width + 14,
      beam.damagePerSecond * dt,
    );
    for (final enemy in enemies) {
      if (_distanceToSegment(enemy.position, player.position, end) <
          beam.width + enemy.size / 2) {
        applyBurn(enemy, 4.0, 28 * player.flameDamageMult);
        if (player.hasTalent('skill', 4)) applySlow(enemy, 2.0, 0.5);
      }
    }
    if (beam.timer <= 0) heliosBeam = null;
  }

  void _updateDoubleSingularity(double dt) {
    final skill = doubleSingularity;
    if (skill == null) return;
    skill.timer -= dt;
    final dir = (skill.right.position - skill.left.position).normalize();
    skill.left.position += dir * skill.speed * dt;
    skill.right.position -= dir * skill.speed * dt;
    for (final center in [skill.left.position, skill.right.position]) {
      for (final enemy in enemies) {
        final dist = (enemy.position - center).distance;
        if (dist < skill.pullRadius && dist > 0) {
          enemy.position += (center - enemy.position).normalize() * 190 * dt;
          if (player.hasTalent('skill', 3)) {
            _damageEnemy(
              enemy,
              skill.damagePerSecond * dt,
              const Color(0xFFB388FF),
              isTick: true,
            );
          }
        }
      }
    }
    if ((skill.left.position - skill.right.position).distance < 42 ||
        skill.timer <= 0) {
      final center = (skill.left.position + skill.right.position) / 2;
      _damageArea(
        center,
        380,
        330 * player.damageMult,
        const Color(0xFFB388FF),
      );
      pulses.add(Pulse(center: center)..maxRadius = 460);
      if (player.hasTalent('skill', 5)) {
        for (final drop in expDrops) {
          drop.isMagnetic = true;
        }
      }
      skill.left.life = 0;
      skill.right.life = 0;
      doubleSingularity = null;
    }
  }

  void _updateMegaDisc(double dt) {
    final disc = megaDisc;
    if (disc == null) return;
    disc.timer -= dt;
    disc.position += disc.velocity * dt;
    var bounced = false;
    final left = player.position.dx - 620;
    final right = player.position.dx + 620;
    final top = player.position.dy - 620;
    final bottom = player.position.dy + 620;
    if (disc.position.dx < left || disc.position.dx > right) {
      disc.velocity = Offset(-disc.velocity.dx, disc.velocity.dy);
      bounced = true;
    }
    if (disc.position.dy < top || disc.position.dy > bottom) {
      disc.velocity = Offset(disc.velocity.dx, -disc.velocity.dy);
      bounced = true;
    }
    if (bounced) _spawnRicochetChildren(disc);
    for (final enemy in enemies) {
      if ((enemy.position - disc.position).distance < 48 + enemy.size / 2) {
        _damageEnemy(
          enemy,
          disc.damage * dt * 5,
          Colors.amberAccent,
          isTick: true,
        );
      }
    }
    if (boss != null &&
        (boss!.position - disc.position).distance < 60 + boss!.size) {
      damageBoss(disc.damage * dt * 5);
      if (random.nextDouble() < 0.18) _spawnRicochetChildren(disc);
    }
    if (disc.timer <= 0) megaDisc = null;
  }

  void _spawnRicochetChildren(MegaDiscSkill disc) {
    final angle = atan2(disc.velocity.dy, disc.velocity.dx);
    for (final offset in [-pi / 4, pi / 4]) {
      discs.add(
        BounceDiscObj(
            position: disc.position,
            velocity: Offset(cos(angle + offset), sin(angle + offset)) * 420,
          )
          ..bounces = player.hasTalent('skill', 5) ? 8 : 4
          ..pierce = disc.childPierce
          ..damageMult = 0.8,
      );
    }
  }

  void _updateCounterforce(double dt) {
    final dome = counterforceDome;
    if (dome == null) return;
    dome.timer -= dt;
    if (dome.timer <= 0) {
      _releaseCounterforce(dome);
      counterforceDome = null;
    }
  }

  void _releaseCounterforce(CounterforceSkill dome) {
    final damage = 90 * dome.charge * dome.conversion * player.damageMult;
    final radius = dome.radius * (1.2 + min(1.4, dome.charge / 8));
    _damageArea(
      player.position,
      radius,
      damage,
      const Color(0xFF69F0AE),
      knockback: 180,
    );
    if (player.hasTalent('skill', 4)) {
      player.health = min(player.maxHealth, player.health + dome.charge * 5);
    }
    if (player.hasTalent('skill', 5)) {
      for (final enemy in enemies) {
        if ((enemy.position - player.position).distance < radius) {
          applyStun(enemy, 3.0);
        }
      }
    }
    pulses.add(Pulse(center: player.position)..maxRadius = radius);
  }

  void _updateOracleJudgement(double dt) {
    final judgement = oracleJudgement;
    if (judgement == null) return;
    judgement.timer -= dt;
    final target = judgement.target;
    if (target is Enemy && !target.isDead) {
      judgement.position = target.position;
      if (player.hasTalent('skill', 4)) applySlow(target, 0.2, 0.1);
    } else if (target is Boss) {
      judgement.position = target.position;
    }
    if (judgement.timer <= 0) {
      _fireOracleJudgement(judgement);
      oracleJudgement = null;
    }
  }

  void _fireOracleJudgement(OracleJudgementSkill judgement) {
    final start = judgement.position - const Offset(0, 700);
    final end = judgement.position + const Offset(0, 700);
    lasers.add(
      LaserBeam(
        start: start,
        end: end,
        color: const Color(0xFF40C4FF),
        width: 42,
      )..life = 0.8,
    );
    var overflow = 0.0;
    final target = judgement.target;
    if (target is Enemy && !target.isDead) {
      overflow = max(0.0, judgement.damage - target.health);
      _damageEnemy(target, judgement.damage, const Color(0xFF40C4FF));
    } else if (target is Boss) {
      damageBoss(judgement.damage);
    } else {
      _damageArea(
        judgement.position,
        80,
        judgement.damage,
        const Color(0xFF40C4FF),
      );
    }
    _chainOracleOverflow(judgement.position, overflow, judgement.searchRadius);
  }

  void _chainOracleOverflow(Offset origin, double damage, double radius) {
    var remaining = damage;
    var currentOrigin = origin;
    var chains = player.hasTalent('skill', 5) ? 8 : 4;
    while (remaining > 8 && chains > 0) {
      final enemy = _closestEnemyTo(currentOrigin, maxDistance: radius);
      if (enemy == null) break;
      final dealt = min(enemy.health + 40, remaining / 2);
      lasers.add(
        LaserBeam(
          start: currentOrigin,
          end: enemy.position,
          color: const Color(0xFF40C4FF),
          width: 9,
        )..life = 0.45,
      );
      remaining -= dealt;
      currentOrigin = enemy.position;
      _damageEnemy(enemy, dealt, const Color(0xFF40C4FF));
      chains--;
      if (!player.hasTalent('skill', 5)) break;
    }
  }

  void _updateVectorGate(double dt) {
    final gate = vectorGate;
    if (gate == null) return;
    gate.timer -= dt;
    lasers.add(
      LaserBeam(
        start: gate.start,
        end: gate.end,
        color: const Color(0xFF00E5FF),
        width: 10,
      )..life = 0.07,
    );
    if (player.hasTalent('skill', 4) &&
        !gate.playerUsed &&
        _distanceToSegment(player.position, gate.start, gate.end) < 26) {
      gate.playerUsed = true;
      player.health = min(player.maxHealth, player.health + 10);
    }
    if (gate.timer <= 0) vectorGate = null;
  }

  void _updateOrbitalTethers(double dt) {
    final tether = orbitalTether;
    if (tether == null) return;
    tether.timer -= dt;
    for (var i = 0; i < tether.nodes.length; i++) {
      final pos = tether.nodes[i];
      final dir = (player.position - pos).normalize();
      tether.nodes[i] = pos + dir * tether.reelSpeed * dt;
      lasers.add(
        LaserBeam(
          start: player.position,
          end: tether.nodes[i],
          color: const Color(0xFF76FF03),
          width: 6,
        )..life = 0.06,
      );
      _damageAlongLine(
        player.position,
        tether.nodes[i],
        16,
        tether.damagePerSecond * dt,
      );
      if (player.hasTalent('skill', 4)) {
        _stunAlongLine(player.position, tether.nodes[i], 18, 1.0);
      }
    }
    if (tether.timer <= 0 ||
        tether.nodes.every((node) => (node - player.position).distance < 32)) {
      if (player.hasTalent('skill', 5)) {
        _damageArea(
          player.position,
          240,
          280 * player.damageMult,
          const Color(0xFF76FF03),
        );
      }
      orbitalTether = null;
    }
  }

  void _updateQuasarJet(double dt) {
    final jet = quasarJet;
    if (jet == null) return;
    if (jet.chargeTimer > 0) {
      jet.chargeTimer = max(0.0, jet.chargeTimer - dt);
      if (jet.chargeTimer <= 0) {
        jet.beamTimer = jet.duration;
        if (player.hasTalent('skill', 5)) {
          player.position -= Offset(cos(jet.angle), sin(jet.angle)) * 120;
          targetPos = player.position;
        }
      }
      return;
    }
    jet.beamTimer -= dt;
    final directions = player.hasTalent('skill', 5)
        ? [jet.angle, jet.angle - 0.23, jet.angle + 0.23]
        : [jet.angle];
    for (final angle in directions) {
      final end = player.position + Offset(cos(angle), sin(angle)) * 1600;
      lasers.add(
        LaserBeam(
          start: player.position + Offset(cos(angle), sin(angle)) * 32,
          end: end,
          color: Colors.yellowAccent,
          width: jet.width,
        )..life = 0.08,
      );
      _damageAlongLine(
        player.position,
        end,
        jet.width,
        jet.damagePerSecond * dt,
      );
      if (player.hasTalent('skill', 4)) {
        fireTrailTimer += dt;
        if (fireTrailTimer > 0.18) {
          fireTrailTimer = 0;
          pulses.add(
            Pulse(
              center: player.position + Offset(cos(angle), sin(angle)) * 140,
            )..maxRadius = 70,
          );
        }
      }
    }
    if (jet.beamTimer <= 0) quasarJet = null;
  }

  void _updateSapperNet(double dt) {
    final net = sapperNet;
    if (net == null) return;
    net.timer -= dt;
    for (var i = 0; i < net.nodes.length; i++) {
      final start = net.nodes[i];
      final end = net.nodes[(i + 1) % net.nodes.length];
      lasers.add(
        LaserBeam(start: start, end: end, color: Colors.redAccent, width: 7)
          ..life = 0.07,
      );
      _damageAlongLine(start, end, 18, net.damagePerSecond * dt);
      if (player.hasTalent('skill', 4)) _slowAlongLine(start, end, 20, 0.5);
    }
    for (final enemy in enemies) {
      for (final node in net.nodes) {
        if ((enemy.position - node).distance < net.triggerRadius) {
          _detonateSapperNet(net);
          sapperNet = null;
          return;
        }
      }
    }
    if (net.timer <= 0) {
      _detonateSapperNet(net);
      sapperNet = null;
    }
  }

  void _detonateSapperNet(SapperNetSkill net) {
    if (net.detonated) return;
    net.detonated = true;
    for (final node in net.nodes) {
      _damageArea(
        node,
        125 * player.mineRadiusMult,
        130 * player.mineDamageMult,
        Colors.redAccent,
      );
      createExplosion(node, Colors.redAccent);
      if (player.hasTalent('skill', 5)) {
        blackHoles.add(
          BlackHoleObj(position: node)
            ..life = 2.0
            ..radius = 45,
        );
      }
    }
    if (player.hasTalentId('sapper_guard_4')) {
      player.health = min(player.maxHealth, player.health + 5);
    }
  }

  void _updateTemporalLoop(double dt) {
    final loop = temporalLoop;
    if (loop == null) return;
    loop.timer -= dt;
    for (final enemy in enemies) {
      loop.history
          .putIfAbsent(enemy, () => <Offset>[])
          .insert(0, enemy.position);
      final history = loop.history[enemy]!;
      if (history.length > 140) history.removeLast();
    }
    loop.history.removeWhere(
      (enemy, _) => enemy.isDead || !enemies.contains(enemy),
    );
    if (loop.timer <= 0) temporalLoop = null;
  }

  void _updateTectonicSkill(double dt) {
    final skill = tectonicSkill;
    if (skill == null) return;
    skill.timer -= dt;
    for (final line in skill.lines) {
      lasers.add(
        LaserBeam(
          start: line.start,
          end: line.end,
          color: Colors.redAccent,
          width: 22,
        )..life = 0.08,
      );
      _damageAlongLine(line.start, line.end, 20, skill.damagePerSecond * dt);
      _slowAlongLine(line.start, line.end, 24, skill.slow);
    }
    if (player.hasTalent('skill', 4)) {
      skill.meteorTimer += dt;
      if (skill.meteorTimer >= 1.0) {
        skill.meteorTimer = 0;
        final line = skill.lines[random.nextInt(skill.lines.length)];
        final t = random.nextDouble();
        meteors.add(
          MeteorObj(position: line.start + (line.end - line.start) * t)
            ..targetRadius = 75,
        );
      }
    }
    if (skill.timer <= 0) {
      if (player.hasTalent('skill', 5)) {
        _damageArea(
          player.position,
          280,
          420 * player.damageMult,
          Colors.redAccent,
        );
      }
      tectonicSkill = null;
    }
  }

  void _updateValkyrieTurret(double dt) {
    final turret = valkyrieTurret;
    if (turret == null) return;
    turret.timer -= dt;
    targetPos = player.position;
    if (turret.timer <= 0) valkyrieTurret = null;
  }

  void _updateObsidianCitadel(double dt) {
    final citadel = obsidianCitadel;
    if (citadel == null) return;
    citadel.timer -= dt;
    for (final enemy in enemies) {
      final dist = (enemy.position - citadel.center).distance;
      if ((dist - citadel.radius).abs() < enemy.size + 18) {
        final dir = (enemy.position - citadel.center).normalize();
        enemy.position += dir * 95 * dt;
        _damageEnemy(
          enemy,
          citadel.damagePerSecond * dt,
          Colors.deepOrangeAccent,
          isTick: true,
        );
        if (player.hasTalent('skill', 4)) {
          player.health = min(player.maxHealth, player.health + 1 * dt);
        }
      }
    }
    if (citadel.timer <= 0) {
      for (final spike in citadel.spikes) {
        final dir = (spike.position - citadel.center).normalize();
        projectiles.add(
          Projectile(
            position: spike.position,
            velocity: dir * 760,
            color: Colors.brown,
            damage: 85 * player.spikeDamageMult,
            pierce: true,
          ),
        );
        spike.life = 0;
      }
      obsidianCitadel = null;
    }
  }

  bool tryBlockIncomingProjectile(Projectile projectile) {
    if (_vanguardBlocks(projectile.position, projectile.damage)) return true;
    final dome = counterforceDome;
    if (dome != null &&
        (projectile.position - player.position).distance < dome.radius) {
      dome.charge += projectile.damage / 35.0;
      return true;
    }
    if ((player.hasTalentId('bastion_weapon_5') ||
            player.hasTalentId('orbiter_guard_1')) &&
        (projectile.position - player.position).distance <
            max(player.auraRadius, player.orbitalRadius) + 18) {
      if (player.hasTalentId('orbiter_guard_4')) {
        player.health = min(player.maxHealth, player.health + 2);
      }
      return true;
    }
    if ((player.hasTalentId('ricochet_guard_4') ||
            player.hasTalentId('vector_guard_3') ||
            player.hasTalentId('singular_guard_2')) &&
        random.nextDouble() < 0.18) {
      projectiles.add(
        Projectile(
          position: projectile.position,
          velocity: -projectile.velocity,
          color: Colors.cyanAccent,
          damage: projectile.damage * 2,
          pierce: true,
        ),
      );
      return true;
    }
    return false;
  }

  bool tryBlockEnemyContact(Enemy enemy) {
    if (_vanguardBlocks(enemy.position, enemy.health * 0.12)) {
      final dir = (enemy.position - player.position).normalize();
      enemy.position += dir * (player.hasTalent('skill', 4) ? 90 : 45);
      if (player.hasTalent('skill', 4)) applyStun(enemy, 1.2);
      return true;
    }
    final dome = counterforceDome;
    if (dome != null &&
        (enemy.position - player.position).distance < dome.radius) {
      dome.charge += enemy.damage / 4;
      enemy.position += (enemy.position - player.position).normalize() * 70;
      return true;
    }
    final citadel = obsidianCitadel;
    if (citadel != null &&
        ((enemy.position - citadel.center).distance - citadel.radius).abs() <
            enemy.size + 22) {
      _damageEnemy(enemy, citadel.damagePerSecond * 0.25, Colors.brown);
      return true;
    }
    if (player.hasTalentId('phantom_guard_5')) return true;
    if (player.hasTalentId('oracle_guard_5') &&
        (targetPos - player.position).distance > 4) {
      return true;
    }
    return false;
  }

  bool _vanguardBlocks(Offset position, double storedDamage) {
    final shield = vanguardShield;
    if (shield == null) return false;
    final rel = position - player.position;
    final dist = rel.distance;
    if (dist > shield.radius || dist <= 0) return false;
    final angle = atan2(rel.dy, rel.dx);
    final delta = atan2(
      sin(angle - shield.direction),
      cos(angle - shield.direction),
    ).abs();
    if (delta > shield.arc / 2) return false;
    shield.storedDamage += max(8.0, storedDamage);
    if (player.hasTalent('skill', 3)) {
      player.health = min(player.maxHealth, player.health + 1);
    }
    return true;
  }

  void applyVectorGateToProjectile(Projectile projectile) {
    final gate = vectorGate;
    if (gate == null || gate.boosted.contains(projectile)) return;
    if (_distanceToSegment(projectile.position, gate.start, gate.end) > 18) {
      return;
    }
    gate.boosted.add(projectile);
    projectile.velocity *= gate.boost;
    projectile.damage *= gate.boost;
    projectile.pierce = true;
    final angle = atan2(projectile.velocity.dy, projectile.velocity.dx);
    final speed = projectile.velocity.distance;
    for (final offset in [-0.12, 0.12]) {
      projectiles.add(
        Projectile(
          position: projectile.position,
          velocity: Offset(cos(angle + offset), sin(angle + offset)) * speed,
          color: projectile.color,
          damage: projectile.damage * 0.72,
          pierce: true,
          isExplosive: projectile.isExplosive,
        ),
      );
    }
    if (player.hasTalent('skill', 5)) {
      final target = _closestTargetPosition();
      if (target != null) {
        lasers.add(
          LaserBeam(
            start: (gate.start + gate.end) / 2,
            end: target,
            color: const Color(0xFF00E5FF),
            width: 5,
          )..life = 0.2,
        );
        _damageAlongLine(
          (gate.start + gate.end) / 2,
          target,
          12,
          38 * player.damageMult,
        );
      }
    }
  }

  bool tryHitTemporalShadow(Projectile projectile) {
    final loop = temporalLoop;
    if (loop == null) return false;
    for (final entry in loop.history.entries) {
      final enemy = entry.key;
      if (enemy.isDead) continue;
      final history = entry.value;
      if (history.isEmpty) continue;
      final index = min(
        history.length - 1,
        max(0, (loop.shadowDelay * 32).round()),
      );
      final shadow = history[index];
      if ((projectile.position - shadow).distance < 28 + enemy.size / 2) {
        final damage = projectile.damage * loop.shadowDamageMult;
        _damageEnemy(enemy, damage, const Color(0xFFB2FF59));
        if (enemy.isDead && player.hasTalent('skill', 5)) {
          _stunNearest(enemy.position, 3, 3.0);
        }
        return true;
      }
    }
    return false;
  }

  void applyBurn(Enemy enemy, double duration, double dps) {
    enemy.burnTimer = max(enemy.burnTimer, duration);
    enemy.burnDps = max(enemy.burnDps, dps);
    if (player.hasTalentId('helios_weapon_4')) {
      enemy.vulnerabilityTimer = max(enemy.vulnerabilityTimer, duration);
      enemy.vulnerabilityMult = max(enemy.vulnerabilityMult, 1.2);
    }
  }

  void applyBleed(Enemy enemy, double duration, double dps) {
    enemy.bleedTimer = max(enemy.bleedTimer, duration);
    enemy.bleedDps = max(enemy.bleedDps, dps);
  }

  void applySlow(Enemy enemy, double duration, double multiplier) {
    enemy.slowTimer = max(enemy.slowTimer, duration);
    enemy.slowMultiplier = min(enemy.slowMultiplier, multiplier);
  }

  void applyStun(Enemy enemy, double duration) {
    enemy.stunTimer = max(enemy.stunTimer, duration);
  }

  void _slowAlongLine(
    Offset start,
    Offset end,
    double width,
    double multiplier,
  ) {
    for (final enemy in enemies) {
      if (_distanceToSegment(enemy.position, start, end) <
          width + enemy.size / 2) {
        applySlow(enemy, 1.0, multiplier);
      }
    }
  }

  void _stunAlongLine(Offset start, Offset end, double width, double duration) {
    for (final enemy in enemies) {
      if (_distanceToSegment(enemy.position, start, end) <
          width + enemy.size / 2) {
        applyStun(enemy, duration);
      }
    }
  }

  void _stunNearest(Offset origin, int count, double duration) {
    final targets = List<Enemy>.from(enemies)
      ..sort(
        (a, b) => (a.position - origin).distanceSquared.compareTo(
          (b.position - origin).distanceSquared,
        ),
      );
    for (final enemy in targets.take(count)) {
      applyStun(enemy, duration);
    }
  }

  void _resolveDeathSave() {
    if (player.health > 0 ||
        !player.deathSaveAvailable ||
        deathSaveCooldown > 0) {
      return;
    }
    player.deathSaveAvailable = false;
    deathSaveCooldown = 9999;
    isGameOver = false;
    player.health = max(1.0, player.maxHealth * 0.5);
    player.invulnerabilityTimer = max(player.invulnerabilityTimer, 3.5);
    shieldTimer = max(shieldTimer, 3.0);
    _damageArea(
      player.position,
      520,
      500 * player.damageMult,
      Colors.white,
      knockback: 220,
    );
    bossProjectiles.clear();
    enemyProjectiles.clear();
    shakeIntensity = max(shakeIntensity, 20.0);
  }

  Enemy? _closestEnemyTo(
    Offset origin, {
    double maxDistance = double.infinity,
  }) {
    Enemy? closest;
    var best = maxDistance * maxDistance;
    for (final enemy in enemies) {
      if (enemy.isDead) continue;
      final distance = (enemy.position - origin).distanceSquared;
      if (distance < best) {
        best = distance;
        closest = enemy;
      }
    }
    return closest;
  }

  Offset? _highestHealthTargetPosition() {
    Object? best;
    var hp = boss?.health ?? -1.0;
    if (boss != null) best = boss;
    for (final enemy in enemies) {
      if (!enemy.isDead && enemy.health > hp) {
        hp = enemy.health;
        best = enemy;
      }
    }
    if (best is Boss) return best.position;
    if (best is Enemy) return best.position;
    return null;
  }

  Object? _highestHealthTarget() {
    Object? best = boss;
    var hp = boss?.health ?? -1.0;
    for (final enemy in enemies) {
      if (!enemy.isDead && enemy.health > hp) {
        best = enemy;
        hp = enemy.health;
      }
    }
    return best;
  }

  Offset _averagePoint(List<Offset> points) {
    var sum = Offset.zero;
    for (final point in points) {
      sum += point;
    }
    return sum / points.length.toDouble();
  }

  Offset _randomOffset(double radius) {
    final angle = random.nextDouble() * 2 * pi;
    return Offset(cos(angle), sin(angle)) * radius * random.nextDouble();
  }

  double _distanceToSegment(Offset point, Offset start, Offset end) {
    final line = end - start;
    final lengthSquared = line.distanceSquared;
    if (lengthSquared == 0) return (point - start).distance;
    final relative = point - start;
    final t = ((relative.dx * line.dx + relative.dy * line.dy) / lengthSquared)
        .clamp(0.0, 1.0)
        .toDouble();
    return (point - (start + line * t)).distance;
  }

  bool reviveAfterRewardedAd() {
    if (!canReviveByAd) return false;
    adReviveUsed = true;
    isGameOver = false;
    isPaused = false;
    isMathTime = false;
    currentQuestion = null;
    damageFlashTimer = 0.0;
    player.health = max(player.maxHealth * 0.55, 1.0);
    player.invulnerabilityTimer = max(player.invulnerabilityTimer, 4.0);
    shieldTimer = max(shieldTimer, 4.0);
    bossProjectiles.clear();
    enemyProjectiles.clear();
    bossHazards.clear();

    for (final enemy in enemies) {
      final offset = enemy.position - player.position;
      if (offset.distance < 260.0) {
        final direction = offset.distance > 0
            ? offset.normalize()
            : const Offset(1, 0);
        enemy.position = player.position + direction * 260.0;
      }
    }
    if (boss != null && (boss!.position - player.position).distance < 300.0) {
      final offset = boss!.position - player.position;
      final direction = offset.distance > 0
          ? offset.normalize()
          : const Offset(1, 0);
      boss!.position = player.position + direction * 300.0;
    }

    emitAudioCue('skill', activeSkillDef.type.index);
    shakeIntensity = max(shakeIntensity, 14.0);
    return true;
  }

  void callBossEarly() {
    if (!canCallBossEarly) return;
    earlyBossSpawnTime = totalGameTime + earlyBossLeadTime;
    bossSystemAlertTriggered = false;
    bossIntroStarted = false;
    bossIntroTimer = 0.0;
    bossSystemAlertTimer = 3.0;
    emitAudioCue('boss_alarm', selectedMap.bossArchetype.index);
    shakeIntensity = max(shakeIntensity, 10.0);
  }

  void _recordPlayerDamage(double damage) {
    if (!damage.isFinite || damage <= 0) return;
    _damageSample += min(damage, 25000.0);
  }

  void _updateCombatDps(double dt) {
    _damageSampleTimer += dt;
    if (_damageSampleTimer < 1.0) return;
    final instantDps = _damageSample / _damageSampleTimer;
    recentPlayerDps = recentPlayerDps * 0.68 + instantDps * 0.32;
    _damageSample = 0.0;
    _damageSampleTimer = 0.0;
  }

  void emitWeaponSound(WeaponType weapon, {double? durationSeconds}) {
    int? durationMs;
    if (durationSeconds != null &&
        durationSeconds.isFinite &&
        durationSeconds > 0) {
      durationMs = (durationSeconds * 1000).round();
    }
    if (pendingWeaponSounds.length < 24) {
      pendingWeaponSounds.add(WeaponAudioCue(weapon, durationMs: durationMs));
    }
  }

  List<WeaponAudioCue> drainWeaponSounds() {
    final sounds = List<WeaponAudioCue>.from(pendingWeaponSounds);
    pendingWeaponSounds.clear();
    return sounds;
  }

  void emitAudioCue(String family, [int variant = 0]) {
    if (pendingAudioCues.length < 24) {
      pendingAudioCues.add(AudioCue(family, variant));
    }
  }

  List<AudioCue> drainAudioCues() {
    final cues = List<AudioCue>.from(pendingAudioCues);
    pendingAudioCues.clear();
    return cues;
  }

  bool activateCharacterSkill() {
    if (isPaused ||
        isLevelUp ||
        isMathTime ||
        isMerchantOpen ||
        isGameOver ||
        bossDefeated) {
      return false;
    }

    if (selectedCharacter.activeSkill == ActiveSkillType.bastionWall &&
        counterforceDome != null) {
      _releaseCounterforce(counterforceDome!);
      counterforceDome = null;
      return true;
    }

    if (player.activeSkillCooldown > 0) return false;

    final skill = activeSkillDef;
    final growth = max<int>(0, player.activeSkillLevel - 1);
    final levelScale = 1.0 + growth * 0.18;
    final radiusScale = 1.0 + growth * 0.12;
    final power = skill.basePower * levelScale * player.activeSkillPowerMult;
    final damageScale = player.damageMult * (doubleDamageTimer > 0 ? 2.0 : 1.0);
    player.activeSkillCooldown =
        skill.cooldown * player.activeSkillCooldownMult;

    switch (skill.type) {
      case ActiveSkillType.vanguardProtocol:
        final target =
            _closestTargetPosition() ?? player.position + const Offset(1, 0);
        vanguardShield = VanguardShieldSkill(
          timer: player.hasTalent('skill', 2) ? 4.5 : 3.0,
          duration: player.hasTalent('skill', 2) ? 4.5 : 3.0,
          direction: atan2(
            target.dy - player.position.dy,
            target.dx - player.position.dx,
          ),
          arc: player.hasTalent('skill', 1) ? 2 * pi / 3 : pi / 2,
          radius: 120 * radiusScale,
        );
        shieldTimer = max(shieldTimer, 1.0);
      case ActiveSkillType.phantomShift:
        final targets =
            List<Enemy>.from(enemies.where((enemy) => !enemy.isDead))..sort(
              (a, b) => (a.position - player.position).distanceSquared
                  .compareTo((b.position - player.position).distanceSquared),
            );
        final limit = player.hasTalent('skill', 1) ? 7 : 5;
        final echoes = <Offset>[];
        player.invulnerabilityTimer = max(player.invulnerabilityTimer, 2.2);
        for (final enemy in targets.take(limit)) {
          final start = player.position;
          player.position = enemy.position + const Offset(12, 0);
          targetPos = player.position;
          echoes.add(player.position);
          lasers.add(
            LaserBeam(
              start: start,
              end: player.position,
              color: skill.color,
              width: 16,
            )..life = 0.25,
          );
          final dealt = power * damageScale * 1.35;
          _damageEnemy(enemy, dealt, skill.color);
          if (player.hasTalent('skill', 2)) {
            player.health = min(player.maxHealth, player.health + dealt * 0.10);
          }
          if (player.hasTalent('skill', 4)) applyBleed(enemy, 5.0, 24);
        }
        for (final echo in echoes) {
          _damageArea(
            echo,
            94 * player.bladeRangeMult,
            80 * player.bladeDamageMult,
            skill.color,
          );
          if (player.hasTalent('skill', 5)) {
            projectiles.add(
              Projectile(
                position: echo,
                velocity: (echo - player.position).normalize() * 720,
                color: skill.color,
                damage: 55 * player.damageMult,
                pierce: true,
              ),
            );
          }
        }
      case ActiveSkillType.droneSwarm:
        final hiveDuration = player.hasTalent('skill', 1) ? 7.0 : 5.0;
        final fireRate = player.hasTalent('skill', 2) ? 5.0 : 3.0;
        if (player.droneCount <= 0) player.droneCount = 1;
        droneHive = DroneHiveSkill(
          anchor: player.position,
          timer: hiveDuration,
          duration: hiveDuration,
          fireRateMult: fireRate,
        );
      case ActiveSkillType.teslaCrown:
        final circuitDuration = player.hasTalent('skill', 1) ? 5.0 : 3.0;
        livingCircuit = CircuitSkill(
          timer: circuitDuration,
          duration: circuitDuration,
          damage: (player.hasTalent('skill', 3) ? 260 : 175) * damageScale,
          width: 20 + growth * 3,
          lastPoint: player.position,
        )..points.add(player.position);
      case ActiveSkillType.solarFlare:
        heliosBeam = HeliosBeamSkill(
          timer: 4.0,
          duration: 4.0,
          angle: random.nextDouble() * 2 * pi,
          width: player.hasTalent('skill', 1) ? 46 : 30,
          damagePerSecond:
              (player.hasTalent('skill', 5) ? 260 : 170) * damageScale,
          rotationSpeed: player.hasTalent('skill', 2) ? 5.8 : 3.2,
        );
      case ActiveSkillType.gravityLock:
        final center = _closestTargetPosition() ?? player.position;
        final offset = const Offset(230, 0) * radiusScale;
        final left = BlackHoleObj(position: center - offset)
          ..life = 4
          ..radius = 70;
        final right = BlackHoleObj(position: center + offset)
          ..life = 4
          ..radius = 70;
        blackHoles.addAll([left, right]);
        doubleSingularity = SingularitySkill(
          left: left,
          right: right,
          timer: 4.0,
          speed: player.hasTalent('skill', 2) ? 190 : 125,
          pullRadius: (player.hasTalent('skill', 1) ? 260 : 185) * radiusScale,
          damagePerSecond: 80 * damageScale,
        );
      case ActiveSkillType.discStorm:
        final target =
            _closestTargetPosition() ?? player.position + const Offset(1, 0);
        final direction = (target - player.position).normalize();
        megaDisc = MegaDiscSkill(
          position: player.position,
          velocity: direction * (player.hasTalent('skill', 2) ? 720 : 520),
          timer: player.hasTalent('skill', 3) ? 8.0 : 5.0,
          damage:
              (player.hasTalent('skill', 1) ? 150 : 100) *
              player.discDamageMult,
          childPierce: player.hasTalent('skill', 4),
        );
      case ActiveSkillType.bastionWall:
        counterforceDome = CounterforceSkill(
          timer: player.hasTalent('skill', 2) ? 6.0 : 4.0,
          duration: player.hasTalent('skill', 2) ? 6.0 : 4.0,
          radius: (player.hasTalent('skill', 1) ? 95 : 70) * radiusScale,
          conversion: player.hasTalent('skill', 3) ? 1.5 : 1.0,
        );
      case ActiveSkillType.oracleMark:
        final target = _highestHealthTarget();
        final pos = target is Boss
            ? target.position
            : target is Enemy
            ? target.position
            : player.position;
        oracleJudgement = OracleJudgementSkill(
          target: target,
          position: pos,
          timer: player.hasTalent('skill', 1) ? 0.5 : 1.5,
          damage: (player.hasTalent('skill', 2) ? 720 : 480) * damageScale,
          searchRadius: player.hasTalent('skill', 3) ? 720 : 480,
        );
      case ActiveSkillType.vectorBurst:
        final target =
            _closestTargetPosition() ?? player.position + const Offset(1, 0);
        final dir = (target - player.position).normalize();
        final perp = Offset(-dir.dy, dir.dx);
        final center = player.position + dir * 105;
        final length = player.hasTalent('skill', 1) ? 225.0 : 150.0;
        vectorGate = VectorGateSkill(
          start: center - perp * length / 2,
          end: center + perp * length / 2,
          timer: player.hasTalent('skill', 2) ? 7.0 : 5.0,
          boost: player.hasTalent('skill', 3) ? 3.0 : 2.0,
        );
      case ActiveSkillType.orbitalSurge:
        final count = max(3, player.orbitalCount);
        final distance = player.hasTalent('skill', 1) ? 560.0 : 400.0;
        orbitalTether = OrbitalTetherSkill(
          nodes: [
            for (var i = 0; i < count; i++)
              player.position +
                  Offset(cos(i * 2 * pi / count), sin(i * 2 * pi / count)) *
                      distance,
          ],
          timer: 2.7,
          duration: 2.7,
          damagePerSecond:
              (player.hasTalent('skill', 3) ? 210 : 140) *
              player.orbitalDamageMult,
          reelSpeed: player.hasTalent('skill', 2) ? 420 : 280,
        );
      case ActiveSkillType.quasarVolley:
        final target =
            _closestTargetPosition() ?? player.position + const Offset(1, 0);
        final angle = atan2(
          target.dy - player.position.dy,
          target.dx - player.position.dx,
        );
        quasarJet = QuasarJetSkill(
          chargeTimer: player.hasTalent('skill', 1) ? 1.0 : 2.0,
          beamTimer: 0.0,
          damagePerSecond: 360 * damageScale,
          width: player.hasTalent('skill', 2) ? 80 : 54,
          duration: player.hasTalent('skill', 3) ? 2.5 : 1.5,
          angle: angle,
        );
      case ActiveSkillType.minefield:
        final netRadius = player.hasTalent('skill', 1) ? 150.0 : 105.0;
        sapperNet = SapperNetSkill(
          nodes: [
            player.position + const Offset(1, 0) * netRadius,
            player.position + const Offset(0, 1) * netRadius,
            player.position + const Offset(-1, 0) * netRadius,
            player.position + const Offset(0, -1) * netRadius,
          ],
          timer: player.hasTalent('skill', 3) ? 8.0 : 5.0,
          damagePerSecond:
              (player.hasTalent('skill', 2) ? 160 : 105) *
              player.mineDamageMult,
          triggerRadius: 48,
        );
      case ActiveSkillType.chronosField:
        temporalLoop = TemporalLoopSkill(
          timer: player.hasTalent('skill', 1) ? 6.0 : 4.0,
          shadowDelay: player.hasTalent('skill', 2) ? 2.0 : 1.0,
          shadowDamageMult: player.hasTalent('skill', 3) ? 2.0 : 1.5,
        );
      case ActiveSkillType.meteorCommand:
        final len = player.hasTalent('skill', 1) ? 420.0 : 300.0;
        tectonicSkill = TectonicSkill(
          lines: [
            for (var i = 0; i < 3; i++)
              FractureLine(
                player.position,
                player.position +
                    Offset(cos(i * 2 * pi / 3), sin(i * 2 * pi / 3)) * len,
              ),
          ],
          timer: player.hasTalent('skill', 2) ? 6.0 : 4.0,
          damagePerSecond: 120 * player.meteorDamageMult,
          slow: player.hasTalent('skill', 3) ? 0.05 : 0.2,
        );
      case ActiveSkillType.valkyrieSalvo:
        valkyrieTurret = ValkyrieTurretSkill(
          timer: 5.0,
          fireRateMult: player.hasTalent('skill', 1) ? 7.0 : 5.0,
          widthMult: player.hasTalent('skill', 2) ? 4.5 : 3.0,
        );
        if (player.hasTalent('skill', 3)) {
          player.maxEnergyShield = max(player.maxEnergyShield, 50);
          player.energyShield = max(player.energyShield, 50);
        }
      case ActiveSkillType.obsidianFortress:
        final citadelRadius = player.hasTalent('skill', 1) ? 145.0 : 110.0;
        final citadelCount = player.hasTalent('skill', 2) ? 18 : 12;
        final citadelDuration = player.hasTalent('skill', 3) ? 5.0 : 3.0;
        final ring = <SpikeObj>[];
        for (var i = 0; i < citadelCount; i++) {
          final angle = i * 2 * pi / citadelCount;
          final spike = SpikeObj(
            position:
                player.position +
                Offset(cos(angle), sin(angle)) * citadelRadius,
          )..life = citadelDuration + 0.2;
          ring.add(spike);
          spikes.add(spike);
        }
        obsidianCitadel = ObsidianCitadelSkill(
          center: player.position,
          spikes: ring,
          timer: citadelDuration,
          radius: citadelRadius,
          damagePerSecond: 150 * player.spikeDamageMult,
        );
    }

    shakeIntensity = max(shakeIntensity, 8.0);
    activeSkillUses++;
    return true;
  }

  Enemy? _closestEnemy() {
    Enemy? closest;
    var distance = double.infinity;
    for (final enemy in enemies) {
      if (enemy.isDead) continue;
      final candidate = (enemy.position - player.position).distanceSquared;
      if (candidate < distance) {
        distance = candidate;
        closest = enemy;
      }
    }
    return closest;
  }

  Offset? _closestTargetPosition() {
    final closestEnemy = _closestEnemy();
    if (boss == null) return closestEnemy?.position;
    if (closestEnemy == null) return boss!.position;
    return (boss!.position - player.position).distanceSquared <
            (closestEnemy.position - player.position).distanceSquared
        ? boss!.position
        : closestEnemy.position;
  }

  void _damageEnemy(
    Enemy enemy,
    double damage,
    Color color, {
    bool isTick = false,
  }) {
    if (enemy.isDead) return;
    var finalDamage = damage;
    if (enemy.vulnerabilityTimer > 0) {
      finalDamage *= enemy.vulnerabilityMult;
    }
    if (player.critChance > 0 && random.nextDouble() < player.critChance) {
      finalDamage *= player.critDamageMult;
    }
    if ((enemy.position - player.position).distance < 150) {
      finalDamage *= player.closeRangeDamageMult;
    }
    enemy.health -= finalDamage;
    addDamagePopUp(enemy.position, finalDamage, color, isTick: isTick);
    if (enemy.health <= 0) killEnemy(enemy, color);
  }

  void _damageArea(
    Offset center,
    double radius,
    double damage,
    Color color, {
    double knockback = 0,
  }) {
    for (final enemy in enemies) {
      if (enemy.isDead || (enemy.position - center).distance > radius) continue;
      if (knockback > 0) {
        enemy.position += (enemy.position - center).normalize() * knockback;
      }
      _damageEnemy(enemy, damage, color);
    }
    if (boss != null &&
        (boss!.position - center).distance < radius + boss!.size) {
      damageBoss(damage);
    }
  }

  void _damageAlongLine(Offset start, Offset end, double width, double damage) {
    final line = end - start;
    final lineLengthSquared = line.distanceSquared;
    if (lineLengthSquared == 0) return;

    double distanceToLine(Offset point) {
      final relative = point - start;
      final t =
          ((relative.dx * line.dx + relative.dy * line.dy) / lineLengthSquared)
              .clamp(0.0, 1.0)
              .toDouble();
      return (point - (start + line * t)).distance;
    }

    for (final enemy in enemies) {
      if (!enemy.isDead &&
          distanceToLine(enemy.position) < width + enemy.size / 2) {
        _damageEnemy(enemy, damage, activeSkillDef.color);
      }
    }
    if (boss != null && distanceToLine(boss!.position) < width + boss!.size) {
      damageBoss(damage);
    }
  }

  void addDamagePopUp(
    Offset pos,
    double damage,
    Color color, {
    bool isTick = false,
    bool isBoss = false,
  }) {
    _recordPlayerDamage(damage);

    if (isBoss) {
      if (damage >= 8 || random.nextDouble() < 0.05) {
        boss?.hitFlashTimer = 0.11;
        emitAudioCue(
          damage >= 100 ? 'boss_hit_heavy' : 'boss_hit',
          selectedMap.bossArchetype.index,
        );
      }
      if (damage >= 20) {
        shakeIntensity = min(
          12.0,
          shakeIntensity + (damage >= 100 ? 1.8 : 0.55),
        );
      }
    } else {
      Enemy? impactedEnemy;
      var nearestDistance = 55.0;
      for (final enemy in enemies) {
        if (enemy.isDead) continue;
        final distance = (enemy.position - pos).distance;
        if (distance < nearestDistance) {
          nearestDistance = distance;
          impactedEnemy = enemy;
        }
      }
      impactedEnemy?.hitFlashTimer = 0.095;
      if (!isTick && impactedEnemy != null) {
        final pushDirection = (impactedEnemy.position - player.position)
            .normalize();
        impactedEnemy.position +=
            pushDirection * min(8.0, max(1.5, damage * 0.025));
        shakeIntensity = min(7.0, shakeIntensity + (damage >= 85 ? 0.9 : 0.22));
      }
      if (!isTick || random.nextDouble() < 0.05) {
        final armored =
            impactedEnemy?.type == EnemyType.tank ||
            impactedEnemy?.type == EnemyType.charger;
        emitAudioCue(
          armored
              ? 'armor_hit'
              : damage >= 85
              ? 'enemy_hit_heavy'
              : 'enemy_hit',
          random.nextInt(4),
        );
      }
    }

    final sparkCount = isTick
        ? (random.nextDouble() < 0.08 ? 1 : 0)
        : damage >= 85
        ? 5
        : 3;
    for (var i = 0; i < sparkCount && particles.length < 320; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final speed = 90 + random.nextDouble() * (damage >= 85 ? 260 : 150);
      particles.add(
        Particle(
          position: pos,
          velocity: Offset(cos(angle), sin(angle)) * speed,
          color: i == 0 ? Colors.white : color,
        )..life = damage >= 85 ? 0.32 : 0.2,
      );
    }

    if (!showDamageNumbers) return;
    double finalDmg = damage;
    if (isTick) {
      if (random.nextDouble() > 0.15) return;
      finalDmg *= 6.66;
    }
    if (finalDmg < 1.0) finalDmg = 1.0;
    if (damagePopups.length >= 120) damagePopups.removeAt(0);
    damagePopups.add(
      DamagePopUp(
        position:
            pos +
            Offset(
              (random.nextDouble() - 0.5) * 40.0,
              (random.nextDouble() - 0.5) * 30.0,
            ),
        text: finalDmg.toInt().toString(),
        color: color,
      ),
    );
  }

  void killEnemy(Enemy enemy, Color explodeColor) {
    if (enemy.isDead) return;
    enemy.isDead = true;
    if (player.activeSkillCooldownRefundOnKill > 0 &&
        player.activeSkillCooldown > 0) {
      player.activeSkillCooldown = max(
        0.0,
        player.activeSkillCooldown - player.activeSkillCooldownRefundOnKill,
      );
    }
    emitAudioCue(
      enemy.type == EnemyType.tank || enemy.type == EnemyType.charger
          ? 'armor_break'
          : 'enemy_break',
      enemy.type.index,
    );
    score += 10;
    enemyKills++;
    addExperienceDrop(
      enemy.position,
      enemy.type == EnemyType.tank
          ? 4
          : enemy.type == EnemyType.charger
          ? 2
          : 1,
    );
    final goldMultiplier = SaveSystem.globalGoldMultiplier;
    if (random.nextDouble() < min(0.44, 0.18 * goldMultiplier)) {
      addGoldDrop(enemy.position, max(1, (5 * goldMultiplier).round()));
    }

    final powerUpMultiplier = SaveSystem.globalPowerUpMultiplier;
    if (powerUpDropCooldown <= 0 &&
        powerUps.length < 2 &&
        random.nextDouble() < min(0.065, 0.012 * powerUpMultiplier)) {
      final randomType =
          PowerUpType.values[random.nextInt(PowerUpType.values.length)];
      powerUps.add(PowerUpItem(position: enemy.position, type: randomType));
      powerUpDropCooldown = max(14.0, 32.0 / powerUpMultiplier);
    }
    if (chestDropCooldown <= 0 &&
        chestDrops.length < 3 &&
        random.nextDouble() < _chestDropChance(enemy.type)) {
      addChestDrop(enemy.position);
      chestDropCooldown = 18.0;
    }
    createExplosion(enemy.position, explodeColor);
    shakeIntensity = min(shakeIntensity + 2.0, 10.0);
  }

  double _chestDropChance(EnemyType type) {
    switch (type) {
      case EnemyType.tank:
        return 0.014;
      case EnemyType.charger:
        return 0.012;
      case EnemyType.dasher:
        return 0.006;
      case EnemyType.fast:
      case EnemyType.swarmer:
        return 0.004;
      case EnemyType.zigzag:
      case EnemyType.standard:
        return 0.005;
    }
  }

  void addExperienceDrop(Offset position, int value) {
    for (final drop in expDrops) {
      if (!drop.isMagnetic && (drop.position - position).distance <= 64) {
        final total = drop.value + value;
        drop.position =
            (drop.position * drop.value.toDouble() +
                position * value.toDouble()) /
            total.toDouble();
        drop.value = total;
        drop.life = max(drop.life, 30.0);
        return;
      }
    }
    expDrops.add(
      ExpDrop(
        position: position,
        uniqueId: 'tmp_${DateTime.now().microsecondsSinceEpoch}',
        value: value,
      ),
    );
  }

  void addGoldDrop(Offset position, int value) {
    for (final drop in goldDrops) {
      if (!drop.isMagnetic && (drop.position - position).distance <= 70) {
        final total = drop.value + value;
        drop.position =
            (drop.position * drop.value.toDouble() +
                position * value.toDouble()) /
            total.toDouble();
        drop.value = total;
        drop.life = max(drop.life, 30.0);
        return;
      }
    }
    goldDrops.add(
      GoldDrop(
        position: position,
        uniqueId:
            'gold_${DateTime.now().microsecondsSinceEpoch}_${random.nextInt(1000)}',
        value: value,
      ),
    );
  }

  void addChestDrop(Offset position) {
    chestDrops.add(
      ChestDrop(
        position: position,
        uniqueId:
            'chest_${DateTime.now().microsecondsSinceEpoch}_${random.nextInt(1000)}',
      ),
    );
  }

  void openChest(ChestDrop drop) {
    if (chestOpening != null) return;
    final rarity = rollChestRarity(random);
    final rewards = <ChestReward>[
      for (final upgrade in UpgradeHandler.pickChestWeaponUpgrades(
        player,
        rarity.rewardSlots,
        random,
      ))
        ChestReward.upgrade(upgrade),
    ];

    while (rewards.length < rarity.rewardSlots) {
      rewards.add(_fallbackChestReward());
    }

    chestOpening = ChestOpening(
      rarity: rarity,
      rewards: rewards,
      seed: random.nextInt(1 << 30),
    );
    emitAudioCue('chest_open', rarity.index);
    shakeIntensity = max(shakeIntensity, 10.0 + rarity.index * 4.0);
  }

  ChestReward _fallbackChestReward() {
    if (random.nextBool()) {
      return ChestReward.crystals(2 + random.nextInt(2));
    }
    final goldMultiplier = SaveSystem.globalGoldMultiplier;
    return ChestReward.gold(((70 + random.nextInt(111)) * goldMultiplier).round());
  }

  void claimChestOpening() {
    final opening = chestOpening;
    if (opening == null) return;
    for (final reward in opening.rewards) {
      switch (reward.kind) {
        case ChestRewardKind.upgrade:
          final upgrade = reward.upgrade;
          if (upgrade != null) {
            UpgradeHandler.apply(upgrade, player, drones);
          }
          break;
        case ChestRewardKind.gold:
          player.gold += reward.amount;
          break;
        case ChestRewardKind.crystals:
          player.crystals += reward.amount;
          break;
      }
    }
    chestOpening = null;
    lastTime = Duration.zero;
  }

  void createExplosion(Offset position, Color color) {
    final particleCount = min(9, max(0, 320 - particles.length));
    for (int i = 0; i < particleCount; i++) {
      double angle = random.nextDouble() * 2 * pi;
      double speed = random.nextDouble() * 280.0 + 100.0;
      particles.add(
        Particle(
          position: position,
          velocity: Offset(cos(angle) * speed, sin(angle) * speed),
          color: color,
        ),
      );
    }
  }

  void damageBoss(double dmg) {
    if (boss != null) {
      final vulnerabilityMultiplier = boss!.vulnerabilityTimer > 0 ? 1.4 : 1.0;
      final finalDamage =
          dmg *
          vulnerabilityMultiplier *
          player.talentBossDamageMult *
          player.eliteBossDamageMult;
      boss!.health -= finalDamage;
      addDamagePopUp(
        boss!.position,
        finalDamage,
        boss!.vulnerabilityTimer > 0 ? Colors.cyanAccent : Colors.redAccent,
        isBoss: true,
      );
      if (boss!.health <= 0) {
        final defeatedArchetype = boss!.archetype.index;
        final defeatedPosition = boss!.position;
        bossDefeated = true;
        score += 5000;
        boss = null;
        bossProjectiles.clear();
        bossHazards.clear();
        createExplosion(defeatedPosition, selectedMap.primaryColor);
        createExplosion(
          defeatedPosition + const Offset(35, -20),
          selectedMap.secondaryColor,
        );
        createExplosion(defeatedPosition + const Offset(-30, 24), Colors.white);
        shakeIntensity = 24;
        emitAudioCue('boss_death', defeatedArchetype);
      }
    }
  }

  void debugDamageBossPercent(double percent) {
    if (boss == null) return;
    final vulnerabilityMultiplier = boss!.vulnerabilityTimer > 0 ? 1.4 : 1.0;
    final modifier =
        vulnerabilityMultiplier *
        player.talentBossDamageMult *
        player.eliteBossDamageMult;
    final normalizedModifier = max(0.001, modifier);
    damageBoss(boss!.maxHealth * percent / normalizedModifier);
  }

  void answerMathQuestion(int index) {
    if (!isMathTime || currentQuestion == null) return;
    isMathTime = false;
    lastTime = Duration.zero;
    if (boss == null) return;
    if (index == currentQuestion!.correctAnswerIndex) {
      final bossPosition = boss!.position;
      boss!.vulnerabilityTimer = 7.0;
      damageBoss(boss!.maxHealth * 0.022);
      shakeIntensity = 14.0;
      createExplosion(bossPosition, Colors.cyanAccent);
    } else {
      if (shieldTimer <= 0) {
        player.takeDamage(16.0);
        damageFlashTimer = 0.3;
      }
      final baseAngle = atan2(
        player.position.dy - boss!.position.dy,
        player.position.dx - boss!.position.dx,
      );
      for (var i = -2; i <= 2; i++) {
        final angle = baseAngle + i * 0.18;
        bossProjectiles.add(
          Projectile(
            position: boss!.position,
            velocity: Offset(cos(angle), sin(angle)) * 360.0,
            color: Colors.redAccent,
            damage: 10.0,
            pierce: true,
          ),
        );
      }
      if (player.health <= 0) isGameOver = true;
    }
  }

  void queueLevelUps(int count) {
    pendingLevelUps += count;
    if (!isLevelUp) triggerLevelUp();
  }

  void triggerLevelUp() {
    if (pendingLevelUps <= 0) return;
    isLevelUp = true;
    if (player.hasTalentId('technomancer_style_5')) {
      overclockTimer = max(overclockTimer, 5.0);
    }
    if (player.hasTalentId('helios_style_5')) {
      _damageArea(
        player.position,
        180,
        120 * player.damageMult,
        Colors.orangeAccent,
      );
      enemyProjectiles.clear();
      bossProjectiles.clear();
    }
    currentChoices = UpgradeHandler.getChoices(player);
    emitAudioCue(
      currentChoices.any((upgrade) => upgrade.isEvolution)
          ? 'evolution_ready'
          : 'level_up',
      player.level,
    );
  }

  void applyUpgrade(Upgrade upgrade) {
    UpgradeHandler.apply(upgrade, player, drones);
    if (upgrade.isEvolution) {
      emitAudioCue('evolution', upgrade.type.index);
    }
    pendingLevelUps = max(0, pendingLevelUps - 1);
    isLevelUp = pendingLevelUps > 0;
    if (isLevelUp) currentChoices = UpgradeHandler.getChoices(player);
    lastTime = Duration.zero;
  }
}

