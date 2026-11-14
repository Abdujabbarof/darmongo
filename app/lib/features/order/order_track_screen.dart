// S20 — Buyurtmani kuzatish: GET /orders/{id} har 10 soniyada (yakuniy holatda to‘xtaydi), ilova qayta ochilganda ham.
// Yo‘lda: kuryer yo‘li ko‘chalar bo‘ylab (`core/routing.dart`, bir marta); simulyatsiyada kuryer shu chiziq bo‘ylab `progress` ulushida.
// Marshrut xizmati javob bermasa — chiziqsiz, kuryer backend bergan nuqtada.
// Yakuniy holat (jurnal §29, §30): holat kartasi tepada — belgi, sarlavha, «Xaridni davom ettirish» (bosh sahifa) va «Buyurtmalarim»;
// yetkazildi / berildi — ✓ va «Rahmat!», bosqichlar blok ostida; bekor qilindi (qaytarildi, amalga oshmadi) — ✕, bosqichlarsiz.
// Xarita ro‘yxat oxirida (sayt mobil tartibi). Ekran ochiq turganda holat yakuniyga o‘tsa — yengil tebranish va qisqa xabar.
// Sayt `app/[locale]/(site)/buyurtma/[id]/page.tsx` + `components/order/OrderTracker.tsx`; M7 — `cancel_sheet.dart`.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/routing.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import '../startup/startup.dart';
import 'cancel_sheet.dart';
import 'order_state.dart';

class OrderTrackScreen extends ConsumerStatefulWidget {
  const OrderTrackScreen({super.key, required this.id});
  final int id;

  /// Yangilash oralig‘i (sayt `refetchInterval`).
  static const interval = OrderAutoRefresh.interval;

  @override
  ConsumerState<OrderTrackScreen> createState() => _OrderTrackScreenState();
}

class _OrderTrackScreenState extends ConsumerState<OrderTrackScreen> {
  String? cancelErr;

  Future<void> _cancel(Order o) async {
    final err = await showCancelSheet(context, o);
    if (mounted) setState(() => cancelErr = err);
  }

  Future<void> _retryCancel(Order o) async {
    final err = await cancelOrder(ref, o.id);
    if (mounted) setState(() => cancelErr = err);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    // Yakuniy holatga o‘tdi (yetkazildi yoki bekor qilindi — yangilanishda yoki M7 dan keyin; avval yakuniy bo‘lmagan holat ko‘rilgan) —
    // ochilganda allaqachon yakunlangan bo‘lsa xabar yo‘q.
    ref.listen(orderProvider(widget.id), (prev, next) {
      final was = prev?.value?.status;
      final o = next.value;
      if (was == null || was.isFinal || o == null || !o.status.isFinal) return;
      HapticFeedback.lightImpact();
      _finalToast(context, orderHead(l, o), done: o.status == OrderStatus.delivered);
    });
    return Scaffold(
      appBar: InnerAppBar(title: l.orderTrackTitle),
      body: OrderAutoRefresh(id: widget.id, child: OrderLoader(id: widget.id, builder: (o) => _content(context, l, o))),
    );
  }

  Widget _content(BuildContext context, L l, Order o) {
    final locale = ref.watch(localeProvider).languageCode;
    final phone = ref.watch(publicSettingsProvider.select((s) => s?.supportPhone ?? ''));
    final names = locale == 'ru' ? ref.watch(orderNamesProvider(orderItemIds(o))).value ?? const <int, String>{} : const <int, String>{};
    final delivery = o.isDelivery;
    final fin = o.status.isFinal;
    final courier = delivery && o.courier != null && o.status == OrderStatus.inTransit ? o.courier : null;
    final routeKey = courier != null && o.destLat != null && o.destLng != null ? (o.branch.lat, o.branch.lng, o.destLat!, o.destLng!) : null;
    final route = routeKey == null ? null : ref.watch(orderRouteProvider(routeKey)).value;
    final path = route != null && route.length > 1 ? route : null;
    final courierAt = courier == null ? null : (courier.simulated && path != null ? pointAlong(path, courier.progress) : LatLng(courier.lat, courier.lng));
    final code = o.code;
    final pins = [
      MapPinData(id: 'branch', lat: o.branch.lat, lng: o.branch.lng, label: l.orderPinBranch),
      if (delivery && o.destLat != null && o.destLng != null)
        MapPinData(id: 'home', lat: o.destLat!, lng: o.destLng!, label: l.orderHome, active: true, kind: PinKind.home),
      if (courierAt != null)
        MapPinData(id: 'courier', lat: courierAt.latitude, lng: courierAt.longitude, label: l.orderPinCourier, active: true, kind: PinKind.courier),
    ];
    const gap = SizedBox(height: 16);
    final done = o.status == OrderStatus.delivered;
    final map = SizedBox(
      height: 300,
      child: AppMap(key: const ValueKey('track-map'), pins: pins, route: path, fit: true, labels: true, semanticLabel: l.orderMapLabel),
    );
    final head = Semantics(
      liveRegion: true,
      child: Text(orderHead(l, o),
          key: const ValueKey('order-head'),
          textAlign: fin ? TextAlign.center : TextAlign.start,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: DG.ink, height: 24 / 18)),
    );

