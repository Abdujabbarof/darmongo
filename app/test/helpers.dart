import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:darmongo/app.dart';
import 'package:darmongo/core/api/api_client.dart';
import 'package:darmongo/core/geo.dart';
import 'package:darmongo/core/routing.dart';
import 'package:darmongo/core/session.dart';
import 'package:darmongo/core/storage/storage.dart';
import 'package:darmongo/features/branch/branch_sheet.dart';
import 'package:darmongo/features/notify/local_notifications.dart';
import 'package:darmongo/features/shell/connectivity.dart';
import 'package:darmongo/router.dart';

/// Lokal backend javoblari (test/fixtures) — `GET /api/v1/...` yo‘li bo‘yicha.
class FakeApi implements HttpClientAdapter {
  FakeApi({this.offline = false, Map<String, Object>? extra}) : extra = extra ?? {};

  bool offline;
  final Map<String, Object> extra;
  final requests = <RequestOptions>[];

  static String fixture(String name) => File('test/fixtures/$name.json').readAsStringSync();

  /// Fixture: oddiy javob yoki xato (`{"status": 422, "body": {...}}` → `(422, body)`).
  static Object fx(String name) {
    final raw = fixture(name);
    final v = jsonDecode(raw);
    if (v is Map && v.length == 2 && v['status'] is int && v['body'] is Map) return (v['status'] as int, jsonEncode(v['body']));
    return raw;
  }

  static bool _exists(String name) => File('test/fixtures/$name.json').existsSync();

  /// So‘rov tanasi (POST/PATCH) — Map.
  static Map<String, dynamic> body(RequestOptions o) {
    final d = o.data;
    if (d is Map<String, dynamic>) return d;
    if (d is String && d.isNotEmpty) return jsonDecode(d) as Map<String, dynamic>;
    return const {};
  }

  /// POST /checkout/quote — tanaga qarab (3-bosqich fixture’lari, lokal backend javoblari).
  static Object _quote(RequestOptions o) {
    final b = body(o);
    final ids = [for (final x in (b['items'] as List? ?? const [])) (x as Map)['product_id']];
    final delivery = b['fulfillment'] == 'delivery';
    if (delivery && ids.contains(103)) return fx('err_rx_delivery');
    if (delivery && ids.contains(99)) return fx('err_cold_delivery');
    if (ids.contains(40)) return fx('err_insufficient');
    if (b['source'] == 'quick') return fx('quote_quick');
    if (delivery) return fx('quote_delivery');
    if (ids.contains(103)) return fx('quote_rx_pickup');
    return fx(b['branch_id'] == null ? 'quote_pickup_auto' : 'quote_pickup');
  }

  /// POST /orders — tanaga qarab.
  static Object _order(RequestOptions o) {
    final b = body(o);
    final ids = [for (final x in (b['items'] as List? ?? const [])) (x as Map)['product_id']];
    if (b['source'] == 'quick') return fx('order_quick');
    if (b['fulfillment'] == 'delivery') return fx('order_delivery');
    if (ids.contains(103)) return fx('order_rx');
    return fx('order_pickup');
  }

  /// GET /products?ids= — so‘ralgan mahsulotlar: products_cart dan, bo‘lmasa `product_<id>` fixture’idan.
  static String _byIds(String raw) {
    final ids = raw.split(',').map(int.tryParse).whereType<int>().toList();
    final base = {for (final x in (jsonDecode(fixture('products_cart')) as Map)['items'] as List) (x as Map)['id']: x};
    final items = [
      for (final id in ids)
        if (base[id] != null) base[id] else if (_exists('product_$id')) (jsonDecode(fixture('product_$id')) as Map)['product'],
    ];
    return jsonEncode({'items': items, 'total': items.length, 'count': items.length, 'limit': items.length, 'offset': 0});
  }

  static const _orders = {346: 'order_pickup', 347: 'order_delivery', 348: 'order_rx', 349: 'order_quick', 350: 'order_delivered'};

