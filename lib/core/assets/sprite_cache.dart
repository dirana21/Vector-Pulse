import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vector_pulse/domain/models/hero_skin.dart';

class SpriteCache {
  static Future<void>? _loadFuture;
  static Future<void>? _loadHeroSkinFuture;

  static ui.Image? weaponPlasma;
  static ui.Image? weaponRocket;
  static ui.Image? weaponSaw;
  static ui.Image? weaponBoomerang;
  static ui.Image? weaponVoidMine;
  static ui.Image? weaponDisc;
  static ui.Image? weaponScythe;
  static ui.Image? weaponMeteor;
  static ui.Image? weaponDrone;

  
  static List<ui.Image> weaponBlackHole = [];

  static List<ui.Image> weaponFlamethrower = [];
  static ui.Image? weaponSpike;
  static ui.Image? weaponShrapnel;

  static ui.Image? dropExp;
  static ui.Image? dropGold;
  static ui.Image? mapNeonMatrix;
  static ui.Image? mapQuantumReactor;
  static ui.Image? mapMagneticWastelands;
  static ui.Image? mapFractalAbyss;
  static ui.Image? mapGlassLabyrinth;
  static ui.Image? mapChronosChamber;
  static ui.Image? mapAcousticVoid;
  static ui.Image? mapDataSea;
  static ui.Image? mapAbsoluteZero;
  static ui.Image? bossAstrolabeIdleSheet;
  static ui.Image? bossAstrolabeFractureSheet;
  static ui.Image? bossAstrolabeOverloadSheet;
  static ui.Image? bossAstrolabeAttackTooth;
  static ui.Image? bossAstrolabeAttackSnare;
  static ui.Image? bossAstrolabeAttackRewind;
  static ui.Image? bossAstrolabeAttackPendulum;
  static ui.Image? bossResonanceSentinelSheet;
  static ui.Image? bossResonanceFractureSheet;
  static ui.Image? bossResonanceOverloadSheet;
  static ui.Image? bossResonanceAttackChladni;
  static ui.Image? bossResonanceAttackSine;
  static ui.Image? bossResonanceAttackBpm;
  static ui.Image? bossResonanceAttackBarrier;
  static ui.Image? bossAlgorithmSentinelSheet;
  static ui.Image? bossAlgorithmFractureSheet;
  static ui.Image? bossAlgorithmOverloadSheet;
  static ui.Image? bossAlgorithmAttackGlider;
  static ui.Image? bossAlgorithmAttackQrBlack;
  static ui.Image? bossAlgorithmAttackQrWhite;
  static ui.Image? bossAlgorithmAttackMazeTrap;
  static ui.Image? bossKochSentinelSheet;
  static ui.Image? bossKochFractureSheet;
  static ui.Image? bossKochOverloadSheet;
  static ui.Image? bossKochAttackColdBeam;
  static ui.Image? bossKochAttackSnowflakePool;
  static ui.Image? bossKochAttackMicroTriangle;
  static ui.Image? bossKochAttackAvalanche;
  static ui.Image? bossPrimeSentinelSheet;
  static ui.Image? bossPrimeFractureSheet;
  static ui.Image? bossPrimeOverloadSheet;
  static ui.Image? bossPrimeSpiralBullet;
  static ui.Image? bossPrimeTriangleTrace;
  static ui.Image? bossPrimeErasureDisc;
  static final Map<String, ui.Image> heroSkinSheets = {};

  static Future<void> loadAll() {
    return _loadFuture ??= _loadAllOnce();
  }

  static Future<void> loadHeroSkins() {
    return _loadHeroSkinFuture ??= _loadHeroSkinsOnce();
  }

