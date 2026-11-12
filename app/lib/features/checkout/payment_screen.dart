// S18 — To‘lov va tasdiqlash: sayt `components/checkout/CheckoutPayment.tsx`.
// To‘lov usullari — quote `payment_methods` dan (D-54); POST /orders + Idempotency-Key (qayta urinishda o‘sha kalit).
// Onlayn to‘lov demo’da simulyatsiya — backend darhol «to‘langan» qiladi.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../cart/cart.dart';
import '../catalog/query.dart';
import '../catalog/widgets.dart';
import '../startup/startup.dart';
import 'checkout_data.dart';
import 'guard.dart';
import 'models.dart';
import 'parts.dart';

const _methods = PaymentMethod.values;

String methodTitle(L l, PaymentMethod m) => switch (m) {
      PaymentMethod.payme => l.paymentMPayme,
      PaymentMethod.click => l.paymentMClick,
      PaymentMethod.card => l.paymentMCard,
      PaymentMethod.cash => l.paymentMCash,
    };

String _methodSub(L l, PaymentMethod m) => switch (m) {
      PaymentMethod.payme => l.paymentSPayme,
      PaymentMethod.click => l.paymentSClick,
      PaymentMethod.card => l.paymentSCard,
      PaymentMethod.cash => l.paymentSCash,
    };

