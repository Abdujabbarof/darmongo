// Integratsiya testlari uchun umumiy yordamchilar (haqiqiy API, emulyator): ilovani ochish, kutish, kirish, ekran rasmi.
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
Finder key(String k) => find.byKey(ValueKey(k));

/// Har bir test toza holatdan: mehmon, savat bo‘sh, til — o‘zbek. M9 (bildirishnoma ruxsati) — tizim oynasi, testlarda
/// so‘ralmaydi (widget testlarida tekshiriladi).
Future<void> cleanState() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  await prefs.setString(StorageKeys.lang, 'uz');
  await prefs.setBool(StorageKeys.notifyAsked, true);
  await const SecureTokenStore().delete();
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
  final add = find.descendant(of: key('product-$id'), matching: key('sticky-add'));
  await until(tester, add, timeout: 30);
  await tester.tap(add);
  await until(tester, find.byType(SnackBar));
  await tester.pump(const Duration(seconds: 1));
}

/// S21: yangi tasodifiy raqam, kod 1111; yangi mijoz — ism (S21c). [done] — kirishdan keyin kutiladigan ekran.
Future<void> signIn(WidgetTester tester, {required Finder done}) async {
  await until(tester, key('login-phone'));
  final phone = '90${Random().nextInt(9000000) + 1000000}';
  await tester.enterText(key('login-phone'), phone);
  await tap(tester, key('login-request'));
  await until(tester, key('login-code'));
  await tester.enterText(key('login-code'), '1111');
  await untilAny(tester, [key('login-name'), done]);
  if (key('login-name').evaluate().isNotEmpty) {
    await tester.enterText(key('login-name'), 'Integratsiya');
    await tap(tester, key('login-profile-save'));
  }
  await until(tester, done);
}

/// S16 dan kirish (savat → «Rasmiylashtirish»).
Future<void> login(WidgetTester tester) => signIn(tester, done: key('checkout-method'));

/// I04b «Kirish» → S21 → I04 (kabinet menyusi).
Future<void> loginFromProfile(WidgetTester tester, GoRouter router) async {
  router.go('/profile');
  await until(tester, find.text(l.appGuestLogin));
  await tap(tester, find.text(l.appGuestLogin));
  await signIn(tester, done: find.text(l.accountOrders));
}

/// Ilova ichidagi API mijozi (o‘sha token, o‘sha manzil) — test uchun to‘g‘ridan-to‘g‘ri so‘rovlar.
ProviderContainer containerOf(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

/// Jamlamadagi tugma (S16/S17 «To‘lovga o‘tish», S18 «Buyurtmani tasdiqlash») — faol bo‘lishini kutib.
Future<void> submit(WidgetTester tester) async {
  await reveal(tester, key('summary-submit'));
  await waitEnabled(tester, 'summary-submit');
  await tester.tap(key('summary-submit'));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> waitEnabled(WidgetTester tester, String k, {int timeout = 20}) async {
  await until(tester, key(k), reveal: true);
  final end = DateTime.now().add(Duration(seconds: timeout));
  while (tester.widget<DGButton>(key(k)).onPressed == null) {
    if (DateTime.now().isAfter(end)) throw TestFailure('«$k» faol bo‘lmadi');
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Bir nechta elementdan biri chiqquncha kutadi.
Future<void> untilAny(WidgetTester tester, List<Finder> fs, {int timeout = 20}) async {
  final end = DateTime.now().add(Duration(seconds: timeout));
  while (fs.every((f) => f.evaluate().isEmpty)) {
    if (DateTime.now().isAfter(end)) throw TestFailure('Chiqmadi: $fs');
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Element yo‘qolguncha kutadi.
Future<void> untilGone(WidgetTester tester, Finder f, {int timeout = 20}) async {
  final end = DateTime.now().add(Duration(seconds: timeout));
  while (f.evaluate().isNotEmpty) {
    if (DateTime.now().isAfter(end)) throw TestFailure('Yo‘qolmadi: $f');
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
