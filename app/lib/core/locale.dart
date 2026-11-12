import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'session.dart';
import 'storage/storage.dart';

/// Ilova tili: tanlangan bo‘lsa — o‘sha; aks holda qurilma tili (ru bo‘lsa ru, boshqa hollarda uz) — APP_TZ §4.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final saved = ref.read(sharedPreferencesProvider).getString(StorageKeys.lang);
    if (saved == 'uz' || saved == 'ru') return Locale(saved!);
    return Locale(deviceLang(PlatformDispatcher.instance.locales));
  }

  static String deviceLang(List<Locale> locales) => locales.isNotEmpty && locales.first.languageCode == 'ru' ? 'ru' : 'uz';

  /// Til almashtirish: ilova va (kirgan bo‘lsa) `PATCH /me {lang}` birga (APP_TZ §6).
  /// [sync] = false — server allaqachon yangilangan (S21c `PATCH /me {name, lang}`).
  Future<void> set(String lang, {bool sync = true}) async {
    if (lang != 'uz' && lang != 'ru') return;
    state = Locale(lang);
    await ref.read(sharedPreferencesProvider).setString(StorageKeys.lang, lang);
    if (sync && ref.read(sessionProvider).loggedIn) {
      try {
        await ref.read(apiProvider).patch('/me', body: {'lang': lang});
      } catch (_) {
        // til lokal saqlandi; server keyingi safar yangilanadi
      }
    }
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);
