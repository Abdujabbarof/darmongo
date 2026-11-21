// Sayt bilan moslik (21.11.2026, jurnal §36): bosh sahifa tasmasi va brendlar, S13 fotosi, S15 qatori, S19 kodi,
// S21b kataklari, olib ketishda «Yandex’da yo‘l» (S19, S20, S24). Foydalanuvchining telefoni — 360 px.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:darmongo/features/catalog/widgets.dart';
import 'package:darmongo/features/checkout/parts.dart';
import 'package:darmongo/l10n/app_localizations_uz.dart';

import 'helpers.dart';

final l = LUz();
const _branch = {'dg_branch': '{"id":1,"name":"DarmonGo — Yunusobod (DG-01)","is247":true,"mode":"pickup"}'};
final _v = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
const _route = ValueKey('route-link');

/// Element qurilguncha pastga aylantiradi va ekran o‘rtasiga olib keladi (stage3_test `reveal`).
Future<void> reveal(WidgetTester tester, Finder f) async {
  for (var i = 0; i < 60 && f.evaluate().isEmpty; i++) {
    final pos = tester.state<ScrollableState>(_v.first).position;
    if (pos.pixels >= pos.maxScrollExtent) break;
    pos.jumpTo((pos.pixels + 300).clamp(0, pos.maxScrollExtent));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await Scrollable.ensureVisible(f.evaluate().first, alignment: 0.5);
  await tester.pumpAndSettle();
}

/// Buyurtma fixture’i boshqa holatda (masalan, yakunlangan olib ketish).
String _orderWith(String fixture, Map<String, Object> patch) => jsonEncode({...jsonDecode(FakeApi.fixture(fixture)) as Map<String, dynamic>, ...patch});

void main() {
  test('Yandex havolasi — saytdagi `yandexRouteUrl` bilan bir xil', () {
    expect(yandexRouteUrl(41.37545, 69.24078), 'https://yandex.uz/maps/?rtext=~41.37545,69.24078&rtt=auto');
  });

  testWidgets('Bosh sahifa: afzalliklar kartasi min(300, 82%) — 360 px da keyingi karta ~10% ko‘rinadi', (tester) async {
    for (final w in [360.0, 390.0, 430.0]) {
      setPhone(tester, width: w, height: 800);
      await pumpApp(tester, prefs: _branch);
      final card = tester.getRect(find.ancestor(of: find.text(l.homeBenefitNearestTitle), matching: find.byType(Container)).first);
      expect(card.width, closeTo(w * 0.82 < 300 ? w * 0.82 : 300, 0.5), reason: '@$w');
    }
    // 360 px: 16 + 295,2 + 12 — keyingi karta 36,8 px (10%)
    expect(360 - (16 + 360 * 0.82 + 12), closeTo(36, 1));
  });

  testWidgets('Bosh sahifa: «Mashhur brendlar» — 8 tasi 4×2, katak 48 px, 360 px da nom bir qatorda', (tester) async {
    setPhone(tester, width: 360, height: 800);
    final home = jsonDecode(FakeApi.fixture('home')) as Map<String, dynamic>;
    final brands = (home['brands'] as List).cast<Map<String, dynamic>>();
    brands[2] = {...brands[2], 'name': 'Прокладки'}; // darmongo.uz dagi nom: 360 px da «Прокладк / и» bo‘linardi
    await pumpApp(tester, env: TestEnv(api: FakeApi(extra: {'GET /home': jsonEncode(home)}), prefs: _branch));
    final block = find.byKey(const ValueKey('home-brands'));
    await reveal(tester, block);
    final names = [for (final b in brands.take(8)) b['name'] as String];
    Rect tile(String n) => tester.getRect(find.ancestor(of: find.descendant(of: block, matching: find.text(n)), matching: find.byType(Material)).first);
    final rects = [for (final n in names) tile(n)];
    expect(rects.map((r) => r.top.round()).toSet(), hasLength(2), reason: '2 qator');
    for (final r in rects) {
      expect(r.height, 48);
      expect(r.width, closeTo((360 - 32 - 24) / 4, 0.5));
    }
    expect(rects[4].left, rects[0].left, reason: 'ikkinchi qator birinchi ustundan');
    expect(rects[4].top - rects[0].bottom, 8);
    expect(find.descendant(of: block, matching: find.text(brands[8]['name'] as String)), findsNothing, reason: '9-brend ko‘rsatilmaydi');
    // 360 px: yozuv 11 px, nom bir qatorda
    final text = find.descendant(of: block, matching: find.text('Прокладки'));
    expect(tester.widget<Text>(text).style?.fontSize, 11);
    expect(tester.getSize(text).height, lessThan(20));
  });

  testWidgets('S13: foto bo‘lsa — ramkani to‘ldiradi (cover), nuqtalar yo‘q; foto yo‘q — joy egallovchi va nuqtalar', (tester) async {
    setPhone(tester, width: 360, height: 800);
    final pj = jsonDecode(FakeApi.fixture('product_1')) as Map<String, dynamic>;
    (pj['product'] as Map<String, dynamic>)['image_url'] = 'http://img.test/p.png';
    await pumpApp(tester, env: TestEnv(api: FakeApi(extra: {'GET /products/1': jsonEncode(pj)}), prefs: _branch), initial: '/product/1');
    final photo = find.byKey(const ValueKey('pdp-photo'));
    expect(photo, findsOneWidget);
    final img = tester.widget<Image>(find.descendant(of: photo, matching: find.byType(Image)));
    expect(img.fit, BoxFit.cover);
    expect((img.image as NetworkImage).url, 'http://img.test/p.png');
    final r = tester.getRect(photo);
    expect(r.width, 360 - 32);
    expect(r.height, closeTo((360 - 32) * 0.8, 0.5));
    expect(find.byKey(const ValueKey('pdp-dots')), findsNothing);

    await pumpApp(tester, initial: '/product/1', prefs: _branch);
    expect(find.byKey(const ValueKey('pdp-photo')), findsNothing);
    expect(find.byKey(const ValueKey('pdp-dots')), findsOneWidget);
  });

  testWidgets('S15 (360 px): miqdor rasmning chap chetidan, narx bilan bir qatorda', (tester) async {
    setPhone(tester, width: 360, height: 800);
    final prefs = {
      ..._branch,
      'dg_cart': jsonEncode([
        {'product_id': 1, 'mode': 'pack', 'qty': 2, 'selected': true},
        {'product_id': 54, 'mode': 'unit', 'qty': 2, 'selected': true},
      ]),
    };
    await pumpApp(tester, env: TestEnv(token: 'test-token', prefs: prefs), initial: '/cart');
    final rows = find.byKey(const ValueKey('cart-row-qty'));
    await reveal(tester, rows.last);
    expect(rows, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      final card = find.ancestor(of: rows.at(i), matching: find.byType(Container)).first;
      final image = tester.getRect(find.descendant(of: card, matching: find.byType(ProductImage)));
      final qty = tester.getRect(find.descendant(of: rows.at(i), matching: find.byType(QtyStepper)));
      final price = tester.getRect(find.descendant(of: rows.at(i), matching: find.textContaining('so‘m')));
      expect(qty.left, image.left, reason: 'miqdor rasm chetidan');
      expect(qty.top, greaterThan(image.bottom), reason: 'miqdor rasm ostida');
      expect(price.center.dy, closeTo(qty.center.dy, 1), reason: 'narx miqdor yonida');
      expect(tester.getRect(card).right - price.right, closeTo(13, 0.5), reason: 'narx kartaning o‘ng ichki chetida');
    }
  });

  testWidgets('S19: kod markazda; olib ketishda «Yandex’da yo‘l», yetkazishda yo‘q', (tester) async {
    setPhone(tester, width: 360, height: 800);
    final env = TestEnv(token: 'test-token', prefs: _branch);
    await pumpApp(tester, env: env, initial: '/cart/order/346/accepted');
    await reveal(tester, find.byKey(const ValueKey('order-code')));
    expect(tester.getRect(find.byKey(const ValueKey('order-code'))).center.dx, closeTo(180, 0.5));
    expect(find.byKey(_route), findsOneWidget);
    expect(find.descendant(of: find.byKey(_route), matching: find.text(l.orderYandexRoute)), findsOneWidget);
    expect(tester.getSize(find.byKey(_route)).height, greaterThanOrEqualTo(44), reason: 'bosish maydoni');

    await pumpApp(tester, env: env, initial: '/cart/order/347/accepted');
    await reveal(tester, find.byKey(const ValueKey('order-code')));
    expect(tester.getRect(find.byKey(const ValueKey('order-code'))).center.dx, closeTo(180, 0.5));
    expect(find.byKey(_route), findsNothing);
  });

  testWidgets('S20: «Yandex’da yo‘l» tafsilotlarda — olib ketish, yakunlanmagan buyurtma', (tester) async {
    setPhone(tester, width: 360, height: 800);
    final details = find.byKey(const ValueKey('order-details'));
    Future<int> links(String initial, {FakeApi? api}) async {
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token', prefs: _branch), initial: initial);
      await reveal(tester, details);
      return find.descendant(of: details, matching: find.byKey(_route)).evaluate().length;
    }

    expect(await links('/cart/order/346'), 1);
    expect(await links('/cart/order/347'), 0, reason: 'yetkazish');
    final done = _orderWith('order_pickup', {'status': 'delivered', 'can_cancel': false});
    expect(await links('/cart/order/346', api: FakeApi(extra: {'GET /orders/346': done})), 0, reason: 'yakunlangan');
  });

  testWidgets('S24: «Yandex’da yo‘l» filial manzili ostida — olib ketish, yakunlanmagan buyurtma', (tester) async {
    setPhone(tester, width: 360, height: 800);
    final place = find.byKey(const ValueKey('order-place'));
    Future<int> links({FakeApi? api}) async {
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token', prefs: _branch), initial: '/profile/orders/346');
      await reveal(tester, place);
      return find.descendant(of: place, matching: find.byKey(_route)).evaluate().length;
    }

    expect(await links(), 1);
    final done = _orderWith('order_pickup', {'status': 'delivered', 'can_cancel': false});
    expect(await links(api: FakeApi(extra: {'GET /orders/346': done})), 0, reason: 'yakunlangan');
  });

  testWidgets('S21b: SMS kod kataklari forma markazida (360 va 430 px)', (tester) async {
    for (final w in [360.0, 430.0]) {
      setPhone(tester, width: w, height: 800);
      await pumpApp(tester, initial: '/login');
      await tester.enterText(find.byKey(const ValueKey('login-phone')), '901234567');
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('login-request')));
      await settle(tester);
      final box = tester.getRect(find.ancestor(of: find.byKey(const ValueKey('login-code')), matching: find.byType(Stack)).first);
      final first = tester.getRect(find.byKey(const ValueKey('login-cell-0')));
      final last = tester.getRect(find.byKey(const ValueKey('login-cell-3')));
      expect(first.left - box.left, closeTo(box.right - last.right, 0.5), reason: '@$w: chap va o‘ng bo‘shliq teng');
    }
  });
}
