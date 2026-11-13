// 4-bosqich integratsiya testlari (APP_TZ §14, «Integratsiya 4–6»): Android emulyator + lokal backend (docker compose up db api).
// Ishga tushirish (Mac terminalida, ~/Desktop/DarmonGo/app papkasida, emulyator yoqilgan):
//   flutter test integration_test/cabinet_test.dart -d emulator-5554
// Ekran rasmlari bilan (build/integration_shots/*.png):
//   flutter drive --driver=test_driver/integration_test.dart --target=integration_test/cabinet_test.dart -d emulator-5554
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:darmongo/core/session.dart';
import 'package:darmongo/core/locale.dart';
import 'package:darmongo/features/branch/branch_state.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUp(cleanState);

  testWidgets('4: kabinet — S23 → S24 → M7 bekor qilish, «Bekor qilingan» tabida', (tester) async {
    final router = await boot(tester);
    await loginFromProfile(tester, router);
    await snap('4_i04');
    // Demo simulyator buyurtmani 3 soniyada «Yig‘ilmoqda» ga o‘tkazadi — bekor qilish uchun `auto_demo: false` (faqat admin boshqaradi).
    final api = containerOf(tester).read(apiProvider);
    final order = await api.post('/orders', body: {
      'items': [
        {'product_id': 1, 'mode': 'pack', 'qty': 1},
      ],
      'fulfillment': 'pickup',
      'branch_id': 1,
      'payment_method': 'cash',
      'auto_demo': false,
    }, headers: {
      'Idempotency-Key': 'it-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 30)}',
    }) as Map<String, dynamic>;
    final id = order['id'] as int;
    expect(order['status'], 'confirmed');

    await tap(tester, find.text(l.accountOrders));
    await until(tester, key('order-card-$id'), timeout: 30);
    await snap('4_s23');
    await tap(tester, find.descendant(of: key('order-card-$id'), matching: key('card-details')));
    await until(tester, key('detail-code'), reveal: true);
    await snap('4_s24');
    await tap(tester, key('cancel-open'));
    await until(tester, key('cancel-confirm'));
    await snap('4_m7');
    await tester.tap(key('cancel-confirm'));
    await untilGone(tester, key('cancel-open'), timeout: 30);
    await until(tester, find.descendant(of: key('order-status'), matching: find.text(l.orderStatusCancelled)), reveal: true);
    final fresh = await api.get('/orders/$id') as Map<String, dynamic>;
    expect(fresh['status'], 'cancelled', reason: 'backend — bekor qilingan');
    await snap('4_s24_cancelled');

    router.go('/profile/orders');
    await until(tester, key('tab-cancelled'));
    await tester.tap(key('tab-cancelled'));
    await until(tester, key('order-card-$id'), timeout: 30);
    await snap('4_s23_cancelled');
  });

  testWidgets('5: til — S27c da rus tili: ilova matnlari va profil (PATCH /me), qaytib o‘zbek', (tester) async {
    final router = await boot(tester);
    await loginFromProfile(tester, router);
    await tap(tester, find.text(l.accountSettings));
    await until(tester, key('settings-lang'));
    await tester.tap(find.descendant(of: key('settings-lang'), matching: find.text(l.langRuFull)));
    await until(tester, find.text('Настройки'), timeout: 30);
    expect(find.text('Каталог'), findsWidgets, reason: 'pastki menyu — rus tilida');
    final api = containerOf(tester).read(apiProvider);
    expect((await api.get('/me') as Map<String, dynamic>)['lang'], 'ru', reason: 'profil tili saqlandi (SMS ham shu tilda)');
    await snap('5_s27c_ru');

    router.go('/catalog');
    await until(tester, find.text('Бренды'), reveal: true, timeout: 30); // S02 — ma’lumotnomalar bo‘limi rus tilida
    await snap('5_s02_ru');

    router.go('/profile/settings');
    await until(tester, key('settings-lang'));
    await tester.tap(find.descendant(of: key('settings-lang'), matching: find.text(l.langUzFull)));
    await until(tester, find.text(l.accountSettings), timeout: 30);
    expect(containerOf(tester).read(localeProvider).languageCode, 'uz');
    expect((await api.get('/me') as Map<String, dynamic>)['lang'], 'uz');
  });

  testWidgets('6: S28 → S29 «Shu filialni tanlash» → S13 dagi mavjudlik matni shu filial bo‘yicha', (tester) async {
    final router = await boot(tester);
    for (final (id, place) in [(3, 'Mirzo Ulug‘bek'), (5, 'Ko‘kcha')]) {
      router.go('/profile/pharmacies');
      await until(tester, key('s28'), timeout: 30);
      await tap(tester, key('branch-row-$id'));
      await until(tester, key('branch-choose'), reveal: true, timeout: 30);
      await tap(tester, key('branch-choose'));
      await until(tester, find.text(l.branchesChosen));
      expect(containerOf(tester).read(branchProvider)?.id, id);
      await snap('6_s29_$id');

      router.go('/product/1');
      final stock = find.descendant(of: key('product-1'), matching: key('pdp-branch-stock'));
      await until(tester, stock, reveal: true, timeout: 30);
      final texts = find.descendant(of: stock, matching: find.byType(Text)).evaluate().map((e) => (e.widget as Text).data ?? '').join(' ');
      expect(texts, contains(place), reason: 'S13: «$place filialida bor/yo‘q»');
      await snap('6_s13_$id');
    }
  });
}
