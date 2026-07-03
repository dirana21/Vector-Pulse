import 'package:flutter/material.dart';
import 'package:vector_pulse/domain/models/character.dart';


import 'package:vector_pulse/presentation/rendering/characters/vanguard.dart';
import 'package:vector_pulse/presentation/rendering/characters/phantom.dart';
import 'package:vector_pulse/presentation/rendering/characters/technomancer.dart';
import 'package:vector_pulse/presentation/rendering/characters/terawatt.dart';
import 'package:vector_pulse/presentation/rendering/characters/helios.dart';
import 'package:vector_pulse/presentation/rendering/characters/singular.dart';
import 'package:vector_pulse/presentation/rendering/characters/ricochet.dart';
import 'package:vector_pulse/presentation/rendering/characters/bastion.dart';
import 'package:vector_pulse/presentation/rendering/characters/oracle.dart';
import 'package:vector_pulse/presentation/rendering/characters/vector.dart';
import 'package:vector_pulse/presentation/rendering/characters/orbiter.dart';
import 'package:vector_pulse/presentation/rendering/characters/quasar.dart';
import 'package:vector_pulse/presentation/rendering/characters/sapper.dart';
import 'package:vector_pulse/presentation/rendering/characters/chronos.dart';
import 'package:vector_pulse/presentation/rendering/characters/atlas.dart';
import 'package:vector_pulse/presentation/rendering/characters/valkyrie.dart';
import 'package:vector_pulse/presentation/rendering/characters/obsidian.dart';

class CharacterDemoDispatcher {
  static void draw(
    Canvas canvas,
    double time,
    CharacterDef char, {
    Color? overrideColor,
  }) {
    final color = overrideColor ?? char.displayColor;
    switch (char.name) {
      case 'АВАНГАРД':
        drawVanguard(canvas, time, color);
        break;
      case 'ФАНТОМ':
        drawPhantom(canvas, time, color);
        break;
      case 'ТЕХНОМАНТ':
        drawTechnomancer(canvas, time, color);
        break;
      case 'ТЕРАВАТТ':
        drawTerawatt(canvas, time, color);
        break;
      case 'ГЕЛИОС':
        drawHelios(canvas, time, color);
        break;
      case 'СИНГУЛЯР':
        drawSingular(canvas, time, color);
        break;
      case 'РИКОШЕТ':
        drawRicochet(canvas, time, color);
        break;
      case 'БАСТИОН':
        drawBastion(canvas, time, color);
        break;
      case 'ОРАКУЛ':
        drawOracle(canvas, time, color);
        break;
      case 'ВЕКТОР':
        drawVector(canvas, time, color);
        break;
      case 'ОРБИТЕР':
        drawOrbiter(canvas, time, color);
        break;
      case 'КВАЗАР':
        drawQuasar(canvas, time, color);
        break;
      case 'САПЁР':
        drawSapper(canvas, time, color);
        break;
      case 'ХРОНОС':
        drawChronos(canvas, time, color);
        break;
      case 'АТЛАС':
        drawAtlas(canvas, time, color);
        break;
      case 'ВАЛЬКИРИЯ':
        drawValkyrie(canvas, time, color);
        break;
      case 'ОБСИДИАН':
        drawObsidian(canvas, time, color);
        break;
      default:
        drawVanguard(canvas, time, color);
        break;
    }
  }
}
