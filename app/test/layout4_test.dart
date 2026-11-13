import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:darmongo/core/geo.dart';
import 'package:darmongo/l10n/app_localizations.dart';
import 'package:darmongo/l10n/app_localizations_ru.dart';
import 'package:darmongo/l10n/app_localizations_uz.dart';

import 'helpers.dart';

/// 4-bosqich (kirish va kabinet) ekranlari — layout_test / layout3_test bilan bir xil talab (APP_TZ §5, §9): kenglik 320–430,
/// balandlik 568–932, shrift 1,3 gacha, uz/ru — overflow yo‘q; planshet 768 px. Har bir sahifa boshidan oxirigacha aylantiriladi
/// (dangasa ro‘yxat bloklari faqat chizilganda tekshiriladi); bo‘sh holatlar, xatolar va oynalar (M7, M9, o‘chirish, tuman) ham.
void main() {
  const phones = [(320.0, 568.0), (360.0, 780.0), (390.0, 844.0), (430.0, 932.0)];
  final combos = [
    for (final (w, h) in phones)
      for (final s in [1.0, 1.3])
        for (final lang in ['uz', 'ru']) (w: w, h: h, s: s, lang: lang),
    for (final lang in ['uz', 'ru']) (w: 768.0, h: 1024.0, s: 1.0, lang: lang),
  ];
  final flows = <String, Future<void> Function(_Run r)>{
    'I04, S22': _profile,
    'S22b, S22c': _addresses,
    'S23, S24, M7': _orders,
    'S25, S26, S27': _lists,
    'S27b, S27c': _notifications,
    'S28, S29': _pharmacies,
    'M9': _m9,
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

class _Run {
  _Run(this.tester, this.scale, this.lang) : t = lang == 'uz' ? LUz() : LRu();
  final WidgetTester tester;
  final double scale;
  final String lang;
  final L t;

  Future<void> open(String route, {TestEnv? env}) =>
      pumpApp(tester, env: env ?? _env(), initial: route, textScale: scale, locale: Locale(lang));

  void ok(String reason) {
    final e = tester.takeException();
    expect(e, isNull, reason: e is FlutterError ? '$reason\n${e.toStringDeep()}' : reason);
  }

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

  Future<void> has(String key) => reveal(find.byKey(ValueKey(key)));

  Future<void> top() async {
    tester.state<ScrollableState>(_v.first).position.jumpTo(0);
    await tester.pumpAndSettle();
  }
}

final _v = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
const _empty = '{"items":[],"count":0}';

TestEnv _env({FakeApi? api, bool token = true, FakeGeo? geo, FakeNotifier? notifier}) =>
    TestEnv(api: api, token: token ? 'test-token' : null, geo: geo, notifier: notifier);

FakeApi _api(Map<String, Object> extra) => FakeApi(extra: extra);

Object _offline(RequestOptions o) => throw DioException.connectionError(requestOptions: o, reason: 'offline');

Future<void> _profile(_Run r) async {
  await r.open('/profile', env: _env(api: _api({'GET /me': FakeApi.fx('me_full')})));
  await r.scrollAll('I04');
  await r.open('/profile', env: _env(token: false));
  await r.scrollAll('I04b');

  await r.open('/profile/edit');
  await r.scrollAll('S22');
  await r.tester.enterText(find.byKey(const ValueKey('profile-name')), '');
  await r.tapKey('profile-save');
  await r.scrollAll('S22 xato');
  await r.tester.enterText(find.byKey(const ValueKey('profile-name')), 'Umar Karimov Abdullayevich');
  await r.tapKey('profile-save');
  await r.has('profile-msg');
  await r.scrollAll('S22 saqlandi');

  await r.open('/profile/edit', env: _env(api: _api({'PATCH /me': _offline})));
  await r.tapKey('profile-save');
  await r.scrollAll('S22 saqlanmadi');
}

Future<void> _addresses(_Run r) async {
  await r.open('/profile/addresses');
  await r.scrollAll('S22b');
  await r.tapKey('address-delete-29');
  await r.scrollAll('S22b o‘chirish', within: find.byType(BottomSheet));
  await r.open('/profile/addresses', env: _env(api: _api({'GET /me/addresses': _empty})));
  await r.scrollAll('S22b bo‘sh');
  await r.open('/profile/addresses', env: _env(api: _api({'GET /me/addresses': _offline})));
  await r.scrollAll('S22b aloqa yo‘q');

  await r.open('/profile/addresses/new');
  await r.scrollAll('S22c');
  await r.tapKey('address-save');
  await r.scrollAll('S22c xatolar');

  await r.open('/profile/addresses/28', env: _env(api: _api({'PATCH /me/addresses/28': (422, '{"error":"limit_reached","message":"x"}')})));
  await r.has('zone-status');
  await r.scrollAll('S22c tahrirlash');
  await r.tapKey('address-save');
  await r.has('address-form-error');
  await r.scrollAll('S22c 10 ta chegara');

  final out = '{"delivery_fee":15000,"free_delivery_threshold":150000,"in_zone":false,"nearest_branch":null}';
  await r.open('/profile/addresses/29', env: _env(api: _api({'GET /geo/check': out})));
  await r.has('zone-status');
  await r.scrollAll('S22c hududdan tashqarida');
}

Future<void> _orders(_Run r) async {
  await r.open('/profile/orders');
  await r.scrollAll('S23 faol');
  for (final tab in ['completed', 'cancelled']) {
    await r.top();
    await r.tester.tap(find.byKey(ValueKey('tab-$tab')));
    await settle(r.tester);
    await r.scrollAll('S23 $tab');
  }
  await r.open('/profile/orders', env: _env(api: _api({'GET /orders': FakeApi.fx('orders_empty')})));
  await r.scrollAll('S23 bo‘sh');
  await r.open('/profile/orders', env: _env(token: false));
  await r.scrollAll('S23 mehmon');

  for (final (id, fx) in [
    (346, 'order_pickup'),
    (347, 'order_delivery'),
    (347, 'order_transit'),
    (347, 'order_delivery_ready'),
    (348, 'order_rx_ready'),
    (349, 'order_quick'),
    (350, 'order_delivered'),
    (346, 'order_cancelled'),
  ]) {
    await r.open('/profile/orders/$id', env: _env(api: _api({'GET /orders/$id': FakeApi.fx(fx)})));
    await r.has('order-payment');
    await r.scrollAll('S24 $fx');
  }

  await r.open('/profile/orders/347', env: _env(api: _api({'POST /orders/347/cancel': FakeApi.fx('err_cancel_late')})));
  await r.tapKey('cancel-open');
  await r.scrollAll('M7', within: find.byKey(const ValueKey('cancel-sheet')));
  await r.tester.tap(find.byKey(const ValueKey('cancel-confirm')));
  await settle(r.tester);
  await r.has('cancel-error');
  await r.scrollAll('S24 kech qolindi');
}

Future<void> _lists(_Run r) async {
  await r.open('/favorites', env: _env(token: false));
  await r.scrollAll('S25 mehmon');
  await r.open('/favorites');
  await r.scrollAll('S25');
  await r.tapKey('fav-add-all');
  await r.has('fav-added');
  await r.scrollAll('S25 savatda');
  await r.open('/favorites', env: _env(api: _api({'GET /me/favorites': _empty})));
  await r.scrollAll('S25 bo‘sh');

  await r.open('/profile/prescriptions');
  await r.scrollAll('S26');
  await r.open('/profile/prescriptions', env: _env(api: _api({'GET /me/prescriptions': _empty})));
  await r.scrollAll('S26 bo‘sh');

  await r.open('/profile/receipts');
  await r.scrollAll('S27');
  await r.open('/profile/receipts', env: _env(api: _api({'GET /me/receipts': _empty})));
  await r.scrollAll('S27 bo‘sh');
}

Future<void> _notifications(_Run r) async {
  await r.open('/notifications', env: _env(api: _api({'GET /notifications': FakeApi.fx('notifications')})));
  await r.scrollAll('S27b');
  await r.open('/notifications');
  await r.scrollAll('S27b bo‘sh');

  await r.open('/profile/settings', env: _env(api: _api({'PATCH /me/settings': (500, '{"error":"internal_error"}')})));
  await r.scrollAll('S27c');
  await r.tapKey('toggle-notify_sms');
  await r.scrollAll('S27c xato');
}

Future<void> _pharmacies(_Run r) async {
  await r.open('/profile/pharmacies', env: _env(token: false, geo: FakeGeo(const GeoOk(41.34, 69.28))));
  await r.scrollAll('S28');
  await r.tapKey('branch-more');
  await r.scrollAll('S28 hammasi');
  await r.top();
  await r.tapKey('chip-nearest');
  await r.scrollAll('S28 eng yaqini');
  await r.top();
  await r.tapKey('chip-district');
  await r.scrollAll('S28 tuman', within: find.byType(BottomSheet));
  await r.tester.tap(find.byKey(const ValueKey('district-all')));
  await settle(r.tester);
  await r.tester.enterText(find.byKey(const ValueKey('branch-search')), 'zzzz');
  await settle(r.tester);
  await r.scrollAll('S28 topilmadi');
  await r.tester.enterText(find.byKey(const ValueKey('branch-search')), '');
  await r.tester.tap(find.descendant(of: find.byKey(const ValueKey('branches-view')), matching: find.text(r.t.branchesMap)));
  await settle(r.tester);
  await r.scrollAll('S28 xarita');

  await r.open('/profile/pharmacies', env: _env(token: false, geo: FakeGeo(const GeoFail(GeoFailReason.denied))));
  await r.tapKey('chip-nearest');
  await r.scrollAll('S28 joylashuv rad etildi');

  await r.open('/profile/pharmacies/1', env: _env(token: false));
  await r.scrollAll('S29');
  await r.tapKey('branch-choose');
  await r.scrollAll('S29 tanlangan');
  await r.open('/profile/pharmacies/999', env: _env(token: false));
  await r.scrollAll('S29 topilmadi');
}

Future<void> _m9(_Run r) async {
  await r.open('/cart/order/346/accepted', env: _env(notifier: FakeNotifier(allowed: false)));
  await r.scrollAll('M9', within: find.byKey(const ValueKey('m9')));
  expect(find.byKey(const ValueKey('m9')), findsOneWidget);
  await r.tester.tap(find.byKey(const ValueKey('notify-later')));
  await settle(r.tester);
  await r.scrollAll('S19 (M9 dan keyin)');
}
