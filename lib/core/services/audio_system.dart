import 'package:flutter/services.dart';

import 'package:vector_pulse/domain/models/game_map.dart';
import 'package:vector_pulse/domain/models/weapon.dart';

class AudioSystem {
  static const _channel = MethodChannel('vector_pulse/audio');
  static final Map<String, int> _lastSoundAt = {};
  static bool _musicStarted = false;
  static bool _gameplayPaused = false;
  static int? _musicTheme;
  static const Set<String> _pauseAllowedEffects = {
    'level_up',
    'evolution_ready',
    'evolution',
    'chest_open',
    'boss_death',
  };

  static Future<void> startMusic(GameMapDef map) async {
    if (_musicStarted && _musicTheme == map.musicTheme) return;
    _musicStarted = true;
    _gameplayPaused = false;
    _musicTheme = map.musicTheme;
    try {
      await _channel.invokeMethod('startMusic', {
        'theme': map.musicTheme,
        'bpm': switch (map.id) {
          1 => 124,
          2 => 136,
          3 => 132,
          4 => 140,
          5 => 128,
          6 => 118,
          7 => 150,
          8 => 146,
          9 => 122,
          _ => 156,
        },
      });
    } catch (_) {
      
    }
  }

  static Future<void> stopMusic() async {
    _musicStarted = false;
    _gameplayPaused = false;
    try {
      await _channel.invokeMethod('stopMusic');
    } catch (_) {
      
    }
  }

  static Future<void> pauseMusic() async {
    try {
      await _channel.invokeMethod('pauseMusic');
    } catch (_) {
      
    }
  }

  static Future<void> resumeMusic() async {
    try {
      await _channel.invokeMethod('resumeMusic');
    } catch (_) {
      
    }
  }

  static Future<void> pauseGameplay() async {
    if (_gameplayPaused) return;
    _gameplayPaused = true;
    try {
      await _channel.invokeMethod('pauseGameplay');
    } catch (_) {
      
    }
  }

  static Future<void> resumeGameplay() async {
    if (!_gameplayPaused) return;
    _gameplayPaused = false;
    try {
      await _channel.invokeMethod('resumeGameplay');
    } catch (_) {
      
    }
  }

  static void playWeapon(WeaponType weapon, {int? durationMs}) {
    if (_gameplayPaused) return;
    final family = _familyFor(weapon);
    final now = DateTime.now().millisecondsSinceEpoch;
    final throttle = _throttleFor(family);
    if (now - (_lastSoundAt[family] ?? 0) < throttle) return;
    _lastSoundAt[family] = now;
    _channel
        .invokeMethod<void>('playSfx', {
          'family': family,
          'variant': weapon.index % 4,
          if (durationMs != null) 'durationMs': durationMs,
        })
        .catchError((_) {});
  }

  static void playSkill() {
    if (_gameplayPaused) return;
    _channel
        .invokeMethod<void>('playSfx', {'family': 'skill', 'variant': 0})
        .catchError((_) {});
  }

  static void playEffect(String family, int variant) {
    if (_gameplayPaused && !_pauseAllowedEffects.contains(family)) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final throttle = switch (family) {
      'enemy_hit' => 42,
      'enemy_hit_heavy' || 'armor_hit' => 70,
      'mine_explode' => 90,
      'meteor_impact' => 140,
      'boss_hit' => 90,
      'boss_hit_heavy' => 125,
      'enemy_break' || 'armor_break' => 80,
      'enemy_shot' => 120,
      'boss_alarm' => 1200,
      'boss_shot' => 120,
      'boss_slam' => 240,
      'level_up' || 'evolution_ready' || 'evolution' => 450,
      _ => 0,
    };
    if (now - (_lastSoundAt['effect_$family'] ?? 0) < throttle) return;
    _lastSoundAt['effect_$family'] = now;
    _channel
        .invokeMethod<void>('playSfx', {'family': family, 'variant': variant})
        .catchError((_) {});
  }

  static int _throttleFor(String family) {
    return switch (family) {
      'pulse' => 420,
      'orbital' => 520,
      'plasma' => 360,
      'mine' => 360,
      'laser' => 460,
      'shrapnel' => 420,
      'aura' => 520,
      'lightning' => 520,
      'boomerang' => 620,
      'disc' => 760,
      'gravity' => 1800,
      'flame' => 850,
      'meteor' => 780,
      'railgun' => 1150,
      'spike' => 260,
      'blade' => 320,
      'drone' => 180,
      'vector' => 420,
      _ => 150,
    };
  }

  static String _familyFor(WeaponType weapon) {
    return switch (weapon) {
      WeaponType.pulse || WeaponType.superPulse => 'pulse',
      WeaponType.orbital || WeaponType.plasmaSaw => 'orbital',
      WeaponType.plasma || WeaponType.quantumRockets => 'plasma',
      WeaponType.mine || WeaponType.voidMines => 'mine',
      WeaponType.laser || WeaponType.hyperLaser => 'laser',
      WeaponType.shrapnel || WeaponType.flakCannon => 'shrapnel',
      WeaponType.aura || WeaponType.zeroAura => 'aura',
      WeaponType.lightning || WeaponType.teslaStorm => 'lightning',
      WeaponType.boomerang || WeaponType.chronosBlades => 'boomerang',
      WeaponType.blackHole || WeaponType.supernovaCollapse => 'gravity',
      WeaponType.flamethrower || WeaponType.hellfireJet => 'flame',
      WeaponType.meteor || WeaponType.starfall => 'meteor',
      WeaponType.railgun || WeaponType.doomsdayRailgun => 'railgun',
      WeaponType.bounceDisc || WeaponType.glitchDisc => 'disc',
      WeaponType.spikeTrail || WeaponType.obsidianSpikes => 'spike',
      WeaponType.bladeSweep || WeaponType.phantomReaper => 'blade',
      WeaponType.droneSummon || WeaponType.carrierCore => 'drone',
      WeaponType.vectorCannon || WeaponType.vectorLance => 'vector',
    };
  }
}
