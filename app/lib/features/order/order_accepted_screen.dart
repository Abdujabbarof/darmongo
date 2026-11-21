// S19 — Buyurtma qabul qilindi: GET /orders/{id}. Olib ketishda — olish kodi va filial xaritasi.
// Sayt `app/[locale]/(checkout)/buyurtma/[id]/qabul-qilindi/page.tsx`. «Ilovani yuklab oling» bloki ilovada yo‘q.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/nav.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import '../notify/permission_sheet.dart';
import 'order_state.dart';

class OrderAcceptedScreen extends ConsumerWidget {
  const OrderAcceptedScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: const CheckoutAppBar(),
      body: OrderLoader(id: id, builder: (o) => _AskNotify(child: _Content(order: o))),
    );
  }
}

/// M9 — buyurtma qabul qilingach (birinchi marta), sahifa chizilgandan keyin.
class _AskNotify extends ConsumerStatefulWidget {
  const _AskNotify({required this.child});
  final Widget child;

  @override
  ConsumerState<_AskNotify> createState() => _AskNotifyState();
}

class _AskNotifyState extends ConsumerState<_AskNotify> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) maybeAskNotifyPermission(context, ref);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _Content extends StatelessWidget {
  const _Content({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final o = order;
    final pickup = !o.isDelivery;
    final branch = shortBranchName(o.branch.name);
    final time = formatTime(o.eta);
    final code = o.code;
    Widget item(String icon, String text) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: DGIcon(icon, size: 16, color: DG.primaryD)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14, color: DG.ink, height: 19 / 14))),
        ]);

    return ListView(
      key: const ValueKey('order-accepted'),
      padding: const EdgeInsets.fromLTRB(DG.pad, 16, DG.pad, 32),
      children: [
        const StepsBar(active: 3),
        const SizedBox(height: 40),
        Center(
          child: Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(color: DG.primary, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const DGIcon('check', size: 40, strokeWidth: 2.6, color: DG.ink),
          ),
        ),
        const SizedBox(height: 32),
        Semantics(header: true, child: Text(l.orderAcceptedTitle, textAlign: TextAlign.center, style: DGText.pageTitle(24))),
        const SizedBox(height: 8),
        Text(l.orderAcceptedText(o.number), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14)),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: DG.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(pickup ? l.orderPickupAt(branch) : l.orderDeliveryTo, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: DG.ink)),
            const SizedBox(height: 6),
            Text(pickup ? o.branch.address : o.address, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13)),
            // Olib ketishda — filialgacha yo‘l (sayt W-57); havolaning 44 px maydoni oraliqni o‘zi beradi
            if (pickup) RouteLink(lat: o.branch.lat, lng: o.branch.lng),
            SizedBox(height: pickup ? 4 : 16),
            item('clock', pickup ? l.orderReadyAt(time) : l.orderArriveAt(time)),
            const SizedBox(height: 12),
            item(pickup ? 'box' : 'scooter', pickup ? l.orderHold(24) : l.orderCollectsFrom(branch)),
            if (code.isNotEmpty) ...[
              const SizedBox(height: 20),
              // Kod va uning yozuvi markazda (sayt W-49)
              Text(pickup ? l.orderPickupCode : l.orderHandoverCode, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: DG.ink2)),
              const SizedBox(height: 8),
              Center(child: CodeBoxes(key: const ValueKey('order-code'), code: code)),
            ],
            if (o.hasRx) ...[
              const SizedBox(height: 20),
              Container(
                key: const ValueKey('rx-reminder'),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(color: DG.dangerT, borderRadius: BorderRadius.circular(12)),
                child: Text(l.orderRxReminder, style: const TextStyle(fontSize: 13, color: DG.ink, height: 18 / 13)),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              height: 180,
              child: AppMap(
                semanticLabel: l.orderMapLabel,
                fit: true,
                pins: [
                  MapPinData(id: 'b', lat: o.branch.lat, lng: o.branch.lng, label: branch, active: pickup),
                  if (!pickup && o.destLat != null && o.destLng != null)
                    MapPinData(id: 'd', lat: o.destLat!, lng: o.destLng!, label: l.orderHome, active: true, kind: PinKind.home),
                ],
              ),
            ),
          ]),
        ),
        const SizedBox(height: 28),
        DGButton(
          key: const ValueKey('track-order'),
          label: l.orderTrack,
          height: 52,
          expand: true,
          onPressed: () => context.pushReplacement('${tabPrefix(context)}/order/${o.id}'),
        ),
        const SizedBox(height: 12),
        DGButton(label: l.orderContinue, kind: ButtonKind.outline, height: 52, expand: true, onPressed: () => context.go('/catalog')),
      ],
    );
  }
}
