import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/models.dart';
import '../../core/session.dart';
import '../branch/branch_state.dart';

/// `GET /settings/public` — ochilishda bir marta olinadi (I01).
final publicSettingsProvider = NotifierProvider<PublicSettingsNotifier, PublicSettings?>(PublicSettingsNotifier.new);

class PublicSettingsNotifier extends Notifier<PublicSettings?> {
  @override
  PublicSettings? build() => null;

  Future<PublicSettings> load() async {
    final s = PublicSettings.fromJson(await ref.read(apiProvider).get('/settings/public') as Map<String, dynamic>);
    state = s;
    return s;
  }
}

enum StartupStatus { loading, ready, offline }

/// I01 ochilish: sozlamalar, token tekshiruvi (`GET /me`) va standart filial. Aloqa yo‘q — I06.
class StartupNotifier extends Notifier<StartupStatus> {
  @override
  StartupStatus build() {
    Future.microtask(run);
    return StartupStatus.loading;
  }

  Future<void> run() async {
    state = StartupStatus.loading;
    try {
      await Future.wait([
        ref.read(publicSettingsProvider.notifier).load(),
        ref.read(sessionProvider.notifier).restore(),
        ref.read(branchProvider.notifier).ensureDefault(),
      ]);
      state = StartupStatus.ready;
    } on ApiException catch (e) {
      state = e.isNetwork || e.status >= 500 ? StartupStatus.offline : StartupStatus.ready;
    } catch (_) {
      state = StartupStatus.offline;
    }
  }
}

final startupProvider = NotifierProvider<StartupNotifier, StartupStatus>(StartupNotifier.new);
