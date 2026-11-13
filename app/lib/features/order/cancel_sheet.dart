// M7 — buyurtmani bekor qilish (faqat `can_cancel`: qabul qilingan yoki to‘lov kutilayotgan). Sayt `components/order/CancelOrder.tsx`.
// POST /orders/{id}/cancel → javob buyurtma holatiga yoziladi; xato — kod qaytariladi (S20 kartasi).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../account/account_data.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import '../startup/startup.dart';

/// Bekor qilish so‘rovi: muvaffaqiyatda buyurtma yangilanadi va `null`, xatoda — kod (`invalid_status_transition`, `network_error`…).
Future<String?> cancelOrder(WidgetRef ref, int id) async {
  try {
    final o = await ref.read(checkoutRepoProvider).cancel(id);
    ref.read(orderProvider(id).notifier).set(o);
    // S23 ro‘yxati va menyudagi «faol buyurtmalar» soni
    ref.invalidate(ordersProvider);
    ref.read(sessionProvider.notifier).refresh();
    return null;
  } catch (e) {
    ref.invalidate(orderProvider(id));
    return apiError(e).code;
  }
}

/// M7 oynasi; natija — xato kodi (yoki muvaffaqiyat/yopilganda `null`).
Future<String?> showCancelSheet(BuildContext context, Order order) => showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CancelSheet(order: order),
    );

class _CancelSheet extends ConsumerStatefulWidget {
  const _CancelSheet({required this.order});
  final Order order;

  @override
  ConsumerState<_CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends ConsumerState<_CancelSheet> {
  bool busy = false;

  Future<void> _confirm() async {
    setState(() => busy = true);
    final err = await cancelOrder(ref, widget.order.id);
    if (mounted) Navigator.of(context).pop(err);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final o = widget.order;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final yes = DGButton(
      key: const ValueKey('cancel-confirm'),
      label: l.cancelYes,
      kind: ButtonKind.danger,
      height: 50,
      expand: true,
      busy: busy,
      onPressed: _confirm,
    );
    final no = DGButton(label: l.cancelNo, kind: ButtonKind.outline, height: 50, expand: true, onPressed: busy ? null : () => Navigator.of(context).pop());
    return SingleChildScrollView(
      key: const ValueKey('cancel-sheet'),
      padding: const EdgeInsets.fromLTRB(DG.pad + 4, 0, DG.pad + 4, 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SheetHandle(),
        const SizedBox(height: 18),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(color: DG.dangerT, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const DGIcon('alert', size: 24, color: DG.danger),
          ),
        ),
        const SizedBox(height: 16),
        Semantics(
            header: true, child: Text(l.cancelTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 28 / 22, color: DG.ink))),
        const SizedBox(height: 8),
        Text(o.paid ? l.cancelTextPaid(o.number) : l.cancelText(o.number), style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14)),
        const SizedBox(height: 20),
        if (wide)
          Row(children: [Expanded(child: yes), const SizedBox(width: 12), Expanded(child: no)])
        else ...[
          yes,
          const SizedBox(height: 12),
          no,
        ],
      ]),
    );
  }
}

/// Bekor qilish xatosi kartasi (S20): kech qolindi — ma’lumot va yordam telefoni; aloqa — qayta urinish.
class CancelErrorCard extends ConsumerWidget {
  const CancelErrorCard({super.key, required this.code, required this.onRetry});
  final String code;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final phone = ref.watch(publicSettingsProvider.select((s) => s?.supportPhone ?? ''));
    final late = code == 'invalid_status_transition';
    final net = code == 'network_error';
    return ProblemCard(
      testKey: const ValueKey('cancel-error'),
      kind: late
          ? ProblemKind.info
          : net
              ? ProblemKind.net
              : ProblemKind.danger,
      title: late
          ? l.cancelLateTitle
          : net
              ? l.cancelNetTitle
              : l.cancelFailTitle,
      text: late ? l.cancelLateText : null,
      actions: late && phone.isNotEmpty
          ? [(label: l.cancelHelp, onTap: () => launchUrl(Uri.parse(telHref(phone))), primary: false)]
          : net
              ? [(label: l.cancelRetry, onTap: onRetry, primary: false)]
              : const [],
    );
  }
}
