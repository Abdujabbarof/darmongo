// S27b — Bildirishnomalar: `GET /notifications` (oxirgi 50 ta), kunlar bo‘yicha guruhlar; bosilganda o‘qilgan bo‘ladi va
// buyurtma (S24) ochiladi; «Hammasini o‘qilgan deb belgilash». Sayt `components/account/Notifications.tsx`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/nav.dart';
import '../catalog/widgets.dart';
import 'account_data.dart';
import 'account_models.dart';
import 'account_widgets.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool busy = false;

  @override
  void initState() {
    super.initState();
    // Kuzatuvchi so‘nggi marta so‘ragandan beri yangisi bo‘lishi mumkin — ochilganda yangilanadi (eski ro‘yxat ko‘rinib turadi).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(notificationsProvider.notifier).poll().catchError((_) => null);
    });
  }

  Future<void> _readAll() async {
    setState(() => busy = true);
    try {
      await ref.read(notificationsProvider.notifier).readAll();
    } catch (_) {
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _open(AppNotification n) {
    ref.read(notificationsProvider.notifier).markRead(n.id);
    if (n.orderId != null) pushIn(context, '/orders/${n.orderId}');
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final async = ref.watch(notificationsProvider);
    final unread = async.value?.unreadCount ?? 0;

    return AccountScaffold(
      title: l.accountNotifications,
      body: AccountList(
        listKey: const ValueKey('s27b'),
        title: l.accountNotifications,
        note: unread > 0 ? l.accountNewCount(unread) : null,
        onRefresh: () async {
          await ref.read(notificationsProvider.notifier).poll();
        },
        children: asyncBlock(
          async,
          onRetry: () => ref.invalidate(notificationsProvider),
          loading: [for (var i = 0; i < 4; i++) const Padding(padding: EdgeInsets.only(bottom: 10), child: Skeleton(height: 72, radius: 18))],
          data: (p) {
            final items = p?.items ?? const <AppNotification>[];
            if (items.isEmpty) return [EmptyState(icon: 'bell', title: l.accountNoNotifications, text: l.accountNoNotificationsText)];
            final groups = <(String, List<AppNotification>)>[];
            for (final n in items) {
              final r = relDay(n.createdAt);
              final label = r == 0 ? l.accountDayToday : r == 1 ? l.accountDayYesterday : formatDate(n.createdAt, locale);
              if (groups.isNotEmpty && groups.last.$1 == label) {
                groups.last.$2.add(n);
              } else {
                groups.add((label, [n]));
              }
            }
            return [
              for (final g in groups) ...[
                Semantics(header: true, child: Text(g.$1, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: DG.ink3))),
                const SizedBox(height: 10),
                for (final n in g.$2) Padding(padding: const EdgeInsets.only(bottom: 10), child: _Row(n: n, locale: locale, onTap: () => _open(n))),
                const SizedBox(height: 6),
              ],
              if (unread > 0) ...[
                const SizedBox(height: 2),
                DGButton(key: const ValueKey('read-all'), label: l.accountReadAll, kind: ButtonKind.outline, height: 48, expand: true, busy: busy, onPressed: _readAll),
              ],
            ];
          },
        ),
      ),
    );
  }
}

/// Bildirishnoma qatori: o‘qilmagani — kulrang fonda, oq doira va o‘ngda nuqta.
class _Row extends StatelessWidget {
  const _Row({required this.n, required this.locale, required this.onTap});
  final AppNotification n;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final unread = n.unread;
    return Semantics(
      button: true,
      label: unread ? l.accountUnread : null,
      child: Material(
        key: ValueKey(unread ? 'notif-unread-${n.id}' : 'notif-read-${n.id}'),
        color: unread ? DG.neutral : DG.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: unread ? DG.white : DG.neutral, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: DGIcon(n.orderId != null ? 'box' : 'doc', size: 18, color: DG.primaryD),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(n.titleFor(locale), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: DG.ink)),
                  const SizedBox(height: 4),
                  Text(n.bodyFor(locale), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13)),
                ]),
              ),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(formatTime(n.createdAt), style: const TextStyle(fontSize: 12, color: DG.ink3)),
                const SizedBox(height: 12),
                if (unread) Container(width: 10, height: 10, decoration: const BoxDecoration(color: DG.primary, shape: BoxShape.circle)) else const SizedBox(height: 10),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
