import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kalitlar — saytdagi cookie/localStorage nomlari bilan bir xil (web/lib/constants.ts).
abstract final class StorageKeys {
  static const branch = 'dg_branch';
  static const cart = 'dg_cart';
  static const lang = 'dg_lang';
  static const token = 'dg_customer';

  /// M9 bir marta ko‘rsatildi (ilovaga xos).
  static const notifyAsked = 'dg_notify_asked';
}

/// `main()` da override qilinadi (SharedPreferences.getInstance()).
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError('sharedPreferencesProvider'));

/// Mijoz tokeni — telefonning himoyalangan xotirasi (Keychain / Keystore), D-62.
abstract class TokenStore {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> delete();
}

class SecureTokenStore implements TokenStore {
  const SecureTokenStore();

  static const _s = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  @override
  Future<String?> read() async {
    try {
      return await _s.read(key: StorageKeys.token);
    } catch (_) {
      return null; // shikastlangan kalit (masalan, qayta o‘rnatishdan keyin) — mehmon sifatida davom etamiz
    }
  }

  @override
  Future<void> write(String token) => _s.write(key: StorageKeys.token, value: token);

  @override
  Future<void> delete() => _s.delete(key: StorageKeys.token);
}

final tokenStoreProvider = Provider<TokenStore>((ref) => const SecureTokenStore());
