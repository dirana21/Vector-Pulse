import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/game/systems/spawner.dart';
import 'package:vector_pulse/game/systems/systems.dart';
import 'package:vector_pulse/game/systems/upgrade_handler.dart';
import 'package:vector_pulse/data/synergies/synergy_registry.dart';
import 'package:vector_pulse/data/upgrades_db.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/chest_reward.dart';
import 'package:vector_pulse/domain/models/enemy.dart';
import 'package:vector_pulse/domain/models/enemy_theme.dart';
import 'package:vector_pulse/domain/models/global_talent.dart';
import 'package:vector_pulse/domain/models/upgrade.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/domain/models/active_skill.dart';
import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/domain/models/hero_skin.dart';
import 'package:vector_pulse/domain/models/hero_talent.dart';
import 'package:vector_pulse/domain/models/player.dart';
import 'package:vector_pulse/domain/models/projectile.dart';
import 'package:vector_pulse/domain/models/shop_item.dart';
import 'package:vector_pulse/core/services/save_system.dart';

void main() {
  test('character roster contains seventeen unique heroes', () {
    expect(gameCharacters.length, 17);
    expect(
      gameCharacters.map((character) => character.name).toSet().length,
      17,
    );
  });

  test('every hero has a unique active skill prepared for talents', () {
    expect(activeSkillDatabase.length, 17);
    expect(
      gameCharacters.map((character) => character.activeSkill).toSet().length,
      gameCharacters.length,
    );
    for (final character in gameCharacters) {
      final skill = activeSkillDatabase[character.activeSkill];
      expect(skill != null, true);
      expect(skill!.cooldown > 0, true);
      expect(skill.basePower > 0, true);
    }
  });

  test('every hero has five complete sequential talent paths', () {
    for (final character in gameCharacters) {
      final tree = heroTalentTree(character);
      expect(tree.branches.length, 5);
      expect(tree.branches.expand((branch) => branch.nodes).length, 25);
      expect(
        tree.branches
            .expand((branch) => branch.nodes)
            .map((node) => node.id)
            .toSet()
            .length,
        25,
      );
    }
  });

  test('mastery levels grant twenty five permanent talent points', () {
    expect(SaveSystem.masteryLevelForXp(0), 1);
    expect(SaveSystem.masteryLevelForXp(249), 1);
    expect(SaveSystem.masteryLevelForXp(250), 2);
    expect(SaveSystem.masteryLevelForXp(42150), 25);
    expect(SaveSystem.maxMasteryLevel, 25);
    SaveSystem.heroMasteryXp['talent_test'] =
        SaveSystem.masteryLevelThresholds.last;
    expect(SaveSystem.masteryPointsEarned('talent_test'), 25);
    SaveSystem.heroMasteryXp.remove('talent_test');
  });

  test('talent path reset returns spent points without mastery loss', () async {
    SharedPreferences.setMockInitialValues({});
    await SaveSystem.init();
    final heroKey = gameCharacters.first.activeSkill.name;
    SaveSystem.heroMasteryXp[heroKey] = SaveSystem.masteryLevelThresholds[4];
    final branch = heroTalentTree(gameCharacters.first).branches.first;

    expect(
      await SaveSystem.purchaseHeroTalent(heroKey, branch.nodes[0].id),
      true,
    );
    expect(
      await SaveSystem.purchaseHeroTalent(
        heroKey,
        branch.nodes[1].id,
        prerequisite: branch.nodes[0].id,
      ),
      true,
    );
    expect(SaveSystem.spentTalentPoints(heroKey), 2);

    expect(
      await SaveSystem.resetHeroTalentBranch(
        heroKey,
        branch.nodes.map((node) => node.id),
      ),
      true,
    );
    expect(SaveSystem.spentTalentPoints(heroKey), 0);
    expect(SaveSystem.availableTalentPoints(heroKey), 5);
    SaveSystem.heroMasteryXp.remove(heroKey);
    SaveSystem.heroTalents.remove(heroKey);
  });

  test('global talents are purchased once and affect every new run', () async {
    SharedPreferences.setMockInitialValues({});
    await SaveSystem.init();

    final baseEngine = GameEngine(selectedCharacter: gameCharacters.first);
    SaveSystem.globalGold = 10000;
    SaveSystem.globalCrystals = 100;
    final crystalsBefore = SaveSystem.globalCrystals;

    expect(
      await SaveSystem.purchaseGlobalTalent(globalTalentById('hunt_density')),
      false,
    );

    expect(
      await SaveSystem.purchaseGlobalTalent(
        globalTalentById('damage_protocol'),
      ),
      true,
    );
    expect(
      await SaveSystem.purchaseGlobalTalent(globalTalentById('piercing_vector')),
      true,
    );
    expect(
      await SaveSystem.purchaseGlobalTalent(globalTalentById('xp_matrix')),
      true,
    );
    expect(
      await SaveSystem.purchaseGlobalTalent(globalTalentById('magnet_field')),
      true,
    );
    expect(
      await SaveSystem.purchaseGlobalTalent(globalTalentById('hunt_density')),
      true,
    );
    expect(
      await SaveSystem.purchaseGlobalTalent(globalTalentById('gold_extractor')),
      true,
    );
    expect(
      await SaveSystem.purchaseGlobalTalent(
        globalTalentById('supply_frequency'),
      ),
      true,
    );
    expect(SaveSystem.globalCrystals, crystalsBefore);

    final boostedEngine = GameEngine(selectedCharacter: gameCharacters.first);
    expect(
      boostedEngine.player.damageMult,
      greaterThan(baseEngine.player.damageMult),
    );
    expect(
      boostedEngine.player.sectorExpMultiplier,
      greaterThan(baseEngine.player.sectorExpMultiplier),
    );
    expect(
      boostedEngine.player.magnetRadius,
      greaterThan(baseEngine.player.magnetRadius),
    );
    expect(SaveSystem.globalEnemyDensityMultiplier, greaterThan(1.0));
    expect(SaveSystem.globalGoldMultiplier, greaterThan(1.0));
    expect(SaveSystem.globalPowerUpMultiplier, greaterThan(1.0));
    expect(SaveSystem.globalDamageMultiplier, greaterThan(1.04));

    SharedPreferences.setMockInitialValues({});
    await SaveSystem.init();
  });

  test('crystal exchange supports custom amounts', () async {
    SharedPreferences.setMockInitialValues({});
    await SaveSystem.init();
    SaveSystem.globalGold = 50;
    SaveSystem.globalCrystals = 7;

    expect(await SaveSystem.exchangeCrystalForGold(3), true);
    expect(SaveSystem.globalGold, 350);
    expect(SaveSystem.globalCrystals, 4);

    expect(await SaveSystem.exchangeCrystalForGold(0), false);
    expect(await SaveSystem.exchangeCrystalForGold(5), false);
    expect(SaveSystem.globalGold, 350);
    expect(SaveSystem.globalCrystals, 4);
  });

  test('global talent tree has valid branches and reachable links', () {
    expect(globalTalentBranches.length, 3);
    expect(
      globalTalentDatabase.map((talent) => talent.id).toSet().length,
      globalTalentDatabase.length,
    );

    for (final branch in globalTalentBranches) {
      final talents = globalTalentsForBranch(branch.id);
      expect(talents, isNotEmpty, reason: branch.id);
      expect(
        talents.where((talent) => talent.prerequisiteId == null).length,
        1,
        reason: branch.id,
      );
      expect(
        talents
            .where((talent) => talent.prerequisiteId == talents.first.id)
            .length,
        greaterThan(1),
        reason: branch.id,
      );
    }

    final byId = {for (final talent in globalTalentDatabase) talent.id: talent};
    for (final talent in globalTalentDatabase) {
      expect(
        globalTalentBranches.any((branch) => branch.id == talent.branchId),
        true,
        reason: talent.id,
      );
      expect(talent.treeX, inInclusiveRange(0, 1), reason: talent.id);
      expect(talent.treeY, inInclusiveRange(0, 1), reason: talent.id);
      expect(talent.baseGoldCost, greaterThan(0), reason: talent.id);
      if (talent.prerequisiteId != null) {
        final prerequisite = byId[talent.prerequisiteId];
        expect(prerequisite, isNotNull, reason: talent.id);
        expect(prerequisite!.branchId, talent.branchId, reason: talent.id);
        expect(prerequisite.treeY, lessThan(talent.treeY), reason: talent.id);
      }
    }
  });

  test('hero skins are bought from hero state instead of shop catalog', () async {
    SharedPreferences.setMockInitialValues({
      'globalCrystals': 40,
      'unlockedCharacters': [gameCharacters.first.name],
    });
    await SaveSystem.init();
    final skin = heroSkinsForHero(gameCharacters.first.name).first;

    expect(
      buildShopCatalog().any(
        (item) => item.section == ShopSection.skins || item.skinId != null,
      ),
      false,
    );

    expect(
      await SaveSystem.buySkin(
        skin.heroName,
        skin.id,
        skin.priceCrystals,
      ),
      true,
    );
    expect(SaveSystem.ownsSkin(skin.id), true);
    expect(SaveSystem.isSkinEquipped(skin.heroName, skin.id), true);
    expect(SaveSystem.globalCrystals, 40 - skin.priceCrystals);
    expect(await SaveSystem.unequipSkin(skin.heroName), true);
    expect(SaveSystem.isDefaultSkinEquipped(skin.heroName), true);
    expect(SaveSystem.isSkinEquipped(skin.heroName, skin.id), false);
    expect(SaveSystem.ownsSkin(skin.id), true);
  });

  test('important save data migrates into protected storage', () async {
    SharedPreferences.setMockInitialValues({
      'globalGold': 1234,
      'globalCrystals': 56,
      'unlockedCharacters': [gameCharacters.first.name],
    });
    await SaveSystem.init();

    final prefs = await SharedPreferences.getInstance();
    expect(SaveSystem.globalGold, 1234);
    expect(SaveSystem.globalCrystals, 56);
    expect(prefs.getString('vp_secure_save_v1'), isNotNull);
    expect(prefs.getInt('globalGold'), isNull);
    expect(prefs.getInt('globalCrystals'), isNull);

    await SaveSystem.addGold(66);
    expect(prefs.getInt('globalGold'), isNull);
    expect(prefs.getString('vp_secure_save_v1')!.contains('globalGold'), false);

    SaveSystem.globalGold = 0;
    SaveSystem.globalCrystals = 0;
    await SaveSystem.init();
    expect(SaveSystem.globalGold, 1300);
    expect(SaveSystem.globalCrystals, 56);
  });

  test('every hero has at least one visual skin', () {
    final skinIds = heroSkins.map((skin) => skin.id).toSet();
    expect(skinIds.length, heroSkins.length);
    for (final character in gameCharacters) {
      expect(
        heroSkinsForHero(character.name),
        isNotEmpty,
        reason: character.name,
      );
    }
    for (final skin in heroSkins) {
      expect(File(skin.sheetPath).existsSync(), true, reason: skin.id);
    }
  });

  test('all hero talents can be fully applied with sane combat stats', () {
    final previousTalents = SaveSystem.heroTalents.map(
      (key, value) => MapEntry(key, Set<String>.from(value)),
    );

    try {
      for (final character in gameCharacters) {
        final heroKey = character.activeSkill.name;
        final tree = heroTalentTree(character);
        SaveSystem.heroTalents[heroKey] = tree.branches
            .expand((branch) => branch.nodes)
            .map((node) => node.id)
            .toSet();

        final engine = GameEngine(selectedCharacter: character);
        expect(engine.player.maxHealth.isFinite, true, reason: character.name);
        expect(engine.player.maxHealth > 0, true, reason: character.name);
        expect(engine.player.moveSpeed.isFinite, true, reason: character.name);
        expect(engine.player.moveSpeed > 0, true, reason: character.name);
        expect(engine.player.damageMult.isFinite, true, reason: character.name);
        expect(engine.player.damageMult > 0, true, reason: character.name);
        expect(
          engine.player.activeSkillCooldownMult.isFinite,
          true,
          reason: character.name,
        );
        expect(
          engine.player.activeSkillCooldownMult > 0,
          true,
          reason: character.name,
        );
      }
    } finally {
      SaveSystem.heroTalents = previousTalents;
    }
  });

  test('active skill starts its independent cooldown', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800);

    expect(engine.activateCharacterSkill(), true);
    expect(engine.player.activeSkillCooldown, engine.activeSkillDef.cooldown);
    expect(engine.activateCharacterSkill(), false);
  });

  test('every active skill produces its combat payload when fired', () {
    for (final character in gameCharacters) {
      final engine = GameEngine(selectedCharacter: character)
        ..screenSize = const Size(420, 800)
        ..merchant = null
        ..boss = Boss(position: const Offset(260, 0));
      engine.enemies.add(
        Enemy(
          position: const Offset(120, 0),
          size: 24,
          speed: 0,
          type: EnemyType.standard,
          maxHealth: 1000,
          damage: 0,
        ),
      );

      expect(engine.activateCharacterSkill(), true, reason: character.name);
      expect(engine.activeSkillUses, 1, reason: character.name);
      expect(
        switch (character.activeSkill) {
          ActiveSkillType.vanguardProtocol => engine.vanguardShield != null,
          ActiveSkillType.phantomShift => engine.lasers.isNotEmpty,
          ActiveSkillType.droneSwarm => engine.droneHive != null,
          ActiveSkillType.teslaCrown => engine.livingCircuit != null,
          ActiveSkillType.solarFlare => engine.heliosBeam != null,
          ActiveSkillType.gravityLock => engine.doubleSingularity != null &&
              engine.blackHoles.length >= 2,
          ActiveSkillType.discStorm => engine.megaDisc != null,
          ActiveSkillType.bastionWall => engine.counterforceDome != null,
          ActiveSkillType.oracleMark => engine.oracleJudgement != null,
          ActiveSkillType.vectorBurst => engine.vectorGate != null,
          ActiveSkillType.orbitalSurge => engine.orbitalTether != null,
          ActiveSkillType.quasarVolley => engine.quasarJet != null,
          ActiveSkillType.minefield => engine.sapperNet != null,
          ActiveSkillType.chronosField => engine.temporalLoop != null,
          ActiveSkillType.meteorCommand => engine.tectonicSkill != null,
          ActiveSkillType.valkyrieSalvo => engine.valkyrieTurret != null,
          ActiveSkillType.obsidianFortress => engine.obsidianCitadel != null,
        },
        true,
        reason: '${character.name}: ${character.activeSkill.name}',
      );
    }
  });

  test('active skill talents visibly grow the combat form', () {
    final vector = gameCharacters.firstWhere(
      (character) => character.activeSkill == ActiveSkillType.vectorBurst,
    );
    final engine = GameEngine(selectedCharacter: vector)
      ..screenSize = const Size(400, 800);
    engine.player.activeSkillLevel = 4;

    expect(engine.activateCharacterSkill(), true);
    expect(engine.vectorGate != null, true);
    expect(engine.vectorGate!.boost > 1, true);
  });

  test('camera is pulled back by twenty percent from the previous zoom', () {
    expect(GameEngine.cameraZoom, 0.56);
  });

  test('campaign contains ten escalating maps and unique bosses', () {
    expect(gameMaps.length, 10);
    expect(gameMaps.map((map) => map.id).toList(), [
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
      10,
    ]);
    expect(gameMaps.map((map) => map.bossArchetype).toSet().length, 10);
    for (var i = 1; i < gameMaps.length; i++) {
      expect(
        gameMaps[i].bossHealthMultiplier > gameMaps[i - 1].bossHealthMultiplier,
        true,
      );
    }
  });

  test('each sector has a local enemy theme and two minute wave gates', () {
    expect(enemyThemes.length, gameMaps.length);

    for (final map in gameMaps) {
      final theme = enemyThemeForMap(map.id);
      expect(theme.spawnSequence.toSet().length, EnemyType.values.length);
      expect(theme.variants.keys.toSet(), EnemyType.values.toSet());
      expect(
        theme.variants.values.map((variant) => variant.name).toSet().length,
        EnemyType.values.length,
      );

      final player = Player(position: Offset.zero);
      final earlyEnemies = <Enemy>[];
      Spawner.setRandomSeedForTesting(1000 + map.id);
      for (var i = 0; i < 10; i++) {
        Spawner.spawnEnemy(
          screenSize: const Size(400, 800),
          player: player,
          totalGameTime: 0,
          boss: null,
          bossDefeated: false,
          enemies: earlyEnemies,
          selectedMap: map,
        );
      }
      expect(earlyEnemies.map((enemy) => enemy.mapId).toSet(), {map.id});
      expect(earlyEnemies.map((enemy) => enemy.type).toSet(), {
        theme.spawnSequence.first,
      });

      final secondGateEnemies = <Enemy>[];
      Spawner.setRandomSeedForTesting(2000 + map.id);
      for (var i = 0; i < 18; i++) {
        Spawner.spawnEnemy(
          screenSize: const Size(400, 800),
          player: player,
          totalGameTime: 121,
          boss: null,
          bossDefeated: false,
          enemies: secondGateEnemies,
          selectedMap: map,
        );
      }
      final allowed = theme.spawnSequence.take(2).toSet();
      expect(secondGateEnemies.map((enemy) => enemy.type).toSet(), allowed);
    }
  });

  test('sector maps do not inflate experience directly', () {
    expect(gameMaps.map((map) => map.experienceMultiplier).toList(), [
      for (var i = 0; i < 10; i++) 1.0,
    ]);
  });

  test('enemy waves start with the denser combat pacing', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first);
    expect(engine.currentSpawnInterval, 1.15);
  });

  test('selected map controls spawned boss form and health', () {
    final map = gameMaps[2];
    final engine =
        GameEngine(selectedCharacter: gameCharacters.first, selectedMap: map)
          ..screenSize = const Size(400, 800)
          ..merchant = null
          ..totalGameTime = GameEngine.bossSpawnTime;

    engine.update(0.1);

    expect(engine.boss!.archetype, map.bossArchetype);
    expect(
      engine.boss!.maxHealth,
      GameEngine.balancedBossHealth * map.bossHealthMultiplier,
    );
    expect(
      engine.drainAudioCues().any((cue) => cue.family == 'boss_voice'),
      true,
    );
  });

  test('each run starts with only five crystal pickups on the map', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first);
    expect(engine.crystalDrops.length, 5);
  });

  test('rewarded revive restores the player once per run', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800)
      ..isGameOver = true;
    engine.player.health = 0;
    engine.enemyProjectiles.add(
      Projectile(
        position: Offset.zero,
        velocity: const Offset(1, 0),
        damage: 10,
      ),
    );

    expect(engine.reviveAfterRewardedAd(), true);
    expect(engine.isGameOver, false);
    expect(engine.adReviveUsed, true);
    expect(engine.player.health, engine.player.maxHealth * 0.55);
    expect(engine.player.invulnerabilityTimer >= 4.0, true);
    expect(engine.enemyProjectiles, isEmpty);
    expect(engine.reviveAfterRewardedAd(), false);
  });

  test('enemy and boss hits emit impact feedback', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800);
    final enemy = Enemy(
      position: const Offset(30, 0),
      size: 20,
      speed: 0,
      type: EnemyType.tank,
      maxHealth: 1000,
      damage: 0,
    );
    engine.enemies.add(enemy);

    engine.addDamagePopUp(enemy.position, 150, Colors.white);
    expect(enemy.hitFlashTimer > 0, true);
    expect(
      engine.drainAudioCues().any((cue) => cue.family == 'armor_hit'),
      true,
    );

    engine.boss = Boss(position: const Offset(100, 0));
    engine.damageBoss(300);
    expect(engine.boss!.hitFlashTimer > 0, true);
    expect(
      engine.drainAudioCues().any((cue) => cue.family == 'boss_hit_heavy'),
      true,
    );
  });

  test('new heroes activate their starting weapons', () {
    final helios = GameEngine(
      selectedCharacter: gameCharacters.firstWhere(
        (character) => character.name == 'ГЕЛИОС',
      ),
    );
    final singular = GameEngine(
      selectedCharacter: gameCharacters.firstWhere(
        (character) => character.name == 'СИНГУЛЯР',
      ),
    );
    final ricochet = GameEngine(
      selectedCharacter: gameCharacters.firstWhere(
        (character) => character.name == 'РИКОШЕТ',
      ),
    );
    final bastion = GameEngine(
      selectedCharacter: gameCharacters.firstWhere(
        (character) => character.name == 'БАСТИОН',
      ),
    );
    final oracle = GameEngine(
      selectedCharacter: gameCharacters.firstWhere(
        (character) => character.name == 'ОРАКУЛ',
      ),
    );

    expect(helios.player.hasFlamethrower, true);
    expect(singular.player.hasBlackHole, true);
    expect(ricochet.player.hasBounceDisc, true);
    expect(bastion.player.hasAura, true);
    expect(oracle.player.laserCount, 1);
  });

  test('remaining heroes activate their thematic starting weapons', () {
    final engines = {
      for (final name in [
        'ВЕКТОР',
        'ОРБИТЕР',
        'КВАЗАР',
        'САПЁР',
        'ХРОНОС',
        'АТЛАС',
        'ВАЛЬКИРИЯ',
        'ОБСИДИАН',
      ])
        name: GameEngine(
          selectedCharacter: gameCharacters.firstWhere(
            (character) => character.name == name,
          ),
        ),
    };

    expect(engines['ВЕКТОР']!.player.vectorCannonCount, 1);
    expect(engines['ОРБИТЕР']!.player.orbitalCount, 1);
    expect(engines['КВАЗАР']!.player.plasmaCount, 1);
    expect(engines['САПЁР']!.player.mineDropCount, 1);
    expect(engines['ХРОНОС']!.player.hasBoomerang, true);
    expect(engines['АТЛАС']!.player.hasMeteor, true);
    expect(engines['ВАЛЬКИРИЯ']!.player.hasRailgun, true);
    expect(engines['ОБСИДИАН']!.player.hasSpikeTrail, true);
  });

  test('flamethrower aims at the closest enemy', () {
    final engine = GameEngine(
      selectedCharacter: gameCharacters.firstWhere(
        (character) => character.name == 'ГЕЛИОС',
      ),
    )..screenSize = const Size(400, 800);
    engine.player.shootInterval = double.infinity;
    engine.enemies = [
      Enemy(
        position: const Offset(120, 0),
        size: 20,
        speed: 0,
        type: EnemyType.standard,
        maxHealth: 1000,
        damage: 0,
      ),
      Enemy(
        position: const Offset(-40, 0),
        size: 20,
        speed: 0,
        type: EnemyType.standard,
        maxHealth: 1000,
        damage: 0,
      ),
    ];

    WeaponSystem.update(engine, 0.1);

    expect(
      (engine.player.flameAngle.abs() - 3.141592653589793).abs() < 0.001,
      true,
    );
    expect(engine.enemies[1].health < 1000, true);
  });

  test('evolution requires weapon level ten and its passive', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first);
    final pulseDamage = allUpgradesDatabase.firstWhere(
      (upgrade) => upgrade.type == UpgradeType.pulseDamage,
    );
    final titan = allUpgradesDatabase.firstWhere(
      (upgrade) => upgrade.type == UpgradeType.maxHealth,
    );
    final pulseEvolution = synergyByBaseWeapon[WeaponType.pulse]!;

    UpgradeHandler.apply(titan, engine.player, engine.drones);
    expect(pulseEvolution.canEvolve(engine.player), false);

    for (var i = 0; i < 9; i++) {
      UpgradeHandler.apply(pulseDamage, engine.player, engine.drones);
    }

    expect(engine.player.weaponLevel(WeaponType.pulse), 10);
    expect(pulseEvolution.canEvolve(engine.player), true);
  });

  test('boss warning and spawn are scheduled for fifteen minutes', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800)
      ..merchant = null
      ..totalGameTime =
          GameEngine.bossSpawnTime - GameEngine.bossWarningDuration;

    expect(engine.isBossWarningActive, true);

    engine.totalGameTime = GameEngine.bossSpawnTime;
    engine.update(0.1);

    expect(engine.boss != null, true);
    expect(engine.boss!.maxHealth, GameEngine.balancedBossHealth);
    expect(engine.bossArrivalBannerTimer > 0, true);
  });

  test('boss intro freezes time before the spawn moment', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800)
      ..merchant = null
      ..totalGameTime =
          GameEngine.bossSpawnTime - GameEngine.bossIntroDuration - 0.01;

    engine.update(0.02);

    expect(engine.isBossIntroActive, true);
    expect(
      engine.totalGameTime,
      GameEngine.bossSpawnTime - GameEngine.bossIntroDuration,
    );

    engine.update(1.0);

    expect(engine.boss, null);
    expect(
      engine.totalGameTime,
      GameEngine.bossSpawnTime - GameEngine.bossIntroDuration,
    );

    engine.update(GameEngine.bossIntroDuration);

    expect(engine.boss != null, true);
    expect(engine.totalGameTime, GameEngine.bossSpawnTime);
  });

  test('boss can be called one minute early', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800)
      ..merchant = null
      ..totalGameTime = 120.0;

    expect(engine.canCallBossEarly, true);

    engine.callBossEarly();
    final scheduledSpawn = engine.currentBossSpawnTime;

    expect(scheduledSpawn, closeTo(180.0, 0.001));
    expect(engine.bossCountdownSeconds, 60);
    expect(engine.canCallBossEarly, false);

    engine.totalGameTime = scheduledSpawn - GameEngine.bossWarningDuration;
    expect(engine.isBossWarningActive, true);

    engine.totalGameTime = scheduledSpawn;
    engine.update(0.1);

    expect(engine.boss != null, true);
    expect(engine.earlyBossSpawnTime, null);
  });

  test('boss uses three phases and only simple core codes', () {
    final boss = Boss(
      position: Offset.zero,
      archetype: BossArchetype.coreWarden,
    );
    expect(boss.phase, BossPhase.sentinel);

    boss.health = boss.maxHealth * 0.6;
    expect(boss.phase, BossPhase.fracture);

    boss.health = boss.maxHealth * 0.2;
    expect(boss.phase, BossPhase.overload);

    for (var i = 0; i < 30; i++) {
      final question = boss.generateMathQuestion();
      expect(question.answers.length, 3);
      expect(question.question.contains('∫'), false);
      expect(question.question.contains('d/dx'), false);
    }
  });

  test('tesseract shifts phases at 50 and 10 percent health', () {
    final boss = Boss(position: Offset.zero);
    expect(boss.phase, BossPhase.sentinel);

    boss.health = boss.maxHealth * 0.5;
    expect(boss.phase, BossPhase.fracture);

    boss.health = boss.maxHealth * 0.11;
    expect(boss.phase, BossPhase.fracture);

    boss.health = boss.maxHealth * 0.1;
    expect(boss.phase, BossPhase.overload);
  });

  test('enemy spawner respects the expanded late-game population cap', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800);

    for (var i = 0; i < 200; i++) {
      Spawner.spawnEnemy(
        screenSize: engine.screenSize,
        player: engine.player,
        totalGameTime: 900,
        boss: null,
        bossDefeated: false,
        enemies: engine.enemies,
      );
    }

    expect(engine.enemies.length <= 150, true);
    expect(engine.enemies.length > 62, true);
  });

  test('enemy spawner scales wave size with player dps', () {
    final lowDps = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800);
    final highDps = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800);

    Spawner.setRandomSeedForTesting(42);
    Spawner.spawnEnemy(
      screenSize: lowDps.screenSize,
      player: lowDps.player,
      totalGameTime: 480,
      boss: null,
      bossDefeated: false,
      enemies: lowDps.enemies,
      combatDps: 0,
    );

    Spawner.setRandomSeedForTesting(42);
    Spawner.spawnEnemy(
      screenSize: highDps.screenSize,
      player: highDps.player,
      totalGameTime: 480,
      boss: null,
      bossDefeated: false,
      enemies: highDps.enemies,
      combatDps: 2500,
    );

    expect(highDps.enemies.length > lowDps.enemies.length, true);
  });

  test('nearby experience and gold drops are stacked', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first);
    for (var i = 0; i < 40; i++) {
      engine.addExperienceDrop(Offset(i % 4 * 5.0, 0), 1);
      engine.addGoldDrop(Offset(i % 4 * 5.0, 10), 5);
    }

    expect(engine.expDrops.length, 1);
    expect(engine.expDrops.single.value, 40);
    expect(engine.goldDrops.length, 1);
    expect(engine.goldDrops.single.value, 200);

    engine.expDrops.single.position = engine.player.position;
    LootSystem.update(engine, 0.02);
    expect(engine.pendingLevelUps > 1, true);
    expect(engine.isLevelUp, true);
  });

  test('victory freezes the game loop', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800)
      ..bossDefeated = true;

    final timeBeforeUpdate = engine.totalGameTime;
    engine.update(1.0);

    expect(engine.totalGameTime, timeBeforeUpdate);
  });

  test('level-up never offers more than three choices', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first);

    for (var i = 0; i < 50; i++) {
      expect(UpgradeHandler.getChoices(engine.player).length <= 3, true);
    }
  });

  test('chest pickup opens roulette and grants weapon upgrades', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800);
    final beforeLevels = {
      for (final weapon in engine.player.equippedWeapons)
        weapon: engine.player.weaponLevel(weapon),
    };

    engine.chestDrops.add(
      ChestDrop(position: engine.player.position, uniqueId: 'test_chest'),
    );
    LootSystem.update(engine, 0.02);

    final opening = engine.chestOpening;
    expect(opening, isNotNull);
    expect(opening!.rewards.length, opening.rarity.rewardSlots);
    expect(
      opening.rewards.any((reward) => reward.kind == ChestRewardKind.upgrade),
      true,
    );

    engine.claimChestOpening();

    expect(engine.isChestOpening, false);
    expect(
      beforeLevels.keys.any(
        (weapon) => engine.player.weaponLevel(weapon) > beforeLevels[weapon]!,
      ),
      true,
    );
  });

  test('chest replaces rewards with resources when weapon upgrades are exhausted', () {
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..screenSize = const Size(400, 800);
    for (final weapon in engine.player.equippedWeapons) {
      engine.player.weaponLevels[weapon] = Player.maxWeaponLevel;
    }
    final goldBefore = engine.player.gold;
    final crystalsBefore = engine.player.crystals;

    engine.openChest(
      ChestDrop(position: engine.player.position, uniqueId: 'fallback_chest'),
    );

    final opening = engine.chestOpening;
    expect(opening, isNotNull);
    expect(
      opening!.rewards.every(
        (reward) => reward.kind != ChestRewardKind.upgrade,
      ),
      true,
    );

    engine.claimChestOpening();

    expect(
      engine.player.gold > goldBefore || engine.player.crystals > crystalsBefore,
      true,
    );
  });

  test('lightning upgrades affect active combat logic', () {
    final engine = GameEngine(selectedCharacter: gameCharacters[3])
      ..screenSize = const Size(400, 800);
    engine.player
      ..shootInterval = 999
      ..lightningChains = 5
      ..lightningDamageMult = 2
      ..lightningInterval = 0.5;
    engine.enemies = List.generate(
      5,
      (index) => Enemy(
        position: Offset(50.0 + index * 30, 0),
        size: 20,
        speed: 0,
        type: EnemyType.standard,
        maxHealth: 1000,
        damage: 0,
      ),
    );

    WeaponSystem.update(engine, 0.6);

    expect(engine.enemies.where((enemy) => enemy.health < 1000).length, 5);
  });
}
