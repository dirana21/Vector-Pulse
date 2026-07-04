import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vector_pulse/core/localization/app_localizations.dart';
import 'package:vector_pulse/core/services/save_system.dart';
import 'package:vector_pulse/features/shop/shop_screen.dart';

void main() {
  testWidgets('shop shows item details and exchanges custom crystal amount', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await SaveSystem.init();
    SaveSystem.languageCode = 'en';
    SaveSystem.globalGold = 0;
    SaveSystem.globalCrystals = 12;

    await tester.pumpWidget(const MaterialApp(home: ShopScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.info_outline).first);
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizations.tr('shop_item_use')), findsOneWidget);

    await tester.tap(find.byTooltip(AppLocalizations.tr('close')).last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('1 DIAMONDS'));
    await tester.pumpAndSettle();
    expect(find.text(AppLocalizations.tr('exchange_dialog_title')), findsOneWidget);

    await tester.enterText(find.byType(TextField), '4');
    await tester.pumpAndSettle();
    expect(find.text('You receive 400 gold'), findsOneWidget);

    await tester.tap(find.text(AppLocalizations.tr('exchange_confirm')));
    await tester.pumpAndSettle();

    expect(SaveSystem.globalCrystals, 8);
    expect(SaveSystem.globalGold, 400);
  });
}
