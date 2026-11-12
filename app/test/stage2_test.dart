import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:darmongo/core/storage/storage.dart';
import 'package:darmongo/features/cart/cart.dart';
import 'package:darmongo/features/catalog/nav.dart';
import 'package:darmongo/features/catalog/query.dart';

import 'helpers.dart';

/// Sahifaning vertikal aylanuvchi qismi (gorizontal chiplar qatoridan farqli).
final _v = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);

/// Element qurilguncha pastga aylantiradi, birinchisini ekran o‘rtasiga olib keladi va kadrni chizadi:
/// `scrollUntilVisible` kadr chizmaydi — usiz bosish eski joyga (masalan, pastki tab paneliga) tushadi.
/// [f] — `.first` siz (bo‘sh finder’da `.first` xato beradi).
Future<void> reveal(WidgetTester tester, Finder f) async {
  for (var i = 0; i < 50 && f.evaluate().isEmpty; i++) {
    await tester.drag(_v.first, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 50));
  }
  await Scrollable.ensureVisible(f.evaluate().first, alignment: 0.5);
  await tester.pumpAndSettle();
}

/// 2-bosqich (katalog): sayt mantig‘i bilan bir xil — so‘rovlar, filtrlar, savat, oqimlar.
void main() {
  group('so‘rovlar (sayt apiProductQuery)', () {
    test('kontekst + filtrlar + filial + saralash', () {
      const f = Filters(inBranch: true, delivery: true, rx: 'otc', partial: true, tag: ['fever'], form: ['tabletka', 'sirop'], priceMin: 1000, priceMax: 50000);
      final q = productQuery({'category': 'pain'}, f, sort: Sort.priceAsc, branchId: 3);
      expect(q, {
        'category': 'pain',
        'branch_id': 3,
        'in_branch': 'true',
        'delivery': 'true',
        'rx': 'otc',
        'partial': 'true',
        'tag': 'fever',
        'form': 'tabletka,sirop',
        'price_min': 1000,
        'price_max': 50000,
        'sort': 'price_asc',
        'limit': 24,
      });
    });

    test('filial yo‘q — in_branch yozilmaydi; popular/relevance — sort yozilmaydi; omit va facets', () {
      const f = Filters(inBranch: true, rx: 'rx', brand: ['Bayer'], priceMin: 5);
      expect(productQuery({'q': 'para'}, f, sort: Sort.relevance, limit: 1, facets: false, omit: 'rx'),
          {'q': 'para', 'brand': 'Bayer', 'price_min': 5, 'limit': 1, 'facets': 'false'});
      expect(productQuery({}, f, omit: 'price', offset: 48), {'rx': 'rx', 'brand': 'Bayer', 'limit': 24, 'offset': 48});
    });

    test('kontekstdagi guruh foydalanuvchi filtri bilan qo‘shilmaydi (teglardan tashqari)', () {
      const f = Filters(brand: ['X'], tag: ['pain'], form: ['gel']);
      expect(productQuery({'brand': 'Nurofen', 'form': 'tabletka'}, f), {'brand': 'Nurofen', 'form': 'tabletka', 'tag': 'pain', 'limit': 24});
    });

    test('Filters.fromQuery (sayt parseFilters) va son', () {
      final f = Filters.fromQuery({'brand': 'Nurofen, Panadol', 'form': 'sirop', 'rx': 'x', 'in_branch': '1', 'price_max': '9000', 'price_min': '-5'});
      expect(f.brand, ['Nurofen', 'Panadol']);
      expect(f.form, ['sirop']);
      expect(f.rx, '');
      expect(f.inBranch, isTrue);
      expect(f.priceMin, isNull);
      expect(f.priceMax, 9000);
      expect(f.count, 5);
      expect(Filters.fromQuery(const {}), Filters.empty);
    });

    test('nomlar: tuman, shakl va mamlakat (ru), modda', () {
      expect(branchDistrict('DarmonGo — Yunusobod (DG-01)'), 'Yunusobod');
      expect(formLabel('tabletka', 'ru'), 'Таблетки');
      expect(formLabel('tabletka', 'uz'), 'Tabletka');
      expect(formLabel('yangi shakl', 'ru'), 'Yangi shakl');
      expect(countryLabel('Germaniya', 'ru'), 'Германия');
      expect(substanceLabel('paracetamol'), 'Paracetamol');
      expect(lettersOf(['ATS', 'Akvamaris', 'nurofen']), {'A', 'N'});
    });

    test('banner havolasi (sayt bannerHref)', () {
      expect(bannerLocation('category', 'cold'), '/c/cold');
      expect(bannerLocation('page', 'delivery'), '/page/delivery');
      expect(bannerLocation('collection', 'price_drops'), '/discounts');
      expect(bannerLocation('collection', 'partial'), '/collection/partial');
    });
  });

  group('savat (sayt cart.ts)', () {
    test('qo‘shish miqdorni jamlaydi, dg_cart’da saqlanadi, buzilgan yozuvlar tashlanadi', () async {
      SharedPreferences.setMockInitialValues({
        'dg_cart': jsonEncode([
          {'product_id': 5, 'mode': 'pack', 'qty': 2},
          {'product_id': 'x', 'mode': 'pack', 'qty': 1},
          {'product_id': 6, 'mode': 'box', 'qty': 1},
        ]),
      });
      final sp = await SharedPreferences.getInstance();
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(sp)]);
      addTearDown(c.dispose);
      expect(c.read(cartProvider).map((x) => x.productId), [5]);
      c.read(cartProvider.notifier).add(5);
      c.read(cartProvider.notifier).add(7, mode: CartMode.unit, qty: 3);
      expect(c.read(cartCountProvider), 2);
      expect(jsonDecode(sp.getString('dg_cart')!), [
        {'product_id': 5, 'mode': 'pack', 'qty': 3, 'selected': true},
        {'product_id': 7, 'mode': 'unit', 'qty': 3, 'selected': true},
      ]);
      c.read(cartProvider.notifier).setQty(7, CartMode.unit, 500);
      expect(c.read(cartProvider).last.qty, 99);
    });
  });

  group('oqimlar', () {
    testWidgets('S01: tezkor chiplar, banner, afzalliklar, «Maxsus toifalar» tablari va brendlar', (tester) async {
      setPhone(tester);
      await pumpApp(tester);
      expect(find.text('Chegirmalar'), findsOneWidget);
      expect(find.text('Bepul yetkazish'), findsOneWidget);
      expect(find.text('Og‘riq va isitma'), findsOneWidget); // GET /categories → dori bo‘limlari
      expect(find.text('Shamollash mavsumi'), findsOneWidget); // hero banner
      expect(find.text('Yetkazish bepul'), findsOneWidget);
      expect(find.text('Akvamaris bebi tomchilari 10 ml'), findsOneWidget); // Xitlar
      await reveal(tester, find.text('Yangi'));
      await tester.tap(find.text('Yangi').first);
      await settle(tester);
      expect(find.text('Analgin 500 mg №10'), findsOneWidget);
      expect(find.text('Akvamaris bebi tomchilari 10 ml'), findsNothing);
      await tester.scrollUntilVisible(find.text('Mashhur brendlar'), 300, scrollable: _v.first);
      expect(find.text('Nurofen'), findsOneWidget);
      // S05 (alifbo) ilovada yo‘q; D-56 bo‘limlari — yo‘q
      expect(find.text('Dorilar alifbo bo‘yicha'), findsNothing);
      expect(find.text('Maqolalar'), findsNothing);
      expect(find.text('Aksiyalar'), findsNothing);
    });

    testWidgets('«Savatga» → tab nishoni 1, M5 xabari, «Savatni ochish» → savat tabi', (tester) async {
      setPhone(tester);
      await pumpApp(tester);
      await reveal(tester, find.text('Savatga'));
      await tester.tap(find.text('Savatga').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Akvamaris bebi tomchilari 10 ml savatga qo‘shildi'), findsOneWidget);
      expect(find.text('1'), findsWidgets);
      await tester.tap(find.text('Savatni ochish'));
      await settle(tester);
      expect(routerOf(tester).state.uri.path, '/cart');
      final sp = await SharedPreferences.getInstance();
      expect(jsonDecode(sp.getString('dg_cart')!), [
        {'product_id': 94, 'mode': 'pack', 'qty': 1, 'selected': true},
      ]);
    });

    testWidgets('mehmon yurakni bossa — kirish sahifasi', (tester) async {
      setPhone(tester);
      await pumpApp(tester);
      await reveal(tester, find.bySemanticsLabel('Sevimlilarga qo‘shish'));
      await tester.tap(find.bySemanticsLabel('Sevimlilarga qo‘shish').first);
      await settle(tester);
      expect(routerOf(tester).state.uri.path, '/login');
    });

    testWidgets('kirgan mijoz: yurak → PUT /me/favorites/{id} (optimistik)', (tester) async {
      setPhone(tester);
      final env = TestEnv(token: 'tok');
      env.api.extra['GET /me'] = {'id': 1, 'phone': '+998901234567', 'name': 'Test', 'lang': 'uz', 'profile_complete': true, 'counts': <String, int>{}};
      await pumpApp(tester, env: env);
      await reveal(tester, find.bySemanticsLabel('Sevimlilarga qo‘shish'));
      await tester.tap(find.bySemanticsLabel('Sevimlilarga qo‘shish').first);
      await settle(tester);
      expect(env.api.requests.where((r) => r.method == 'PUT' && r.path.contains('/me/favorites/')), hasLength(1));
      expect(find.bySemanticsLabel('Sevimlilardan olib tashlash'), findsWidgets);
    });

    testWidgets('S02 akkordeon → S03: sarlavha, son, chiplar, kartalar, mavjudlik (W-10)', (tester) async {
      setPhone(tester);
      await pumpApp(tester, initial: '/catalog');
      expect(find.text('11 ta bo‘lim'), findsOneWidget);
      await tester.tap(find.text('Dori vositalari'));
      await settle(tester);
      expect(find.text('Bo‘limdagi barcha mahsulotlar'), findsOneWidget);
      await tester.tap(find.text('Og‘riq va isitma'));
      await settle(tester);
      expect(routerOf(tester).state.uri.path, '/catalog/c/pain');
      expect(find.text('18 ta mahsulot'), findsOneWidget);
      expect(find.text('Isitma'), findsOneWidget); // simptom teglari — chip
      expect(find.text('Diklofenak gel 1% 40 g'), findsOneWidget);
      expect(find.text('Filtrlar'), findsOneWidget);
      expect(find.text('Mashhurlari'), findsOneWidget);
      // Standart DG-01 (tanlanmagan) — mavjudlik shu filial bo‘yicha
      expect(find.text('Yunusobodda bor'), findsWidgets);
      await reveal(tester, find.text('Retsept bilan, filialda'));
      expect(find.text('Retsept bilan, filialda'), findsWidgets);
    });

    testWidgets('M6: qoralama → «Ko‘rsatish — N ta» → so‘rovda rx=otc, «Filtrlar» yonida 1', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/c/pain');
      await tester.tap(find.byKey(const ValueKey('filters-open')));
      await settle(tester);
      expect(find.byKey(const ValueKey('filter-sheet')), findsOneWidget);
      expect(find.text('Ko‘rsatish — 18 ta'), findsOneWidget);
      // katak yonida son ham bor («Retseptsiz  12») — Text.rich
      await tester.tap(find.descendant(of: find.byKey(const ValueKey('filter-panel')), matching: find.textContaining('Retseptsiz')));
      await tester.pump(const Duration(milliseconds: 350));
      await settle(tester);
      expect(env.api.requests.where((r) => r.uri.queryParameters['facets'] == 'false' && r.uri.queryParameters['rx'] == 'otc'), isNotEmpty);
      expect(find.text('Ko‘rsatish — 18 ta'), findsOneWidget); // fixture — preview ham 18
      await tester.tap(find.byKey(const ValueKey('filters-apply')));
      await settle(tester);
      expect(find.byKey(const ValueKey('filter-sheet')), findsNothing);
      final main = env.api.requests.lastWhere((r) => r.path.endsWith('/products') && r.uri.queryParameters['limit'] == '24');
      expect(main.uri.queryParameters['rx'], 'otc');
      expect(main.uri.queryParameters['branch_id'], '1');
      // disjunktiv facet: rx guruhisiz alohida so‘rov
      expect(env.api.requests.where((r) => r.uri.queryParameters['limit'] == '1' && !r.uri.queryParameters.containsKey('rx')), isNotEmpty);
      expect(find.bySemanticsLabel('Filtrlar, 1'), findsOneWidget);
    });

    testWidgets('saralash varag‘i → «Avval arzonlari» → sort=price_asc', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/c/pain');
      await tester.tap(find.byKey(const ValueKey('sort-open')));
      await settle(tester);
      await tester.tap(find.text('Avval arzonlari'));
      await settle(tester);
      expect(env.api.requests.where((r) => r.uri.queryParameters['limit'] == '24' && r.uri.queryParameters['sort'] == 'price_asc'), hasLength(1));
      expect(find.text('Arzonlari'), findsOneWidget);
    });

    testWidgets('«Yana 24 ta ko‘rsatish» → offset=24, kartalar qo‘shiladi', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/c/medicines');
      expect(find.text('90 ta mahsulot'), findsOneWidget);
      // ota toifa: bolalari chip bo‘lib chiqadi
      expect(find.text('Og‘riq va isitma'), findsOneWidget);
      await reveal(tester, find.byKey(const ValueKey('load-more')));
      expect(find.text('Yana 24 ta ko‘rsatish'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('load-more')));
      await settle(tester);
      final more = env.api.requests.where((r) => r.uri.queryParameters['offset'] == '24');
      expect(more, hasLength(1));
      expect(more.first.uri.queryParameters['facets'], 'false');
      await reveal(tester, find.byKey(const ValueKey('load-more'))); // tugma yangi kartalar ostiga tushdi
      expect(find.text('Yana 24 ta ko‘rsatish'), findsOneWidget); // 48 / 90 — hali bor
    });

    testWidgets('S04: maydon → tavsiyalar (250 ms) → natijalar, tablar va modda kartasi (W-12)', (tester) async {
      setPhone(tester);
      await pumpApp(tester);
      await tester.tap(find.text('Dori yoki modda nomi'));
      await settle(tester);
      expect(routerOf(tester).state.uri.path, '/search');
      expect(find.text('Nimani qidiramiz?'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('search-input')), 'p');
      await settle(tester);
      expect(find.text('Kamida 2 ta belgi kiriting'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('search-input')), 'para');
      await tester.pump(const Duration(milliseconds: 300));
      await settle(tester);
      expect(find.text('Paratsetamol 500 mg №20'), findsOneWidget);
      expect(find.text('Barcha natijalar · 11'), findsOneWidget);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await settle(tester);
      expect(find.text('«para» bo‘yicha'), findsOneWidget);
      expect(find.text('16 ta natija'), findsOneWidget); // 11 + 5 + 0
      expect(find.text('Ta’sir qiluvchi modda: Paracetamol'), findsOneWidget);
      await tester.tap(find.textContaining('Moddalar'));
      await settle(tester);
      expect(find.text('Ibuprofen+paracetamol'), findsOneWidget);
      await tester.tap(find.textContaining('Brendlar'));
      await settle(tester);
      expect(find.text('«para» bo‘yicha hech narsa topilmadi'), findsOneWidget);
    });

    testWidgets('S06: mashhur brendlar, alifbo (bo‘sh harflar o‘chiq), harf → letter=, brend sahifasi S07', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/brands');
      expect(find.text('37 ta brend'), findsOneWidget);
      expect(find.text('Mashhur brendlar'), findsOneWidget);
      await reveal(tester, find.text('N'));
      await tester.tap(find.text('N'));
      await settle(tester);
      expect(env.api.requests.where((r) => r.path.endsWith('/brands') && r.uri.queryParameters['letter'] == 'N'), hasLength(1));
      expect(find.text('«N» harfi'), findsOneWidget);
      expect(find.text('Mashhur brendlar'), findsNothing);
    });

    testWidgets('S07: ma’lumot kartasi, toifa chiplari ?brand=, brend filtri yashirin', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/brands/Nurofen');
      expect(find.text('Nurofen — Buyuk Britaniya'), findsOneWidget);
      expect(find.textContaining('Shakllari: suspenziya, tabletka. DarmonGo’da 2 ta mahsulot, 25\u00a0000\u00a0so‘m – 45\u00a0000\u00a0so‘m'), findsOneWidget);
      expect(env.api.requests.where((r) => r.path.endsWith('/products') && r.uri.queryParameters['brand'] == 'Nurofen'), isNotEmpty);
      await tester.tap(find.text('Og‘riq va isitma'));
      await settle(tester);
      expect(routerOf(tester).state.uri.toString(), '/c/pain?brand=Nurofen');
      expect(env.api.requests.where((r) => r.uri.queryParameters['category'] == 'pain' && r.uri.queryParameters['brand'] == 'Nurofen'), isNotEmpty);
    });

    testWidgets('S12: modda — arzonidan qimmatiga (sort=price_asc), shakl chiplari', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/substances/paracetamol');
      expect(find.text('Ta’sir qiluvchi modda: Paracetamol'), findsOneWidget);
      expect(env.api.requests.where((r) => r.uri.queryParameters['inn'] == 'paracetamol' && r.uri.queryParameters['sort'] == 'price_asc'), isNotEmpty);
      expect(find.text('Arzonlari'), findsOneWidget);
    });

    testWidgets('S32 va S10 + shakl sahifasi', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      await pumpApp(tester, env: env, initial: '/discounts');
      expect(find.text('Chegirmalar'), findsWidgets);
      expect(env.api.requests.where((r) => r.uri.queryParameters['collection'] == 'price_drops'), isNotEmpty);
      await pumpApp(tester, env: env, initial: '/forms');
      expect(find.text('18 ta shakl'), findsOneWidget);
      await reveal(tester, find.text('Tabletka')); // alifbo tartibida — pastda
      await tester.tap(find.text('Tabletka'));
      await settle(tester);
      expect(env.api.requests.where((r) => r.uri.queryParameters['form'] == 'tabletka'), isNotEmpty);
    });

    testWidgets('noma’lum toifa va brend — «Topilmadi»', (tester) async {
      setPhone(tester);
      await pumpApp(tester, initial: '/c/yoq-toifa');
      expect(find.text('Topilmadi'), findsOneWidget);
      await pumpApp(tester, initial: '/brands/Yoqbrend');
      expect(find.text('Topilmadi'), findsOneWidget);
    });

    testWidgets('server xatosi — xato holati, «Qayta urinish» bilan qayta yuklanadi', (tester) async {
      setPhone(tester);
      final env = TestEnv();
      env.api.extra['GET /products'] = (500, '{"error":"internal_error"}');
      await pumpApp(tester, env: env, initial: '/c/pain');
      expect(find.text('Aloqa uzildi'), findsOneWidget);
      env.api.extra.remove('GET /products');
      await tester.tap(find.text('Qayta urinish'));
      await settle(tester);
      expect(find.text('18 ta mahsulot'), findsOneWidget);
    });
  });
}
