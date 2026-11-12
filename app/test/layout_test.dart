import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:darmongo/core/geo.dart';
import 'package:darmongo/core/theme/theme.dart';
import 'package:darmongo/features/startup/startup_screens.dart';
import 'package:darmongo/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'helpers.dart';

/// APP_TZ §5, §9: kenglik 320–430, balandlik 568–932, tizim shrifti 1,3 gacha — overflow (sariq-qora chiziq) yo‘q.
/// Flutter overflow’ni FlutterError sifatida bildiradi — test o‘zi yiqiladi.
void main() {
  const sizes = [(320.0, 568.0), (360.0, 780.0), (390.0, 844.0), (430.0, 932.0)];
  const scales = [1.0, 1.3];
  const routes = [
    '/', '/profile', '/profile/help', '/profile/help/offer', '/profile/contacts', '/catalog',
    // 2-bosqich: katalog
    '/c/pain', '/c/medicines', '/c/yoq-toifa', '/collection/hits', '/discounts', '/search', '/search?q=para',
    '/brands', '/brands/Nurofen', '/makers', '/forms', '/substances', '/substances/paracetamol',
  ];

  for (final (w, h) in sizes) {
    for (final s in scales) {
      for (final lang in ['uz', 'ru']) {
        testWidgets('${w.toInt()}×${h.toInt()}, shrift $s, $lang: ekranlar buzilmaydi', (tester) async {
          setPhone(tester, width: w, height: h);
          for (final r in routes) {
            await pumpApp(tester, initial: r, textScale: s, locale: Locale(lang));
            expect(tester.takeException(), isNull, reason: r);
          }
        });

        testWidgets('${w.toInt()}×${h.toInt()}, shrift $s, $lang: M6 (oxirigacha) va saralash varag‘i', (tester) async {
          setPhone(tester, width: w, height: h);
          await pumpApp(tester, initial: '/c/pain', textScale: s, locale: Locale(lang));
          await tester.tap(find.byKey(const ValueKey('filters-open')));
          await settle(tester);
          final list = find.descendant(of: find.byKey(const ValueKey('filter-sheet')), matching: find.byType(Scrollable)).first;
          for (var i = 0; i < 8; i++) {
            await tester.drag(list, const Offset(0, -400));
            await tester.pump(const Duration(milliseconds: 50));
          }
          await settle(tester);
          expect(tester.takeException(), isNull, reason: 'M6');
          await tester.tap(find.byTooltip(lang == 'uz' ? 'Yopish' : 'Закрыть'));
          await settle(tester);
          await tester.tap(find.byKey(const ValueKey('sort-open')));
          await settle(tester);
          expect(tester.takeException(), isNull, reason: 'sort');
        });

        testWidgets('${w.toInt()}×${h.toInt()}, shrift $s, $lang: S37 mavzu varag‘i', (tester) async {
          setPhone(tester, width: w, height: h);
          await pumpApp(tester, initial: '/profile/contacts', textScale: s, locale: Locale(lang));
          final topic = find.bySemanticsLabel(RegExp(lang == 'uz' ? r'^Mavzu' : r'^Тема'));
          for (var i = 0; i < 20 && topic.evaluate().isEmpty; i++) {
            await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
            await tester.pump(const Duration(milliseconds: 50));
          }
          await Scrollable.ensureVisible(topic.evaluate().first, alignment: 0.5);
          await settle(tester);
          await tester.tap(topic.first);
          await settle(tester);
          expect(find.byType(BottomSheet), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('${w.toInt()}×${h.toInt()}, shrift $s, $lang: M2 va I08', (tester) async {
          setPhone(tester, width: w, height: h);
          await pumpApp(tester, env: TestEnv(geo: FakeGeo(const GeoFail(GeoFailReason.denied))), textScale: s, locale: Locale(lang));
          await tester.tap(find.byKey(const ValueKey('branch-pill')));
          await settle(tester);
          await tester.tap(find.byKey(const ValueKey('geo-locate'))); // «Joylashuvimni aniqlash» → rad etilgan → I08
          await settle(tester);
          expect(tester.takeException(), isNull);
        });

        testWidgets('${w.toInt()}×${h.toInt()}, shrift $s, $lang: I06, I07', (tester) async {
          setPhone(tester, width: w, height: h);
          for (final screen in [OfflineScreen(onRetry: () {}), UpdateRequiredScreen(onUpdate: () {})]) {
            await tester.pumpWidget(ProviderScope(
              child: MediaQuery(
                data: MediaQueryData.fromView(tester.view).copyWith(textScaler: TextScaler.linear(s)),
                child: MaterialApp(
                  theme: buildTheme(),
                  locale: Locale(lang),
                  supportedLocales: L.supportedLocales,
                  localizationsDelegates: const [L.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
                  home: screen,
                ),
              ),
            ));
            await settle(tester);
            expect(tester.takeException(), isNull);
          }
        });
      }
    }
  }
}
