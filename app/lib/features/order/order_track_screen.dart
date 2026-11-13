// S20 — Buyurtmani kuzatish: GET /orders/{id} har 10 soniyada (yakuniy holatda to‘xtaydi), ilova qayta ochilganda ham.
// Yo‘lda: kuryer yo‘li ko‘chalar bo‘ylab (`core/routing.dart`, bir marta); simulyatsiyada kuryer shu chiziq bo‘ylab `progress` ulushida.
// Marshrut xizmati javob bermasa — chiziqsiz, kuryer backend bergan nuqtada.
// Sayt `app/[locale]/(site)/buyurtma/[id]/page.tsx` + `components/order/OrderTracker.tsx`; M7 — `cancel_sheet.dart`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
          SizedBox(height: 300, child: AppMap(key: const ValueKey('track-map'), pins: pins, route: path, fit: true, labels: true, semanticLabel: l.orderMapLabel)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: DG.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(
                liveRegion: true,
                child: Text(orderHead(l, o), key: const ValueKey('order-head'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: DG.ink, height: 24 / 18)),
              ),
              if (!fin || o.status == OrderStatus.delivered) ...[const SizedBox(height: 24), Timeline(order: o)],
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
        ],
      ),
    );
  }
}
