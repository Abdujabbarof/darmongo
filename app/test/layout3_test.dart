import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:darmongo/l10n/app_localizations.dart';
import 'package:darmongo/l10n/app_localizations_ru.dart';
import 'package:darmongo/l10n/app_localizations_uz.dart';

import 'helpers.dart';

/// 3-bosqich (xarid yo‘li) ekranlari — layout_test bilan bir xil talab (APP_TZ §5, §9): kenglik 320–430, balandlik 568–932,
/// shrift 1,3 gacha, uz/ru — overflow yo‘q. Har bir sahifa boshidan oxirigacha aylantiriladi: ro‘yxat bloklari dangasa
/// quriladi, ko‘rinmagan blokdagi overflow faqat u chizilganda bildiriladi. Muammo kartalari (S40b), xatolar va oynalar ham.
/// Planshet (≥ 600 px) — ekranlarda alohida tarmoq bor (S14 xarita + ro‘yxat, S15/S16 jamlama), bir o‘lchamda tekshiriladi.
void main() {
  const phones = [(320.0, 568.0), (360.0, 780.0), (390.0, 844.0), (430.0, 932.0)];
  final combos = [
    for (final (w, h) in phones)
      for (final s in [1.0, 1.3])
        for (final lang in ['uz', 'ru']) (w: w, h: h, s: s, lang: lang),
    for (final lang in ['uz', 'ru']) (w: 768.0, h: 1024.0, s: 1.0, lang: lang),
  ];
  final flows = <String, Future<void> Function(_Run r)>{
    'S13, S14, M4, M5': _product,
    'S15 va muammo kartalari': _cart,
    'S16, S17': _method,
    'S18': _payment,
    'S19, S20, M7': _order,
    'S21–S21c': _login,
  };

  for (final c in combos) {
    for (final MapEntry(key: name, value: flow) in flows.entries) {
      testWidgets('${c.w.toInt()}×${c.h.toInt()}, shrift ${c.s}, ${c.lang}: $name', (tester) async {
        setPhone(tester, width: c.w, height: c.h);
        await flow(_Run(tester, c.s, c.lang));
      });
    }
  }
}

/// Bitta o‘lcham/shrift/til uchun yordamchilar.
class _Run {
  _Run(this.tester, this.scale, this.lang) : t = lang == 'uz' ? LUz() : LRu();
  final WidgetTester tester;
  final double scale;
  final String lang;
  final L t;

  Future<void> open(String route, {TestEnv? env}) =>
      pumpApp(tester, env: env, initial: route, textScale: scale, locale: Locale(lang));

  /// Overflow bo‘lsa — sabab va xato tafsiloti (qaysi Row/Column, fayl va qator).
  void ok(String reason) {
    final e = tester.takeException();
    expect(e, isNull, reason: e is FlutterError ? '$reason\n${e.toStringDeep()}' : reason);
  }

  /// Sahifa (yoki [within] ichidagi oyna) yuqoridan pastgacha, har qadamda kadr chiziladi; keyin yana boshiga.
  Future<void> scrollAll(String reason, {Finder? within}) async {
    ok(reason);
    final f = within == null ? _v : find.descendant(of: within, matching: _v);
    if (f.evaluate().isEmpty) return;
    final pos = tester.state<ScrollableState>(f.first).position;
    final step = pos.viewportDimension * 0.6;
    for (var i = 0; i < 100 && pos.pixels < pos.maxScrollExtent; i++) {
      pos.jumpTo((pos.pixels + step).clamp(0, pos.maxScrollExtent));
      await tester.pump(const Duration(milliseconds: 50));
      ok('$reason, ${pos.pixels.toInt()} px');
    }
    pos.jumpTo(0);
    await tester.pumpAndSettle();
    ok(reason);
  }

