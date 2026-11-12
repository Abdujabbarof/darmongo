// 3-bosqich integratsiya testlari (APP_TZ §14, «Integratsiya 1–3»): Android emulyator + lokal backend (docker compose up db api).
// Ishga tushirish (Mac terminalida, ~/Desktop/DarmonGo/app papkasida, emulyator yoqilgan):
//   flutter test integration_test/purchase_test.dart -d emulator-5554
// Har bir test toza holatdan: mehmon, savat bo‘sh; kirish — yangi tasodifiy raqam, SMS kod 1111 (demo).
// Ekran rasmlari bilan (build/integration_shots/*.png):
//   flutter drive --driver=test_driver/integration_test.dart --target=integration_test/purchase_test.dart -d emulator-5554
import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:darmongo/app.dart';
import 'package:darmongo/core/storage/storage.dart';
import 'package:darmongo/core/widgets/ui.dart';
import 'package:darmongo/l10n/app_localizations_uz.dart';
import 'package:darmongo/router.dart';

final l = LUz();
final _shot = GlobalKey();
final _v = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await prefs.setString(StorageKeys.lang, 'uz');
    await const SecureTokenStore().delete();
  });

  testWidgets('1: mehmon → savat → kirish → olib ketish (naqd) → olish kodi', (tester) async {
    final router = await boot(tester);
    await addToCart(tester, router, 1);
    router.go('/cart');
    await waitEnabled(tester, 'cart-go');
    await snap('1_s15');
    await tap(tester, _key('cart-go'));
    await login(tester);
    await until(tester, _key('chosen-branch'), reveal: true);
    await snap('1_s16');
    await submit(tester);
    await until(tester, _key('payment'));
    await tap(tester, _key('pay-cash'));
    await submit(tester);
    await until(tester, _key('order-accepted'), timeout: 30);
    final code = digits(tester, _key('order-code'));
    expect(code, matches(RegExp(r'^\d{4}$')), reason: 'olish kodi — 4 raqam');
    await snap('1_s19');
    await tap(tester, _key('track-order'));
    await until(tester, _key('order-head'));
    await until(tester, _key('track-code'), reveal: true);
    expect(tester.widget<Text>(_key('track-code')).data, code, reason: 'S20 — o‘sha olish kodi');
    await snap('1_s20');
  });

  testWidgets('2: yetkazish → manzil va xaritada nuqta → Payme (demo) → kuzatish', (tester) async {
    final router = await boot(tester);
    await addToCart(tester, router, 1);
    router.go('/cart');
    await until(tester, _key('cart-fulfillment'));
    await tester.tap(find.descendant(of: _key('cart-fulfillment'), matching: find.text(l.checkoutDelivery)));
    await waitEnabled(tester, 'cart-go');
    await tap(tester, _key('cart-go'));
    await login(tester);
    await until(tester, _key('address-input'), reveal: true);
    await tester.enterText(_key('address-input'), 'Amir Temur ko‘chasi, 108');
    await tester.pump(const Duration(milliseconds: 300));
    await reveal(tester, _key('address-map'));
    await tester.tap(_key('address-map')); // xarita markazi — Toshkent, yetkazish hududida
    await tester.pump(const Duration(seconds: 1));
    expect(_key('out-of-zone'), findsNothing);
    await until(tester, _key('delivery-info'), reveal: true);
    await snap('2_s17');
    await submit(tester);
    await until(tester, _key('pay-payme'));
    expect(tester.widget<InkWell>(_key('pay-cash')).onTap, isNull, reason: 'D-54: kuryer — faqat onlayn, naqd nofaol');
    await tap(tester, _key('pay-payme'));
    await snap('2_s18');
    await submit(tester);
    await until(tester, _key('order-accepted'), timeout: 30);
    await snap('2_s19');
    await tap(tester, _key('track-order'));
    await until(tester, _key('order-head'));
    await until(tester, find.textContaining('Payme'), reveal: true);
    await snap('2_s20');
  });

  testWidgets('3: Rx — yetkazish taqiqlangan → olib ketish, e-retsept → olish kodi', (tester) async {
    final router = await boot(tester);
    await addToCart(tester, router, 103);
    await addToCart(tester, router, 1);
    router.go('/cart');
    await until(tester, _key('cart-fulfillment'));
    await tester.tap(find.descendant(of: _key('cart-fulfillment'), matching: find.text(l.checkoutDelivery)));
    await until(tester, _key('delivery-blocked'));
    await snap('3_s15_rx');
    await tap(tester, find.text(l.cartPageChoosePickup));
    await waitEnabled(tester, 'cart-go');
    expect(_key('delivery-blocked'), findsNothing);
    await tap(tester, _key('cart-go'));
    await login(tester);
    await until(tester, _key('rx-note'));
    await until(tester, _key('chosen-branch'), reveal: true);
    await submit(tester);
    await until(tester, _key('erx-block'), reveal: true);
    await tester.enterText(_key('erx-input'), 'DMED-2026-0001');
    await tester.pump(const Duration(milliseconds: 300));
    await tap(tester, _key('pay-cash'));
    await snap('3_s18');
    await submit(tester);
    await until(tester, _key('order-accepted'), timeout: 30);
    expect(_key('rx-reminder'), findsOneWidget);
    expect(digits(tester, _key('order-code')), matches(RegExp(r'^\d{4}$')));
    await snap('3_s19');
  });
}