  static Future<void> _loadAllOnce() async {
    weaponPlasma = await _loadImage('assets/weapon/weapon1.png');
    weaponRocket = await _loadImage('assets/weapon/weapon2.png');
    weaponSaw = await _loadImage('assets/weapon/weapon3.png');
    weaponBoomerang = await _loadImage('assets/weapon/weapon4.png');
    weaponVoidMine = await _loadImage('assets/weapon/weapon5.png');
    weaponDisc = await _loadImage('assets/weapon/weapon6.png');
    weaponScythe = await _loadImage('assets/weapon/weapon7.png');
    weaponMeteor = await _loadImage('assets/weapon/weapon8.png');
    weaponDrone = await _loadImage('assets/weapon/weapon9.png');
    weaponSpike = await _loadImage('assets/weapon/weapon12.png');
    weaponShrapnel = await _loadImage('assets/weapon/weapon13.png');

    
    for (int i = 1; i <= 3; i++) {
      weaponFlamethrower.add(await _loadImage('assets/weapon/weapon11_$i.png'));
    }

    for (int i = 1; i <= 3; i++) {
      weaponBlackHole.add(await _loadImage('assets/weapon/weapon10_$i.png'));
    }

    dropExp = await _loadImage('assets/enviroment/exp.png');
    dropGold = await _loadImage('assets/enviroment/money.png');
    mapNeonMatrix = await _loadImage('assets/enviroment/neon_matrix.png');
    mapQuantumReactor = await _loadImage(
      'assets/enviroment/quantum_reactor.png',
    );
    mapMagneticWastelands = await _loadImage(
      'assets/enviroment/magnetic_wastelands.png',
    );
    mapFractalAbyss = await _loadImage('assets/enviroment/fractal_abyss.png');
    mapGlassLabyrinth = await _loadImage(
      'assets/enviroment/glass_labyrinth.png',
    );
    mapChronosChamber = await _loadImage(
      'assets/enviroment/chronos_chamber.png',
    );
    mapAcousticVoid = await _loadImage('assets/enviroment/acoustic_void.png');
    mapDataSea = await _loadImage('assets/enviroment/data_sea.png');
    mapAbsoluteZero = await _loadImage('assets/enviroment/absolute_zero.png');
    bossAstrolabeIdleSheet = await _loadImage(
      'assets/boss/astrolabe/astrolabe_idle_sheet.png',
    );
    bossAstrolabeFractureSheet = await _loadImage(
      'assets/boss/astrolabe/astrolabe_fracture_sheet.png',
    );
    bossAstrolabeOverloadSheet = await _loadImage(
      'assets/boss/astrolabe/astrolabe_overload_sheet.png',
    );
    bossAstrolabeAttackTooth = await _loadImage(
      'assets/boss/astrolabe/astrolabe_attack_tooth.png',
    );
    bossAstrolabeAttackSnare = await _loadImage(
      'assets/boss/astrolabe/astrolabe_attack_snare.png',
    );
    bossAstrolabeAttackRewind = await _loadImage(
      'assets/boss/astrolabe/astrolabe_attack_rewind.png',
    );
    bossAstrolabeAttackPendulum = await _loadImage(
      'assets/boss/astrolabe/astrolabe_attack_pendulum.png',
    );
    bossResonanceSentinelSheet = await _loadImage(
      'assets/boss/resonance/resonance_sentinel_sheet.png',
    );
    bossResonanceFractureSheet = await _loadImage(
      'assets/boss/resonance/resonance_fracture_sheet.png',
    );
    bossResonanceOverloadSheet = await _loadImage(
      'assets/boss/resonance/resonance_overload_sheet.png',
    );
    bossResonanceAttackChladni = await _loadImage(
      'assets/boss/resonance/resonance_attack_chladni.png',
    );
    bossResonanceAttackSine = await _loadImage(
      'assets/boss/resonance/resonance_attack_sine.png',
    );
    bossResonanceAttackBpm = await _loadImage(
      'assets/boss/resonance/resonance_attack_bpm.png',
    );
    bossResonanceAttackBarrier = await _loadImage(
      'assets/boss/resonance/resonance_attack_barrier.png',
    );
    bossAlgorithmSentinelSheet = await _loadImage(
      'assets/boss/algorithm/algorithm_sentinel_sheet.png',
    );
    bossAlgorithmFractureSheet = await _loadImage(
      'assets/boss/algorithm/algorithm_fracture_sheet.png',
    );
    bossAlgorithmOverloadSheet = await _loadImage(
      'assets/boss/algorithm/algorithm_overload_sheet.png',
    );
    bossAlgorithmAttackGlider = await _loadImage(
      'assets/boss/algorithm/algorithm_attack_glider.png',
    );
    bossAlgorithmAttackQrBlack = await _loadImage(
      'assets/boss/algorithm/algorithm_attack_qr_black.png',
    );
    bossAlgorithmAttackQrWhite = await _loadImage(
      'assets/boss/algorithm/algorithm_attack_qr_white.png',
    );
    bossAlgorithmAttackMazeTrap = await _loadImage(
      'assets/boss/algorithm/algorithm_attack_maze_trap.png',
    );
    bossKochSentinelSheet = await _loadImage(
      'assets/boss/koch/koch_sentinel_sheet.png',
    );
    bossKochFractureSheet = await _loadImage(
      'assets/boss/koch/koch_fracture_sheet.png',
    );
    bossKochOverloadSheet = await _loadImage(
      'assets/boss/koch/koch_overload_sheet.png',
    );
    bossKochAttackColdBeam = await _loadImage(
      'assets/boss/koch/koch_attack_cold_beam.png',
    );
    bossKochAttackSnowflakePool = await _loadImage(
      'assets/boss/koch/koch_attack_snowflake_pool.png',
    );
    bossKochAttackMicroTriangle = await _loadImage(
      'assets/boss/koch/koch_attack_micro_triangle.png',
    );
    bossKochAttackAvalanche = await _loadImage(
      'assets/boss/koch/koch_attack_avalanche.png',
    );
    bossPrimeSentinelSheet = await _loadImage(
      'assets/boss/prime/prime_sentinel_sheet.png',
    );
    bossPrimeFractureSheet = await _loadImage(
      'assets/boss/prime/prime_fracture_sheet.png',
    );
    bossPrimeOverloadSheet = await _loadImage(
      'assets/boss/prime/prime_overload_sheet.png',
    );
    bossPrimeSpiralBullet = await _loadImage(
      'assets/boss/prime/prime_spiral_bullet.png',
    );
    bossPrimeTriangleTrace = await _loadImage(
      'assets/boss/prime/prime_triangle_trace.png',
    );
    bossPrimeErasureDisc = await _loadImage(
      'assets/boss/prime/prime_erasure_disc.png',
    );
    await loadHeroSkins();
  }

  static Future<void> _loadHeroSkinsOnce() async {
    for (final skin in heroSkins) {
      heroSkinSheets[skin.id] ??= await _loadImage(skin.sheetPath);
    }
  }

  static ui.Image? heroSkinSheet(String? skinId) {
    if (skinId == null || skinId.isEmpty) return null;
    return heroSkinSheets[skinId];
  }

  static Future<ui.Image> _loadImage(String path) async {
    final data = await rootBundle.load(path);
    final list = data.buffer.asUint8List();
    return await decodeImageFromList(list);
  }
}
