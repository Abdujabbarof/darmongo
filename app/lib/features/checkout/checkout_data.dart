// Xarid yo‘li ma’lumotlari — sayt porti: `web/lib/checkout.ts` (qoralama), `web/lib/quote.ts` (savat narxi),
// `components/checkout/useCheckout.ts`, `CheckoutMethod.tsx` (filial tanlovi), `CheckoutPayment.tsx` (S18 so‘rovi).
// Narx va jami — faqat `POST /checkout/quote` dan (WEB_TZ §3); savatda faqat mahsulot, rejim va miqdor.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/api/api_client.dart';
import '../../core/api/models.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../branch/branch_state.dart';
import '../cart/cart.dart';
import '../catalog/catalog_data.dart';
import '../catalog/models.dart';
import 'models.dart';

typedef Coords = ({double lat, double lng});

/// Rasmiylashtirish qoralamasi (S16–S18). Saytda — sessionStorage; ilovada — xotirada: orqaga qaytilganda yo‘qolmaydi,
/// ilova yopilganda o‘chadi. `null` — qoralama hali yo‘q (savatda olish usuli sayt filiali rejimidan olinadi).
class CheckoutDraft {
  const CheckoutDraft({
    this.fulfillment = Fulfillment.pickup,
    this.branchId,
    this.address,
    this.lat,
    this.lng,
    this.addressId,
    this.apartment,
    this.entrance,
    this.floor,
    this.intercom,
    this.courierComment,
    this.otherRecipient = false,
    this.recipientName,
    this.recipientPhone,
    this.paymentMethod,
    this.erxId,
    this.idempotencyKey,
  });

  final Fulfillment fulfillment;
  final int? branchId;
  final String? address;
  final double? lat;
  final double? lng;
  final int? addressId;
  final String? apartment;
  final String? entrance;
  final String? floor;
  final String? intercom;
  final String? courierComment;

  /// «Buyurtmani boshqa odam oladi».
  final bool otherRecipient;
  final String? recipientName;
  final String? recipientPhone;
  final PaymentMethod? paymentMethod;
  final String? erxId;

  /// `POST /orders` uchun — qayta urinishda o‘sha kalit (buyurtma ikki marta yaratilmaydi).
  final String? idempotencyKey;

  CheckoutDraft copyWith({
    Fulfillment? fulfillment,
    int? branchId,
    String? address,
    double? lat,
    double? lng,
    int? addressId,
    bool clearAddressId = false,
    String? apartment,
    String? entrance,
    String? floor,
    String? intercom,
    String? courierComment,
    bool? otherRecipient,
    String? recipientName,
    String? recipientPhone,
    PaymentMethod? paymentMethod,
    String? erxId,
    String? idempotencyKey,
  }) =>
      CheckoutDraft(
        fulfillment: fulfillment ?? this.fulfillment,
        branchId: branchId ?? this.branchId,
        address: address ?? this.address,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        addressId: clearAddressId ? null : addressId ?? this.addressId,
        apartment: apartment ?? this.apartment,
        entrance: entrance ?? this.entrance,
        floor: floor ?? this.floor,
        intercom: intercom ?? this.intercom,
        courierComment: courierComment ?? this.courierComment,
        otherRecipient: otherRecipient ?? this.otherRecipient,
        recipientName: recipientName ?? this.recipientName,
        recipientPhone: recipientPhone ?? this.recipientPhone,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        erxId: erxId ?? this.erxId,
        idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      );
}

class CheckoutDraftNotifier extends Notifier<CheckoutDraft?> {
  @override
  CheckoutDraft? build() => null;

  CheckoutDraft get current => state ?? const CheckoutDraft();

  void update(CheckoutDraft Function(CheckoutDraft d) f) => state = f(current);

  void clear() => state = null;
}

final checkoutDraftProvider = NotifierProvider<CheckoutDraftNotifier, CheckoutDraft?>(CheckoutDraftNotifier.new);

String newIdempotencyKey() => const Uuid().v4();

/// Telefon: faqat 9 ta raqam (+998 siz) — sayt `phoneDigits`.
String phoneDigits(String v) {
  var d = v.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('998')) d = d.substring(3);
  return d.length > 9 ? d.substring(0, 9) : d;
}

bool isValidPhone(String v) => phoneDigits(v).length == 9;

/// Savat narxi (S15): yakuniy narx faqat backend’dan (sayt `cartQuote`).
class CartQuote {
  const CartQuote(this.quote, {this.estimated = false, this.fallback = false});
  final Quote quote;