const _badge = {PaymentMethod.payme: 'Payme', PaymentMethod.click: 'Click', PaymentMethod.card: 'Uzcard · Humo'};

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool agree = true;
  String? erxError;
  Object? submitErr;
  bool busy = false;
  bool done = false;
  final _erxFocus = FocusNode();
  final _erxKey = GlobalKey();

  @override
  void dispose() {
    _erxFocus.dispose();
    super.dispose();
  }

  Future<void> _submit(Quote q, PaymentMethod method, Map<String, Object?> body) async {
    final l = L.of(context);
    final draftN = ref.read(checkoutDraftProvider.notifier);
    final draft = draftN.current;
    setState(() => submitErr = null);
    if (q.requiresErx && (draft.erxId ?? '').trim().length < 4) {
      setState(() => erxError = l.orderErrorsErxRequired);
      final c = _erxKey.currentContext;
      if (c != null) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 250), alignment: 0.2);
      _erxFocus.requestFocus();
      return;
    }
    var key = draft.idempotencyKey;
    if (key == null) {
      key = newIdempotencyKey();
      draftN.update((d) => d.copyWith(idempotencyKey: key));
    }
    setState(() => busy = true);
    try {
      final order = await ref.read(checkoutRepoProvider).createOrder({
        ...body,
        'payment_method': method.name,
        if (q.requiresErx) 'erx_id': draft.erxId!.trim(),
      }, key);
      if (!mounted) return;
      done = true;
      final cart = ref.read(cartProvider.notifier);
      final lines = selectedLines(ref.read(cartProvider));
      context.go('/cart/order/${order.id}/accepted');
      cart.removeLines(lines);
      draftN.clear();
    } catch (e) {
      if (!mounted) return;
      final err = apiError(e);
      setState(() => busy = false);
      if (err.isUnauthorized) {
        context.push<bool>('/login');
        return;
      }
      setState(() {
        submitErr = err;
        if (err.code == 'erx_required') erxError = l.orderErrorsErxRequired;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final draft = ref.watch(checkoutDraftProvider);
    final bodyJson = ref.watch(payBodyProvider);
    final sel = selectedLines(ref.watch(cartProvider));
    final settings = ref.watch(publicSettingsProvider);
    final products = ref.watch(cartProductsProvider).value ?? const {};
    final me = ref.watch(meProvider).value;

    if (bodyJson == null || draft == null) {
      // Qoralama tayyor emas (filial yoki nuqta yo‘q) — S16 ga (sayt `router.replace('/rasmiylashtirish')`).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!done && mounted && (ModalRoute.of(context)?.isCurrent ?? false) && sel.isNotEmpty) context.go('/cart/checkout');
      });
      return const CheckoutGuard(child: Scaffold(appBar: CheckoutAppBar(), body: SizedBox.shrink()));
    }
    final body = jsonDecode(bodyJson) as Map<String, Object?>;
    final f = draft.fulfillment;
    final quote = ref.watch(payQuoteProvider);
    final loading = quote.isLoading;
    final qErr = quote.hasError && !loading ? apiError(quote.error!) : null;
    final q = qErr == null ? quote.value : null;
    final allowed = q?.paymentMethods ?? const <PaymentMethod>[];
    final method = draft.paymentMethod != null && allowed.contains(draft.paymentMethod) ? draft.paymentMethod : allowed.firstOrNull;
    final units = sel.fold(0, (s, x) => s + x.qty);
    final sErr = submitErr == null ? null : apiError(submitErr!);

    final rows = <SummaryRow>[
      (label: l.cartPageGoods(units), value: q == null ? '…' : formatPrice(q.subtotal, locale)),
      f == Fulfillment.pickup
          ? (label: l.checkoutPickup, value: l.checkoutFree)
          : (label: l.checkoutDelivery, value: q == null ? '…' : q.deliveryFee == 0 ? l.checkoutFree : formatPrice(q.deliveryFee, locale)),
      (label: l.paymentPaymentRow, value: method == null ? '…' : methodTitle(l, method)),
    ];
    final methodLine = q == null
        ? '…'
        : f == Fulfillment.pickup
            ? l.paymentPickupLine(shortBranchName(q.branch.name), q.etaMinutes)
            : l.paymentDeliveryLine(draft.address ?? '', q.etaMinutes);
    String lineName(QuoteLine x) => products[x.productId] == null ? x.name : productName(products[x.productId]!, locale);

    Widget reviewRow(String label, String value, Key key) => Row(key: key, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 13, color: DG.ink2)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: DG.ink, height: 19 / 14)),
            ]),
          ),
          TextButton(
            onPressed: () => context.pop(),
            style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: DG.primaryD, padding: const EdgeInsets.symmetric(horizontal: 4)),
            child: Text(l.paymentChange, style: const TextStyle(fontSize: 13)),
          ),
        ]);

    return CheckoutGuard(
      child: Scaffold(
        appBar: const CheckoutAppBar(),
        body: ListView(
          key: const ValueKey('payment'),
          padding: const EdgeInsets.fromLTRB(DG.pad, 16, DG.pad, 32),
          children: [
            const StepsBar(active: 2),
            const SizedBox(height: 28),
            Semantics(header: true, child: Text(l.paymentTitle, style: DGText.pageTitle(22))),
            const SizedBox(height: 20),
            Semantics(header: true, child: Text(l.paymentMethodTitle, style: DGText.section())),
            const SizedBox(height: 16),
            Semantics(
              container: true,
              label: l.paymentMethodTitle,
              child: Column(key: const ValueKey('pay-methods'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final m in _methods)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _MethodCard(
                      m: m,
                      on: m == method,
                      off: q != null && !allowed.contains(m),
                      onTap: () => ref.read(checkoutDraftProvider.notifier).update((d) => d.copyWith(paymentMethod: m)),
                    ),
                  ),
              ]),
            ),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 1), child: DGIcon('alert', size: 16, color: DG.ink2)),
              const SizedBox(width: 8),
              Expanded(child: Text(l.paymentCashNote, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13))),
            ]),
            if (method != null && method != PaymentMethod.cash) ...[
              const SizedBox(height: 8),
              Text(l.paymentDemoNote, key: const ValueKey('demo-note'), style: const TextStyle(fontSize: 12, color: DG.ink3)),
            ],
            if (q?.requiresErx ?? false) ...[
              const SizedBox(height: 28),
              Container(
                key: _erxKey,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: DG.dangerT, borderRadius: BorderRadius.circular(18)),
                child: Column(key: const ValueKey('erx-block'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    const DGIcon('rx', size: 22, color: DG.danger),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Semantics(
                            header: true, child: Text(l.paymentErxTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: DG.ink)))),
                  ]),
                  const SizedBox(height: 8),
                  Text(l.paymentErxText(q!.lines.where((x) => x.isRx).map(lineName).join(', ')),
                      style: const TextStyle(fontSize: 13, color: DG.ink, height: 18 / 13)),
                  const SizedBox(height: 16),
                  Semantics(
                    label: l.paymentErxTitle,
                    child: DGField(
                      fieldKey: const ValueKey('erx-input'),
                      hint: l.paymentErxPlaceholder,
                      value: draft.erxId ?? '',
                      error: erxError,
                      focusNode: _erxFocus,
                      onChanged: (v) {
                        ref.read(checkoutDraftProvider.notifier).update((d) => d.copyWith(erxId: v));
                        if (erxError != null) setState(() => erxError = null);
                      },
                    ),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 32),
            Semantics(header: true, child: Text(l.paymentReview, style: DGText.section())),
            const SizedBox(height: 16),
            reviewRow(l.paymentMethodRow, methodLine, const ValueKey('review-method')),
            const SizedBox(height: 16),
            reviewRow(l.checkoutRecipient, recipientLine(draft, me), const ValueKey('review-recipient')),
            const SizedBox(height: 12),
            Column(key: const ValueKey('review-lines'), children: [
              for (final (i, x) in (q?.lines ?? const <QuoteLine>[]).indexed)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: DG.line))),
                  child: Row(children: [
                    const SizedBox(width: 48, height: 48, child: ImagePlaceholder(radius: 10)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(lineName(x), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: DG.ink, height: 18 / 14)),
                        const SizedBox(height: 2),
                        Text(
                          l.paymentLineInfo(
                              x.mode == CartMode.unit && products[x.productId] != null ? capitalize(unitName(products[x.productId]!, locale)) : l.cartPagePack,
                              x.qty),
                          style: const TextStyle(fontSize: 12, color: DG.ink2),
                        ),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    Text(formatPrice(x.lineTotal, locale), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: DG.ink)),
                  ]),
                ),
            ]),
            const SizedBox(height: 8),
            DGCheck(
              key: const ValueKey('agree'),
              value: agree,
              alignTop: true,
              onChanged: (v) => setState(() => agree = v),
              child: LinkText(l.paymentAgree, style: const TextStyle(fontSize: 14, color: DG.ink, height: 20 / 14), onTap: () => context.push('/doc/offer')),
            ),
            if (qErr != null) ...[
              const SizedBox(height: 24),
              ProblemCard(
                testKey: const ValueKey('pay-quote-error'),
                kind: qErr.isNetwork ? ProblemKind.net : ProblemKind.danger,
                title: qErr.code == 'insufficient_stock' ? l.paymentGoneTitle : orderErrorText(l, qErr),
                text: qErr.code == 'insufficient_stock' ? l.paymentGoneText : null,
                actions: qErr.code == 'insufficient_stock'
                    ? [(label: l.paymentRefreshCart, onTap: () => context.go('/cart'), primary: true)]
                    : [(label: l.checkoutRetry, onTap: () => ref.invalidate(payQuoteProvider), primary: false)],
              ),
            ],
            if (sErr != null) ...[
              const SizedBox(height: 24),
              ProblemCard(
                testKey: const ValueKey('submit-error'),
                kind: sErr.isNetwork ? ProblemKind.net : ProblemKind.danger,
                title: sErr.isNetwork
                    ? l.paymentNetTitle
                    : sErr.code == 'insufficient_stock'
                        ? l.paymentGoneTitle
                        : orderErrorText(l, sErr),
                text: sErr.isNetwork
                    ? l.paymentNetText
                    : sErr.code == 'insufficient_stock'
                        ? l.paymentGoneText
                        : null,
                actions: sErr.code == 'insufficient_stock'
                    ? [(label: l.paymentRefreshCart, onTap: () => context.go('/cart'), primary: true)]
                    : sErr.isNetwork && q != null && method != null
                        ? [(label: l.checkoutRetry, onTap: () => _submit(q, method, body), primary: true)]
                        : const [],
              ),
            ],
            const SizedBox(height: 28),
            SummaryBox(
              testKey: const ValueKey('pay-summary'),
              rows: rows,
              total: q?.total,
              button: l.paymentConfirm,
              busy: busy,
              onSubmit: q == null || method == null || !agree || qErr != null || loading ? null : () => _submit(q, method, body),
              note: l.paymentTtlNote(settings?.reservationTtlMinutes ?? 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// To‘lov usuli kartasi (S18 `pay_option`): radio, nom, izoh, o‘ngda belgi (Payme, Click, Uzcard · Humo) yoki quti.
class _MethodCard extends StatelessWidget {
  const _MethodCard({required this.m, required this.on, required this.off, required this.onTap});
  final PaymentMethod m;
  final bool on;
  final bool off;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final badge = _badge[m];
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      enabled: !off,
      button: true,
      child: Opacity(
        opacity: off ? 0.5 : 1,
        child: Material(
          color: on ? DG.soft : DG.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: on ? DG.primary : DG.line)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('pay-${m.name}'),
            onTap: off ? null : onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 74),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(children: [
                  DGRadioDot(on: on, disabled: off),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(methodTitle(l, m), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink)),
                      const SizedBox(height: 2),
                      Text(_methodSub(l, m), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: DG.ink2)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  if (badge != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: DG.line)),
                      child: Text(badge, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DG.ink)),
                    )
                  else
                    const DGIcon('box', size: 20, color: DG.ink2),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
