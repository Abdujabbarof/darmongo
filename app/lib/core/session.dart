import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api/api_client.dart';
import 'api/models.dart';
import 'config.dart';
import 'storage/storage.dart';

/// Mijoz sessiyasi: token (secure storage) va `GET /me`. Token yo‘q — mehmon.
class Session {
  const Session({this.token, this.me});

  final String? token;
  final Me? me;

  bool get loggedIn => token != null && token!.isNotEmpty;
}

class SessionNotifier extends Notifier<Session> {
  @override
  Session build() => const Session();

  /// Ochilishda (I01): tokenni o‘qish va profilni olish. 401 — token o‘chiriladi.
  Future<void> restore() async {
    final token = await ref.read(tokenStoreProvider).read();
    if (token == null || token.isEmpty) return;
    state = Session(token: token);
    try {
      final me = Me.fromJson(await ref.read(apiProvider).get('/me') as Map<String, dynamic>);
      state = Session(token: token, me: me);
    } on ApiException catch (e) {
      if (e.isUnauthorized) await logout();
      // tarmoq xatosi: token saqlanadi, profil keyin olinadi
    }
  }

  Future<void> signIn(String token, {Me? me}) async {
    await ref.read(tokenStoreProvider).write(token);
    state = Session(token: token, me: me);
  }

  void updateMe(Me me) => state = Session(token: state.token, me: me);

  /// `GET /me` qayta (menyudagi sonlar: faol buyurtmalar, retseptlar, o‘qilmaganlar). Xato — jim, eski qiymat qoladi.
  Future<void> refresh() async {
    final token = state.token;
    if (token == null || token.isEmpty) return;
    try {
      final me = Me.fromJson(await ref.read(apiProvider).get('/me') as Map<String, dynamic>);
      if (state.token == token) state = Session(token: token, me: me);
    } catch (_) {}
  }

  Future<void> logout() async {
    await ref.read(tokenStoreProvider).delete();
    state = const Session();
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, Session>(SessionNotifier.new);

final apiProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    baseUrl: AppConfig.apiBaseUrl,
    tokenReader: () => ref.read(sessionProvider).token,
    onUnauthorized: () => ref.read(sessionProvider.notifier).logout(),
  );
});