  /// Yetkazish manzili hali yo‘q — narx olib ketish bo‘yicha, yetkazish narxi sozlamalardan taxminiy.
  final bool estimated;

  /// Tanlangan filialda hammasi yo‘q — eng yaqin «hammasi bor» filial tanlandi (D-38).
  final bool fallback;
}

/// Olib ketish uchun filial varianti (S16): `missing` — shu filialda yetmaydigan mahsulotlar soni.
class BranchOption {
  const BranchOption(this.branch, this.missing);
  final Branch branch;
  final int missing;
}

class CheckoutRepo {
  CheckoutRepo(this.api);
  final ApiClient api;

  /// Ochiq so‘rov: token eskirgan bo‘lsa (401 — sessiya o‘chiriladi) — tokensiz qayta (sayt `getProductPage`).
  Future<dynamic> _open(Future<dynamic> Function() send) async {
    try {
      return await send();
    } on ApiException catch (e) {
      if (!e.isUnauthorized) rethrow;
      return await send();
    }
  }

  /// `GET /products/{id}?branch_id` — topilmasa null.
  Future<ProductPage?> productPage(int id, int? branchId) async {
    try {
      final r = await _open(() => api.get('/products/$id', query: {'branch_id': ?branchId}));
      return ProductPage.fromJson(r as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.status == 404 || e.status == 400) return null;
      rethrow;
    }
  }

