// M4 — «1 bosishda sotib olish» (D-55): faqat tanlangan filialdan olib ketish, to‘lov filialda (naqd).
// Sayt `components/product/QuickBuy.tsx`: POST /checkout/quote {source: quick} → POST /orders + Idempotency-Key.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_sheet.dart';
import '../branch/branch_state.dart';
import '../cart/cart.dart';
import '../catalog/models.dart';
import '../catalog/nav.dart';
import '../catalog/query.dart';
import '../catalog/widgets.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import 'product_screen.dart';

typedef QuickKey = ({int productId, CartMode mode, int qty, int branchId});

final quickQuoteProvider = FutureProvider.autoDispose.family<Quote, QuickKey>((ref, k) => ref.watch(checkoutRepoProvider).quote({
      'items': [
        {'product_id': k.productId, 'mode': k.mode.name, 'qty': k.qty},
      ],
      'fulfillment': 'pickup',
      'branch_id': k.branchId,
      'source': 'quick',
    }));

/// M4 ni ochish. Sessiya eskirgan bo‘lsa (401) — S21, kirgandan keyin oyna qayta ochiladi (sayt `?buy=1`).
Future<void> showQuickBuy(BuildContext context, {required Product p, required String name, required CartMode mode, required int qty}) async {
  final r = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => QuickBuySheet(p: p, name: name, mode: mode, qty: qty),
  );
  if (!context.mounted) return;
  if (r == 'login') {
    final ok = await context.push<bool>('/login');
    if (ok == true && context.mounted) await showQuickBuy(context, p: p, name: name, mode: mode, qty: qty);
  } else if (r != null && r.startsWith('order:')) {
    pushIn(context, '/order/${r.substring(6)}/accepted');
  }
}

class QuickBuySheet extends ConsumerStatefulWidget {
  const QuickBuySheet({super.key, required this.p, required this.name, required this.mode, required this.qty});
  final Product p;
  final String name;
  final CartMode mode;
  final int qty;

  @override
  ConsumerState<QuickBuySheet> createState() => _QuickBuySheetState();
}

class _QuickBuySheetState extends ConsumerState<QuickBuySheet> {
  late int qty = widget.qty;
  String erx = '';
  String? erxError;
  String? submitError;
  bool busy = false;
  final key = newIdempotencyKey();

  Future<void> _submit(Quote? q, int branchId) async {
    final l = L.of(context);
    setState(() => submitError = null);
    if ((q?.requiresErx ?? false) && erx.trim().length < 4) {
      setState(() => erxError = l.orderErrorsErxRequired);
      return;
    }
    setState(() => busy = true);
    try {
      final order = await ref.read(checkoutRepoProvider).createOrder({
        'items': [
          {'product_id': widget.p.id, 'mode': widget.mode.name, 'qty': qty},
        ],
        'fulfillment': 'pickup',
        'branch_id': branchId,
        'payment_method': 'cash',
        'source': 'quick',
        if (erx.trim().isNotEmpty) 'erx_id': erx.trim(),
      }, key);
      if (mounted) Navigator.of(context).pop('order:${order.id}');
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException && e.isUnauthorized) {
        Navigator.of(context).pop('login');
        return;
      }
      setState(() {
        busy = false;
        submitError = orderErrorText(l, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final branch = ref.watch(branchProvider);
    final p = widget.p;
    final me = ref.watch(meProvider);
    final quote = branch == null ? null : ref.watch(quickQuoteProvider((productId: p.id, mode: widget.mode, qty: qty, branchId: branch.id)));
    final q = quote?.value;
    final quoteErr = quote != null && quote.hasError && !quote.isLoading ? apiError(quote.error!) : null;
    final total = q?.total ?? (widget.mode == CartMode.unit ? p.unitPrice : p.packPrice) * qty;
    final pending = quote == null || quote.isLoading;

    ref.listen(meProvider, (_, next) {
      final e = next.error;
      if (e is ApiException && e.isUnauthorized && mounted) Navigator.of(context).pop('login');
    });

    Widget row(String label, String value, {Widget? action}) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(fontSize: 12, color: DG.ink2)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: DG.ink, height: 19 / 14)),
            ]),
          ),
          ?action,
        ]);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        key: const ValueKey('quick-buy'),
        padding: const EdgeInsets.fromLTRB(DG.pad + 4, 0, DG.pad + 4, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          const SheetHandle(),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Semantics(
                    header: true, child: Text(l.quickBuyTitle, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 28 / 22, color: DG.ink))),
              ),
            ),
            IconButton(tooltip: l.commonClose, onPressed: () => Navigator.of(context).pop(), icon: const DGIcon('close', size: 20)),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            const SizedBox(width: 64, height: 64, child: ImagePlaceholder(radius: 14)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.name,
                    maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 19 / 15, color: DG.ink)),
                const SizedBox(height: 4),
                Text(modeLabel(l, p, widget.mode, locale), style: const TextStyle(fontSize: 13, color: DG.ink2)),
              ]),
            ),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            QtyStepper(value: qty, onChanged: (v) => setState(() => qty = v), width: 120, label: l.quickBuyQty),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: OneLine(
                  Text(formatPrice(total, locale),
                      key: const ValueKey('quick-total'),
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: DG.ink)),
                  alignment: AlignmentDirectional.centerEnd,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          row(
            l.quickBuyPickup,
            branch == null ? '—' : l.quickBuyPickupValue(branchDistrict(branch.name), q?.etaMinutes ?? 10),
            action: TextButton(
              onPressed: () => showBranchSheet(context),
              style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: DG.primaryD, padding: const EdgeInsets.symmetric(horizontal: 8)),
              child: Text(l.quickBuyChange, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),
          const SizedBox(height: 14),
          row(l.quickBuyPhone, me.value == null ? '…' : formatPhone(me.value!.phone)),
          const SizedBox(height: 14),
          row(l.quickBuyPayment, l.quickBuyPayAtBranch),
          if (q?.requiresErx ?? false) ...[
            const SizedBox(height: 16),
            DGField(
              fieldKey: const ValueKey('quick-erx'),
              label: l.quickBuyErx,
              hint: l.quickBuyErxPlaceholder,
              value: erx,
              error: erxError,
              onChanged: (v) => setState(() {
                erx = v;
                erxError = null;
              }),
            ),
          ],
          if (quoteErr != null) ...[
            const SizedBox(height: 16),
            AlertLine(quoteErr.code == 'insufficient_stock' ? l.quickBuyNotEnoughHere : orderErrorText(l, quoteErr), testKey: 'quick-quote-error'),
          ],
          if (submitError != null) ...[const SizedBox(height: 16), AlertLine(submitError!, testKey: 'quick-submit-error')],
          const SizedBox(height: 20),
          DGButton(
            key: const ValueKey('quick-buy-submit'),
            label: busy ? l.quickBuySending : l.quickBuySubmit(formatPrice(total, locale)),
            height: 52,
            expand: true,
            busy: busy,
            onPressed: branch == null || quoteErr != null || pending ? null : () => _submit(q, branch.id),
          ),
          const SizedBox(height: 16),
          Text(l.quickBuyNote(q?.pickupHoldHours ?? 24), style: const TextStyle(fontSize: 12, color: DG.ink2, height: 16 / 12)),
        ]),
      ),
    );
  }
}
