// S20 — kuryer yo‘li (dizayn `map_box(route=…)`): filialdan uygacha ko‘chalar bo‘ylab chiziq. Sayt `web/lib/route.ts`.
// Ilova OSRM `route/v1/driving` ga to‘g‘ridan-to‘g‘ri murojaat qiladi (sayt — Next serveri orqali, `web/app/api/order-route`).
// Manzil: `--dart-define=ROUTING_URL=…` (standart — OSRM demo serveri, faqat sinov uchun; jurnal §26).
// Xato yoki javob bo‘lmasa — null: xarita chiziqsiz, kuryer backend bergan nuqtada (avvalgidek).
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import 'config.dart';

abstract class RouteService {
  Future<List<LatLng>?> route(LatLng from, LatLng to);
}

class OsrmRouteService implements RouteService {
  OsrmRouteService({Dio? dio, String? baseUrl})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
              headers: {'User-Agent': 'DarmonGo-App/1.0 (darmongo.uz)', 'Accept': 'application/json'},
            )),
        _base = baseUrl ?? AppConfig.routingUrl;

  final Dio _dio;
  final String _base;

  @override
  Future<List<LatLng>?> route(LatLng from, LatLng to) async {
    try {
      final res = await _dio.get<Object?>(
        '$_base/route/v1/driving/${from.longitude},${from.latitude};${to.longitude},${to.latitude}',
        queryParameters: const {'overview': 'full', 'geometries': 'geojson'},
      );
      return routeFromOsrm(res.data, from, to);
    } catch (_) {
      return null;
    }
  }
}

final routeServiceProvider = Provider<RouteService>((ref) => OsrmRouteService());

/// Filial → manzil yo‘li: ekran ochiq turganda bir marta (10 soniyalik yangilanishda qayta so‘ralmaydi);
/// ekran yopilsa unutiladi — tarmoq xatosidan keyin keyingi ochilishda qayta urinadi.
final orderRouteProvider = FutureProvider.autoDispose.family<List<LatLng>?, (double, double, double, double)>(
  (ref, k) => ref.watch(routeServiceProvider).route(LatLng(k.$1, k.$2), LatLng(k.$3, k.$4)),
);

double _round(double v) => (v * 1e5).roundToDouble() / 1e5; // ≈1 m

/// OSRM javobidagi [lng, lat] lar → LatLng; filial va uy nuqtalari chetlariga qo‘shiladi (OSRM eng yaqin ko‘chadan boshlaydi).
List<LatLng>? routeFromOsrm(Object? json, LatLng from, LatLng to) {
  if (json is! Map || json['code'] != 'Ok') return null;
  final routes = json['routes'];
  if (routes is! List || routes.isEmpty || routes.first is! Map) return null;
  final geometry = (routes.first as Map)['geometry'];
  final coords = geometry is Map ? geometry['coordinates'] : null;
  if (coords is! List || coords.length < 2) return null;
  final pts = <LatLng>[];
  for (final c in coords) {
    if (c is! List || c.length < 2 || c[0] is! num || c[1] is! num) return null;
    pts.add(LatLng(_round((c[1] as num).toDouble()), _round((c[0] as num).toDouble())));
  }
  final a = LatLng(_round(from.latitude), _round(from.longitude));
  final b = LatLng(_round(to.latitude), _round(to.longitude));
  if (pts.first != a) pts.insert(0, a);
  if (pts.last != b) pts.add(b);
  return pts;
}

/// Yo‘l bo‘ylab [f] (0..1) ulushdagi nuqta — masofa bo‘yicha. Kuryer simulyatsiyasi (backend `progress`) shu nuqtada ko‘rsatiladi:
/// backend filial→uy to‘g‘ri chiziq bo‘yicha hisoblaydi, xaritada esa kuryer ko‘chadan yuradi. Shahar ichida tekis yaqinlashuv yetarli.
LatLng pointAlong(List<LatLng> route, double f) {
  final last = route.last;
  if (route.length < 2 || !(f > 0)) return route.first;
  if (f >= 1) return last;
  final k = math.cos(route.first.latitude * math.pi / 180); // shu kenglikda uzunlik darajasi qisqaroq
  final seg = <double>[];
  var total = 0.0;
  for (var i = 1; i < route.length; i++) {
    final dy = route[i].latitude - route[i - 1].latitude;
    final dx = (route[i].longitude - route[i - 1].longitude) * k;
    final d = math.sqrt(dx * dx + dy * dy);
    seg.add(d);
    total += d;
  }
  var left = f * total;
  for (var i = 0; i < seg.length; i++) {
    if (left <= seg[i] && seg[i] > 0) {
      final t = left / seg[i];
      final p = route[i], q = route[i + 1];
      return LatLng(p.latitude + (q.latitude - p.latitude) * t, p.longitude + (q.longitude - p.longitude) * t);
    }
    left -= seg[i];
  }
  return last;
}
