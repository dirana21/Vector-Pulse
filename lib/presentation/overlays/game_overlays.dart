import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/data/synergies/synergy_registry.dart';
import 'package:vector_pulse/domain/models/chest_reward.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/domain/models/boss.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/presentation/rendering/entity_painter.dart';
import 'package:vector_pulse/presentation/rendering/characters/character_dispatcher.dart';

part 'hud_overlay.dart';
part 'boss_alert_overlays.dart';
part 'math_question_overlay.dart';
part 'game_over_overlay.dart';
part 'level_up_overlay.dart';
part 'chest_roulette_overlay.dart';
