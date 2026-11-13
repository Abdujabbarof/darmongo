import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';

import 'package:darmongo/core/format.dart';
import 'package:darmongo/core/geo.dart';
import 'package:darmongo/core/locale.dart';
import 'package:darmongo/core/session.dart';
import 'package:darmongo/core/storage/storage.dart';
import 'package:darmongo/core/widgets/app_bars.dart';
import 'package:darmongo/core/widgets/ui.dart';
import 'package:darmongo/features/account/account_models.dart';
import 'package:darmongo/features/branch/branch_state.dart';
import 'package:darmongo/features/cart/cart.dart';
import 'package:darmongo/features/checkout/checkout_data.dart';
import 'package:darmongo/features/notify/notify_watcher.dart';
import 'package:darmongo/l10n/app_localizations_uz.dart';

import 'helpers.dart';

/// 4-bosqich: kirish va kabinet (S22–S27c, S28, S29, M7, M9, I04), ilova ichidagi bildirishnomalar (D-63).
final l = LUz();
final _v = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
Finder _key(String k) => find.byKey(ValueKey(k));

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

Future<void> tap(WidgetTester tester, Finder f) async {
  await reveal(tester, f);
  await tester.tap(f.first);
  await settle(tester);
}

Future<void> tapKey(WidgetTester tester, String key) => tap(tester, _key(key));

List<RequestOptions> sent(FakeApi api, String method, String path) => api.requests.where((r) => r.method == method && r.uri.path == '/api/v1$path').toList();

T providerOf<T>(WidgetTester tester, ProviderListenable<T> p) => ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)).read(p);

String path(WidgetTester tester) => routerOf(tester).state.uri.path;

Future<void> top(WidgetTester tester) async {
  tester.state<ScrollableState>(_v.first).position.jumpTo(0);
  await tester.pumpAndSettle();
}

TestEnv user({FakeApi? api, FakeNotifier? notifier, Map<String, Object> prefs = const {}}) =>
    TestEnv(api: api, token: 'test-token', notifier: notifier, prefs: prefs);

/// `GET /me` — menyudagi sonlar bilan (2 faol buyurtma, 1 retsept, 3 o‘qilmagan).
FakeApi fullApi([Map<String, Object> extra = const {}]) => FakeApi(extra: {'GET /me': FakeApi.fx('me_full'), ...extra});

