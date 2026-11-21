// S15 — Savat: sayt `components/checkout/CartPage.tsx` va `savat/page.tsx`.
// Narx va jami — faqat POST /checkout/quote; mavjudlik — GET /products?ids (BE-32). «Siz uchun» — ommabop mahsulotlar.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/models.dart';
import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_sheet.dart';
import '../branch/branch_state.dart';
import '../catalog/models.dart';
import '../catalog/nav.dart';
import '../catalog/query.dart';
import '../catalog/widgets.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import '../startup/startup.dart';
import 'cart.dart';

int modePrice(Product p, CartMode m) => m == CartMode.unit ? p.unitPrice : p.packPrice;

/// Rasmiylashtirishga o‘tish: mehmon — avval S21, kirgandan keyin S16 (sayt `/kirish?next=/rasmiylashtirish`).
Future<void> goCheckout(BuildContext context, WidgetRef ref, {required Fulfillment fulfillment, int? branchId}) async {
  ref.read(checkoutDraftProvider.notifier).update((d) => d.copyWith(fulfillment: fulfillment, branchId: branchId));
  if (!ref.read(sessionProvider).loggedIn) {
    final ok = await context.push<bool>('/login');
    if (ok != true || !context.mounted) return;
  }
  if (context.mounted) await context.push('/cart/checkout');
}

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final items = ref.watch(cartProvider);
    final wide = MediaQuery.sizeOf(context).width >= 600;

    final header = Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text(l.cartPageTitle, style: DGText.pageTitle())),
        if (items.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(l.listingProductsCount(items.length), style: const TextStyle(fontSize: 15, color: DG.ink2)),
        ],
      ]),
    );

    if (items.isEmpty) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: DG.primaryD,
            onRefresh: () => ref.refresh(popularProvider.future),
            child: ListView(padding: const EdgeInsets.fromLTRB(0, 0, 0, 32), children: [
              Padding(padding: const EdgeInsets.symmetric(horizontal: DG.pad), child: header),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DG.pad),
                child: EmptyState(
                  icon: 'cart',
                  title: l.cartPageEmptyTitle,
                  text: l.cartPageEmptyText,
                  actions: [DGButton(label: l.cartPageToCatalog, height: 50, onPressed: () => context.go('/catalog'))],
                ),
              ),
              const _ForYou(),
            ]),
          ),
        ),
      );
    }

    final view = _CartView.of(ref, l, locale);
    final priceSample = items.fold('', (String a, it) {
      final v = _rowPrice(it, view.map?[it.productId], view.lines['${it.productId}:${it.mode.name}']);
      final t = v == null ? '' : formatPrice(v, locale);
      return t.length > a.length ? t : a;
    });
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: DG.primaryD,
          onRefresh: () async {
            ref.invalidate(cartProductsProvider);
            ref.invalidate(cartQuoteProvider);
            await ref.read(cartQuoteProvider.future).catchError((_) => null);
          },
          child: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DG.pad),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                header,
                ..._problems(context, ref, l, locale, view),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: DGCheck(
                      key: const ValueKey('select-all'),
                      value: view.allSelected,
                      onChanged: (v) => ref.read(cartProvider.notifier).selectAll(v),
                      child: Text(l.cartPageSelectAll, style: const TextStyle(fontSize: 15, color: DG.ink)),
                    ),
                  ),
                  TextButton(
                    onPressed: view.sel.isEmpty ? null : () => ref.read(cartProvider.notifier).removeSelected(),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      foregroundColor: DG.danger,
                      disabledForegroundColor: DG.danger.withValues(alpha: 0.4),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    child: Text(l.cartPageRemoveSelected, style: const TextStyle(fontSize: 13)),
                  ),
                ]),
                const SizedBox(height: 8),
                for (final it in items) ...[
                  _CartRow(
                    key: ValueKey('cart-row-${it.productId}-${it.mode.name}'),
                    it: it,
                    p: view.map?[it.productId],
                    line: view.lines['${it.productId}:${it.mode.name}'],
                    district: view.district,
                    priceSample: priceSample,
                  ),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 12),
                SummaryBox(
                  testKey: const ValueKey('cart-summary'),
                  rows: view.rows(l, locale),
                  total: view.total,
                  progress: view.progress,
                  button: wide ? l.cartPageToCheckout : null,
                  onSubmit: view.canGo ? () => goCheckout(context, ref, fulfillment: view.f, branchId: view.q?.branch.id) : null,
                  note: [if (view.estimated && view.f == Fulfillment.delivery) l.cartPageFeeEstimated, l.cartPagePriceFixed].join('\n'),
                ),
              ]),
            ),
            const _ForYou(),
          ]),
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : _StickyGo(
              total: view.total,
              sub: view.f == Fulfillment.delivery ? l.cartPageStickyDelivery(view.sel.length) : l.cartPageStickyPickup(view.sel.length),
              onGo: view.canGo ? () => goCheckout(context, ref, fulfillment: view.f, branchId: view.q?.branch.id) : null,
            ),
    );
  }

  /// Olish usuli, yig‘uvchi filial va muammo kartalari (S40b holatlari).
  List<Widget> _problems(BuildContext context, WidgetRef ref, L l, String locale, _CartView v) {
    void changeF(Fulfillment f) => ref.read(checkoutDraftProvider.notifier).update((d) => d.copyWith(fulfillment: f));
    final err = v.err;
    final gap = const SizedBox(height: 16);
    return [
      DGSegmented<Fulfillment>(
        key: const ValueKey('cart-fulfillment'),
        semanticsLabel: l.checkoutMethodAria,
        items: [(Fulfillment.delivery, l.checkoutDelivery), (Fulfillment.pickup, l.checkoutPickup)],
        value: v.f,
        onChanged: changeF,
      ),
      if (v.q != null && err == null && v.deliveryErr == null) ...[
        gap,
        Container(
          key: const ValueKey('cart-branch'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            const DGIcon('pin', size: 18, color: DG.primaryD),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                v.fallback ? l.cartPageCollectsFallback(branchDistrict(v.q!.branch.name)) : l.cartPageCollects(branchDistrict(v.q!.branch.name)),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: DG.ink, height: 17 / 13),
              ),
            ),
          ]),
        ),
      ],
      if (v.deliveryErr != null) ...[
        gap,
        ProblemCard(
          testKey: const ValueKey('delivery-blocked'),
          kind: v.deliveryErr == 'cold' ? ProblemKind.cold : ProblemKind.danger,
          title: v.deliveryErr == 'rx'
              ? l.cartPageRxTitle
              : l.cartPageColdTitle(v.coldBlocked.isNotEmpty ? productName(v.coldBlocked.first, locale) : l.cartPageSomeItem),
          text: v.deliveryErr == 'rx'
              ? l.cartPageRxText(v.rxBlocked.isEmpty ? '—' : v.rxBlocked.map((p) => productName(p, locale)).join(', '))
              : l.orderErrorsColdChainPickupOnly,
          actions: [(label: l.cartPageChoosePickup, onTap: () => changeF(Fulfillment.pickup), primary: true)],
        ),
      ],
      if (err?.code == 'delivery_out_of_zone' && v.deliveryErr == null) ...[
        gap,
        ProblemCard(
          testKey: const ValueKey('out-of-zone'),
          kind: ProblemKind.danger,
          title: l.checkoutOutOfZoneTitle,
          text: l.checkoutOutOfZoneText,
          actions: [
            (label: l.checkoutToPickup, onTap: () => changeF(Fulfillment.pickup), primary: true),
            (label: l.checkoutOtherAddress, onTap: () => showBranchSheet(context), primary: false),
          ],
        ),
      ],
      if (err != null && v.deliveryErr == null && err.code != 'insufficient_stock' && err.code != 'delivery_out_of_zone') ...[
        gap,
        ProblemCard(
          testKey: const ValueKey('cart-error'),
          kind: err.isNetwork ? ProblemKind.net : ProblemKind.danger,
          title: orderErrorText(l, err),
          actions: [(label: l.checkoutRetry, onTap: () => ref.invalidate(cartQuoteProvider), primary: false)],
        ),
      ],
      for (final s in v.shortages) ...[gap, _ShortageCard(s: s)],
    ];
  }
}

