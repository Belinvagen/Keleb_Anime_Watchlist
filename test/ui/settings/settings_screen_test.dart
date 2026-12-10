import 'package:anime_watchlist/data/repository/settings_repository.dart';
import 'package:anime_watchlist/di/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

Future<ProviderContainer> _openSettings(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) async {
  final container = await pumpApp(tester, prefs: prefs);
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Settings'),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

SwitchListTile _switch(WidgetTester tester, String title) =>
    tester.widget(find.widgetWithText(SwitchListTile, title));

void main() {
  testWidgets('toggling a switch saves the value', (tester) async {
    final container = await _openSettings(tester);
    final prefs = container.read(sharedPreferencesProvider);

    expect(_switch(tester, 'Episode notifications').value, isFalse);

    await tester.tap(find.text('Episode notifications'));
    await tester.pumpAndSettle();

    expect(_switch(tester, 'Episode notifications').value, isTrue);
    expect(prefs.getBool(notificationsEnabledKey), isTrue);

    await tester.tap(find.text('Sync on Wi-Fi only'));
    await tester.pumpAndSettle();

    expect(_switch(tester, 'Sync on Wi-Fi only').value, isTrue);
    expect(prefs.getBool(wifiOnlySyncKey), isTrue);
  });

  testWidgets('Wi-Fi only is disabled while notifications are off',
      (tester) async {
    await _openSettings(tester);

    expect(_switch(tester, 'Sync on Wi-Fi only').onChanged, isNull);
  });

  testWidgets('shows saved values on start', (tester) async {
    await _openSettings(
      tester,
      prefs: {notificationsEnabledKey: true, wifiOnlySyncKey: true},
    );

    expect(_switch(tester, 'Episode notifications').value, isTrue);
    expect(_switch(tester, 'Sync on Wi-Fi only').value, isTrue);
  });

  testWidgets('choosing Dark saves it and switches the app theme',
      (tester) async {
    final container = await _openSettings(tester);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(
      container.read(sharedPreferencesProvider).getString(themeModeKey),
      'dark',
    );
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });
}
