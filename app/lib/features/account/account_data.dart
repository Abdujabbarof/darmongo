// Kabinet ma’lumotlari (S22–S27c) va dorixonalar (S28, S29) — sayt `app/[locale]/(site)/profil/*`, `components/account/*`,
// `components/branches/Branches.tsx`. Barcha so‘rovlar mijoz tokeni bilan; 401 — sessiya o‘chiriladi (ApiClient).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/models.dart';
import '../../core/session.dart';
import '../catalog/catalog_data.dart';
import '../catalog/models.dart';
import 'account_models.dart';

class AccountRepo {
  AccountRepo(this.api);
  final ApiClient api;

  /// Sahifadagi qatorlar soni (sayt `LIMIT`).
  static const pageSize = 20;

  Future<OrderPage> orders(OrderGroup g, {int page = 1}) async => OrderPage.fromJson(
      await api.get('/orders', query: {'group': g.name, 'limit': pageSize, 'offset': (page - 1) * pageSize}) as Map<String, dynamic>);

  Future<List<Product>> favorites(int? branchId) async {
    final r = await api.get('/me/favorites', query: {'branch_id': ?branchId}) as Map<String, dynamic>;
    return ProductList.fromJson(r).items;
  }

  Future<List<Prescription>> prescriptions() async {
    final r = await api.get('/me/prescriptions') as Map<String, dynamic>;
    return (r['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(Prescription.fromJson).toList();
  }

  Future<List<Receipt>> receipts({int page = 1}) async {
    final r = await api.get('/me/receipts', query: {'limit': pageSize, 'offset': (page - 1) * pageSize}) as Map<String, dynamic>;
    return (r['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(Receipt.fromJson).toList();
  }

  Future<NotificationsPage> notifications() async => NotificationsPage.fromJson(await api.get('/notifications') as Map<String, dynamic>);

  Future<void> markRead(int id) => api.post('/notifications/$id/read');

  Future<void> readAll() => api.post('/notifications/read-all');

  /// `PATCH /me` va `PATCH /me/settings` — javobda to‘liq profil (`GET /me` kabi).
  Future<Me?> updateMe(Map<String, Object?> body) async => _me(await api.patch('/me', body: body));

  Future<Me?> updateSettings(String key, bool value) async => _me(await api.patch('/me/settings', body: {key: value}));

  Me? _me(Object? r) {
    if (r is! Map<String, dynamic> || r['id'] == null) return null;
    return Me.fromJson(r);
  }

  Future<void> saveAddress(int? id, Map<String, Object?> body) =>
      id == null ? api.post('/me/addresses', body: body) : api.patch('/me/addresses/$id', body: body);

  Future<void> deleteAddress(int id) => api.delete('/me/addresses/$id');

  /// `GET /branches/{id}` — topilmasa null.
  Future<BranchDetail?> branch(int id) async {
    try {
      return BranchDetail.fromJson(await api.get('/branches/$id') as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.status == 404 || e.status == 400) return null;
      rethrow;
    }
  }
}

final accountRepoProvider = Provider<AccountRepo>((ref) => AccountRepo(ref.watch(apiProvider)));

// ------------------------------------------------------------------ S23

typedef OrdersKey = ({OrderGroup group, int page});

final ordersProvider = FutureProvider.autoDispose.family<OrderPage, OrdersKey>((ref, k) {
  ref.watch(loggedInProvider);
  return ref.watch(accountRepoProvider).orders(k.group, page: k.page);
});

// ------------------------------------------------------------------ S25, S26, S27

/// S25: mavjudlik tanlangan filial bo‘yicha (`GET /me/favorites?branch_id`).
final favoritesProvider = FutureProvider.autoDispose<List<Product>>((ref) {
  if (!ref.watch(loggedInProvider)) return const [];
  return ref.watch(accountRepoProvider).favorites(ref.watch(branchIdProvider));
});

final prescriptionsProvider = FutureProvider.autoDispose<List<Prescription>>((ref) {
  ref.watch(loggedInProvider);
  return ref.watch(accountRepoProvider).prescriptions();
});

final receiptsProvider = FutureProvider.autoDispose.family<List<Receipt>, int>((ref, page) {
  ref.watch(loggedInProvider);
  return ref.watch(accountRepoProvider).receipts(page: page);
});

// ------------------------------------------------------------------ S27b

/// Bildirishnomalar (S27b, qo‘ng‘iroqchadagi son, lokal bildirishnoma kuzatuvchisi). Kirmagan — null.
/// Har so‘rovdan keyin profildagi o‘qilmaganlar soni yangilanadi (`Me.unreadNotifications`).
class NotificationsNotifier extends AsyncNotifier<NotificationsPage?> {
  @override
  Future<NotificationsPage?> build() async {
    if (!ref.watch(loggedInProvider)) return null;
    final p = await ref.read(accountRepoProvider).notifications();
    _sync(p.unreadCount);
    return p;
  }

  /// Fonda yangilash — yuklanish holatisiz (ro‘yxat sakramaydi).
  Future<NotificationsPage?> poll() async {
    if (!ref.read(sessionProvider).loggedIn) return null;
    // Birinchi yuklanish hali davom etyapti — o‘sha so‘rov natijasi (ikki marta so‘ralmaydi).
    if (state.isLoading && !state.hasValue) return future;
    final p = await ref.read(accountRepoProvider).notifications();
    if (!ref.read(sessionProvider).loggedIn) return null;
    state = AsyncData(p);
    _sync(p.unreadCount);
    return p;
  }

  /// Bitta bildirishnoma o‘qilgan (bosilganda): darhol ko‘rinadi, so‘rov xatosi jim (sayt `useMarkRead`).
  Future<void> markRead(int id) async {
    final cur = state.value;
    if (cur != null) {
      final was = cur.items.where((n) => n.id == id && n.unread).isNotEmpty;
      final now = DateTime.now().toUtc();
      state = AsyncData(NotificationsPage(
        items: [for (final n in cur.items) n.id == id ? n.read(now) : n],
        unreadCount: was && cur.unreadCount > 0 ? cur.unreadCount - 1 : cur.unreadCount,
      ));
      _sync(state.value!.unreadCount);
    }
    try {
      await ref.read(accountRepoProvider).markRead(id);
    } catch (_) {}
  }

  /// «Hammasini o‘qilgan deb belgilash» — so‘ng ro‘yxat qayta so‘raladi (sayt `router.refresh()`).
  Future<void> readAll() async {
    await ref.read(accountRepoProvider).readAll();
    await poll();
  }

  void _sync(int unread) {
    final s = ref.read(sessionProvider);
    final me = s.me;
    if (s.loggedIn && me != null && me.unreadNotifications != unread) {
      ref.read(sessionProvider.notifier).updateMe(me.copyWith(unreadNotifications: unread));
    }
  }
}

final notificationsProvider = AsyncNotifierProvider<NotificationsNotifier, NotificationsPage?>(NotificationsNotifier.new);

// ------------------------------------------------------------------ S29

final branchDetailProvider = FutureProvider.autoDispose.family<BranchDetail?, int>((ref, id) => ref.watch(accountRepoProvider).branch(id));