/// S15 hisob-kitobi (sayt `CartPage` o‘zgaruvchilari).
class _CartView {
  _CartView({
    required this.f,
    required this.sel,
    required this.map,
    required this.district,
    required this.q,
    required this.err,
    required this.estimated,
    required this.fallback,
    required this.loading,
    required this.items,
    required this.settings,
  });

  final Fulfillment f;
  final List<CartItem> sel;
  final Map<int, Product>? map;
  final String district;
  final Quote? q;
  final ApiExceptionView? err;
  final bool estimated;
  final bool fallback;
  final bool loading;
  final List<CartItem> items;
  final PublicSettings? settings;

  static _CartView of(WidgetRef ref, L l, String locale) {
    final items = ref.watch(cartProvider);
    final quote = ref.watch(cartQuoteProvider);
    final branch = ref.watch(branchProvider);
    final loading = quote.isLoading;
    final e = quote.hasError && !loading ? apiError(quote.error!) : null;
    final cq = e != null ? null : quote.value;
    return _CartView(
      f: ref.watch(cartFulfillmentProvider),
      sel: selectedLines(items),
      map: ref.watch(cartProductsProvider).value,
      district: branch == null ? '' : branchDistrict(branch.name),
      q: cq?.quote,
      err: e == null ? null : ApiExceptionView(e.code, e.isNetwork, Shortage.fromError(e)),
      estimated: cq?.estimated ?? false,
      fallback: cq?.fallback ?? false,
      loading: loading,
      items: items,
      settings: ref.watch(publicSettingsProvider),
    );
  }

