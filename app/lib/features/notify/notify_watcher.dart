// Ilova ichidagi bildirishnomalar (D-63, 11.11): kirgan mijoz uchun ilova ochiq turganda `GET /notifications` har 30 soniyada
// va ilova qayta ochilganda so‘raladi. Yangi o‘qilmagan bildirishnoma kelsa — qo‘ng‘iroqchadagi son yangilanadi, lokal bildirishnoma
// chiqadi (S27c «push» yoqiq bo‘lsa), ochiq buyurtma sahifalari yangilanadi. Bosilganda buyurtma ochiladi: yetkazish yo‘lda — S20,
// aks holda S24 (APP_TZ §7.1). Ochilgandagi bildirishnomalar «ko‘rilgan» hisoblanadi — eski xabarlar qayta chiqmaydi.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/locale.dart';
import '../../core/session.dart';
import '../../l10n/app_localizations.dart';
import '../account/account_data.dart';
import '../account/account_models.dart';
import '../catalog/catalog_data.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import 'local_notifications.dart';

/// So‘rov oralig‘i (testlarda almashtiriladi).
final notifyPollIntervalProvider = Provider<Duration>((ref) => const Duration(seconds: 30));

class NotifyWatcher extends ConsumerStatefulWidget {
  const NotifyWatcher({super.key, required this.router, required this.child});
  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<NotifyWatcher> createState() => _NotifyWatcherState();
}

class _NotifyWatcherState extends ConsumerState<NotifyWatcher> with WidgetsBindingObserver {
  Timer? _timer;
  Set<int>? _seen;
  bool _foreground = true;
  bool _busy = false;
  ProviderSubscription<bool>? _sub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.read(localNotifierProvider).init(_onTap);
    _sub = ref.listenManual<bool>(loggedInProvider, (prev, next) => next ? _start() : _stop(), fireImmediately: true);
  }

  @override
  void dispose() {
    _sub?.close();
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground && _timer != null) _tick();
  }

  void _start() {
    _stop();
    _timer = Timer.periodic(ref.read(notifyPollIntervalProvider), (_) => _tick());
    _tick();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _seen = null;
  }

  Future<void> _tick() async {
    if (!mounted || !_foreground || _busy) return;
    _busy = true;
    try {
      final p = await ref.read(notificationsProvider.notifier).poll();
      if (p == null || !mounted || _timer == null) return;
      final seen = _seen;
      _seen = {...?seen, ...p.items.map((n) => n.id)};
      if (seen == null) return; // birinchi so‘rov — boshlang‘ich holat
      final fresh = p.items.where((n) => n.unread && !seen.contains(n.id)).toList();
      if (fresh.isEmpty) return;
      _onFresh(fresh);
    } catch (_) {
      // tarmoq xatosi — keyingi safar
    } finally {
      _busy = false;
    }
  }

  void _onFresh(List<AppNotification> fresh) {
    // Menyudagi sonlar (faol buyurtmalar) va ochiq buyurtma sahifalari.
    ref.read(sessionProvider.notifier).refresh();
    ref.invalidate(ordersProvider);
    for (final id in {for (final n in fresh) ?n.orderId}) {
      ref.invalidate(orderProvider(id));
    }
    final me = ref.read(sessionProvider).me;
    if (me != null && !me.settings.notifyPush) return;
    final locale = ref.read(localeProvider);
    final l = lookupL(locale);
    final local = ref.read(localNotifierProvider);
    // Bir vaqtda ko‘pi bilan 3 ta (qolganlari S27b ro‘yxatida).
    for (final n in fresh.take(3)) {
      local.show(
        id: n.id,
        title: n.titleFor(locale.languageCode),
        body: n.bodyFor(locale.languageCode),
        channelName: l.appNotifyChannel,
        payload: n.orderId == null ? 'n:${n.id}' : 'order:${n.orderId}:${n.id}',
      );
    }
  }

  /// Bildirishnoma bosildi: o‘qilgan deb belgilanadi va buyurtma ochiladi.
  Future<void> _onTap(String? payload) async {
    if (!mounted || payload == null) return;
    final parts = payload.split(':');
    final nid = int.tryParse(parts.last);
    if (nid != null && ref.read(sessionProvider).loggedIn) ref.read(notificationsProvider.notifier).markRead(nid);
    if (parts.first != 'order' || parts.length < 3) {
      widget.router.push('/notifications');
      return;
    }
    final orderId = int.tryParse(parts[1]);
    if (orderId == null) return;
    var route = '/profile/orders/$orderId';
    try {
      final o = await ref.read(checkoutRepoProvider).order(orderId);
      if (o != null && o.isDelivery && o.status == OrderStatus.inTransit) route = '/profile/order/$orderId';
    } catch (_) {}
    if (mounted) widget.router.go(route);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
