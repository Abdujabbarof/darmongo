import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:darmongo/app.dart';
import 'package:darmongo/core/api/api_client.dart';
import 'package:darmongo/core/geo.dart';
import 'package:darmongo/core/session.dart';
import 'package:darmongo/core/storage/storage.dart';
import 'package:darmongo/features/branch/branch_sheet.dart';
import 'package:darmongo/features/shell/connectivity.dart';
import 'package:darmongo/router.dart';

/// Lokal backend javoblari (test/fixtures) — `GET /api/v1/...` yo‘li bo‘yicha.
class FakeApi implements HttpClientAdapter {
  FakeApi({this.offline = false, Map<String, Object>? extra}) : extra = extra ?? {};

  bool offline;
  final Map<String, Object> extra;
  final requests = <RequestOptions>[];

  static String fixture(String name) => File('test/fixtures/$name.json').readAsStringSync();

  Object? _route(RequestOptions o) {
    final p = o.uri.path.replaceFirst('/api/v1', '');
    final q = o.uri.queryParameters;
    if (extra.containsKey('${o.method} $p')) return extra['${o.method} $p'];
    return switch ((o.method, p)) {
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

class TestEnv {
  TestEnv({FakeApi? api, this.geo, this.token, this.prefs = const {}}) : api = api ?? FakeApi();

  final FakeApi api;
  final FakeGeo? geo;
  final String? token;
  final Map<String, Object> prefs;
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