  /// Element qurilguncha pastga aylantiradi (xarita barmoq harakatini oladi — `jumpTo`) va ekran o‘rtasiga olib keladi.
  Future<void> reveal(Finder f) async {
    for (var i = 0; i < 60 && f.evaluate().isEmpty; i++) {
      final pos = tester.state<ScrollableState>(_v.first).position;
      if (pos.pixels >= pos.maxScrollExtent) break;
      pos.jumpTo((pos.pixels + 300).clamp(0, pos.maxScrollExtent));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(f, findsWidgets);
    await Scrollable.ensureVisible(f.evaluate().first, alignment: 0.5);
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder f) async {
    await reveal(f);
    await tester.tap(f.first);
    await settle(tester);
  }

  Future<void> tapKey(String key) => tap(find.byKey(ValueKey(key)));

  /// Kalitli blok bor (pastda bo‘lsa — aylantirib).
  Future<void> has(String key) => reveal(find.byKey(ValueKey(key)));

  /// S15 → S16: tor ekranda pastki panel tugmasi, keng ekranda — jamlama ichidagi tugma.
  Future<void> checkout() async {
    final sticky = find.byKey(const ValueKey('cart-go'));
    await tap(sticky.evaluate().isNotEmpty ? sticky : find.byKey(const ValueKey('summary-submit')));
  }

  Future<void> delivery() async {
    await tester.tap(find.text(t.checkoutDelivery).first);
    await settle(tester);
  }
}

final _v = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);

String _cart0({bool rx = false}) => jsonEncode([
      {'product_id': 1, 'mode': 'pack', 'qty': 2, 'selected': true},
      {'product_id': 54, 'mode': 'unit', 'qty': 2, 'selected': true},
      if (rx) {'product_id': 103, 'mode': 'pack', 'qty': 1, 'selected': true},
    ]);

String _one(int id) => jsonEncode([
      {'product_id': id, 'mode': 'pack', 'qty': 1, 'selected': true},
    ]);

TestEnv _env({String? cart, FakeApi? api, bool token = true, String? branch}) =>
    TestEnv(api: api, token: token ? 'test-token' : null, prefs: {'dg_cart': ?cart, 'dg_branch': ?branch});

/// M2 da yetkazish manzili tanlangan (sayt filiali «yetkazish» rejimida) — S15 narxi shu nuqta bo‘yicha.
final _deliveryBranch = jsonEncode({'id': 1, 'name': 'DarmonGo DG-01', 'is247': true, 'mode': 'delivery', 'lat': 41.2, 'lng': 69.1});

Object _offline(RequestOptions o) => throw DioException.connectionError(requestOptions: o, reason: 'offline');

Future<void> _product(_Run r) async {
  await r.open('/product/1', env: _env(token: false));
  await r.scrollAll('S13');
  await r.tester.tap(find.byKey(const ValueKey('sticky-add')));
  await settle(r.tester);
  r.ok('M5');

  for (final id in [103, 99]) {
    await r.open('/product/$id', env: _env(token: false));
    await r.scrollAll('S13 #$id');
  }

  await r.open('/product/1/branches');
  await r.scrollAll('S14');
  final map = find.text(r.t.branchStockMap);
  if (map.evaluate().isNotEmpty) {
    await r.tester.tap(map.first);
    await settle(r.tester);
    r.ok('S14 xarita');
  }

  for (final id in [1, 103]) {
    await r.open('/product/$id', env: _env());
    await r.tapKey('quick-buy-open');
    await r.scrollAll('M4 #$id', within: find.byKey(const ValueKey('quick-buy')));
  }
}

Future<void> _cart(_Run r) async {
  await r.open('/cart', env: _env(cart: _cart0()));
  await r.scrollAll('S15');
  await r.delivery();
  await r.scrollAll('S15 yetkazish');

  await r.open('/cart', env: _env());
  await r.scrollAll('S15 bo‘sh');

  for (final (name, cart) in [('Rx', _cart0(rx: true)), ('sovuq', _one(99))]) {
    await r.open('/cart', env: _env(cart: cart));
    await r.delivery();
    await r.has('delivery-blocked');
    await r.scrollAll('S15 $name');
  }

  await r.open('/cart', env: _env(cart: _one(40)));
  await r.has('shortage-40');
  await r.scrollAll('S15 yetishmovchilik');

  final zone = FakeApi(extra: {
    'POST /checkout/quote': (RequestOptions o) =>
        FakeApi.body(o)['fulfillment'] == 'delivery' ? FakeApi.fx('err_out_of_zone') : FakeApi.fx('quote_pickup'),
  });
  await r.open('/cart', env: _env(cart: _cart0(), api: zone, branch: _deliveryBranch));
  await r.delivery();
  await r.has('out-of-zone');
  await r.scrollAll('S15 hududdan tashqari');

  await r.open('/cart', env: _env(cart: _cart0(), api: FakeApi(extra: {'POST /checkout/quote': _offline})));
  await r.has('cart-error');
  await r.scrollAll('S15 aloqa yo‘q');
}