  Map<String, QuoteLine> get lines => {for (final x in q?.lines ?? const <QuoteLine>[]) x.key: x};
  int get units => sel.fold(0, (s, x) => s + x.qty);
  bool get allSelected => items.isNotEmpty && items.every((x) => x.selected);

  /// Yetkazishda manzil hali yo‘q: cheklovlar mahsulot ma’lumotidan.
  List<Product> get _blocked => f == Fulfillment.delivery && map != null
      ? [
          for (final x in sel)
            if (map![x.productId] case final p? when !p.deliveryAllowed || p.isRx) p,
        ]
      : const [];
  List<Product> get rxBlocked => _blocked.where((p) => p.isRx).toList();
  List<Product> get coldBlocked => _blocked.where((p) => !p.isRx).toList();

  String? get deliveryErr => err?.code == 'rx_delivery_not_allowed' || rxBlocked.isNotEmpty
      ? 'rx'
      : err?.code == 'cold_chain_pickup_only' || coldBlocked.isNotEmpty
          ? 'cold'
          : null;

  int? get fee {
    if (f == Fulfillment.pickup) return 0;
    final q = this.q;
    if (q == null) return null;
    if (!estimated) return q.deliveryFee;
    return q.subtotal > (settings?.freeDeliveryThreshold ?? 0) ? 0 : settings?.deliveryFee ?? 0;
  }

  int? get total => q == null || fee == null ? null : q!.subtotal + fee!;

  ({int left, double ratio})? get progress {
    final q = this.q;
    final threshold = q?.freeDeliveryThreshold ?? settings?.freeDeliveryThreshold ?? 0;
    if (f != Fulfillment.delivery || q == null || fee == null || fee! <= 0 || threshold <= 0) return null;
    return (left: threshold - q.subtotal, ratio: q.subtotal / threshold);
  }

  List<Shortage> get shortages => err?.code == 'insufficient_stock' ? err!.shortages : const [];

  bool get canGo => sel.isNotEmpty && q != null && err == null && deliveryErr == null && !loading;

  List<SummaryRow> rows(L l, String locale) => [
        (label: l.cartPageGoods(units), value: q == null ? '…' : formatPrice(q!.subtotal, locale)),
        f == Fulfillment.pickup
            ? (label: l.checkoutPickup, value: l.checkoutFree)
            : (label: l.checkoutDelivery, value: fee == null ? '…' : fee == 0 ? l.checkoutFree : formatPrice(fee!, locale)),
      ];
}

/// Quote xatosining kerakli qismi.
class ApiExceptionView {
  const ApiExceptionView(this.code, this.isNetwork, this.shortages);
  final String code;
  final bool isNetwork;
  final List<Shortage> shortages;
}

/// Savat qatori (screens_c.py `cart_row`): belgilash, rasm, nom, rejim va Rx belgisi, mavjudlik, miqdor, narx, o‘chirish.
/// Qator narxi: quote’dagi summa, bo‘lmasa mahsulot narxi × miqdor.
int? _rowPrice(CartItem it, Product? p, QuoteLine? line) => line?.lineTotal ?? (p == null ? null : modePrice(p, it.mode) * it.qty);

