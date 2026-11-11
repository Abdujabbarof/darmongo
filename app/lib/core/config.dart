import 'dart:io' show Platform;

/// Ishga tushirish sozlamalari (APP_TZ §3).
/// API manzili: `--dart-define=API_BASE_URL=https://darmongo.uz`. Berilmasa — lokal backend
/// (Android emulyator `10.0.2.2`, iOS simulyator `localhost`).
abstract final class AppConfig {
  static const _apiFromEnv = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_apiFromEnv.isNotEmpty) return _apiFromEnv.replaceAll(RegExp(r'/+$'), '');
    return Platform.isAndroid ? 'http://10.0.2.2:8080' : 'http://localhost:8080';
  }

  /// Birinchi tashrifdagi standart filial (D-60, WEB_TZ §8.1).
  static const defaultBranchCode = 'DG-01';

  /// I07 — backend eng kichik versiyani qaytarmaguncha o‘chiq (APP_TZ §7, §12).
  static const forceUpdateEnabled = false;
}
