import 'package:geolocator/geolocator.dart';

/// Joylashuv natijasi (web/lib/geo.ts bilan bir xil): muvaffaqiyat yoki sabab.
sealed class GeoResult {
  const GeoResult();
}

class GeoOk extends GeoResult {
  const GeoOk(this.lat, this.lng);
  final double lat;
  final double lng;
}

enum GeoFailReason { denied, unavailable }

class GeoFail extends GeoResult {
  const GeoFail(this.reason);
  final GeoFailReason reason;
}

/// Joylashuv — faqat foydalanuvchi «Joylashuvimni aniqlash» ni bosganda so‘raladi (D-60).
/// Rad etilgan bo‘lsa — `denied` (I08: «Sozlamalarni ochish»).
abstract class GeoService {
  Future<GeoResult> locate();
  Future<void> openSettings();
}

class DeviceGeoService implements GeoService {
  const DeviceGeoService();

  @override
  Future<GeoResult> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return const GeoFail(GeoFailReason.unavailable);
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return const GeoFail(GeoFailReason.denied);
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 10)),
      );
      return GeoOk(p.latitude, p.longitude);
    } catch (_) {
      return const GeoFail(GeoFailReason.unavailable);
    }
  }

  @override
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }
}