/// Ilovani `main()` dagidek ochadi (haqiqiy API, himoyalangan xotira) va bosh sahifani kutadi.
Future<GoRouter> boot(WidgetTester tester) async {
  final prefs = await SharedPreferences.getInstance();
  final router = buildRouter();
  await tester.pumpWidget(RepaintBoundary(
    key: _shot,
    child: ProviderScope(
      key: UniqueKey(),
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      retry: (count, error) => null,
      child: DarmonGoApp(router: router),
    ),
  ));
  await until(tester, find.text(l.bottomNavCatalog), timeout: 30);
  return router;
}

/// S13 → «Savatga» (M5).
Future<void> addToCart(WidgetTester tester, GoRouter router, int id) async {
  router.go('/product/$id');
  // Aynan shu mahsulot sahifasi (oldingi S13 hali ekranda bo‘lishi mumkin).
  final add = find.descendant(of: _key('product-$id'), matching: _key('sticky-add'));
  await until(tester, add, timeout: 30);
  await tester.tap(add);
  await until(tester, find.byType(SnackBar));
  await tester.pump(const Duration(seconds: 1));
}

/// S21: yangi tasodifiy raqam, kod 1111; yangi mijoz — ism (S21c).
Future<void> login(WidgetTester tester) async {
  await until(tester, _key('login-phone'));
  final phone = '90${Random().nextInt(9000000) + 1000000}';
  await tester.enterText(_key('login-phone'), phone);
  await tap(tester, _key('login-request'));
  await until(tester, _key('login-code'));
  await tester.enterText(_key('login-code'), '1111');
  await until(tester, find.byWidgetPredicate((w) => w.key == const ValueKey('login-name') || w.key == const ValueKey('checkout-method')));
  if (_key('login-name').evaluate().isNotEmpty) {
    await tester.enterText(_key('login-name'), 'Integratsiya');
    await tap(tester, _key('login-profile-save'));
  }
  await until(tester, _key('checkout-method'));
}

/// Jamlamadagi tugma (S16/S17 «To‘lovga o‘tish», S18 «Buyurtmani tasdiqlash») — faol bo‘lishini kutib.
Future<void> submit(WidgetTester tester) async {
  await reveal(tester, _key('summary-submit'));
  await waitEnabled(tester, 'summary-submit');
  await tester.tap(_key('summary-submit'));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> waitEnabled(WidgetTester tester, String key, {int timeout = 20}) async {
  await until(tester, _key(key), reveal: true);
  final end = DateTime.now().add(Duration(seconds: timeout));
  while (tester.widget<DGButton>(_key(key)).onPressed == null) {
    if (DateTime.now().isAfter(end)) throw TestFailure('«$key» faol bo‘lmadi');
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Element chiqquncha kutadi (haqiqiy tarmoq); [reveal] — pastdagi blokni aylantirib topadi.
Future<void> until(WidgetTester tester, Finder f, {int timeout = 20, bool reveal = false}) async {
  final end = DateTime.now().add(Duration(seconds: timeout));
  while (f.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) throw TestFailure('Chiqmadi: $f');
    if (reveal && _v.evaluate().isNotEmpty) {
      final pos = tester.state<ScrollableState>(_v.first).position;
      pos.jumpTo(pos.pixels >= pos.maxScrollExtent ? 0 : min(pos.pixels + 300, pos.maxScrollExtent));
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
  if (reveal) await tester.ensureVisible(f.first);
  await tester.pump(const Duration(milliseconds: 300));
}

/// Pastdagi blokni ko‘rinadigan qiladi (xarita barmoq harakatini oladi — `jumpTo`).
Future<void> reveal(WidgetTester tester, Finder f) => until(tester, f, reveal: true);

Future<void> tap(WidgetTester tester, Finder f) async {
  await reveal(tester, f);
  await tester.tap(f.first);
  await tester.pump(const Duration(milliseconds: 500));
}

/// CodeBoxes ichidagi raqamlar.
String digits(WidgetTester tester, Finder boxes) =>
    find.descendant(of: boxes, matching: find.byType(Text)).evaluate().map((e) => (e.widget as Text).data ?? '').join();

/// Ekran rasmi — test natijasiga (`reportData`); `flutter drive` drayveri uni build/integration_shots/ ga yozadi.
Future<void> snap(String name) async {
  final boundary = _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 1.5);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final binding = IntegrationTestWidgetsFlutterBinding.instance;
  (binding.reportData ??= <String, dynamic>{})['shot_$name'] = base64Encode(bytes!.buffer.asUint8List());
}