    return RefreshIndicator(
      color: DG.primaryD,
      onRefresh: () => ref.refresh(orderProvider(widget.id).future),
      child: ListView(
        key: const ValueKey('order-track'),
        padding: const EdgeInsets.fromLTRB(DG.pad, 20, DG.pad, 32),
        children: [
          Semantics(header: true, child: Text(l.orderOrderNo(o.number), style: DGText.pageTitle(22))),
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerLeft, child: StatusBadge(order: o)),
          const SizedBox(height: 20),
          if (!fin) ...[map, const SizedBox(height: 20)],
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: DG.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (fin) ...[
                Column(key: ValueKey(done ? 'order-done' : 'order-cancelled'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(color: done ? DG.primary : DG.dangerT, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: DGIcon(done ? 'check' : 'close', size: 28, strokeWidth: 2.6, color: done ? DG.ink : DG.danger),
                    ),
                  ),
                  const SizedBox(height: 16),
                  head,
                  if (done) ...[
                    const SizedBox(height: 4),
                    Text(l.orderThanks, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14)),
                  ],
                  const SizedBox(height: 20),
                  DGButton(key: const ValueKey('order-continue'), label: l.orderContinue, height: 52, expand: true, onPressed: () => context.go('/')),
                  const SizedBox(height: 12),
                  DGButton(
                    key: const ValueKey('order-list'),
                    label: l.accountOrders,
                    kind: ButtonKind.outline,
                    height: 52,
                    expand: true,
                    onPressed: () => context.go('/profile/orders'),
                  ),
                ]),
                if (done) ...[
                  const SizedBox(height: 24),
                  const Divider(height: 1, thickness: 1, color: DG.line),
                  const SizedBox(height: 24),
                  Timeline(order: o),
                ],
              ] else ...[
                head,
                const SizedBox(height: 24),
                Timeline(order: o),
              ],
              if (!delivery && o.status == OrderStatus.ready && o.pickupDeadline != null) ...[
                const SizedBox(height: 8),
                Text(l.orderHoldUntil(formatTime(o.pickupDeadline!)), style: const TextStyle(fontSize: 13, color: DG.ink2)),
              ],
            ]),
          ),
          if (courier != null) ...[
            gap,
            Container(
              key: const ValueKey('courier'),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(color: DG.line2, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: const DGIcon('scooter', size: 22, color: DG.ink),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.orderCourier(courier.name), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: DG.ink)),
                    const SizedBox(height: 2),
                    Text(l.orderCourierSub, style: const TextStyle(fontSize: 13, color: DG.ink2)),
                  ]),
                ),
              ]),
            ),
          ],
          if (code.isNotEmpty && !fin) ...[
            gap,
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(20)),
              child: Wrap(spacing: 12, runSpacing: 8, alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.end, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(delivery ? l.orderTellCourier : l.orderTellBranch, style: const TextStyle(fontSize: 14, color: DG.ink2)),
                  const SizedBox(height: 4),
                  Text(code,
                      key: const ValueKey('track-code'),
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: 6.4, color: DG.ink)),
                ]),
                Text(delivery ? l.orderNoCodeNoOrder : l.orderHold(24), style: const TextStyle(fontSize: 12, color: DG.ink2)),
              ]),
            ),
          ],
          if (o.hasRx && !delivery && !fin) ...[
            gap,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: DG.dangerT, borderRadius: BorderRadius.circular(12)),
              child: Text(l.orderRxReminder, style: const TextStyle(fontSize: 13, color: DG.ink, height: 18 / 13)),
            ),
          ],
          gap,
          OrderDetails(order: o, names: names),
          if (o.canCancel) ...[
            gap,
            TextButton(
              key: const ValueKey('cancel-open'),
              onPressed: () => _cancel(o),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: DG.danger,
                overlayColor: DG.dangerT,
                shape: const StadiumBorder(),
              ),
              child: Text(l.cancelButton, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ],
          if (cancelErr != null) ...[gap, CancelErrorCard(code: cancelErr!, onRetry: () => _retryCancel(o))],
          if (phone.isNotEmpty) ...[
            gap,
            DGButton(label: l.orderHelp, kind: ButtonKind.outline, height: 52, expand: true, onPressed: () => launchUrl(Uri.parse(telHref(phone)))),
          ],
          if (fin) ...[const SizedBox(height: 20), map],
        ],
      ),
    );
  }
}

/// Holat yakuniyga o‘tganda — siyoh fonda qisqa xabar, 6 soniya: yetkazildi — ✓, bekor qilindi — ✕
/// (sayt `order-done-toast` / `order-cancel-toast`, uslub — `addToCart`).
void _finalToast(BuildContext context, String text, {required bool done}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    key: ValueKey(done ? 'order-done-toast' : 'order-cancel-toast'),
    behavior: SnackBarBehavior.floating,
    backgroundColor: DG.ink,
    elevation: 6,
    duration: const Duration(seconds: 6),
    margin: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 16),
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    content: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(children: [
        DGIcon(done ? 'check' : 'close', size: 18, strokeWidth: 2.4, color: done ? DG.primary : DG.danger),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: DG.white))),
      ]),
    ),
  ));
}