class _CartRow extends ConsumerWidget {
  const _CartRow({super.key, required this.it, required this.p, required this.line, required this.district, required this.priceSample});
  final CartItem it;
  final Product? p;
  final QuoteLine? line;
  final String district;

  /// Savatdagi eng uzun narx matni: narx tanlagich yoniga sig‘adimi — barcha qatorlar uchun bir xil qaror.
  final String priceSample;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final p = this.p;
    final cart = ref.read(cartProvider.notifier);
    final name = p == null ? '…' : productName(p, locale);
    final unit = p == null ? '' : unitName(p, locale);
    final label = it.mode == CartMode.unit ? capitalize(unit) : l.cartPagePack;
    final price = _rowPrice(it, p, line);
    final need = p == null ? 0 : (it.mode == CartMode.unit ? it.qty : it.qty * p.unitsPerPack);
    final here = p?.availableInBranch;
    void open() => pushIn(context, '/product/${it.productId}');

    Widget badge(String text, Color bg, Color fg, {Color? border}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6), border: border == null ? null : Border.all(color: border)),
          child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
        );
    Widget dot(Color c) => Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle));

    Widget? stock;
    if (p != null && p.isRx) {
      stock = Text(l.cartPageRxNeeded, style: const TextStyle(fontSize: 12, color: DG.danger));
    } else if (here != null && district.isNotEmpty) {
      final ok = here >= need;
      stock = Row(children: [
        dot(ok ? DG.primary : DG.ink3),
        const SizedBox(width: 6),
        Flexible(
          child: Text(ok ? l.cartPageInPlace(district) : l.cartPageNotEnoughPlace(district),
              style: TextStyle(fontSize: 12, color: ok ? DG.primaryD : DG.ink3, height: 16 / 12)),
        ),
      ]);
    }

    // Ikki qator (sayt W-53): yuqorida belgi, rasm va matn; pastda miqdor va narx rasm chetidan butun kenglikda.
    // Oldin ular matn ustunida edi — rasm ostida bo‘sh joy qolar, tor ekranda narx miqdor ostiga tushardi.
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
      decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: DG.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          DGCheck(
            value: it.selected,
            semanticsLabel: l.cartPageSelectAria(name),
            onChanged: (v) => cart.setSelected(it.productId, it.mode, v),
            alignTop: true,
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: GestureDetector(
              onTap: open,
              child: ExcludeSemantics(child: SizedBox(width: 72, height: 72, child: ProductImage(url: p?.imageUrl ?? '', radius: 14))),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Semantics(
                      link: true,
                      child: GestureDetector(
                        onTap: open,
                        child: Text(name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink, height: 20 / 15)),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l.cartPageRemoveAria(name),
                  onPressed: () => cart.remove(it.productId, it.mode),
                  icon: const DGIcon('trash', size: 18, color: DG.ink2),
                ),
              ]),
              Wrap(spacing: 8, runSpacing: 6, children: [
                badge(label, it.mode == CartMode.unit ? DG.soft : DG.neutral, it.mode == CartMode.unit ? DG.primaryD : DG.ink),
                if (p?.isRx ?? false) badge(l.cartPageRxBadge, DG.white, DG.danger, border: DG.danger),
              ]),
              if (stock != null) ...[const SizedBox(height: 8), stock],
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        // Belgilash katagi 44 px: miqdor rasmning chap chetidan boshlanadi; o‘ngda 8 — narx kartaning ichki chetida
        Padding(
          key: const ValueKey('cart-row-qty'),
          padding: const EdgeInsetsDirectional.only(start: 44, end: 8),
          child: _StepperPrice(
            stepper: QtyStepper(value: it.qty, onChanged: (q) => cart.setQty(it.productId, it.mode, q), label: l.cartPageQtyAria(name)),
            price: price == null ? '…' : formatPrice(price, locale),
            sample: priceSample,
          ),
        ),
      ]),
    );
  }
}

/// Miqdor tanlagich va qator narxi. Dizayndagidek bir qatorda (narx o‘ngda); tor ekranda yoki katta shriftda narx
/// tanlagich yoniga sig‘masa — uning ostida, o‘ngda (aks holda narx so‘z o‘rtasidan bo‘linadi).
class _StepperPrice extends StatelessWidget {
  const _StepperPrice({required this.stepper, required this.price, required this.sample});
  final QtyStepper stepper;
  final String price;
  final String sample;

