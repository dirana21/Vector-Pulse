import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vector_pulse/domain/models/hero_skin.dart';
import 'package:vector_pulse/features/main_menu/main_menu_screen.dart';
import 'package:vector_pulse/presentation/rendering/characters/skin_sprite_renderer.dart';

void main() {
  test('generated skin sheets are available for menu and gameplay renderers', () {
    expect(MainMenuScreen, isNotNull);
    expect(SkinSpriteRenderer, isNotNull);

    const pngSignature = [137, 80, 78, 71, 13, 10, 26, 10];
    final menuBackground = File('assets/menu/main_menu_pulse.png')
        .readAsBytesSync();
    expect(menuBackground.length, greaterThan(8));
    expect(menuBackground.take(8).toList(), pngSignature);

    for (final skin in heroSkins) {
      final bytes = File(skin.sheetPath).readAsBytesSync();

      expect(bytes.length, greaterThan(8), reason: skin.id);
      expect(bytes.take(8).toList(), pngSignature, reason: skin.id);
    }
  });
}