Future<void> _method(_Run r) async {
  await r.open('/cart', env: _env(cart: _cart0()));
  await r.checkout();
  await r.has('checkout-method');
  await r.scrollAll('S16');

  await r.delivery();
  await r.tapKey('summary-submit'); // manzil tanlanmagan — xato matnlari
  await r.scrollAll('S17 xatolar');
  await r.tap(find.text(r.t.accountLabelHome));
  await r.scrollAll('S17 manzil');
  await r.tapKey('other-recipient');
  await r.scrollAll('S17 boshqa qabul qiluvchi');

  await r.open('/cart', env: _env(cart: _cart0(rx: true)));
  await r.checkout();
  await r.has('rx-note');
  await r.scrollAll('S16 Rx');
}

Future<void> _payment(_Run r) async {
  await r.open('/cart', env: _env(cart: _cart0()));
  await r.checkout();
  await r.tapKey('summary-submit');
  await r.has('payment');
  await r.scrollAll('S18');

  await r.open('/cart', env: _env(cart: _cart0()));
  await r.delivery();
  await r.checkout();
  await r.tap(find.text(r.t.accountLabelHome));
  await r.tapKey('summary-submit');
  await r.scrollAll('S18 yetkazish');

  await r.open('/cart', env: _env(cart: _cart0(rx: true)));
  await r.checkout();
  await r.tapKey('summary-submit');
  await r.has('erx-block');
  await r.tapKey('summary-submit'); // e-retsept raqamisiz — xato
  await r.scrollAll('S18 Rx');

  await r.open('/cart', env: _env(cart: _cart0(), api: FakeApi(extra: {'POST /orders': _offline})));
  await r.checkout();
  await r.tapKey('summary-submit');
  await r.tapKey('summary-submit');
  await r.has('submit-error');
  await r.scrollAll('S18 aloqa yo‘q');
}

Future<void> _order(_Run r) async {
  for (final id in [346, 347, 348, 349]) {
    await r.open('/cart/order/$id/accepted', env: _env());
    await r.scrollAll('S19 #$id');
  }
  for (final (id, fx) in [(346, 'order_pickup'), (347, 'order_transit'), (347, 'order_delivery_ready'), (348, 'order_rx_ready'), (350, 'order_delivered'), (346, 'order_cancelled')]) {
    await r.open('/profile/order/$id', env: _env(api: FakeApi(extra: {'GET /orders/$id': FakeApi.fx(fx)})));
    await r.scrollAll('S20 $fx');
  }

  await r.open('/profile/order/346', env: _env(api: FakeApi(extra: {'POST /orders/346/cancel': FakeApi.fx('err_cancel_late')})));
  await r.tapKey('cancel-open');
  await r.scrollAll('M7', within: find.byKey(const ValueKey('cancel-sheet')));
  await r.tester.tap(find.byKey(const ValueKey('cancel-confirm')));
  await settle(r.tester);
  await r.has('cancel-error');
  await r.scrollAll('S20 kech qolindi');

  await r.open('/profile/order/346', env: _env(token: false, api: FakeApi(extra: {'GET /orders/346': (401, '{"error":"unauthorized"}')})));
  await r.scrollAll('S20 401');
}

Future<void> _login(_Run r) async {
  final tester = r.tester;
  await r.open('/login', env: _env(token: false));
  await r.scrollAll('S21');
  await tester.enterText(find.byKey(const ValueKey('login-phone')), '90123');
  await r.tapKey('login-request');
  await r.scrollAll('S21 xato');

  await tester.enterText(find.byKey(const ValueKey('login-phone')), '901234567');
  await r.tapKey('login-request');
  await r.has('login-code');
  await r.scrollAll('S21b');
  await tester.enterText(find.byKey(const ValueKey('login-code')), '1112');
  await settle(tester);
  await r.scrollAll('S21b noto‘g‘ri kod');

  await tester.enterText(find.byKey(const ValueKey('login-code')), '1111');
  await settle(tester);
  await r.has('login-name');
  await r.scrollAll('S21c');
}