  /// `GET /products/{id}/availability?lat&lng` — koordinata berilsa, masofa bo‘yicha saralangan.
  Future<List<BranchStock>> availability(int id, {double? lat, double? lng}) async {
    final r = await _open(() => api.get('/products/$id/availability', query: {'lat': ?lat, 'lng': ?lng}));
    return ((r as Map<String, dynamic>)['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(BranchStock.fromJson).toList();
  }

  /// Savatdagi mahsulotlar: `GET /products?ids=…&limit=200&branch_id` (BE-32).
  Future<Map<int, Product>> products(String ids, int? branchId) async {
    final r = await _open(() => api.get('/products', query: {'ids': ids, 'limit': 200, 'branch_id': ?branchId}));
    final list = ProductList.fromJson(r as Map<String, dynamic>);
    return {for (final p in list.items) p.id: p};
  }

  /// `GET /products?sort=popular&limit=10` — savatdagi «Siz uchun».
  Future<List<Product>> popular(int? branchId) async {
    final r = await _open(() => api.get('/products', query: {'sort': 'popular', 'limit': 10, 'branch_id': ?branchId}));
    return ProductList.fromJson(r as Map<String, dynamic>).items;
  }

  Future<Quote> quote(Map<String, Object?> body) async =>
      Quote.fromJson(await _open(() => api.post('/checkout/quote', body: body)) as Map<String, dynamic>);

  /// - yetkazish + manzil koordinatasi → yetkazish narxi;
  /// - yetkazish, manzil yo‘q → olib ketish narxi (yetkazish narxi taxminiy);
  /// - olib ketish → tanlangan filial; unda hammasi bo‘lmasa — filialsiz (backend eng yaqin «hammasi bor» filialni tanlaydi).
  Future<CartQuote> cartQuote({required List<Object?> items, required Fulfillment fulfillment, int? branchId, Coords? coords}) async {
    Future<Quote> post(Map<String, Object?> extra) => quote({'items': items, ...extra});
    if (fulfillment == Fulfillment.delivery) {
      if (coords != null) return CartQuote(await post({'fulfillment': 'delivery', 'lat': coords.lat, 'lng': coords.lng}));
      return CartQuote(await post({'fulfillment': 'pickup'}), estimated: true);
    }
    if (branchId != null) {
      try {
        return CartQuote(await post({'fulfillment': 'pickup', 'branch_id': branchId}));
      } on ApiException catch (e) {
        if (e.code != 'insufficient_stock') rethrow;
      }
    }
    return CartQuote(await post({'fulfillment': 'pickup'}), fallback: branchId != null);
  }

  /// `POST /orders` + `Idempotency-Key` (qayta urinishda o‘sha kalit).
  Future<Order> createOrder(Map<String, Object?> body, String key) async =>
      Order.fromJson(await api.post('/orders', body: body, headers: {'Idempotency-Key': key}) as Map<String, dynamic>);

  /// `GET /orders/{id}` — faqat o‘z buyurtmasi; topilmasa yoki boshqa mijozniki — null. 401 — yuqoriga (kirish).
  Future<Order?> order(int id) async {
    try {
      return Order.fromJson(await api.get('/orders/$id') as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.status == 400 || e.status == 403 || e.status == 404) return null;
      rethrow;
    }
  }

  /// M7 — `POST /orders/{id}/cancel`.
  Future<Order> cancel(int id) async => Order.fromJson(await api.post('/orders/$id/cancel') as Map<String, dynamic>);

  Future<List<Address>> addresses() async {
    final r = await api.get('/me/addresses') as Map<String, dynamic>;
    return (r['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(Address.fromJson).toList();
  }

  Future<Me> me() async => Me.fromJson(await api.get('/me') as Map<String, dynamic>);
}

final checkoutRepoProvider = Provider<CheckoutRepo>((ref) => CheckoutRepo(ref.watch(apiProvider)));

// ------------------------------------------------------------------ S13, S14

/// S13: `GET /products/{id}?branch_id`; filial yoki kirish holati o‘zgarsa — qayta.
final productPageProvider = FutureProvider.autoDispose.family<ProductPage?, int>((ref, id) {
  ref.watch(loggedInProvider);
  return ref.watch(checkoutRepoProvider).productPage(id, ref.watch(branchIdProvider));
});

typedef AvailabilityKey = ({int id, double? lat, double? lng});

final availabilityProvider =
    FutureProvider.autoDispose.family<List<BranchStock>, AvailabilityKey>((ref, k) => ref.watch(checkoutRepoProvider).availability(k.id, lat: k.lat, lng: k.lng));

// ------------------------------------------------------------------ S15

/// Savatdagi mahsulot id’lari (saralangan) — miqdor o‘zgarganda mahsulotlar qayta so‘ralmaydi.
final cartIdsProvider = Provider<String>((ref) {
  final ids = {for (final x in ref.watch(cartProvider)) x.productId}.toList()..sort();
  return ids.join(',');
});

/// Savatdagi mahsulotlar ma’lumoti (nom, rasm, mavjudlik).
final cartProductsProvider = FutureProvider.autoDispose<Map<int, Product>>((ref) async {
  final ids = ref.watch(cartIdsProvider);
  if (ids.isEmpty) return const {};
  return ref.watch(checkoutRepoProvider).products(ids, ref.watch(branchIdProvider));
});

final popularProvider = FutureProvider.autoDispose<List<Product>>((ref) => ref.watch(checkoutRepoProvider).popular(ref.watch(branchIdProvider)));

/// Buyurtmaga ketadigan qatorlar (JSON) — qiymat bo‘yicha taqqoslanadi: belgilanmagan qator o‘zgarsa narx qayta so‘ralmaydi.
final selectedKeyProvider = Provider<String>((ref) => jsonEncode(quoteItems(selectedLines(ref.watch(cartProvider)))));

/// Savatdagi olish usuli: qoralama bo‘lsa — undan, aks holda sayt filiali rejimi (header’dagi «Olib ketish / Yetkazib berish»).
final cartFulfillmentProvider = Provider<Fulfillment>((ref) {
  final d = ref.watch(checkoutDraftProvider);
  if (d != null) return d.fulfillment;
  return ref.watch(branchProvider.select((b) => b?.mode)) == BranchMode.delivery ? Fulfillment.delivery : Fulfillment.pickup;
});

Coords? _siteCoords(SelectedBranch? b) => b?.mode == BranchMode.delivery && b?.lat != null && b?.lng != null ? (lat: b!.lat!, lng: b.lng!) : null;

/// S15 narxi (sayt `cartQuote`): belgilangan qatorlar, olish usuli, sayt filiali va (yetkazishda) uning manzili.
final cartQuoteProvider = FutureProvider.autoDispose<CartQuote?>((ref) async {
  final key = ref.watch(selectedKeyProvider);
  final f = ref.watch(cartFulfillmentProvider);
  final b = ref.watch(branchProvider);
  if (key == '[]') return null;
  return ref.watch(checkoutRepoProvider).cartQuote(items: jsonDecode(key) as List, fulfillment: f, branchId: b?.id, coords: _siteCoords(b));
});

// ------------------------------------------------------------------ S16, S17

final checkoutFulfillmentProvider = Provider<Fulfillment>((ref) => ref.watch(checkoutDraftProvider.select((d) => d?.fulfillment ?? Fulfillment.pickup)));

/// Yetkazish nuqtasi: qoralamadagi, aks holda sayt filiali «yetkazish» rejimidagi manzil.
final checkoutCoordsProvider = Provider<Coords?>((ref) {
  final d = ref.watch(checkoutDraftProvider);
  if (d?.lat != null && d?.lng != null) return (lat: d!.lat!, lng: d.lng!);
  return _siteCoords(ref.watch(branchProvider));
});

/// Har bir mahsulot bo‘yicha kerakli birliklar (qadoq × units_per_pack + bo‘lib).
final needUnitsProvider = Provider.autoDispose<Map<int, int>>((ref) {
  final map = ref.watch(cartProductsProvider).value;
  final m = <int, int>{};
  for (final x in selectedLines(ref.watch(cartProvider))) {
    final u = x.mode == CartMode.unit ? x.qty : x.qty * (map?[x.productId]?.unitsPerPack ?? 1);
    m[x.productId] = (m[x.productId] ?? 0) + u;
  }
  return m;
});

/// S16: har bir mahsulotning filiallardagi qoldig‘i → faol filiallar; avval hammasi borlari, so‘ng masofa bo‘yicha.
final branchOptionsProvider = Provider.autoDispose<AsyncValue<List<BranchOption>>>((ref) {
  if (ref.watch(checkoutFulfillmentProvider) != Fulfillment.pickup) return const AsyncData([]);
  final c = ref.watch(checkoutCoordsProvider);
  final need = ref.watch(needUnitsProvider);
  if (need.isEmpty) return const AsyncData([]);
  final ids = need.keys.toList();
  final results = [for (final id in ids) ref.watch(availabilityProvider((id: id, lat: c?.lat, lng: c?.lng)))];
  for (final r in results) {
    if (r.hasError && !r.hasValue) return AsyncError(r.error!, r.stackTrace ?? StackTrace.current);
  }
  if (results.any((r) => !r.hasValue)) return const AsyncLoading();
  final by = <int, (Branch, int)>{};
  for (var i = 0; i < ids.length; i++) {
    final n = need[ids[i]] ?? 0;
    for (final s in results[i].value!) {
      final cur = by[s.branch.id] ?? (s.branch, 0);
      by[s.branch.id] = (cur.$1, cur.$2 + (s.availableUnits < n ? 1 : 0));
    }
  }
  final list = [
    for (final v in by.values)
      if (v.$1.isActive) BranchOption(v.$1, v.$2),
  ];
  list.sort((a, b) {
    final m = (a.missing > 0 ? 1 : 0) - (b.missing > 0 ? 1 : 0);
    if (m != 0) return m;
    return (a.branch.distanceKm ?? double.infinity).compareTo(b.branch.distanceKm ?? double.infinity);
  });
  return AsyncData(list);
});

/// Tanlangan filial (S16): qoralamadagi (hammasi bor bo‘lsa) → sayt filiali → birinchi «hammasi bor» (sayt effekti).
final chosenBranchIdProvider = Provider.autoDispose<int?>((ref) {
  final opts = ref.watch(branchOptionsProvider).value ?? const <BranchOption>[];
  bool ok(int? id) => id != null && opts.any((o) => o.branch.id == id && o.missing == 0);
  final d = ref.watch(checkoutDraftProvider.select((d) => d?.branchId));
  if (ok(d)) return d;
  final site = ref.watch(branchIdProvider);
  if (ok(site)) return site;
  return opts.where((o) => o.missing == 0).firstOrNull?.branch.id;
});

/// S16/S17 narxi: olib ketish — tanlangan filial; yetkazish — nuqta (manzil matni o‘zgarsa qayta so‘ralmaydi).
final methodQuoteProvider = FutureProvider.autoDispose<Quote?>((ref) async {
  final key = ref.watch(selectedKeyProvider);
  final f = ref.watch(checkoutFulfillmentProvider);
  final repo = ref.watch(checkoutRepoProvider);
  if (key == '[]') return null;
  final items = jsonDecode(key) as List;
  if (f == Fulfillment.pickup) {
    final id = ref.watch(chosenBranchIdProvider);
    if (id == null) return null;
    return repo.quote({'items': items, 'fulfillment': 'pickup', 'branch_id': id});
  }
  final c = ref.watch(checkoutCoordsProvider);
  ref.watch(checkoutDraftProvider.select((d) => d?.addressId));
  if (c == null) return null;
  return repo.quote({'items': items, 'fulfillment': 'delivery', 'lat': c.lat, 'lng': c.lng, 'address': ref.read(checkoutDraftProvider)?.address ?? ''});
});

/// S17: saqlangan manzillar (faqat yetkazishda so‘raladi).
final addressesProvider = FutureProvider.autoDispose<List<Address>>((ref) => ref.watch(checkoutRepoProvider).addresses());

/// Mijoz (qabul qiluvchi, M4 telefoni): sessiyada bo‘lmasa — `GET /me`.
final meProvider = FutureProvider.autoDispose<Me?>((ref) async {
  final s = ref.watch(sessionProvider);
  if (!s.loggedIn) return null;
  if (s.me != null) return s.me;
  final me = await ref.read(checkoutRepoProvider).me();
  ref.read(sessionProvider.notifier).updateMe(me);
  return me;
});

// ------------------------------------------------------------------ S18

/// S18 so‘rovi (quote va buyurtma uchun): qoralama tayyor bo‘lmasa — null (sayt `ready`).
final payBodyProvider = Provider.autoDispose<String?>((ref) {
  final d = ref.watch(checkoutDraftProvider);
  final key = ref.watch(selectedKeyProvider);
  if (d == null || key == '[]') return null;
  final pickup = d.fulfillment == Fulfillment.pickup;
  if (pickup ? d.branchId == null : d.lat == null || d.lng == null) return null;
  return jsonEncode({
    'items': jsonDecode(key),
    'fulfillment': d.fulfillment.name,
    if (pickup) 'branch_id': d.branchId,
    if (!pickup) ...{
      'lat': d.lat,
      'lng': d.lng,
      'address': (d.address ?? '').trim(),
      'address_id': ?d.addressId,
      'apartment': ?d.apartment,
      'entrance': ?d.entrance,
      'floor': ?d.floor,
      'intercom': ?d.intercom,
      'courier_comment': ?d.courierComment,
    },
    if (d.otherRecipient) ...{
      'recipient_name': (d.recipientName ?? '').trim(),
      'recipient_phone': '+998${phoneDigits(d.recipientPhone ?? '')}',
    },
    'source': 'checkout',
  });
});

final payQuoteProvider = FutureProvider.autoDispose<Quote?>((ref) async {
  final body = ref.watch(payBodyProvider);
  if (body == null) return null;
  return ref.watch(checkoutRepoProvider).quote(jsonDecode(body) as Map<String, Object?>);
});

// ------------------------------------------------------------------ S19, S20

/// `GET /orders/{id}`; M7 dan keyin javob o‘rnatiladi ([set]). S20 har 10 soniyada yangilaydi (invalidate).
class OrderNotifier extends AsyncNotifier<Order?> {
  OrderNotifier(this.id);
  final int id;

  @override
  Future<Order?> build() => ref.watch(checkoutRepoProvider).order(id);

  void set(Order o) => state = AsyncData(o);
}

final orderProvider = AsyncNotifierProvider.autoDispose.family<OrderNotifier, Order?, int>(OrderNotifier.new);

/// Rx mahsulot nomlari (qoralamadagi qatorlardan) — S16 eslatmasi, S15 kartasi.
String rxNames(Iterable<Product> ps, String locale) => ps.map((p) => locale == 'ru' && p.nameRu.isNotEmpty ? p.nameRu : p.name).join(', ');

/// Qabul qiluvchi qatori: «Umar, +998 90 123-45-67».
String recipientLine(CheckoutDraft d, Me? me) => d.otherRecipient
    ? '${d.recipientName ?? ''}, ${formatPhone(d.recipientPhone ?? '')}'
    : me == null
        ? '…'
        : [me.name, formatPhone(me.phone)].where((s) => s.isNotEmpty).join(', ');

/// Rus tilida buyurtma qatorlari nomlari (sayt `orderNames`): `GET /products?ids=…` → id → `name_ru`.
final orderNamesProvider = FutureProvider.autoDispose.family<Map<int, String>, String>((ref, ids) async {
  if (ids.isEmpty) return const {};
  final map = await ref.watch(checkoutRepoProvider).products(ids, null);
  return {for (final p in map.values) p.id: p.nameRu.isNotEmpty ? p.nameRu : p.name};
});

/// Buyurtma qatorlari id’lari (saralangan, vergul bilan) — [orderNamesProvider] kaliti.
String orderItemIds(Order o) => ({for (final x in o.items) x.productId}.toList()..sort()).join(',');
