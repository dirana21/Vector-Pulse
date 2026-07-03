import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/data/upgrades_db.dart';
import 'package:vector_pulse/domain/models/character.dart';
import 'package:vector_pulse/domain/models/weapon.dart';
import 'package:vector_pulse/game/engine/game_engine.dart';
import 'package:vector_pulse/presentation/overlays/game_overlays.dart';

void main() {
  testWidgets('level-up choices fit a narrow phone layout', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      SaveSystem.languageCode = 'ru';
    });

    SaveSystem.languageCode = 'en';
    final engine = GameEngine(selectedCharacter: gameCharacters.first)
      ..isLevelUp = true
      ..currentChoices = allUpgradesDatabase
          .where((upgrade) => upgrade.description.length > 18)
          .take(3)
          .toList();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LevelUpOverlay(engine: engine, onUpdate: () {}),
        ),
      ),
    );

    expect(find.byType(LevelUpOverlay), findsOneWidget);
    final firstCardTop = tester
        .getRect(find.byKey(ValueKey('level_up_choice_${engine.currentChoices.first.type.name}')))
        .top;
    for (final upgrade in engine.currentChoices) {
      final cardRect =
          tester.getRect(find.byKey(ValueKey('level_up_choice_${upgrade.type.name}')));
      expect(cardRect.left, greaterThanOrEqualTo(0));
      expect(cardRect.right, lessThanOrEqualTo(320));
      expect((cardRect.top - firstCardTop).abs(), lessThan(1));
      expect(cardRect.height, lessThanOrEqualTo(170));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('hud weapon strip wraps instead of overflowing', (tester) async {
    tester.view.physicalSize = const Size(240, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      SaveSystem.languageCode = 'ru';
    });

    SaveSystem.languageCode = 'en';
    final engine = GameEngine(selectedCharacter: gameCharacters.first);
    final weapons = WeaponType.values.take(engine.player.maxWeaponSlots).toList();
    engine.player.equippedWeapons = weapons;
    for (final weapon in weapons) {
      engine.player.weaponLevels[weapon] = 10;
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HudOverlay(engine: engine),
        ),
      ),
    );

    expect(find.byType(HudOverlay), findsOneWidget);
    expect(find.text('CYBER NET'), findsOneWidget);
    expect(find.text('КИБЕР-СЕТЬ'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