void main() {
  group('birlik', () {
    test('relDay: Toshkent kuni bo‘yicha bugun / kecha', () {
      // appNow — 12-noyabr, Toshkent 15:00 (flutter_test_config.dart)
      expect(relDay(DateTime.parse('2026-11-12T00:30:00+05:00')), 0);
      expect(relDay(DateTime.parse('2026-11-11T23:59:00+05:00')), 1);
      expect(relDay(DateTime.parse('2026-11-11T19:30:00Z')), 0, reason: 'UTC 19:30 — Toshkentda 12-noyabr 00:30');
      expect(relDay(DateTime.parse('2026-11-11T18:59:00Z')), 1, reason: 'UTC 18:59 — Toshkentda 11-noyabr 23:59');
      expect(relDay(DateTime.parse('2026-11-10T12:00:00+05:00')), isNull);
    });

    test('modellar: OrderPage sonlari, retsept holati, bildirishnoma tili', () {
      final p = OrderPage.fromJson(jsonDecode(FakeApi.fixture('orders_active')) as Map<String, dynamic>);
      expect([p.count(OrderGroup.active), p.count(OrderGroup.completed), p.count(OrderGroup.cancelled)], [2, 1, 1]);
      expect(p.items.last.pickupCode, '3310');
      final rx = (jsonDecode(FakeApi.fixture('me_prescriptions'))['items'] as List).map((x) => Prescription.fromJson(x as Map<String, dynamic>)).toList();
      expect(rx.map((x) => x.status), [RxStatus.active, RxStatus.used]);
      expect(rx.first.items.first.products.first.id, 103);
      final n = NotificationsPage.fromJson(jsonDecode(FakeApi.fixture('notifications')) as Map<String, dynamic>);
      expect(n.unreadCount, 3);
      expect(n.items.first.titleFor('ru'), 'Заказ № DG-001347');
      expect(n.items.last.orderId, isNull);
      expect(n.items.last.unread, isFalse);
    });
  });

  group('I04, S22', () {
    testWidgets('I04: menyudagi sonlar va bo‘limlarga o‘tish', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: user(api: fullApi()), initial: '/profile');
      expect(find.text('Umar'), findsOneWidget);
      expect(find.text('2'), findsWidgets, reason: 'faol buyurtmalar');
      await tester.tap(find.text(l.accountOrders));
      await settle(tester);
      expect(path(tester), '/profile/orders');
      expect(_key('s23'), findsOneWidget);
    });

    testWidgets('S22: ism va til saqlanadi (PATCH /me), til o‘zgarsa — ilova rus tiliga', (tester) async {
      setPhone(tester);
      final env = user();
      await pumpApp(tester, env: env, initial: '/profile/edit');
      await tester.enterText(_key('profile-name'), '  ');
      await tapKey(tester, 'profile-save');
      expect(find.text(l.accountNameRequired), findsOneWidget);
      expect(sent(env.api, 'PATCH', '/me'), isEmpty);
      await tester.enterText(_key('profile-name'), 'Umar Karimov');
      await tester.tap(find.descendant(of: _key('profile-lang'), matching: find.text('Русский')));
      await settle(tester);
      await tapKey(tester, 'profile-save');
      final patch = sent(env.api, 'PATCH', '/me');
      expect(patch, hasLength(1), reason: 'bitta so‘rov — til ham shu so‘rovda');
      expect(FakeApi.body(patch.single), {'name': 'Umar Karimov', 'lang': 'ru'});
      expect(providerOf(tester, localeProvider).languageCode, 'ru');
      expect(find.text('Сохранено'), findsOneWidget);
    });
  });

  group('S23, S24, M7', () {
    testWidgets('S23: tablar va sonlar, kartalar, yakunlanganda «Qayta buyurtma»', (tester) async {
      setPhone(tester);
      final env = user();
      await pumpApp(tester, env: env, initial: '/profile/orders');
      expect(find.textContaining('${l.accountTabActive} 2'), findsOneWidget);
      expect(_key('order-card-347'), findsOneWidget);
      expect(find.text(l.accountCardPickupCode('Yunusobod (DG-01)', '3310')), findsOneWidget, reason: 'tayyor — olish kodi kartada');
      expect(find.descendant(of: _key('order-card-347'), matching: _key('card-track')), findsOneWidget);
      expect(find.descendant(of: _key('order-card-348'), matching: _key('card-track')), findsNothing);
      await tester.tap(_key('tab-completed'));
      await settle(tester);
      expect(sent(env.api, 'GET', '/orders').last.uri.queryParameters['group'], 'completed');
      expect(_key('order-card-350'), findsOneWidget);
      await tapKey(tester, 'reorder');
      expect(path(tester), '/cart');
      final cart = providerOf(tester, cartProvider);
      expect(cart.map((x) => (x.productId, x.mode, x.qty)), [(1, CartMode.pack, 2), (54, CartMode.unit, 2)]);
    });

    testWidgets('S23 → S24: olish kodi, to‘lov kartasi; bo‘sh tab', (tester) async {
      setPhone(tester);
      final api = FakeApi(extra: {'GET /orders/348': FakeApi.fx('order_rx_ready')});
      await pumpApp(tester, env: user(api: api), initial: '/profile/orders');
      await tap(tester, find.descendant(of: _key('order-card-348'), matching: _key('card-details')));
      expect(path(tester), '/profile/orders/348');
      await reveal(tester, _key('detail-code'));
      expect(find.textContaining('3310'), findsWidgets);
      await reveal(tester, _key('order-payment'));
      expect(find.text(l.orderPayAtBranch), findsOneWidget);
      expect(find.text(l.accountReceiptLater), findsOneWidget);
      await tester.tap(find.byTooltip(l.commonBack));
      await settle(tester);
      expect(path(tester), '/profile/orders');
    });

    testWidgets('S24 → M7: bekor qilish, ro‘yxat va menyu sonlari yangilanadi', (tester) async {
      setPhone(tester);
      final env = user();
      await pumpApp(tester, env: env, initial: '/profile/orders/347');
      expect(find.text(l.accountCancelHint), findsOneWidget);
      final me0 = sent(env.api, 'GET', '/me').length;
      await tapKey(tester, 'cancel-open');
      await tester.tap(_key('cancel-confirm'));
      await settle(tester);
      expect(sent(env.api, 'POST', '/orders/347/cancel'), hasLength(1));
      expect(sent(env.api, 'GET', '/me').length, greaterThan(me0), reason: 'faol buyurtmalar soni');
      expect(_key('cancel-open'), findsNothing);
      tester.state<ScrollableState>(_v.first).position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.descendant(of: _key('order-status'), matching: find.text(l.orderStatusCancelled)), findsOneWidget);
    });

    testWidgets('S24: topshirilgan — «Qayta buyurtma» va cheklar havolasi; yetkazish yo‘lda — «Kuzatish» → S20', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: user(), initial: '/profile/orders/350');
      await reveal(tester, _key('reorder'));
      expect(find.text(l.accountReceiptsLink), findsOneWidget);
      expect(_key('detail-track'), findsNothing);
      await pumpApp(tester, env: user(api: FakeApi(extra: {'GET /orders/347': FakeApi.fx('order_transit')})), initial: '/profile/orders/347');
      await tapKey(tester, 'detail-track');
      expect(path(tester), '/profile/order/347');
    });
  });

  group('S22b, S22c', () {
    testWidgets('S22b: asosiy va hududdan tashqari belgilari; o‘chirish tasdiq bilan', (tester) async {
      setPhone(tester);
      final env = user();
      await pumpApp(tester, env: env, initial: '/profile/addresses');
      expect(find.text(l.accountAddressCount(2)), findsOneWidget);
      expect(find.descendant(of: _key('address-card-28'), matching: find.text(l.accountDefault)), findsOneWidget);
      expect(find.descendant(of: _key('address-card-29'), matching: find.text(l.accountOutOfZone)), findsOneWidget);
      await tapKey(tester, 'address-delete-29');
      expect(find.text(l.accountDeleteTitle), findsOneWidget);
      await tester.tap(_key('address-delete-confirm'));
      await settle(tester);
      expect(sent(env.api, 'DELETE', '/me/addresses/29'), hasLength(1));
      expect(find.text(l.accountDeleteTitle), findsNothing);
    });

    testWidgets('S22c: tekshiruv, xaritada nuqta → hudud, saqlash (POST)', (tester) async {
      setPhone(tester);
      final env = user();
      await pumpApp(tester, env: env, initial: '/profile/addresses/new');
      await tapKey(tester, 'address-save');
      expect(find.text(l.accountAddressRequired), findsOneWidget);
      expect(find.text(l.accountPinRequired), findsOneWidget);
      await tester.enterText(_key('address-text'), 'Mirobod tumani, Oybek ko‘chasi, 18');
      await tester.pump();
      await reveal(tester, _key('address-map'));
      await tester.tap(_key('address-map'));
      await tester.pump(const Duration(milliseconds: 400)); // xarita: ikki marta bosish kutiladi
      await settle(tester);
      await reveal(tester, _key('zone-status'));
      expect(find.textContaining('Manzil yetkazish hududida'), findsOneWidget);
      await tap(tester, _key('label-work'));
      final check = tester.widget<Widget>(_key('make-default'));
      expect(check, isNotNull);
      await tapKey(tester, 'address-save');
      final post = sent(env.api, 'POST', '/me/addresses');
      expect(post, hasLength(1));
      final b = FakeApi.body(post.single);
      expect(b['label'], 'work');
      expect(b['address'], 'Mirobod tumani, Oybek ko‘chasi, 18');
      expect(b['lat'], isA<double>());
      expect(path(tester), '/profile/addresses');
    });

    testWidgets('S22c: tahrirlash (PATCH), 10 ta chegara xatosi', (tester) async {
      setPhone(tester);
      final api = FakeApi(extra: {'PATCH /me/addresses/28': (422, '{"error":"limit_reached","message":"x"}')});
      await pumpApp(tester, env: user(api: api), initial: '/profile/addresses/28');
      expect(find.text(l.accountEditAddress), findsWidgets);
      await tapKey(tester, 'address-save');
      expect(sent(api, 'PATCH', '/me/addresses/28'), hasLength(1));
      await reveal(tester, _key('address-form-error'));
      expect(find.text(l.accountLimitReached), findsOneWidget);
    });
  });

  group('S25, S26, S27', () {
    testWidgets('S25: mehmon — kirish taklifi; kirgan — ro‘yxat va «Hammasini savatga»', (tester) async {
      setPhone(tester);
      await pumpApp(tester, initial: '/favorites');
      expect(_key('favorites-guest'), findsOneWidget);
      await pumpApp(tester, env: user(), initial: '/favorites');
      expect(find.text(l.accountProductCount(3)), findsOneWidget);
      await tapKey(tester, 'fav-add-all');
      expect(_key('fav-added'), findsOneWidget);
      expect(providerOf(tester, cartProvider).map((x) => x.productId).toSet(), {6, 1, 10});
    });

    testWidgets('S26: faol retsept → savatga, e-retsept raqami qoralamada', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: user(), initial: '/profile/prescriptions');
      expect(find.text(l.accountRxCount(1)), findsOneWidget);
      expect(find.text(l.accountRxUsed), findsOneWidget);
      expect(_key('rx-to-cart-4'), findsNothing, reason: 'ishlatilgan retseptda tugma yo‘q');
      await tapKey(tester, 'rx-to-cart-3');
      expect(path(tester), '/cart');
      expect(providerOf(tester, cartProvider).map((x) => (x.productId, x.qty)), [(103, 1)]);
      expect(providerOf(tester, checkoutDraftProvider)?.erxId, '2622-1012-7781');
    });

    testWidgets('S27: cheklar, «Tez orada», izoh', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: user(), initial: '/profile/receipts');
      expect(find.text(l.accountReceiptCount(3)), findsOneWidget);
      expect(_key('receipt-soon'), findsNWidgets(3));
      await reveal(tester, find.text(l.accountReceiptPendingNote));
    });
  });

  group('S27b, S27c, bildirishnomalar (D-63)', () {
    testWidgets('S27b: kunlar bo‘yicha, o‘qilmaganlar; bosilsa — o‘qilgan va S24', (tester) async {
      setPhone(tester);
      final api = fullApi({'GET /notifications': FakeApi.fx('notifications')});
      await pumpApp(tester, env: user(api: api), initial: '/notifications');
      expect(find.text(l.accountNewCount(3)), findsOneWidget);
      expect(find.text(l.accountDayToday), findsOneWidget);
      expect(find.text(l.accountDayYesterday), findsOneWidget);
      expect(_key('notif-unread-1530'), findsOneWidget);
      expect(_key('notif-read-1527'), findsOneWidget);
      await tester.tap(_key('notif-unread-1530'));
      await settle(tester);
      expect(sent(api, 'POST', '/notifications/1530/read'), hasLength(1));
      expect(path(tester), '/notifications/orders/347');
      expect(_key('order-detail'), findsOneWidget);
      expect(providerOf(tester, sessionProvider).me?.unreadNotifications, 2, reason: 'qo‘ng‘iroqcha soni darhol kamayadi');
    });

    testWidgets('S27b: sarlavhadagi ✓✓ → tasdiq oynasi («Ortga» / «Ha, belgilash»); bo‘sh holatda tugma yo‘q', (tester) async {
      setPhone(tester);
      var read = false;
      final api = fullApi({
        'GET /notifications': (RequestOptions o) => FakeApi.fx(read ? 'notifications_empty' : 'notifications'),
        'POST /notifications/read-all': (RequestOptions o) {
          read = true;
          return '{}';
        },
      });
      await pumpApp(tester, env: user(api: api), initial: '/notifications');
      // Tugma sarlavhada (AppBar ichida), ro‘yxat ostida katta tugma yo‘q
      expect(find.descendant(of: find.byType(InnerAppBar), matching: _key('read-all')), findsOneWidget);
      expect(find.widgetWithText(DGButton, l.accountReadAll), findsNothing);
      // «Ortga» — hech narsa yuborilmaydi
      await tapKey(tester, 'read-all');
      expect(_key('read-all-sheet'), findsOneWidget);
      expect(find.text(l.accountReadAllTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(DGButton, l.accountBack));
      await settle(tester);
      expect(_key('read-all-sheet'), findsNothing);
      expect(sent(api, 'POST', '/notifications/read-all'), isEmpty);
      // «Ha, belgilash»
      await tapKey(tester, 'read-all');
      await tapKey(tester, 'read-all-confirm');
      expect(sent(api, 'POST', '/notifications/read-all'), hasLength(1));
      expect(_key('read-all-sheet'), findsNothing);
      expect(find.text(l.accountNoNotifications), findsOneWidget);
      expect(_key('read-all'), findsNothing);
    });

    testWidgets('S27b: belgilab bo‘lmasa — xato oynada, qayta urinish mumkin', (tester) async {
      setPhone(tester);
      var fail = true;
      final api = fullApi({
        'GET /notifications': (RequestOptions o) => FakeApi.fx(fail ? 'notifications' : 'notifications_empty'),
        'POST /notifications/read-all': (RequestOptions o) {
          if (fail) {
            fail = false;
            throw DioException.connectionError(requestOptions: o, reason: 'offline');
          }
          return '{}';
        },
      });
      await pumpApp(tester, env: user(api: api), initial: '/notifications');
      await tapKey(tester, 'read-all');
      await tapKey(tester, 'read-all-confirm');
      expect(_key('read-all-sheet'), findsOneWidget);
      expect(find.text(l.accountReadAllFailed), findsOneWidget);
      await tapKey(tester, 'read-all-confirm');
      expect(_key('read-all-sheet'), findsNothing);
      expect(sent(api, 'POST', '/notifications/read-all'), hasLength(2));
    });

    testWidgets('kuzatuvchi: yangi holat → lokal bildirishnoma, son; bosilganda S24', (tester) async {
      setPhone(tester);
      var n = 0;
      // `GET /me` — serverdagi son bilan mos (me_full: 3 ta o‘qilmagan); yangi xabarda /me ham qayta so‘raladi.
      final api = fullApi({'GET /notifications': (RequestOptions o) => FakeApi.fx(++n == 1 ? 'notifications_empty' : 'notifications')});
      final notifier = FakeNotifier();
      await pumpApp(tester, env: user(api: api, notifier: notifier));
      expect(notifier.shown, isEmpty, reason: 'ochilgandagi xabarlar — boshlang‘ich holat');
      await tester.pump(const Duration(seconds: 30));
      await settle(tester);
      expect(notifier.shown.map((x) => x.id).toList(), [1530, 1529, 1528], reason: 'faqat yangi o‘qilmaganlar, ko‘pi bilan 3 ta');
      expect(notifier.shown.first.title, 'Buyurtma № DG-001347');
      expect(providerOf(tester, sessionProvider).me?.unreadNotifications, 3);
      // Uchinchi so‘rov — yangi narsa yo‘q, qayta chiqmaydi.
      await tester.pump(const Duration(seconds: 30));
      await settle(tester);
      expect(notifier.shown, hasLength(3));
      // Bildirishnoma bosildi: buyurtma 347 — yetkazish, qabul qilingan → S24.
      notifier.onTap!(notifier.shown.first.payload);
      await settle(tester);
      expect(path(tester), '/profile/orders/347');
      expect(sent(api, 'POST', '/notifications/1530/read'), hasLength(1));
    });

    testWidgets('kuzatuvchi: S27c da «push» o‘chiq — lokal bildirishnoma chiqmaydi', (tester) async {
      setPhone(tester);
      var n = 0;
      final me = jsonDecode(FakeApi.fixture('me_full')) as Map<String, dynamic>;
      (me['settings'] as Map)['notify_push'] = false;
      final api = FakeApi(extra: {
        'GET /me': jsonEncode(me),
        'GET /notifications': (RequestOptions o) => FakeApi.fx(++n == 1 ? 'notifications_empty' : 'notifications'),
      });
      final notifier = FakeNotifier();
      await pumpApp(tester, env: user(api: api, notifier: notifier));
      await tester.pump(const Duration(seconds: 30));
      await settle(tester);
      expect(notifier.shown, isEmpty);
      expect(providerOf(tester, sessionProvider).me?.unreadNotifications, 3, reason: 'ro‘yxat va son baribir yangilanadi');
    });

    testWidgets('S27c: almashtirgich darhol saqlanadi, xato — qaytariladi; chiqish', (tester) async {
      setPhone(tester);
      var fail = false;
      final api = FakeApi(extra: {'PATCH /me/settings': (RequestOptions o) => fail ? (500, '{"error":"x"}') : '{}'});
      await pumpApp(tester, env: user(api: api), initial: '/profile/settings');
      await tapKey(tester, 'toggle-marketing_opt_in');
      expect(FakeApi.body(sent(api, 'PATCH', '/me/settings').single), {'marketing_opt_in': true});
      expect(providerOf(tester, sessionProvider).me?.settings.marketingOptIn, isTrue);
      fail = true;
      await tapKey(tester, 'toggle-notify_sms');
      expect(find.text(l.accountSaveFailed), findsOneWidget);
      expect(providerOf(tester, sessionProvider).me?.settings.notifySms, isTrue, reason: 'xato — avvalgi qiymat');
      await tapKey(tester, 'logout');
      expect(providerOf(tester, sessionProvider).loggedIn, isFalse);
      expect(path(tester), '/profile');
      expect(find.text(l.appGuestTitle), findsOneWidget);
    });

    testWidgets('S27c: til — PATCH /me {lang} va ilova tili', (tester) async {
      setPhone(tester);
      final env = user();
      await pumpApp(tester, env: env, initial: '/profile/settings');
      await tester.tap(find.descendant(of: _key('settings-lang'), matching: find.text('Русский')));
      await settle(tester);
      expect(FakeApi.body(sent(env.api, 'PATCH', '/me').single), {'lang': 'ru'});
      expect(providerOf(tester, localeProvider).languageCode, 'ru');
      expect(find.text('Настройки'), findsWidgets);
    });

    testWidgets('M9: birinchi buyurtmadan keyin bir marta; «Ruxsat berish» — tizim ruxsati', (tester) async {
      setPhone(tester);
      final notifier = FakeNotifier(allowed: false);
      await pumpApp(tester, env: user(notifier: notifier), initial: '/cart/order/346/accepted');
      expect(_key('m9'), findsOneWidget);
      expect(find.text(l.appNotifyTitle), findsOneWidget);
      await tester.tap(_key('notify-allow'));
      await settle(tester);
      expect(notifier.asked, 1);
      expect(_key('m9'), findsNothing);
      final prefs = providerOf(tester, sharedPreferencesProvider);
      expect(prefs.getBool(StorageKeys.notifyAsked), isTrue);
      // Keyingi buyurtmada — yana chiqmaydi.
      final again = FakeNotifier(allowed: false);
      await pumpApp(tester, env: user(notifier: again, prefs: {StorageKeys.notifyAsked: true}), initial: '/cart/order/346/accepted');
      expect(_key('m9'), findsNothing);
    });

    testWidgets('M9: ruxsat allaqachon bor — ko‘rsatilmaydi', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: user(notifier: FakeNotifier(allowed: true)), initial: '/cart/order/346/accepted');
      expect(_key('m9'), findsNothing);
    });
  });

  group('S28, S29', () {
    testWidgets('S28: qidiruv, tuman, «Eng yaqini», «Yana N ta», xarita', (tester) async {
      setPhone(tester);
      final api = FakeApi();
      await pumpApp(tester, env: TestEnv(api: api, geo: FakeGeo(const GeoOk(41.34, 69.28))), initial: '/profile/pharmacies');
      final all = (jsonDecode(FakeApi.fixture('branches'))['items'] as List).where((b) => b['status'] == 'active').toList();
      expect(find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('branch-row-')), findsNWidgets(6));
      await reveal(tester, _key('branch-more'));
      expect(find.text(l.branchesMore(all.length - 6)), findsOneWidget);
      await top(tester);
      // Qidiruv
      await tester.enterText(_key('branch-search'), 'chilonzor');
      await settle(tester);
      final rows = find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key as ValueKey).value}'.startsWith('branch-row-'));
      final expected = all.where((b) => [b['name'], b['district'], b['address'], b['code']].any((x) => '$x'.toLowerCase().contains('chilonzor'))).length;
      expect(rows, findsNWidgets(expected.clamp(0, 6)));
      await tester.enterText(_key('branch-search'), 'zzzz');
      await settle(tester);
      expect(_key('branches-not-found'), findsOneWidget);
      await tester.enterText(_key('branch-search'), '');
      await settle(tester);
      await top(tester);
      // Eng yaqini — masofa bo‘yicha, birinchisida belgi
      await tapKey(tester, 'chip-nearest');
      expect(sent(api, 'GET', '/branches').where((r) => r.uri.queryParameters.containsKey('lat')), isNotEmpty);
      expect(find.text(l.branchesNearest), findsOneWidget);
      // Tuman
      await tapKey(tester, 'chip-district');
      final district = ({for (final b in all) b['district'] as String}.toList()..sort()).first;
      expect(_key('district-all'), findsOneWidget);
      await tester.tap(_key('district-$district'));
      await settle(tester);
      expect(find.descendant(of: _key('chip-district'), matching: find.text(district)), findsOneWidget);
      // Xarita ko‘rinishi
      await tester.tap(find.descendant(of: _key('branches-view'), matching: find.text(l.branchesMap)));
      await settle(tester);
      expect(_key('branches-map'), findsOneWidget);
    });

    testWidgets('S28 xarita: «Eng yaqini» — joylashuv nuqtasi va eng yaqin filial nomi (tuman tanlansa — faqat nuqta)', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: TestEnv(geo: FakeGeo(const GeoOk(41.34, 69.28))), initial: '/profile/pharmacies');
      await tester.tap(find.descendant(of: _key('branches-view'), matching: find.text(l.branchesMap)));
      await settle(tester);
      expect(_key('map-pin-me'), findsNothing);
      expect(_key('map-hint'), findsOneWidget); // faol belgi yo‘q — kartaning o‘rnida izoh
      await tapKey(tester, 'chip-nearest');
      expect(_key('map-pin-me'), findsOneWidget);
      // branches_near: birinchi faol — Bodomzor (1,1 km); pastda uning kartasi
      expect(find.descendant(of: _key('branches-map'), matching: find.text('Bodomzor')), findsOneWidget);
      expect(find.descendant(of: _key('map-card'), matching: find.text('DarmonGo Bodomzor')), findsOneWidget);
      expect(_key('map-hint'), findsNothing);
      expect(find.bySemanticsLabel(l.branchesYouAreHere), findsOneWidget);
      // Tuman tanlansa ro‘yxatda «Eng yaqin» yo‘q — xaritada ham ajratilmaydi (Bodomzor — Yunusobodda, belgisi qoladi), nuqta qoladi
      await tapKey(tester, 'chip-district');
      await tester.scrollUntilVisible(_key('district-Yunusobod'), 120,
          scrollable: find.descendant(of: find.byType(BottomSheet), matching: find.byType(Scrollable)).first);
      await tester.tap(_key('district-Yunusobod'));
      await settle(tester);
      expect(_key('map-pin-me'), findsOneWidget);
      expect(_key('map-pin-6'), findsOneWidget);
      expect(find.descendant(of: _key('branches-map'), matching: find.text('Bodomzor')), findsNothing);
      // «Eng yaqini» o‘chirilsa — nuqta yo‘qoladi
      await tapKey(tester, 'chip-nearest');
      expect(_key('map-pin-me'), findsNothing);
    });

    // S14 dagi kabi (dizayn izohi «Pin bosilganda filial kartasi ochiladi») — S28 da foydalanuvchi talabi bilan (jurnal §28).
    testWidgets('S28 xarita: belgi bosilsa — u faol, pastda kartasi; karta bosilsa — S29', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: TestEnv(), initial: '/profile/pharmacies');
      await tester.tap(find.descendant(of: _key('branches-view'), matching: find.text(l.branchesMap)));
      await settle(tester);
      expect(_key('map-hint'), findsOneWidget);
      expect(_key('map-card'), findsNothing);
      await tester.tap(_key('map-pin-10'));
      await settle(tester);
      final card = _key('map-card');
      expect(find.descendant(of: card, matching: find.text('DarmonGo Mustaqillik maydoni')), findsOneWidget);
      expect(find.descendant(of: _key('branches-map'), matching: find.text('Mustaqillik maydoni')), findsOneWidget); // faol belgi nomi
      expect(_key('map-hint'), findsNothing);
      expect(tester.getRect(card).top, greaterThan(tester.getRect(_key('branches-map')).bottom));
      await tester.tap(_key('map-pin-16'));
      await settle(tester);
      expect(find.descendant(of: card, matching: find.text('DarmonGo Chilonzor')), findsOneWidget);
      expect(find.descendant(of: _key('branches-map'), matching: find.text('Mustaqillik maydoni')), findsNothing);
      await reveal(tester, card);
      await tap(tester, card);
      expect(path(tester), '/profile/pharmacies/16');
    });

    testWidgets('S29: ma’lumot, «Shu filialni tanlash», yaqin filiallar', (tester) async {
      setPhone(tester);
      await pumpApp(tester, env: TestEnv(), initial: '/profile/pharmacies/1');
      expect(find.text(l.branchesHours247), findsOneWidget);
      expect(find.text('+998 71 200-00-00'), findsOneWidget);
      expect(find.text(l.branchesDeliveryText), findsOneWidget);
      await tapKey(tester, 'branch-choose');
      final b = providerOf(tester, branchProvider);
      expect((b?.id, b?.chosen, b?.mode), (1, true, BranchMode.pickup));
      expect(find.text(l.branchesChosen), findsOneWidget);
      await reveal(tester, find.text(l.branchesNearby));
      await tap(tester, _key('branch-row-2'));
      expect(path(tester), '/profile/pharmacies/2');
    });
  });

  test('kuzatuvchi oralig‘i — 30 soniya', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(notifyPollIntervalProvider), const Duration(seconds: 30));
  });
}
