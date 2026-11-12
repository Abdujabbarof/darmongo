import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:darmongo/core/geo.dart';
import 'package:darmongo/core/widgets/ui.dart';

import 'helpers.dart';

void main() {
  testWidgets('I01 → bosh sahifa: standart filial DG-01, «Filialni tanlang» (D-60)', (tester) async {
    setPhone(tester);
    await pumpApp(tester);
    expect(find.text('Filialni tanlang'), findsOneWidget);
    expect(find.text('Bosh sahifa'), findsWidgets); // tab
  });

  testWidgets('I06: ochilishda aloqa yo‘q → «Qayta urinish» → ilova ochiladi', (tester) async {
    setPhone(tester);
    final api = FakeApi(offline: true);
    await pumpApp(tester, env: TestEnv(api: api));
    expect(find.text('Internet aloqasi yo‘q'), findsOneWidget);
    api.offline = false;
    await tester.tap(find.text('Qayta urinish'));
    await settle(tester);
    expect(find.text('Filialni tanlang'), findsOneWidget);
  });

  testWidgets('M2: filial tanlanadi va saqlanadi; panel yangilanadi', (tester) async {
    setPhone(tester);
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('branch-pill')));
    await settle(tester);
    expect(find.text('Buyurtmani qayerdan olasiz?'), findsOneWidget);
    await tester.tap(find.text('Yunusobod 19-mavze'));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('branch-select')));
    await settle(tester);
    expect(find.text('Yunusobod 19-mavze, 24/7'), findsOneWidget);
    expect(find.text('Filialni tanlang'), findsNothing);
  });

  testWidgets('M2: joylashuv aniqlansa eng yaqin filial belgilanadi va masofa chiqadi', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: TestEnv(geo: FakeGeo(const GeoOk(41.33, 69.28))));
    await tester.tap(find.byKey(const ValueKey('branch-pill')));
    await settle(tester);
    await tester.tap(find.text('Joylashuvimni aniqlash'));
    await settle(tester);
    expect(find.textContaining('km'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('branch-select')));
    await settle(tester);
    expect(find.text('Filialni tanlang'), findsNothing);
  });

  testWidgets('I08: ruxsat rad etilsa — «Sozlamalarni ochish», ro‘yxatdan tanlash ishlaydi', (tester) async {
    setPhone(tester);
    final geo = FakeGeo(const GeoFail(GeoFailReason.denied));
    await pumpApp(tester, env: TestEnv(geo: geo));
    await tester.tap(find.byKey(const ValueKey('branch-pill')));
    await settle(tester);
    await tester.tap(find.text('Joylashuvimni aniqlash'));
    await settle(tester);
    expect(find.text('Joylashuvga ruxsat berilmagan'), findsOneWidget);
    await tester.tap(find.text('Sozlamalarni ochish'));
    expect(geo.settingsOpened, 1);
    expect(find.byKey(const ValueKey('branch-list')), findsOneWidget);
  });

  testWidgets('M2 yetkazish: xaritada nuqta → hududda → filial yetkazish rejimida', (tester) async {
    setPhone(tester);
    await pumpApp(tester, env: TestEnv(geo: FakeGeo(const GeoOk(41.33, 69.28))));
    await tester.tap(find.byKey(const ValueKey('branch-pill')));
    await settle(tester);
    await tester.tap(find.text('Yetkazib berish').last);
    await settle(tester);
    await tester.tap(find.text('Joylashuvimni aniqlash'));
    await settle(tester);
    expect(find.text('Yetkazib beramiz'), findsOneWidget);
    await tester.tap(find.text('Tanlash'));
    await settle(tester);
    expect(find.text('Yetkazish: Bodomzor'), findsOneWidget);
  });

  testWidgets('Til: uz → ru, matnlar almashadi', (tester) async {
    setPhone(tester);
    await pumpApp(tester);
    await tester.tap(find.text('Profil').last);
    await settle(tester);
    expect(find.text('Kirish yoki ro‘yxatdan o‘tish'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lang-row')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('lang-ru')));
    await settle(tester);
    expect(find.text('Вход или регистрация'), findsOneWidget);
    expect(find.text('Профиль'), findsWidgets);
  });

  // Har holat alohida test: bitta test ichida ProviderScope qayta yaratilmaydi (til saqlanib qoladi).
  for (final (w, lang, value) in [(390.0, 'uz', 'O‘zbekcha'), (320.0, 'ru', 'Русский')]) {
    testWidgets('I04b ${w.toInt()} $lang: menyu qatorlarida strelka bir chiziqda, qiymat strelka yonida', (tester) async {
      setPhone(tester, width: w, height: 844);
      await pumpApp(tester, initial: '/profile', locale: Locale(lang));
      // const DGIcon’lar bitta nusxa — joyni har bir elementning o‘z RenderBox’idan olamiz.
      final chevrons = find.byWidgetPredicate((x) => x is DGIcon && x.name == 'chev-r').evaluate().map((e) => e.renderObject! as RenderBox).toList();
      expect(chevrons.length, 5);
      final rights = chevrons.map((b) => b.localToGlobal(Offset(b.size.width, 0)).dx.roundToDouble()).toSet();
      expect(rights.length, 1, reason: 'strelkalar bir xil x da: $rights');
      final chevLeft = chevrons.last.localToGlobal(Offset.zero).dx;
      expect(chevLeft - tester.getTopRight(find.text(value)).dx, moreOrLessEquals(8, epsilon: 0.5));
      expect(chevLeft - tester.getTopRight(find.text('24/7')).dx, moreOrLessEquals(8, epsilon: 0.5));
    });
  }

  testWidgets('I05 → S37: ro‘yxat GET /pages dan, sahifa bo‘limlari va sotuvchi', (tester) async {
    setPhone(tester);
    await pumpApp(tester, initial: '/profile/help');
    expect(find.text('Ommaviy oferta'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Kontaktlar'), 300, scrollable: find.byType(Scrollable).hitTestable().first);
    expect(find.text('Kontaktlar'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ommaviy oferta'), -300, scrollable: find.byType(Scrollable).hitTestable().first);
    await tester.tap(find.text('Ommaviy oferta'));
    await settle(tester);
    expect(find.text('Mundarija'), findsOneWidget);
    expect(find.text('1. Umumiy qoidalar'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Sotuvchi'), 300, scrollable: find.byType(Scrollable).hitTestable().first);
    expect(find.text('Sotuvchi'), findsOneWidget);
  });

  testWidgets('S38: forma tekshiruvi va yuborish (POST /feedback)', (tester) async {
    setPhone(tester);
    final api = FakeApi();
    await pumpApp(tester, env: TestEnv(api: api), initial: '/profile/contacts');
    expect(find.text('+998 71 200-00-00'), findsOneWidget);
    final submit = find.byKey(const ValueKey('contact-submit'));
    await tester.ensureVisible(submit);
    await settle(tester);
    await tester.tap(submit);
    await settle(tester);
    expect(find.text('Ismingizni kiriting'), findsOneWidget);
    expect(find.text('Davom etish uchun rozilik kerak'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Ismingiz'), 'Umar');
    await tester.enterText(find.widgetWithText(TextField, '90 123-45-67'), '901234567');
    await tester.enterText(find.widgetWithText(TextField, 'Xabaringiz'), 'Savol bor edi');
    await tester.tap(find.bySemanticsLabel('Mavzu: Buyurtma, dori sifati, yetkazib berish…'));
    await settle(tester);
    await tester.tap(find.text('Dori sifati'));
    await settle(tester);
    await tester.ensureVisible(find.text('Shaxsiy ma’lumotlarimni qayta ishlashga roziman'));
    await settle(tester);
    await tester.tap(find.text('Shaxsiy ma’lumotlarimni qayta ishlashga roziman'));
    await tester.ensureVisible(submit);
    await settle(tester);
    await tester.tap(submit);
    await settle(tester);
    expect(find.text('Murojaatingiz qabul qilindi'), findsOneWidget);
    final sent = api.requests.where((r) => r.path.endsWith('/feedback')).single;
    expect((sent.data as Map)['phone'], '+998901234567');
    expect((sent.data as Map)['topic'], 'quality');
  });

  testWidgets('Token: GET /me 401 → token o‘chiriladi, mehmon profili', (tester) async {
    setPhone(tester);
    final api = FakeApi(extra: {'GET /me': (401, '{"error":"unauthorized"}')});
    await pumpApp(tester, env: TestEnv(api: api, token: 'eski'), initial: '/profile');
    expect(find.text('Kirish yoki ro‘yxatdan o‘tish'), findsOneWidget);
    final me = api.requests.firstWhere((r) => r.path.endsWith('/me'));
    expect(me.headers['Authorization'], 'Bearer eski');
  });
}
