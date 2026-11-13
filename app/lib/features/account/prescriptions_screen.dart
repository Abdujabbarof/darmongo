// S26 — Retseptlarim: `GET /me/prescriptions` (DMED’gacha — namunaviy). «Dorini savatga qo‘shish»: har bir qatordan sotuvdagi
// birinchi (eng arzon) dori — `packs` qadoq; e-retsept raqami qoralamaga yoziladi (S18 da maydon to‘ldirilgan bo‘ladi).
// Sayt `profil/retseptlar/page.tsx`, `components/account/CabinetActions.tsx`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../cart/cart.dart';
import '../catalog/nav.dart';
import '../catalog/widgets.dart';
import '../checkout/checkout_data.dart';
import 'account_data.dart';
import 'account_models.dart';
import 'account_widgets.dart';

class PrescriptionsScreen extends ConsumerWidget {
  const PrescriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final async = ref.watch(prescriptionsProvider);
    final active = (async.value ?? const <Prescription>[]).where((x) => x.status == RxStatus.active).length;
    return AccountScaffold(
      title: l.accountPrescriptions,
      body: AccountList(
        listKey: const ValueKey('s26'),
        title: l.accountPrescriptions,
        note: active > 0 ? l.accountRxCount(active) : null,
        onRefresh: () => ref.refresh(prescriptionsProvider.future),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(16)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 1), child: DGIcon('doc', size: 18, color: DG.primaryD)),
              const SizedBox(width: 14),
              Expanded(child: Text(l.accountRxInfo, style: const TextStyle(fontSize: 13, color: DG.ink, height: 18 / 13))),
            ]),
          ),
          const SizedBox(height: 20),
          ...asyncBlock(
            async,
            onRetry: () => ref.invalidate(prescriptionsProvider),
            data: (items) => items.isEmpty
                ? [EmptyState(icon: 'doc', title: l.accountNoRx, text: l.accountNoRxText)]
                : [for (final rx in items) Padding(padding: const EdgeInsets.only(bottom: 16), child: _RxCard(rx: rx))],
          ),
        ],
      ),
    );
  }
}

class _RxCard extends ConsumerWidget {
  const _RxCard({required this.rx});
  final Prescription rx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final badge = switch (rx.status) {
      RxStatus.active => l.accountRxActive(formatDate(rx.validUntil, locale)),
      RxStatus.used => l.accountRxUsed,
      RxStatus.expired => l.accountRxExpired(formatDate(rx.validUntil, locale)),
    };
    final doctor = [rx.doctor, rx.clinic].where((s) => s.isNotEmpty).join(', ');
    // Har bir qatordan sotuvdagi birinchi dori (yo‘q bo‘lsa — birinchisi).
    final lines = [
      for (final it in rx.items)
        if (it.products.isNotEmpty) (it, it.products.where((p) => p.inStock).firstOrNull ?? it.products.first),
    ];
    final first = lines.firstOrNull?.$2;

    void toCart() {
      final cart = ref.read(cartProvider.notifier);
      for (final (it, p) in lines) {
        cart.add(p.id, qty: it.packs < 1 ? 1 : it.packs);
      }
      ref.read(checkoutDraftProvider.notifier).update((d) => d.copyWith(erxId: rx.number));
      context.go('/cart');
    }

    return Container(
      key: ValueKey('rx-card-${rx.id}'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: DG.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.accountRxNo(rx.number), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DG.ink, height: 22 / 16)),
        const SizedBox(height: 6),
        Text(l.accountRxMeta(formatDate(rx.issuedAt, locale, year: true), doctor), style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13)),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: Tag(badge, bg: rx.status == RxStatus.active ? DG.soft : DG.neutral, fg: rx.status == RxStatus.active ? DG.primaryD : DG.ink),
        ),
        const SizedBox(height: 16),
        for (final it in rx.items)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [
              const DGIcon('rx', size: 20, color: DG.danger),
              const SizedBox(width: 12),
              Expanded(child: Text(it.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: DG.ink, height: 20 / 14))),
              const SizedBox(width: 12),
              Text(l.accountPacks(it.packs), style: const TextStyle(fontSize: 13, color: DG.ink2)),
            ]),
          ),
        if (rx.status == RxStatus.active) ...[
          const SizedBox(height: 4),
          DGButton(key: ValueKey('rx-to-cart-${rx.id}'), label: l.accountRxToCart, height: 48, expand: true, onPressed: lines.isEmpty ? null : toCart),
          if (first != null) ...[
            const SizedBox(height: 10),
            DGButton(
              label: l.accountRxWhere,
              kind: ButtonKind.outline,
              height: 48,
              expand: true,
              onPressed: () => pushIn(context, '/product/${first.id}/branches'),
            ),
          ],
        ],
      ]),
    );
  }
}
