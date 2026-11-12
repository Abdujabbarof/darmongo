import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:darmongo/core/geo.dart';
import 'package:darmongo/core/theme/theme.dart';
import 'package:darmongo/features/startup/startup_screens.dart';
import 'package:darmongo/l10n/app_localizations.dart';

import 'helpers.dart';

/// Golden’lar — 390×844 (dizayn freymi bilan bir o‘lcham). Yangilash: `flutter test --update-goldens test/golden_test.dart`.
/// Dizayn bilan yonma-yon hisobot: `node tool/golden_report.mjs`.
void main() {
  Future<void> standalone(WidgetTester tester, Widget screen) async {
    setPhone(tester);
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('uz'),
        supportedLocales: L.supportedLocales,
        localizationsDelegates: const [L.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        home: screen,
      ),
    ));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('I01', (tester) async {
    await standalone(tester, const SplashScreen());
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/I01.png'));
  });

  testWidgets('I06', (tester) async {
    await standalone(tester, OfflineScreen(onRetry: () {}));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/I06.png'));
  });

  testWidgets('I07', (tester) async {
    await standalone(tester, UpdateRequiredScreen(onUpdate: () {}));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/I07.png'));
  });

  testWidgets('I02', (tester) async {
    setPhone(tester);
    await pumpApp(tester, prefs: const {'dg_branch': '{"id":1,"name":"DarmonGo — Yunusobod (DG-01)","is247":true,"mode":"pickup"}'});
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/I02.png'));
  });

  testWidgets('I04b', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/profile');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/I04b.png'));
  });

  testWidgets('I05', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/profile/help');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/I05.png'));
  });

  testWidgets('M2', (tester) async {
    setPhone(tester);
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('branch-pill')));
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/M2.png'));
  });

  testWidgets('I08', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: TestEnv(geo: FakeGeo(const GeoFail(GeoFailReason.denied))));
    await tester.tap(find.byKey(const ValueKey('branch-pill')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('geo-locate')));
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/I08.png'));
  });

  testWidgets('S37', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/profile/help/offer');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S37.png'));
  });

  testWidgets('S38', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/profile/contacts');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S38.png'));
  });

  // 2-bosqich — katalog (tanlangan filial: DG-01)
  const branch = {'dg_branch': '{"id":1,"name":"DarmonGo — Yunusobod (DG-01)","is247":true,"mode":"pickup"}'};

  testWidgets('S02', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/catalog', prefs: branch);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S02.png'));
  });

  testWidgets('S03', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/c/pain', prefs: branch);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S03.png'));
  });

  testWidgets('M6', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/c/pain', prefs: branch);
    await tester.tap(find.byKey(const ValueKey('filters-open')));
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/M6.png'));
  });

  testWidgets('S04', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/search?q=para', prefs: branch);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S04.png'));
  });

  testWidgets('S06', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/brands', prefs: branch);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S06.png'));
  });

  testWidgets('I04b ru', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/profile', locale: const Locale('ru'));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/I04b_ru.png'));
  });
}
