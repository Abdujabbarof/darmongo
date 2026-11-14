import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'package:darmongo/core/api/api_client.dart';
import 'package:darmongo/core/format.dart';
import 'package:darmongo/core/routing.dart';
import 'package:darmongo/core/session.dart';
import 'package:darmongo/core/widgets/ui.dart';
import 'package:darmongo/features/branch/branch_state.dart';
import 'package:darmongo/features/cart/cart.dart';
import 'package:darmongo/features/checkout/checkout_data.dart';
import 'package:darmongo/features/checkout/models.dart';
import 'package:darmongo/features/checkout/parts.dart';
import 'package:darmongo/features/order/order_track_screen.dart';
import 'package:darmongo/l10n/app_localizations_ru.dart';
import 'package:darmongo/l10n/app_localizations_uz.dart';

import 'helpers.dart';

/// Sahifaning vertikal aylanuvchi qismi.
final _v = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);

/// Element qurilguncha pastga aylantiradi va ekran o‘rtasiga olib keladi (stage2_test `reveal`).
/// Aylantirish — dasturiy (`jumpTo`): sahifa o‘rtasidagi xarita barmoq harakatini o‘ziga oladi.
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

Future<void> tapKey(WidgetTester tester, String key) async {
  await reveal(tester, find.byKey(ValueKey(key)));
  await tester.tap(find.byKey(ValueKey(key)));
  await settle(tester);
}

/// Savat: Paratsetamol 2 qadoq + Omeprazol 2 blister (quote_pickup fixture’i bilan bir xil).
String cartJson({bool rx = false}) => jsonEncode([
      {'product_id': 1, 'mode': 'pack', 'qty': 2, 'selected': true},
      {'product_id': 54, 'mode': 'unit', 'qty': 2, 'selected': true},
      if (rx) {'product_id': 103, 'mode': 'pack', 'qty': 1, 'selected': true},
    ]);

TestEnv loggedIn({bool rx = false, FakeApi? api}) => TestEnv(api: api, token: 'test-token', prefs: {'dg_cart': cartJson(rx: rx)});

List<RequestOptions> sent(FakeApi api, String method, String path) =>
    api.requests.where((r) => r.method == method && r.uri.path == '/api/v1$path').toList();

Map<String, dynamic> bodyOf(RequestOptions r) => FakeApi.body(r);

final l = LUz();

