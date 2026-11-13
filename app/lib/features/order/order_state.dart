// S19, S20 umumiy holatlari: yuklanish, xato, kirish talab qilinadi (401), topilmadi.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/widgets.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';

/// `GET /orders/{id}`: buyurtma bo‘lsa — [builder]; 401 — «Kirish» (kirgandan keyin qayta so‘raladi); topilmasa — «Topilmadi».
class OrderLoader extends ConsumerWidget {
  const OrderLoader({super.key, required this.id, required this.builder});
  final int id;
  final Widget Function(Order o) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final async = ref.watch(orderProvider(id));
    final e = async.error;
    if (e is ApiException && e.isUnauthorized) {
      return FullState(
        icon: 'user',
        title: l.loginTitle,
        text: l.loginSubtitle,
        button: l.loginGetCode,
        kind: ButtonKind.primary,
        onPressed: () async {
          final ok = await context.push<bool>('/login');
          if (ok == true) ref.invalidate(orderProvider(id));
        },
      );
    }
    final o = async.value;
    if (o != null) return builder(o);
    if (async.hasError) {
      return ListView(padding: const EdgeInsets.all(DG.pad), children: [
        const SizedBox(height: 20),
        ErrorState(onRetry: () => ref.invalidate(orderProvider(id))),
      ]);
    }
    if (async.isLoading) {
      return ListView(padding: const EdgeInsets.all(DG.pad), children: const [
        Skeleton(height: 24, width: 220),
        SizedBox(height: 20),
        Skeleton(height: 220, radius: 22),
        SizedBox(height: 16),
        Skeleton(height: 140, radius: 20),
      ]);
    }
    return FullState(icon: 'box', title: l.appNotFoundTitle, text: l.appNotFoundText);
  }
}

/// Yakuniy holatgacha har 10 soniyada va ilova qayta ochilganda `GET /orders/{id}` (S20, S24; sayt `refetchInterval`).
class OrderAutoRefresh extends ConsumerStatefulWidget {
  const OrderAutoRefresh({super.key, required this.id, required this.child});
  final int id;
  final Widget child;

  static const interval = Duration(seconds: 10);

  @override
  ConsumerState<OrderAutoRefresh> createState() => _OrderAutoRefreshState();
}

class _OrderAutoRefreshState extends ConsumerState<OrderAutoRefresh> with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(OrderAutoRefresh.interval, (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    if (!mounted) return;
    final o = ref.read(orderProvider(widget.id));
    if (o.value?.status.isFinal ?? false) return;
    if (o.isLoading) return;
    ref.invalidate(orderProvider(widget.id));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
