// 3-bosqich integratsiya testlari (APP_TZ §14, «Integratsiya 1–3»): Android emulyator + lokal backend (docker compose up db api).
// Ishga tushirish (Mac terminalida, ~/Desktop/DarmonGo/app papkasida, emulyator yoqilgan):
//   flutter test integration_test/purchase_test.dart -d emulator-5554
// Har bir test toza holatdan: mehmon, savat bo‘sh; kirish — yangi tasodifiy raqam, SMS kod 1111 (demo).
// Ekran rasmlari bilan (build/integration_shots/*.png):
//   flutter drive --driver=test_driver/integration_test.dart --target=integration_test/purchase_test.dart -d emulator-5554
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(cleanState);

  testWidgets('1: mehmon → savat → kirish → olib ketish (naqd) → olish kodi', (tester) async {
    final router = await boot(tester);
    await addToCart(tester, router, 1);
    router.go('/cart');
    await waitEnabled(tester, 'cart-go');
    await snap('1_s15');
    await tap(tester, key('cart-go'));
    await login(tester);
    await until(tester, key('chosen-branch'), reveal: true);
    await snap('1_s16');
    await submit(tester);
    await until(tester, key('payment'));
    await tap(tester, key('pay-cash'));
    await submit(tester);
    await until(tester, key('order-accepted'), timeout: 30);
    final code = digits(tester, key('order-code'));
    expect(code, matches(RegExp(r'^\d{4}$')), reason: 'olish kodi — 4 raqam');
    await snap('1_s19');
    await tap(tester, key('track-order'));
    await until(tester, key('order-head'));
    await until(tester, key('track-code'), reveal: true);
    expect(tester.widget<Text>(key('track-code')).data, code, reason: 'S20 — o‘sha olish kodi');
    await snap('1_s20');
  });

  testWidgets('2: yetkazish → manzil va xaritada nuqta → Payme (demo) → kuzatish', (tester) async {
    final router = await boot(tester);
    await addToCart(tester, router, 1);
    router.go('/cart');
    await until(tester, key('cart-fulfillment'));
    await tester.tap(find.descendant(of: key('cart-fulfillment'), matching: find.text(l.checkoutDelivery)));
    await waitEnabled(tester, 'cart-go');
    await tap(tester, key('cart-go'));
    await login(tester);
    await until(tester, key('address-input'), reveal: true);
    await tester.enterText(key('address-input'), 'Amir Temur ko‘chasi, 108');
    await tester.pump(const Duration(milliseconds: 300));
    await reveal(tester, key('address-map'));
    await tester.tap(key('address-map')); // xarita markazi — Toshkent, yetkazish hududida
    await tester.pump(const Duration(seconds: 1));
    expect(key('out-of-zone'), findsNothing);
    await until(tester, key('delivery-info'), reveal: true);
    await snap('2_s17');
    await submit(tester);
    await until(tester, key('pay-payme'));
    expect(tester.widget<InkWell>(key('pay-cash')).onTap, isNull, reason: 'D-54: kuryer — faqat onlayn, naqd nofaol');
    await tap(tester, key('pay-payme'));
    await snap('2_s18');
    await submit(tester);
    await until(tester, key('order-accepted'), timeout: 30);
    await snap('2_s19');
    await tap(tester, key('track-order'));
    await until(tester, key('order-head'));
    await until(tester, find.textContaining('Payme'), reveal: true);
    await snap('2_s20');
  });

  testWidgets('3: Rx — yetkazish taqiqlangan → olib ketish, e-retsept → olish kodi', (tester) async {
    final router = await boot(tester);
    await addToCart(tester, router, 103);
    await addToCart(tester, router, 1);
    router.go('/cart');
    await until(tester, key('cart-fulfillment'));
    await tester.tap(find.descendant(of: key('cart-fulfillment'), matching: find.text(l.checkoutDelivery)));
    await until(tester, key('delivery-blocked'));
    await snap('3_s15_rx');
    await tap(tester, find.text(l.cartPageChoosePickup));
    await waitEnabled(tester, 'cart-go');
    expect(key('delivery-blocked'), findsNothing);
    await tap(tester, key('cart-go'));
    await login(tester);
    await until(tester, key('rx-note'));
    await until(tester, key('chosen-branch'), reveal: true);
    await submit(tester);
    await until(tester, key('erx-block'), reveal: true);
    await tester.enterText(key('erx-input'), 'DMED-2026-0001');
    await tester.pump(const Duration(milliseconds: 300));
    await tap(tester, key('pay-cash'));
    await snap('3_s18');
    await submit(tester);
    await until(tester, key('order-accepted'), timeout: 30);
    expect(key('rx-reminder'), findsOneWidget);
    expect(digits(tester, key('order-code')), matches(RegExp(r'^\d{4}$')));
    await snap('3_s19');
  });
}