void main() {
  group('birlik: savat va xatolar', () {
    test('Shortage.fromError — insufficient_stock tafsilotlari', () {
      final raw = jsonDecode(FakeApi.fixture('err_insufficient')) as Map<String, dynamic>;
      final e = ApiException(409, 'insufficient_stock', '', raw['body']['details'] as Map<String, dynamic>);
      final s = Shortage.fromError(e);
      expect(s, hasLength(1));
      expect(s.first.productId, 40);
      expect(s.first.analogs, isNotEmpty);
      expect(Shortage.fromError(const ApiException(422, 'delivery_out_of_zone')), isEmpty);
    });

    test('ru: ko‘plik shakllarida `#` qolmagan — son qo‘yiladi (gen_l10n `#` ni almashtirmaydi)', () {
      final arb = jsonDecode(File('lib/l10n/app_ru.arb').readAsStringSync()) as Map<String, dynamic>;
      expect([for (final e in arb.entries) if (!e.key.startsWith('@') && '${e.value}'.contains('#')) e.key], isEmpty);
      final ru = LRu();
      expect(ru.listingProductsCount(1), '1 товар');
      expect(ru.listingProductsCount(2), '2 товара');
      expect(ru.listingProductsCount(5), '5 товаров');
      expect(ru.checkoutMoreBranches(21), 'Ещё 21 филиал');
    });

    test('orderErrorText: ma’lum kodlar va noma’lum', () {
      expect(orderErrorText(l, const ApiException(422, 'rx_delivery_not_allowed')), l.orderErrorsRxDeliveryNotAllowed);
      expect(orderErrorText(l, const ApiException(0, 'network_error')), l.orderErrorsNetworkError);
      expect(orderErrorText(l, const ApiException(500, 'boom')), l.orderErrorsUnknown);
      expect(orderErrorText(l, Exception('x')), l.orderErrorsNetworkError);
    });

    test('PhoneFormatter: +998 bilan va usiz', () {
      TextEditingValue f(PhoneFormatter p, String t) => p.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: t));
      expect(f(PhoneFormatter(), '901234567').text, '90 123-45-67');
      expect(f(PhoneFormatter(), '998901234567').text, '90 123-45-67');
      expect(f(PhoneFormatter(withCode: true), '+998 9').text, '+998 9');
      expect(f(PhoneFormatter(withCode: true), '+998 90 123-45-678').text, '+998 90 123-45-67');
      expect(f(PhoneFormatter(withCode: true), '901').text, '+998 90 1');
      expect(f(PhoneFormatter(withCode: true), '+998 ').text, '');
      expect(isValidPhone('+998 90 123-45-67'), isTrue);
      expect(isValidPhone('90 123-45'), isFalse);
    });

    test('Order: holat, kod, yakuniy holat', () {
      final o = Order.fromJson(jsonDecode(FakeApi.fixture('order_transit')) as Map<String, dynamic>);
      expect(o.status, OrderStatus.inTransit);
      expect(o.isDelivery, isTrue);
      expect(o.code, o.handoverCode);
      expect(o.courier, isNotNull);
      expect(o.status.isFinal, isFalse);
      final c = Order.fromJson(jsonDecode(FakeApi.fixture('order_cancelled')) as Map<String, dynamic>);
      expect(c.status.isFinal, isTrue);
      expect(orderHead(l, c), l.orderHeadCancelled);
    });

    test('Quote: to‘lov usullari va qatorlar', () {
      final q = Quote.fromJson(jsonDecode(FakeApi.fixture('quote_delivery')) as Map<String, dynamic>);
      expect(q.fulfillment, Fulfillment.delivery);
      expect(q.paymentMethods, [PaymentMethod.payme, PaymentMethod.click, PaymentMethod.card]);
      expect(q.lines.map((x) => x.key), ['1:pack', '54:unit']);
    });
  });

  group('S13, S14, M4', () {
    testWidgets('S13: narx, rejim, savatga qo‘shish, pastki panel; tablar yashirin', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/product/1');
      expect(find.text('Paratsetamol 500 mg №20'), findsWidgets);
      expect(find.text(l.pdpBadgeOtc), findsOneWidget);
      expect(find.text(l.bottomNavCatalog), findsNothing, reason: 'S13 — tablarsiz (I03)');
      expect(find.byKey(const ValueKey('sticky-add')), findsOneWidget);
      // Bo‘lib sotiladi: blister rejimi — narx blister bo‘yicha
      await reveal(tester, find.byKey(const ValueKey('mode-segment')));
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('mode-segment')), matching: find.text('Blister')));
      await settle(tester);
      expect(tester.widget<Text>(find.byKey(const ValueKey('pdp-price'))).data, formatPrice(1800, 'uz'));
      await tester.tap(find.byKey(const ValueKey('sticky-add')));
      await settle(tester);
      final c = providerOf(tester, cartProvider);
      expect(c.single.productId, 1);
      expect(c.single.mode, CartMode.unit);
      expect(find.byType(SnackBar), findsOneWidget, reason: 'M5');
      expect(tester.getRect(find.byType(SnackBar)).bottom, lessThanOrEqualTo(tester.getRect(find.byKey(const ValueKey('sticky-add'))).top),
          reason: 'M5 pastki panel ustida — uni yopmaydi');
    });

    testWidgets('S14: filiallar ro‘yxati, 24/7, «Shu filialdan olish» → S13 ga qaytadi', (tester) async {
      setPhone(tester);
      await pumpApp(tester, initial: '/product/1');
      await reveal(tester, find.textContaining(l.pdpTabBranches));
      await tester.tap(find.textContaining(l.pdpTabBranches).first);
      await settle(tester);
      expect(find.byKey(const ValueKey('branch-stock-list')), findsOneWidget);
      expect(find.text(l.bottomNavCatalog), findsOneWidget, reason: 'S14 — tablar ko‘rinadi');
      await tester.tap(find.byKey(const ValueKey('branch-stock-view')).first);
      await tester.tap(find.text(l.branchStockMap));
      await settle(tester);
      expect(find.byKey(const ValueKey('branch-stock-map')), findsOneWidget);
      await tester.tap(find.text(l.branchStockList));
      await settle(tester);
      await tester.tap(find.text(l.branchStockPickHere).first);
      await settle(tester);
      expect(find.byKey(const ValueKey('buy-box')), findsOneWidget);
    });

    // S14 dizayn izohi: «Pin bosilganda filial kartasi ochiladi»; mobil — «Xarita» tabida pastda tanlangan filial kartasi (jurnal §28).
    testWidgets('S14 xarita: pastda tanlangan filial kartasi, belgi bosilsa — o‘sha filial; ro‘yxatda bo‘lmasa — izoh', (tester) async {
      setPhone(tester);
      await pumpApp(tester, initial: '/product/1');
      await reveal(tester, find.textContaining(l.pdpTabBranches));
      await tester.tap(find.textContaining(l.pdpTabBranches).first);
      await settle(tester);
      await tester.tap(find.text(l.branchStockMap));
      await settle(tester);
      final card = find.byKey(const ValueKey('map-card'));
      final hint = find.byKey(const ValueKey('map-hint'));
      Finder inCard(String text) => find.descendant(of: card, matching: find.text(text));
      // Xarita va qidiruv — sahifa boshida; karta xarita ostida (tekshirishdan oldin unga aylantiriladi)
      Future<void> toTop() async {
        tester.state<ScrollableState>(_v.first).position.jumpTo(0);
        await tester.pumpAndSettle();
      }

      // Standart filial — DG-01 (qoldig‘i bor): xaritada faol, pastda kartasi; telefonda × yo‘q
      expect(providerOf(tester, branchProvider)?.id, 1);
      await reveal(tester, card);
      expect(inCard('Yunusobod (DG-01)'), findsOneWidget);
      expect(find.byKey(const ValueKey('map-card-close')), findsNothing);
      expect(hint, findsNothing);
      expect(tester.getRect(card).top, greaterThanOrEqualTo(tester.getRect(find.byKey(const ValueKey('branch-stock-map'))).bottom));

      await toTop();
      await tester.tap(find.byKey(const ValueKey('map-pin-2')));
      await settle(tester);
      await reveal(tester, card);
      expect(inCard('Yunusobod 19-mavze'), findsOneWidget);
      expect(inCard('Yunusobod (DG-01)'), findsNothing);

      // Qidiruvda faqat Olmazor — bosilgan filial ro‘yxatda yo‘q: izoh; Olmazor belgisi bosilsa — uning kartasi
      await toTop();
      await tester.enterText(find.descendant(of: find.byType(DGSearchField), matching: find.byType(TextField)), 'Olmazor');
      await settle(tester);
      await reveal(tester, hint);
      expect(card, findsNothing);
      expect(find.descendant(of: hint, matching: find.text(l.commonMapPinHint)), findsOneWidget);
      await toTop();
      await tester.tap(find.byKey(const ValueKey('map-pin-8')));
      await settle(tester);
      await reveal(tester, card);
      expect(inCard('Olmazor (DG-08)'), findsOneWidget);
      expect(hint, findsNothing);

      // Kartadagi «Shu filialdan olish» — filial tanlanadi, S13 ga qaytiladi
      await reveal(tester, inCard(l.branchStockPickHere));
      await tester.tap(inCard(l.branchStockPickHere));
      await settle(tester);
      expect(find.byKey(const ValueKey('buy-box')), findsOneWidget);
      expect(providerOf(tester, branchProvider)?.id, 8);
    });

    testWidgets('S14 planshet: karta faqat belgi bosilganda, × bilan yopiladi', (tester) async {
      setPhone(tester, width: 768, height: 1024);
      await pumpApp(tester, initial: '/product/1/branches');
      final card = find.byKey(const ValueKey('map-card'));
      expect(find.byKey(const ValueKey('branch-stock-map')), findsOneWidget);
      expect(card, findsNothing);
      expect(find.byKey(const ValueKey('map-hint')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('map-pin-2')));
      await settle(tester);
      expect(find.descendant(of: card, matching: find.text('Yunusobod 19-mavze')), findsOneWidget);
      final close = find.byKey(const ValueKey('map-card-close'));
      expect(tester.getSize(close), const Size(44, 44));
      await tester.tap(close);
      await settle(tester);
      expect(card, findsNothing);
    });

    testWidgets('M4: mehmon → kirish → oyna → buyurtma → S19', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/product/1');
      await tapKey(tester, 'quick-buy-open');
      expect(find.byKey(const ValueKey('login-phone')), findsOneWidget, reason: 'mehmon — S21');
      await login(tester);
      expect(find.byKey(const ValueKey('quick-buy')), findsOneWidget);
      expect(find.text(l.quickBuyPayAtBranch), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('quick-buy-submit')));
      await settle(tester);
      final order = sent(env.api, 'POST', '/orders').single;
      expect(bodyOf(order), containsPair('source', 'quick'));
      expect(bodyOf(order), containsPair('payment_method', 'cash'));
      expect(order.headers['Idempotency-Key'], isNotEmpty);
      expect(find.byKey(const ValueKey('order-accepted')), findsOneWidget);
      expect(find.byKey(const ValueKey('order-code')), findsOneWidget);
    });
  });

  group('S15', () {
    testWidgets('savat: narx quote’dan, filial kartasi, tanlash va o‘chirish', (tester) async {
      setPhone(tester);
      final env = loggedIn();
      await pumpApp(tester, env: env, initial: '/cart');
      expect(find.byKey(const ValueKey('cart-branch')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const ValueKey('cart-sticky-total'))).data, formatPrice(15000, 'uz'));
      expect(find.text(l.bottomNavCatalog), findsOneWidget, reason: 'S15 — tab ildizi');
      final q = sent(env.api, 'POST', '/checkout/quote').last;
      expect(bodyOf(q)['items'], [
        {'product_id': 1, 'mode': 'pack', 'qty': 2},
        {'product_id': 54, 'mode': 'unit', 'qty': 2},
      ]);
      // Hammasini tanlashdan olib tashlash — tugma nofaol, narx so‘ralmaydi
      await tester.tap(find.byKey(const ValueKey('select-all')));
      await settle(tester);
      expect(tester.widget<DGButton>(find.byKey(const ValueKey('cart-go'))).onPressed, isNull);
    });

    testWidgets('Rx: yetkazishda ogohlantirish, «Olib ketishni tanlash»', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: loggedIn(rx: true), initial: '/cart');
      await tester.tap(find.text(l.checkoutDelivery).first);
      await settle(tester);
      expect(find.byKey(const ValueKey('delivery-blocked')), findsOneWidget);
      await tapKey(tester, 'delivery-blocked');
      await tester.tap(find.text(l.cartPageChoosePickup));
      await settle(tester);
      expect(find.byKey(const ValueKey('delivery-blocked')), findsNothing);
    });

    testWidgets('yetishmovchilik: analog bilan almashtirish', (tester) async {
      setPhone(tester);
      await pumpApp(tester,
          env: TestEnv(token: 'test-token', prefs: {
            'dg_cart': jsonEncode([
              {'product_id': 40, 'mode': 'pack', 'qty': 1, 'selected': true},
            ]),
          }),
          initial: '/cart');
      expect(find.byKey(const ValueKey('shortage-40')), findsOneWidget);
      await reveal(tester, find.text(l.cartPageReplace));
      await tester.tap(find.text(l.cartPageReplace).first);
      await settle(tester);
      expect(providerOf(tester, cartProvider).single.productId, isNot(40));
    });
  });

  group('rasmiylashtirish', () {
    testWidgets('olib ketish: S15 → S16 → S18 (naqd) → S19 — olish kodi, savatdan o‘chadi', (tester) async {
      setPhone(tester);
      final env = loggedIn();
      await pumpApp(tester, env: env, initial: '/cart');
      await tester.tap(find.byKey(const ValueKey('cart-go')));
      await settle(tester);
      expect(find.byKey(const ValueKey('checkout-method')), findsOneWidget);
      expect(find.text(l.bottomNavCatalog), findsNothing, reason: 'S16 — tablarsiz');
      await reveal(tester, find.byKey(const ValueKey('chosen-branch')));
      await tapKey(tester, 'summary-submit');
      expect(find.byKey(const ValueKey('payment')), findsOneWidget);
      await tapKey(tester, 'pay-cash');
      await tapKey(tester, 'summary-submit');
      final order = sent(env.api, 'POST', '/orders').single;
      expect(bodyOf(order), containsPair('payment_method', 'cash'));
      expect(bodyOf(order), containsPair('fulfillment', 'pickup'));
      expect(bodyOf(order)['branch_id'], isNotNull);
      expect(find.byKey(const ValueKey('order-accepted')), findsOneWidget);
      expect(find.byKey(const ValueKey('order-code')), findsOneWidget);
      expect(providerOf(tester, cartProvider), isEmpty);
      expect(providerOf(tester, checkoutDraftProvider), isNull);
      await tapKey(tester, 'track-order');
      expect(find.byKey(const ValueKey('order-track')), findsOneWidget);
    });

    // Sayt bilan bir xil: xaritadagi belgini bosib boshqa filialni tanlash, tanlangan belgi ustida nomi; xarita faqat planshetda (≥ 600).
    testWidgets('S16 planshet: xaritadagi belgi bosilsa filial tanlanadi, hamma dori yo‘q filial — tanlanmaydi', (tester) async {
      setPhone(tester, width: 800, height: 1280);
      await pumpApp(tester, env: loggedIn(), initial: '/cart/checkout');
      final map = find.byKey(const ValueKey('checkout-branch-map'));
      await reveal(tester, map);
      expect(providerOf(tester, chosenBranchIdProvider), 1);
      expect(find.descendant(of: map, matching: find.text('Yunusobod (DG-01)')), findsOneWidget, reason: 'tanlangan belgi ustida nomi');

      await tester.tap(find.byKey(const ValueKey('map-pin-5'))); // Ko‘kcha — ikkala dori ham yo‘q
      await settle(tester);
      expect(providerOf(tester, chosenBranchIdProvider), 1);

      await tester.tap(find.byKey(const ValueKey('map-pin-2'))); // Yunusobod 19-mavze — hammasi bor
      await settle(tester);
      expect(providerOf(tester, chosenBranchIdProvider), 2);
      expect(find.descendant(of: map, matching: find.text('Yunusobod 19-mavze')), findsOneWidget);
      expect(find.descendant(of: map, matching: find.text('Yunusobod (DG-01)')), findsNothing);
      final card = find.byKey(const ValueKey('chosen-branch'));
      await reveal(tester, card);
      expect(find.descendant(of: card, matching: find.text('Yunusobod 19-mavze')), findsOneWidget);
    });

    testWidgets('yetkazish: saqlangan manzil → S18 (Payme) → S19 → kuzatish', (tester) async {
      setPhone(tester);
      final env = loggedIn();
      await pumpApp(tester, env: env, initial: '/cart');
      await tester.tap(find.text(l.checkoutDelivery).first);
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('cart-go')));
      await settle(tester);
      await reveal(tester, find.text(l.accountLabelHome));
      await tester.tap(find.text(l.accountLabelHome));
      await settle(tester);
      await reveal(tester, find.byKey(const ValueKey('delivery-info')));
      await tapKey(tester, 'summary-submit');
      expect(find.byKey(const ValueKey('pay-cash')), findsOneWidget);
      await tapKey(tester, 'summary-submit');
      final order = bodyOf(sent(env.api, 'POST', '/orders').single);
      expect(order['fulfillment'], 'delivery');
      expect(order['payment_method'], 'payme');
      expect(order['address_id'], 28);
      expect(find.byKey(const ValueKey('order-accepted')), findsOneWidget);
    });

    testWidgets('mehmon: «Rasmiylashtirish» → S21 → S16', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: TestEnv(prefs: {'dg_cart': cartJson()}), initial: '/cart');
      await tester.tap(find.byKey(const ValueKey('cart-go')));
      await settle(tester);
      expect(find.byKey(const ValueKey('login-phone')), findsOneWidget);
      await login(tester);
      expect(find.byKey(const ValueKey('checkout-method')), findsOneWidget);
    });

    testWidgets('S18: aloqa uzilsa — qayta urinishda o‘sha Idempotency-Key', (tester) async {
      setPhone(tester);
      var calls = 0;
      final api = FakeApi(extra: {
        'POST /orders': (RequestOptions o) {
          calls++;
          if (calls == 1) throw DioException.connectionError(requestOptions: o, reason: 'offline');
          return FakeApi.fx('order_pickup');
        },
      });
      await pumpApp(tester, env: loggedIn(api: api), initial: '/cart');
      await tester.tap(find.byKey(const ValueKey('cart-go')));
      await settle(tester);
      await tapKey(tester, 'summary-submit');
      await tapKey(tester, 'summary-submit');
      await reveal(tester, find.byKey(const ValueKey('submit-error')));
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('submit-error')), matching: find.text(l.checkoutRetry)));
      await settle(tester);
      final keys = sent(api, 'POST', '/orders').map((r) => r.headers['Idempotency-Key']).toList();
      expect(keys, hasLength(2));
      expect(keys[0], keys[1]);
      expect(find.byKey(const ValueKey('order-accepted')), findsOneWidget);
    });
  });

  group('S20 va M7', () {
    testWidgets('kuzatish: 10 soniyada yangilanadi, kuryer kartasi', (tester) async {
      setPhone(tester);
      var n = 0;
      final api = FakeApi(extra: {'GET /orders/347': (RequestOptions o) => FakeApi.fx(++n == 1 ? 'order_delivery' : 'order_transit')});
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token'), initial: '/profile/order/347');
      expect(find.byKey(const ValueKey('order-head')), findsOneWidget);
      expect(find.byKey(const ValueKey('courier')), findsNothing);
      await tester.pump(OrderTrackScreen.interval);
      await settle(tester);
      await reveal(tester, find.byKey(const ValueKey('courier')));
      await reveal(tester, find.byKey(const ValueKey('track-code')));
    });

    // Kuryer yo‘li (jurnal §26): «Yo‘lda» buyurtmasi, kuryer yo‘lning yarmida (backend `progress`).
    Map<String, dynamic> transitAt(double progress) {
      final o = jsonDecode(FakeApi.fixture('order_transit')) as Map<String, dynamic>;
      (o['courier'] as Map<String, dynamic>)['progress'] = progress;
      return o;
    }

    Marker courierMarker(WidgetTester tester) => tester
        .widget<MarkerLayer>(find.byType(MarkerLayer))
        .markers
        .singleWhere((m) => m.child is Semantics && (m.child as Semantics).properties.label == l.orderPinCourier);

    testWidgets('S20: kuryer yo‘li ko‘chalar bo‘ylab, kuryer chiziqda; yo‘l bir marta so‘raladi', (tester) async {
      setPhone(tester);
      final o = transitAt(0.5);
      final b = o['branch'] as Map<String, dynamic>;
      final route = [
        LatLng((b['lat'] as num).toDouble(), (b['lng'] as num).toDouble()),
        LatLng((b['lat'] as num).toDouble(), (o['dest_lng'] as num).toDouble()),
        LatLng((o['dest_lat'] as num).toDouble(), (o['dest_lng'] as num).toDouble()),
      ];
      final routes = FakeRoutes(route);
      final api = FakeApi(extra: {'GET /orders/347': (RequestOptions _) => jsonEncode(o)});
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token', routes: routes), initial: '/profile/order/347');
      final layer = find.byWidgetPredicate((w) => w is PolylineLayer);
      expect(layer, findsOneWidget);
      expect((tester.widget(layer) as PolylineLayer).polylines.single.points, route);
      expect(courierMarker(tester).point, pointAlong(route, 0.5));
      // Yorliqlar doim: «Filial», «Uy»
      expect(find.text(l.orderPinBranch), findsOneWidget);
      expect(find.text(l.orderHome), findsOneWidget);
      // 10 soniyalik yangilanishda yo‘l qayta so‘ralmaydi
      await tester.pump(OrderTrackScreen.interval);
      await settle(tester);
      expect(routes.calls, 1);
      expect(courierMarker(tester).point, pointAlong(route, 0.5));
    });

    testWidgets('S20: marshrut xizmati javob bermasa — chiziqsiz, kuryer backend nuqtasida', (tester) async {
      setPhone(tester);
      final o = transitAt(0.5);
      final c = o['courier'] as Map<String, dynamic>;
      final api = FakeApi(extra: {'GET /orders/347': (RequestOptions _) => jsonEncode(o)});
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token'), initial: '/profile/order/347');
      expect(find.byWidgetPredicate((w) => w is PolylineLayer), findsNothing);
      expect(courierMarker(tester).point, LatLng((c['lat'] as num).toDouble(), (c['lng'] as num).toDouble()));
      await reveal(tester, find.byKey(const ValueKey('courier')));
    });

    // Yakun (jurnal §29): yetkazildi — ✓, «Rahmat!», «Xaridni davom ettirish» (bosh sahifa), «Buyurtmalarim»; karta tepada, xarita oxirida.
    Finder inDone(String text) => find.descendant(of: find.byKey(const ValueKey('order-done')), matching: find.text(text));

    /// Tebranishlarni yozib boradi (platforma kanali soxtalashtiriladi).
    List<Object?> recordHaptics(WidgetTester tester) {
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') haptics.add(call.arguments);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      return haptics;
    }

    testWidgets('S20 yakun: yetkazilgan buyurtma — ✓, «Rahmat!», tugmalar; karta xaritadan oldin', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: TestEnv(token: 'test-token'), initial: '/profile/order/350');
      expect(find.byKey(const ValueKey('order-done')), findsOneWidget);
      expect(inDone(l.orderHeadDelivered), findsOneWidget);
      expect(inDone(l.orderThanks), findsOneWidget);
      expect(inDone(l.orderContinue), findsOneWidget);
      expect(inDone(l.accountOrders), findsOneWidget);
      expect(find.byKey(const ValueKey('order-done-toast')), findsNothing); // ochilganda allaqachon yetkazilgan — xabar yo‘q
      expect(find.byKey(const ValueKey('track-code')), findsNothing);
      expect(find.byType(Timeline), findsOneWidget); // bosqichlar blok ostida qoladi
      // Birinchi ekranda: blok va ikkala tugma; xarita ro‘yxat oxirida (sayt mobil tartibi)
      expect(tester.getRect(find.byKey(const ValueKey('order-list'))).bottom, lessThan(844 - 34));
      final pos = tester.state<ScrollableState>(_v.first).position;
      final cardAt = pos.pixels + tester.getRect(find.byKey(const ValueKey('order-done'))).top;
      await reveal(tester, find.byKey(const ValueKey('track-map')));
      expect(pos.pixels + tester.getRect(find.byKey(const ValueKey('track-map'))).top, greaterThan(cardAt));
      expect(tester.takeException(), isNull);

      // «Xaridni davom ettirish» — bosh sahifa
      pos.jumpTo(0);
      await settle(tester);
      await tapKey(tester, 'order-continue');
      expect(routerOf(tester).state.uri.path, '/');
    });

    testWidgets('S20 yakun: «Buyurtmalarim» — buyurtmalar ro‘yxati; ruscha matnlar', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: TestEnv(token: 'test-token'), initial: '/profile/order/350');
      await tapKey(tester, 'order-list');
      expect(routerOf(tester).state.uri.path, '/profile/orders');

      final ru = LRu();
      await pumpApp(tester, env: TestEnv(token: 'test-token', prefs: {'dg_lang': 'ru'}), initial: '/profile/order/350');
      expect(inDone(ru.orderHeadDelivered), findsOneWidget);
      expect(inDone(ru.orderThanks), findsOneWidget);
      expect(inDone(ru.orderContinue), findsOneWidget);
      expect(inDone(ru.accountOrders), findsOneWidget);
    });

    testWidgets('S20 yakun: ochiq ekranda «Yetkazildi»ga o‘tsa — tebranish, qisqa xabar, blok va belgi yangilanadi', (tester) async {
      setPhone(tester);
      final haptics = recordHaptics(tester);
      final delivered = jsonDecode(FakeApi.fixture('order_delivered')) as Map<String, dynamic>;
      delivered['id'] = 347;
      var n = 0;
      final api = FakeApi(extra: {'GET /orders/347': (RequestOptions o) => ++n == 1 ? FakeApi.fixture('order_transit') : jsonEncode(delivered)});
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token'), initial: '/profile/order/347');
      expect(find.byKey(const ValueKey('order-done')), findsNothing);
      expect(find.descendant(of: find.byKey(const ValueKey('order-status')), matching: find.text(l.orderStatusInTransit)), findsOneWidget);

      await tester.pump(OrderTrackScreen.interval);
      await settle(tester);
      final toast = find.byKey(const ValueKey('order-done-toast'));
      expect(toast, findsOneWidget);
      expect(find.descendant(of: toast, matching: find.text(l.orderHeadDelivered)), findsOneWidget);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      expect(find.byKey(const ValueKey('order-done')), findsOneWidget);
      expect(find.byKey(const ValueKey('courier')), findsNothing);
      expect(find.descendant(of: find.byKey(const ValueKey('order-status')), matching: find.text(l.orderStatusDelivered)), findsOneWidget);

      // Yakuniy holatda yangilanish to‘xtaydi — xabar va tebranish takrorlanmaydi; xabar 6 soniyada yo‘qoladi
      await tester.pump(OrderTrackScreen.interval);
      await settle(tester);
      expect(n, 2);
      expect(haptics, hasLength(1));
      expect(toast, findsNothing);
    });

    // Bekor qilindi (jurnal §30): ✕, «Buyurtma bekor qilindi», o‘sha tugmalar; bosqichlar yo‘q; to‘lov qatori backend holatidan.
    Finder inCancelled(String text) => find.descendant(of: find.byKey(const ValueKey('order-cancelled')), matching: find.text(text));
    Map<String, dynamic> cancelledAs(int id) => (jsonDecode(FakeApi.fixture('order_cancelled')) as Map<String, dynamic>)..['id'] = id;

    testWidgets('S20 yakun: bekor qilingan buyurtma — ✕, tugmalar, bosqichlarsiz; karta xaritadan oldin; naqd — «To‘lanmagan»', (tester) async {
      setPhone(tester);
      final api = FakeApi(extra: {'GET /orders/346': (RequestOptions _) => jsonEncode(cancelledAs(346))});
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token'), initial: '/profile/order/346');
      final block = find.byKey(const ValueKey('order-cancelled'));
      expect(block, findsOneWidget);
      expect(find.byKey(const ValueKey('order-done')), findsNothing);
      expect(find.descendant(of: block, matching: find.byWidgetPredicate((w) => w is DGIcon && w.name == 'close')), findsOneWidget);
      expect(inCancelled(l.orderHeadCancelled), findsOneWidget);
      expect(inCancelled(l.orderContinue), findsOneWidget);
      expect(inCancelled(l.accountOrders), findsOneWidget);
      expect(find.text(l.orderThanks), findsNothing);
      expect(find.byType(Timeline), findsNothing); // bekor qilinganda bosqichlar ko‘rsatilmaydi
      expect(find.byKey(const ValueKey('track-code')), findsNothing);
      expect(find.byKey(const ValueKey('order-cancel-toast')), findsNothing); // ochilganda allaqachon bekor qilingan — xabar yo‘q
      expect(find.descendant(of: find.byKey(const ValueKey('order-status')), matching: find.text(l.orderStatusCancelled)), findsOneWidget);
      // Birinchi ekranda: blok va ikkala tugma; xarita ro‘yxat oxirida
      expect(tester.getRect(find.byKey(const ValueKey('order-list'))).bottom, lessThan(844 - 34));
      final pos = tester.state<ScrollableState>(_v.first).position;
      final cardAt = pos.pixels + tester.getRect(block).top;
      // Naqd, bekor qilingan (backend `not_charged`) — «Filialda to‘lanadi» emas
      await reveal(tester, find.text(l.orderUnpaid(l.orderPmCash)));
      expect(find.text(l.orderPayAtBranch), findsNothing);
      expect(find.byKey(const ValueKey('cancel-open')), findsNothing);
      await reveal(tester, find.byKey(const ValueKey('track-map')));
      expect(pos.pixels + tester.getRect(find.byKey(const ValueKey('track-map'))).top, greaterThan(cardAt));
      expect(tester.takeException(), isNull);

      // «Xaridni davom ettirish» — bosh sahifa
      pos.jumpTo(0);
      await settle(tester);
      await tapKey(tester, 'order-continue');
      expect(routerOf(tester).state.uri.path, '/');
    });

    testWidgets('S20 yakun: bekor qilingan — «Buyurtmalarim»; onlayn to‘lov — «Pul qaytarildi»; ruscha', (tester) async {
      setPhone(tester);
      final refunded = (jsonDecode(FakeApi.fixture('order_delivery')) as Map<String, dynamic>)
        ..['status'] = 'cancelled'
        ..['payment_status'] = 'refunded'
        ..['can_cancel'] = false;
      final api = FakeApi(extra: {'GET /orders/347': (RequestOptions _) => jsonEncode(refunded)});
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token'), initial: '/profile/order/347');
      expect(find.byKey(const ValueKey('order-cancelled')), findsOneWidget);
      await reveal(tester, find.text(l.orderRefunded(l.orderPmPayme)));
      expect(find.text(l.orderUnpaid(l.orderPmPayme)), findsNothing);
      tester.state<ScrollableState>(_v.first).position.jumpTo(0);
      await settle(tester);
      await tapKey(tester, 'order-list');
      expect(routerOf(tester).state.uri.path, '/profile/orders');

      final ru = LRu();
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token', prefs: {'dg_lang': 'ru'}), initial: '/profile/order/347');
      expect(inCancelled(ru.orderHeadCancelled), findsOneWidget);
      expect(inCancelled(ru.orderContinue), findsOneWidget);
      expect(inCancelled(ru.accountOrders), findsOneWidget);
      await reveal(tester, find.text(ru.orderRefunded(ru.orderPmPayme)));
    });

    testWidgets('S20 yakun: ochiq ekranda filial bekor qilsa — tebranish, qisqa xabar, ✕ bloki', (tester) async {
      setPhone(tester);
      final haptics = recordHaptics(tester);
      var n = 0;
      final api = FakeApi(extra: {'GET /orders/346': (RequestOptions _) => ++n == 1 ? FakeApi.fixture('order_pickup') : jsonEncode(cancelledAs(346))});
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token'), initial: '/profile/order/346');
      expect(find.byKey(const ValueKey('order-cancelled')), findsNothing);
      expect(find.descendant(of: find.byKey(const ValueKey('order-status')), matching: find.text(l.orderStatusConfirmed)), findsOneWidget);

      await tester.pump(OrderTrackScreen.interval);
      await settle(tester);
      final toast = find.byKey(const ValueKey('order-cancel-toast'));
      expect(toast, findsOneWidget);
      expect(find.descendant(of: toast, matching: find.text(l.orderHeadCancelled)), findsOneWidget);
      expect(find.byKey(const ValueKey('order-done-toast')), findsNothing);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      expect(find.byKey(const ValueKey('order-cancelled')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('order-status')), matching: find.text(l.orderStatusCancelled)), findsOneWidget);

      // Yakuniy holatda yangilanish to‘xtaydi — xabar va tebranish takrorlanmaydi; xabar 6 soniyada yo‘qoladi
      await tester.pump(OrderTrackScreen.interval);
      await settle(tester);
      expect(n, 2);
      expect(haptics, hasLength(1));
      expect(toast, findsNothing);
    });

    testWidgets('M7: bekor qilish → holat «Bekor qilindi», ✕ bloki, qisqa xabar va tebranish', (tester) async {
      setPhone(tester);
      final haptics = recordHaptics(tester);
      final env = TestEnv(token: 'test-token');
      await pumpApp(tester, env: env, initial: '/profile/order/346');
      await tapKey(tester, 'cancel-open');
      expect(find.byKey(const ValueKey('cancel-sheet')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('cancel-confirm')));
      await settle(tester);
      expect(sent(env.api, 'POST', '/orders/346/cancel'), hasLength(1));
      expect(find.byKey(const ValueKey('cancel-open')), findsNothing);
      // Bekor qilish tugmasi ro‘yxat pastida — natija qisqa xabar bilan ham ko‘rinadi
      expect(find.descendant(of: find.byKey(const ValueKey('order-cancel-toast')), matching: find.text(l.orderHeadCancelled)), findsOneWidget);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      tester.state<ScrollableState>(_v.first).position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.descendant(of: find.byKey(const ValueKey('order-status')), matching: find.text(l.orderStatusCancelled)), findsOneWidget);
      expect(find.byKey(const ValueKey('order-cancelled')), findsOneWidget);
    });

    testWidgets('M7: kech qolindi → ma’lumot kartasi', (tester) async {
      setPhone(tester);
      final api = FakeApi(extra: {'POST /orders/346/cancel': FakeApi.fx('err_cancel_late')});
      await pumpApp(tester, env: TestEnv(api: api, token: 'test-token'), initial: '/profile/order/346');
      await tapKey(tester, 'cancel-open');
      await tester.tap(find.byKey(const ValueKey('cancel-confirm')));
      await settle(tester);
      expect(find.byKey(const ValueKey('cancel-error')), findsOneWidget);
      expect(find.text(l.cancelLateTitle), findsOneWidget);
    });

    testWidgets('S20: sessiya yo‘q (401) — kirish taklifi', (tester) async {
      setPhone(tester);
      final api = FakeApi(extra: {'GET /orders/346': (401, '{"error":"unauthorized"}')});
      await pumpApp(tester, env: TestEnv(api: api), initial: '/profile/order/346');
      expect(find.text(l.loginGetCode), findsOneWidget);
    });
  });

  group('S21', () {
    testWidgets('telefon → noto‘g‘ri kod → to‘g‘ri kod → «Tanishib olaylik» → profil saqlanadi', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/profile');
      await tester.tap(find.text(l.appGuestLogin));
      await settle(tester);
      await tester.enterText(find.byKey(const ValueKey('login-phone')), '901234567');
      await settle(tester);
      expect(tester.widget<TextField>(find.byKey(const ValueKey('login-phone'))).controller!.text, '90 123-45-67');
      await tester.tap(find.byKey(const ValueKey('login-request')));
      await settle(tester);
      expect(bodyOf(sent(env.api, 'POST', '/auth/otp/request').single), {'phone': '+998901234567'});
      await tester.enterText(find.byKey(const ValueKey('login-code')), '1112');
      await settle(tester);
      expect(find.text(l.loginCodeWrong), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('login-code')), '1111');
      await settle(tester);
      expect(bodyOf(sent(env.api, 'POST', '/auth/otp/verify').last), containsPair('accept_terms', true));
      expect(find.text(l.loginProfileTitle), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('login-name')), 'Umar');
      await tester.tap(find.byKey(const ValueKey('login-profile-save')));
      await settle(tester);
      expect(bodyOf(sent(env.api, 'PATCH', '/me').single), {'name': 'Umar', 'lang': 'uz'});
      expect(providerOf(tester, sessionProvider).loggedIn, isTrue);
      expect(find.byKey(const ValueKey('login-phone')), findsNothing);
    });

    testWidgets('telefon to‘liq emas va shartlarga rozilik yo‘q — xato matni', (tester) async {
      setPhone(tester);
      await pumpApp(tester, initial: '/login');
      await tester.enterText(find.byKey(const ValueKey('login-phone')), '90123');
      await tester.tap(find.byKey(const ValueKey('login-request')));
      await settle(tester);
      expect(find.text(l.loginPhoneInvalid), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('login-phone')), '901234567');
      await tester.tap(find.byKey(const ValueKey('login-terms')));
      await tester.tap(find.byKey(const ValueKey('login-request')));
      await settle(tester);
      expect(find.text(l.loginTermsRequired), findsOneWidget);
    });
  });
}

/// S21: telefon + kod 1111; yangi raqam — ism kiritiladi.
Future<void> login(WidgetTester tester) async {
  await tester.enterText(find.byKey(const ValueKey('login-phone')), '901234567');
  await tester.tap(find.byKey(const ValueKey('login-request')));
  await settle(tester);
  await tester.enterText(find.byKey(const ValueKey('login-code')), '1111');
  await settle(tester);
  await tester.enterText(find.byKey(const ValueKey('login-name')), 'Umar');
  await tester.tap(find.byKey(const ValueKey('login-profile-save')));
  await settle(tester);
}

T providerOf<T>(WidgetTester tester, ProviderListenable<T> p) =>
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)).read(p);