  static const _style = TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: DG.ink);
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final text = OneLine(Text(price, maxLines: 1, softWrap: false, style: _style), alignment: AlignmentDirectional.centerEnd);
    return LayoutBuilder(builder: (context, c) {
      final need = stepper.width + _gap + textWidth(context, sample.length > price.length ? sample : price, _style);
      if (c.maxWidth >= need) return Row(children: [stepper, const SizedBox(width: _gap), Expanded(child: text)]);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(alignment: AlignmentDirectional.centerStart, child: stepper),
        const SizedBox(height: 8),
        text,
      ]);
    });
  }
}

/// Yetishmovchilik kartasi: mahsulotni o‘chirish yoki shu filialdagi analog bilan almashtirish.
class _ShortageCard extends ConsumerWidget {
  const _ShortageCard({required this.s});
  final Shortage s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final cart = ref.read(cartProvider.notifier);
    return ProblemCard(
      testKey: ValueKey('shortage-${s.productId}'),
      kind: ProblemKind.danger,
      title: l.cartPageShortTitle(s.name),
      text: l.cartPageShortText,
      actions: [(label: l.cartPageRemoveFromCart, onTap: () => cart.removeProduct(s.productId), primary: false)],
      child: s.analogs.isEmpty
          ? null
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.cartPageAnalogsHere, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.ink)),
              const SizedBox(height: 4),
              for (final (i, a) in s.analogs.take(3).indexed)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(border: i == 0 ? null : const Border(top: BorderSide(color: DG.line))),
                  child: _AnalogRow(
                    name: productName(a, locale),
                    price: formatPrice(a.packPrice, locale),
                    replace: l.cartPageReplace,
                    onOpen: () => pushIn(context, '/product/${a.id}'),
                    onReplace: () => cart.replace(s.productId, a.id),
                  ),
                ),
            ]),
    );
  }
}

/// Analog qatori. Keng kartada — sayt kabi bitta qator (rasm, nom, narx, «Almashtirish»); telefonda nomga joy qolmaydi —
/// ikki qavat: nom, ostida narx va tugma (sig‘masa tugma keyingi qatorga o‘tadi).
class _AnalogRow extends StatelessWidget {
  const _AnalogRow({required this.name, required this.price, required this.replace, required this.onOpen, required this.onReplace});
  final String name;
  final String price;
  final String replace;
  final VoidCallback onOpen;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    final title = GestureDetector(
      onTap: onOpen,
      child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: DG.ink, height: 17 / 13)),
    );
    final cost = Text(price, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: DG.ink));
    final button = DGButton(label: replace, kind: ButtonKind.soft, height: 44, fontSize: 13, onPressed: onReplace);
    const image = SizedBox(width: 40, height: 40, child: ImagePlaceholder(radius: 8));
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 480
          ? Row(children: [
              image,
              const SizedBox(width: 12),
              Expanded(child: title),
              const SizedBox(width: 8),
              cost,
              const SizedBox(width: 8),
              button,
            ])
          : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              image,
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  title,
                  const SizedBox(height: 4),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [cost, button],
                  ),
                ]),
              ),
            ]),
    );
  }
}

class _ForYou extends ConsumerWidget {
  const _ForYou();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final recs = ref.watch(popularProvider).value ?? const <Product>[];
    if (recs.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: DG.pad), child: SectionTitle(title: l.cartPageForYou, bottom: 18)),
        ProductCarousel(items: recs),
      ]),
    );
  }
}

/// Pastki panel (sayt `data-sticky-bar`): jami, tanlangan mahsulotlar soni, «Rasmiylashtirish».
class _StickyGo extends ConsumerWidget {
  const _StickyGo({required this.total, required this.sub, required this.onGo});
  final int? total;
  final String sub;
  final VoidCallback? onGo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    return DecoratedBox(
      decoration: const BoxDecoration(color: DG.white, border: Border(top: BorderSide(color: DG.line))),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DG.pad, vertical: 12),
            child: Row(children: [
              Expanded(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  OneLine(Text(total == null ? '…' : formatPrice(total!, locale),
                      key: const ValueKey('cart-sticky-total'),
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: DG.ink))),
                  const SizedBox(height: 2),
                  Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: DG.ink2)),
                ]),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: (MediaQuery.sizeOf(context).width * 0.52).clamp(140.0, 220.0),
                child: DGButton(key: const ValueKey('cart-go'), label: l.cartPageCheckoutShort, height: 50, expand: true, onPressed: onGo),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