  Object? _route(RequestOptions o) {
    final p = o.uri.path.replaceFirst('/api/v1', '');
    final q = o.uri.queryParameters;
    if (extra.containsKey('${o.method} $p')) {
      final v = extra['${o.method} $p'];
      return v is Object Function(RequestOptions) ? v(o) : v;
    }
    final seg = p.split('/');
    // 3-bosqich: mahsulot, savat, rasmiylashtirish, buyurtma, kirish
    if (o.method == 'GET' && seg.length == 3 && seg[1] == 'products' && int.tryParse(seg[2]) != null) {
      return _exists('product_${seg[2]}') ? fx('product_${seg[2]}') : null;
    }
    if (o.method == 'GET' && seg.length == 4 && seg[1] == 'products' && seg[3] == 'availability') {
      final near = q.containsKey('lat') && _exists('availability_${seg[2]}_near');
      return _exists('availability_${seg[2]}') ? fx(near ? 'availability_${seg[2]}_near' : 'availability_${seg[2]}') : '{"items":[]}';
    }
    if (seg.length >= 3 && seg[1] == 'orders' && int.tryParse(seg[2]) != null) {
      final id = int.parse(seg[2]);
      if (o.method == 'GET' && seg.length == 3) return _orders[id] == null ? null : fx(_orders[id]!);
      if (o.method == 'POST' && seg.length == 4 && seg[3] == 'cancel') return fx('order_cancelled');
    }
    // 4-bosqich: kabinet va dorixonalar
    if (o.method == 'GET' && p == '/orders') {
      return fx(switch (q['group']) { 'completed' => 'orders_completed', 'cancelled' => 'orders_cancelled', _ => 'orders_active' });
    }
    if (o.method == 'POST' && p.startsWith('/notifications/')) return '{}';
    if (p.startsWith('/me/addresses/') && (o.method == 'PATCH' || o.method == 'DELETE')) return o.method == 'PATCH' ? fx('address_saved') : '{}';
    if (o.method == 'GET' && seg.length == 3 && seg[1] == 'branches' && int.tryParse(seg[2]) != null) return _exists('branch_${seg[2]}') ? fx('branch_${seg[2]}') : null;
    if (o.method == 'GET' && p == '/products' && q.containsKey('ids')) return _byIds(q['ids']!);
    if (o.method == 'GET' && p == '/products' && q['sort'] == 'popular' && q['limit'] == '10' && !q.containsKey('category')) return fx('products_popular');
    return switch ((o.method, p)) {
      ('POST', '/checkout/quote') => _quote(o),
      ('POST', '/orders') => _order(o),
      ('POST', '/auth/otp/request') => fx('otp_request'),
      ('POST', '/auth/otp/verify') => body(o)['code'] == '1111' ? fx('otp_verify_new') : fx('err_otp_invalid'),
      ('GET', '/me') => fx('me'),
      ('PATCH', '/me') => fx('me'),
      ('PATCH', '/me/settings') => '{}',
      ('GET', '/me/addresses') => fx('me_addresses'),
      ('POST', '/me/addresses') => fx('address_saved'),
      ('GET', '/me/favorites') => fx('me_favorites'),
      ('GET', '/me/prescriptions') => fx('me_prescriptions'),
      ('GET', '/me/receipts') => fx('me_receipts'),
      // Odatda bo‘sh (qo‘ng‘iroqcha soni o‘zgarmasin); S27b testlari `extra` bilan `notifications` beradi.
      ('GET', '/notifications') => fx('notifications_empty'),
      ('GET', '/settings/public') => fixture('settings_public'),
      ('GET', '/branches') => q.containsKey('lat') ? fixture('branches_near') : fixture('branches'),
      ('GET', '/pages') => fixture('pages'),
      ('GET', '/pages/offer') => fixture('page_offer'),
      ('GET', '/geo/check') => fixture('geo_check'),
      ('POST', '/feedback') => '{"id": 42}',
      // Katalog (2-bosqich): lokal backend javoblari
      ('GET', '/home') => fixture('home'),
      ('GET', '/categories') => fixture('categories'),
      ('GET', '/products') => q.containsKey('q')
          ? fixture('products_para')
          : q['category'] == 'medicines'
              ? fixture(q.containsKey('offset') ? 'products_medicines_p2' : 'products_medicines')
              : fixture('products_pain'),
      ('GET', '/search/suggest') => fixture('suggest_para'),
      ('GET', '/brands') => q.containsKey('q') ? fixture('brands_para') : fixture('brands'),
      ('GET', '/brands/Nurofen') => fixture('brand_nurofen'),
      ('GET', '/manufacturers') => fixture('manufacturers'),
      ('GET', '/forms') => fixture('forms'),
      ('GET', '/substances') => q.containsKey('q') ? fixture('substances_para') : fixture('substances'),
      ('GET', '/substances/paracetamol') => fixture('substance_paracetamol'),
      ('PUT' || 'DELETE', _) when p.startsWith('/me/favorites/') => '{}',
      _ => null,
    };
  }

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    if (offline) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    final body = _route(options);
    if (body == null) return ResponseBody.fromString('{"error":"not_found"}', 404, headers: _json);
    if (body is (int, String)) return ResponseBody.fromString(body.$2, body.$1, headers: _json);
    return ResponseBody.fromString(body is String ? body : jsonEncode(body), 200, headers: _json);
  }

  static const _json = {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  };

  @override
  void close({bool force = false}) {}
}

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.token]);
  String? token;

  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String t) async => token = t;
  @override
  Future<void> delete() async => token = null;
}

