import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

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

  // 3-bosqich — xarid yo‘li: kirgan mijoz, savatda Paratsetamol 2 qadoq + Omeprazol 2 blister.
  final cart = {
    ...branch,
    'dg_cart': jsonEncode([
      {'product_id': 1, 'mode': 'pack', 'qty': 2, 'selected': true},
      {'product_id': 54, 'mode': 'unit', 'qty': 2, 'selected': true},
    ]),
  };
  TestEnv buyer({FakeApi? api}) => TestEnv(api: api, token: 'test-token', prefs: cart);

  /// Pastdagi tugmani ko‘rinadigan qilib bosadi (sahifa dangasa quriladi; xarita barmoq harakatini oladi — `jumpTo`).
  Future<void> press(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    final v = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    for (var i = 0; i < 60 && f.evaluate().isEmpty; i++) {
      final pos = tester.state<ScrollableState>(v.first).position;
      pos.jumpTo((pos.pixels + 300).clamp(0, pos.maxScrollExtent));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await Scrollable.ensureVisible(f.evaluate().first, alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await settle(tester);
  }

  testWidgets('S13', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/product/1', prefs: branch);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S13.png'));
  });

  testWidgets('M4', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: buyer(), initial: '/product/1');
    await press(tester, 'quick-buy-open');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/M4.png'));
  });

  testWidgets('S15', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: buyer(), initial: '/cart');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S15.png'));
  });

  testWidgets('S16', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: buyer(), initial: '/cart');
    await press(tester, 'cart-go');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S16.png'));
  });

  testWidgets('S18', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: buyer(), initial: '/cart');
    await press(tester, 'cart-go');
    await press(tester, 'summary-submit');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S18.png'));
  });

  testWidgets('S19', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: buyer(), initial: '/cart/order/346/accepted');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S19.png'));
  });

  testWidgets('S20', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: buyer(api: FakeApi(extra: {'GET /orders/347': FakeApi.fx('order_transit')})), initial: '/cart/order/347');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S20.png'));
  });

  testWidgets('S20 kuryer yo‘li', (tester) async {
    setPhone(tester);
    final o = jsonDecode(FakeApi.fixture('order_transit')) as Map<String, dynamic>;
    (o['courier'] as Map<String, dynamic>)['progress'] = 0.6;
    // Filial (41.379, 69.278) → uy (41.3611, 69.2851): ko‘chalar bo‘ylab zinapoya
    const route = [LatLng(41.379, 69.278), LatLng(41.379, 69.2815), LatLng(41.370, 69.2815), LatLng(41.370, 69.2851), LatLng(41.3611, 69.2851)];
    await pumpApp(tester,
        env: TestEnv(api: FakeApi(extra: {'GET /orders/347': jsonEncode(o)}), token: 'test-token', prefs: cart, routes: FakeRoutes(route)),
        initial: '/cart/order/347');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S20_route.png'));
  });

  testWidgets('M7', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: buyer(), initial: '/cart/order/346');
    await press(tester, 'cancel-open');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/M7.png'));
  });

  testWidgets('S21', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/login');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S21.png'));
  });

  testWidgets('I04b ru', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/profile', locale: const Locale('ru'));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/I04b_ru.png'));
  });

  // 4-bosqich — kirish va kabinet: kirgan mijoz (Umar; menyuda 2 faol buyurtma, 1 retsept, 3 o‘qilmagan bildirishnoma).
  TestEnv user({Map<String, Object> extra = const {}, FakeNotifier? notifier, Map<String, Object> prefs = branch}) =>
      TestEnv(
        api: FakeApi(extra: {'GET /me': FakeApi.fx('me_full'), 'GET /notifications': FakeApi.fx('notifications'), ...extra}),
        token: 'test-token',
        prefs: prefs,
        notifier: notifier,
      );
  final cabinet = {
    'I04': '/profile',
    'S22': '/profile/edit',
    'S22b': '/profile/addresses',
    'S22c': '/profile/addresses/new',
    'S23': '/profile/orders',
    'S24': '/profile/orders/346',
    'S25': '/favorites',
    'S26': '/profile/prescriptions',
    'S27': '/profile/receipts',
    'S27c': '/profile/settings',
    'S28': '/profile/pharmacies',
    'S29': '/profile/pharmacies/1',
  };
  for (final MapEntry(key: id, value: route) in cabinet.entries) {
    testWidgets(id, (tester) async {
      setPhone(tester);
      // S29 — hali tanlanmagan filial («Shu filialni tanlash», dizayndagidek).
      await pumpApp(tester, env: user(prefs: id == 'S29' ? const {} : branch), initial: route);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$id.png'));
    });
  }

  testWidgets('S27b', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: user(), initial: '/notifications');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S27b.png'));
  });

  testWidgets('S27b tasdiq oynasi', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: user(), initial: '/notifications');
    await tester.tap(find.byKey(const ValueKey('read-all')));
    await settle(tester);
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S27b_readall.png'));
  });

  testWidgets('M9', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: user(notifier: FakeNotifier(allowed: false)), initial: '/cart/order/346/accepted');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/M9.png'));
  });

  testWidgets('S22 ru', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: user(), initial: '/profile/edit', locale: const Locale('ru'));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/S22_ru.png'));
  });
}
