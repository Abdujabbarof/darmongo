// S24 — Buyurtma tafsiloti (kabinet ichida) + M7. `GET /orders/{id}` — yakuniy holatgacha 10 soniyada yangilanadi.
// Sayt `components/account/OrderDetail.tsx` (screens_c.py `order_detail`).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../cart/cart.dart';
import '../catalog/nav.dart';
import '../catalog/query.dart';
import '../catalog/widgets.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import '../order/cancel_sheet.dart';
import '../order/order_state.dart';
import 'account_widgets.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  String? cancelErr;
  bool busy = false;
  bool failed = false;

  Future<void> _cancel(Order o) async {
    final err = await showCancelSheet(context, o);
    if (mounted) setState(() => cancelErr = err);
  }

  Future<void> _retryCancel(Order o) async {
    final err = await cancelOrder(ref, o.id);
    if (mounted) setState(() => cancelErr = err);
  }

  Future<void> _reorder(Order o) async {
    setState(() {
      busy = true;
      failed = false;
    });
    final ok = await reorder(context, ref, o.id, items: o.items);
    if (mounted) {
      setState(() {
        busy = false;
        failed = !ok;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final number = ref.watch(orderProvider(widget.id).select((a) => a.value?.number));
    return Scaffold(
      appBar: InnerAppBar(title: number == null ? l.accountOrders : l.orderOrderNo(number)),
      body: OrderAutoRefresh(id: widget.id, child: OrderLoader(id: widget.id, builder: (o) => _content(context, l, o))),
    );
  }

  Widget _content(BuildContext context, L l, Order o) {
    final locale = ref.watch(localeProvider).languageCode;
    final names = locale == 'ru' ? ref.watch(orderNamesProvider(orderItemIds(o))).value ?? const <int, String>{} : const <int, String>{};
    final delivery = o.isDelivery;
    final fin = o.status.isFinal;
    final code = o.code;
    final units = o.items.fold<int>(0, (s, x) => s + x.qty);
    final method = o.paymentMethod == PaymentMethod.cash ? l.orderPayAtBranch : paymentName(l, o.paymentMethod);
    final extra = [
      if (o.apartment.isNotEmpty) l.orderApartment(o.apartment),
      if (o.entrance.isNotEmpty) l.accountEntrance(o.entrance),
      if (o.floor.isNotEmpty) l.accountFloor(o.floor),
    ].join(', ');
    const gap = SizedBox(height: 16);

    Widget payRow(String a, String b) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(a, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14))),
            const SizedBox(width: 12),
            Flexible(child: Text(b, textAlign: TextAlign.end, style: const TextStyle(fontSize: 14, color: DG.ink, height: 20 / 14))),
          ]),
        );

    return RefreshIndicator(
      color: DG.primaryD,
      onRefresh: () => ref.refresh(orderProvider(widget.id).future),
      child: ListView(
        key: const ValueKey('order-detail'),
        padding: const EdgeInsets.fromLTRB(DG.pad, 20, DG.pad, 32),
        children: [
          Semantics(header: true, child: Text(l.orderOrderNo(o.number), style: DGText.pageTitle(22))),
          const SizedBox(height: 10),
          Align(alignment: Alignment.centerLeft, child: StatusBadge(order: o)),
          const SizedBox(height: 16),
          // Holat va shkala
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: DG.line)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(
                liveRegion: true,
                child: Text(o.status == OrderStatus.confirmed ? l.orderAcceptedTitle : orderHead(l, o),
                    key: const ValueKey('order-head'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: DG.ink, height: 24 / 18)),
              ),
              if (o.canCancel) ...[
                const SizedBox(height: 6),
                Text(l.accountCancelHint, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13)),
              ],
              if (!fin || o.status == OrderStatus.delivered) ...[const SizedBox(height: 20), Timeline(order: o)],
            ]),
          ),
          gap,
          // Olish yoki yetkazish joyi
          Container(
            key: const ValueKey('order-place'),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(22)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(delivery ? l.accountDeliveryTo(o.address) : l.orderPickupAt(shortBranchName(o.branch.name)),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DG.ink, height: 22 / 16)),
              const SizedBox(height: 6),
              Text(
                delivery
                    ? (extra.isNotEmpty ? extra : l.accountCourierFrom(shortBranchName(o.branch.name)))
                    : [o.branch.address, if (o.branch.is247) l.accountOpen247].join('. '),
                style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13),
              ),
              // Olib ketish, buyurtma yakunlanmagan — filialgacha yo‘l (sayt W-60); havolaning 44 px maydoni oraliqni o‘zi beradi
              if (!delivery && !fin) RouteLink(lat: o.branch.lat, lng: o.branch.lng),
              if (code.isNotEmpty && !fin) ...[
                SizedBox(height: delivery ? 12 : 0),
                Text(
                  delivery
                      ? l.accountHandoverLine(code)
                      : o.pickupDeadline != null
                          ? l.accountPickupLineUntil(code, formatTime(o.pickupDeadline!))
                          : l.accountPickupLine(code, 24),
                  key: const ValueKey('detail-code'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.primaryD, height: 18 / 13),
                ),
              ],
            ]),
          ),
          gap,
          // Mahsulotlar
          Semantics(
            label: l.accountItems,
            container: true,
            child: Column(children: [
              for (final it in o.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: InkWell(
                    onTap: () => openProduct(context, it.productId),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      ClipRRect(borderRadius: BorderRadius.circular(12), child: const SizedBox(width: 56, height: 56, child: ImagePlaceholder())),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(names[it.productId] ?? it.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: DG.ink, height: 20 / 14)),
                          const SizedBox(height: 4),
                          Text(l.accountLineMeta(it.mode == CartMode.unit ? capitalize(it.unitName(locale)) : l.pdpPack, it.qty),
                              style: const TextStyle(fontSize: 12, color: DG.ink2)),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(formatPrice(it.lineTotal, locale), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: DG.ink)),
                      ),
                    ]),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 4),
          // To‘lov kartasi va amallar
          Container(
            key: const ValueKey('order-payment'),
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(24)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Semantics(header: true, child: Text(l.accountPayment, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: DG.ink))),
              const SizedBox(height: 14),
              payRow(l.accountGoods(units), formatPrice(o.subtotal, locale)),
              payRow(delivery ? l.orderDeliveryFee : l.accountPickup, !delivery || o.deliveryFee == 0 ? l.orderFree : formatPrice(o.deliveryFee, locale)),
              payRow(l.accountMethod, method),
              const SizedBox(height: 8),
              const Divider(height: 1, color: DG.line2),
              const SizedBox(height: 16),
              Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Expanded(child: Text(l.orderTotal, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: DG.ink))),
                Text(formatPrice(o.total, locale), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: DG.ink)),
              ]),
              const SizedBox(height: 20),
              if (!fin && delivery) ...[
                DGButton(key: const ValueKey('detail-track'), label: l.accountTrack, height: 48, expand: true, onPressed: () => pushIn(context, '/order/${o.id}')),
                const SizedBox(height: 10),
              ],
              if (o.status == OrderStatus.delivered) ...[
                DGButton(key: const ValueKey('reorder'), label: l.accountReorder, height: 48, expand: true, busy: busy, onPressed: () => _reorder(o)),
                const SizedBox(height: 10),
              ],
              if (o.canCancel) ...[
                DGButton(key: const ValueKey('cancel-open'), label: l.cancelButton, kind: ButtonKind.danger, height: 48, expand: true, onPressed: () => _cancel(o)),
                const SizedBox(height: 10),
              ],
              DGButton(label: l.accountHelp, kind: ButtonKind.outline, height: 48, expand: true, onPressed: () => openProfilePage(context, 'contacts')),
              if (failed) ...[
                const SizedBox(height: 12),
                Semantics(liveRegion: true, child: Text(l.accountReorderFailed, style: const TextStyle(fontSize: 13, color: DG.danger))),
              ],
              if (cancelErr != null) ...[const SizedBox(height: 12), CancelErrorCard(code: cancelErr!, onRetry: () => _retryCancel(o))],
              const SizedBox(height: 14),
              if (o.status == OrderStatus.delivered)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    link: true,
                    child: InkWell(
                      onTap: () => openProfilePage(context, 'receipts'),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: 1,
                          child: Text(l.accountReceiptsLink,
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.primaryD, decoration: TextDecoration.underline, decorationColor: DG.primaryD)),
                        ),
                      ),
                    ),
                  ),
                )
              else
                Text(l.accountReceiptLater, style: const TextStyle(fontSize: 12, color: DG.ink2, height: 16 / 12)),
            ]),
          ),
        ],
      ),
    );
  }
}