class FakeGeo implements GeoService {
  FakeGeo(this.result);
  GeoResult result;
  int settingsOpened = 0;

  @override
  Future<GeoResult> locate() async => result;
  @override
  Future<void> openSettings() async => settingsOpened++;
}

/// Lokal bildirishnoma (plaginsiz): ko‘rsatilganlar ro‘yxati; [allowed] — tizim ruxsati.
class FakeNotifier implements LocalNotifier {
  FakeNotifier({this.allowed = true});
  bool allowed;
  int asked = 0;
  final shown = <({int id, String title, String body, String? payload})>[];
  void Function(String? payload)? onTap;

  @override
  Future<void> init(void Function(String? payload) onTap) async => this.onTap = onTap;
  @override
  Future<bool> enabled() async => allowed;
  @override
  Future<bool> requestPermission() async {
    asked++;
    return allowed = true;
  }

  @override
  Future<void> show({required int id, required String title, required String body, required String channelName, String? payload}) async =>
      shown.add((id: id, title: title, body: body, payload: payload));
}

class TestEnv {
  TestEnv({FakeApi? api, this.geo, this.token, this.prefs = const {}, FakeNotifier? notifier, FakeRoutes? routes})
      : api = api ?? FakeApi(),
        notifier = notifier ?? FakeNotifier(),
        routes = routes ?? FakeRoutes();

  final FakeApi api;
  final FakeGeo? geo;
  final String? token;
  final Map<String, Object> prefs;
  final FakeNotifier notifier;

  /// S20 kuryer yo‘li (OSRM o‘rniga); standart — javob yo‘q (tarmoqqa chiqmaydi, goldenlar o‘zgarmaydi).
  final FakeRoutes routes;
}

/// Marshrut xizmati: [result] — qaytariladigan yo‘l (null — xizmat javob bermadi); [calls] — so‘rovlar soni.
class FakeRoutes implements RouteService {
  FakeRoutes([this.result]);
  List<LatLng>? result;
  int calls = 0;

  @override
  Future<List<LatLng>?> route(LatLng from, LatLng to) async {
    calls++;
    return result;
  }
}

/// Ilovani test muhitida ochadi (soxta API, xotiradagi token, plaginlarsiz).
Future<void> pumpApp(WidgetTester tester,
    {TestEnv? env, String initial = '/', Locale locale = const Locale('uz'), double textScale = 1, Map<String, Object> prefs = const {}}) async {
  final e = env ?? TestEnv(prefs: prefs);
  SharedPreferences.setMockInitialValues({'dg_lang': locale.languageCode, ...e.prefs});
  PackageInfo.setMockInitialValues(appName: 'DarmonGo', packageName: 'uz.darmongo.app', version: '1.0.0', buildNumber: '1', buildSignature: '');
  final sp = await SharedPreferences.getInstance();
  final dio = Dio(BaseOptions(baseUrl: 'http://test/api/v1', validateStatus: (_) => true))..httpClientAdapter = e.api;
  final router = buildRouter();
  if (initial != '/') router.go(initial);
  // UniqueKey: bir testda qayta chaqirilsa — yangi daraxt va yangi ProviderContainer (DarmonGoApp routerni holatida saqlaydi).
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      tokenStoreProvider.overrideWithValue(MemoryTokenStore(e.token)),
      onlineProvider.overrideWith((ref) => Stream.value(true)),
      if (e.geo != null) geoServiceProvider.overrideWithValue(e.geo!),
      localNotifierProvider.overrideWithValue(e.notifier),
      routeServiceProvider.overrideWithValue(e.routes),
      apiProvider.overrideWith((ref) => ApiClient(
            baseUrl: 'http://test',
            dio: dio,
            tokenReader: () => ref.read(sessionProvider).token,
            onUnauthorized: () => ref.read(sessionProvider.notifier).logout(),
          )),
    ],
    retry: (count, error) => null,
    child: MediaQuery(
      data: MediaQueryData.fromView(tester.view).copyWith(textScaler: TextScaler.linear(textScale)),
      child: DarmonGoApp(router: router),
    ),
  ));
  await settle(tester);
}

/// pumpAndSettle + SVG/asset yuklanishi uchun real vaqt.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
  }
}

void setPhone(WidgetTester tester, {double width = 390, double height = 844}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
  tester.view.viewPadding = const FakeViewPadding(top: 47 * 3, bottom: 34 * 3);
  addTearDown(tester.view.reset);
}

GoRouter routerOf(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Scaffold).first));
