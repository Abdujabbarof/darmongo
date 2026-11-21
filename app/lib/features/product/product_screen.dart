// S13 — Mahsulot sahifasi (I03 qobig‘i): sayt `app/[locale]/(site)/mahsulot/[id]/page.tsx`, `ProductBuy.tsx`, `ProductTabs.tsx`.
// Narx — katalog narxi (ma’lumot uchun); savat va buyurtmada yakuniy narx POST /checkout/quote dan. Sharhlar — D-56, yashirin.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_state.dart';
import '../cart/cart.dart';
import '../catalog/models.dart';
import '../catalog/nav.dart';
import '../catalog/query.dart';
import '../catalog/widgets.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import '../startup/startup.dart';
import 'quick_buy_sheet.dart';

String _seg(String name) => Uri.encodeComponent(name);

/// «2026-yil dekabrgacha» / «до декабря 2026 г.» (sayt `expiryLabel`).
String expiryLabel(DateTime d, String locale) {
  const uz = ['yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun', 'iyul', 'avgust', 'sentabr', 'oktabr', 'noyabr', 'dekabr'];
  const ru = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];
  return locale == 'ru' ? 'до ${ru[d.month - 1]} ${d.year} г.' : '${d.year}-yil ${uz[d.month - 1]}gacha';
}

bool canSplit(Product p) => p.partialSaleAllowed && p.unitsPerPack > 1;

/// «Qadoq» / «Blister».
String modeLabel(L l, Product p, CartMode mode, String locale) => mode == CartMode.unit ? capitalize(unitName(p, locale)) : l.pdpPack;

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  CartMode mode = CartMode.pack;
  int qty = 1;
  final _infoKey = GlobalKey();
  final _analogsKey = GlobalKey();
  String? _open;

  void _add(Product p, String name) => addToCart(context, ref, productId: p.id, name: name, mode: mode, qty: qty);

  /// M4 faqat kirgan mijozga; mehmon — S21, kirgandan keyin shu oyna ochiladi (sayt `?buy=1`).
  Future<void> _quick(Product p, String name) async {
    if (!ref.read(sessionProvider).loggedIn) {
      final ok = await context.push<bool>('/login');
      if (ok != true || !mounted) return;
    }
    await showQuickBuy(context, p: p, name: name, mode: mode, qty: qty);
  }

  void _scrollTo(GlobalKey k) {
    final c = k.currentContext;
    if (c != null) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final async = ref.watch(productPageProvider(widget.id));
    final page = async.value;
    final p = page?.product;

    Widget body;
    if (page != null) {
      body = _content(context, page, locale);
    } else if (async.hasError) {
      body = ListView(padding: const EdgeInsets.all(DG.pad), children: [
        const SizedBox(height: 20),
        ErrorState(onRetry: () => ref.invalidate(productPageProvider(widget.id))),
      ]);
    } else if (async.isLoading) {
      body = const _Skeleton();
    } else {
      body = FullState(icon: 'search', title: l.appNotFoundTitle, text: l.appNotFoundText);
    }

    return Scaffold(
      appBar: InnerAppBar(
        title: l.appProductTitle,
        actions: [if (p != null) _AppBarHeart(p: p)],
      ),
      body: body,
      bottomNavigationBar: p == null ? null : _StickyBar(p: p, mode: mode, qty: qty, onAdd: () => _add(p, productName(p, locale))),
    );
  }

  Widget _content(BuildContext context, ProductPage page, String locale) {
    final l = L.of(context);
    final p = page.product;
    final ins = page.instruction;
    final name = productName(p, locale);
    final rawUnit = locale == 'ru' ? p.unitNameRu : p.unitNameUz;

    final facts = <(String, String, String?)>[
      if (p.inn.isNotEmpty) (l.pdpFactInn, substanceLabel(p.inn), '/substances/${_seg(p.inn)}'),
      if (p.manufacturer.isNotEmpty)
        (l.pdpFactMaker, p.country.isNotEmpty ? '${p.manufacturer}, ${countryLabel(p.country, locale)}' : p.manufacturer, '/makers/${_seg(p.manufacturer)}'),
      if (p.brand.isNotEmpty) (l.pdpFactBrand, p.brand, '/brands/${_seg(p.brand)}'),
      if (p.form.isNotEmpty) (l.pdpFactForm, capitalize(formLabel(p.form, locale)), '/forms/${_seg(p.form)}'),
      if (p.unitsPerPack > 1 && rawUnit.isNotEmpty) (l.pdpFactPack, l.pdpFactPackValue(p.unitsPerPack, rawUnit), null),
      if (ins.storage.trim().isNotEmpty) (l.pdpFactStorage, ins.storage, null),
      if (page.nearestExpiry != null) (l.pdpFactExpiry, expiryLabel(page.nearestExpiry!, locale), null),
    ];
    final instruction = [
      (l.pdpInsComposition, ins.composition),
      (l.pdpInsIndications, ins.indications),
      (l.pdpInsContraindications, ins.contraindications),
      (l.pdpInsDosage, ins.dosage),
      (l.pdpInsSideEffects, ins.sideEffects),
      (l.pdpInsStorage, ins.storage),
    ].where((s) => s.$2.trim().isNotEmpty).toList();
    final description = ins.description.trim();

    Widget pad(Widget c) => Padding(padding: const EdgeInsets.symmetric(horizontal: DG.pad), child: c);

    return RefreshIndicator(
      color: DG.primaryD,
      onRefresh: () => ref.refresh(productPageProvider(widget.id).future),
      child: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 40),
        children: [
          pad(_Gallery(url: p.imageUrl, name: name)),
          const SizedBox(height: 20),
          pad(Semantics(header: true, child: Text(name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 30 / 22, color: DG.ink)))),
          const SizedBox(height: 12),
          pad(_Badges(p: p, unit: rawUnit.isEmpty ? 'blister' : rawUnit)),
          if (facts.isNotEmpty) ...[
            const SizedBox(height: 24),
            pad(_Facts(facts: facts)),
          ],
          if (instruction.isNotEmpty)
            pad(Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () {
                  setState(() => _open = 'instruction');
                  WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(_infoKey));
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(l.pdpReadInstruction,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700, color: DG.primaryD, decoration: TextDecoration.underline, decorationColor: DG.primaryD)),
                  ),
                ),
              ),
            )),
          const SizedBox(height: 12),
          pad(Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const DGIcon('doc', size: 18, color: DG.ink2),
              const SizedBox(width: 12),
              Expanded(
                child: Text(ins.contraindications.trim().isNotEmpty ? l.pdpWarnContra : l.pdpWarnConsult,
                    style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13)),
              ),
            ]),
          )),
          const SizedBox(height: 20),
          pad(_BuyBox(
            p: p,
            mode: mode,
            qty: qty,
            branchesWithStock: page.branchesWithStock,
            onMode: (m) => setState(() => mode = m),
            onQty: (v) => setState(() => qty = v),
            onAdd: () => _add(p, name),
            onQuick: () => _quick(p, name),
          )),
          const SizedBox(height: 40),
          pad(KeyedSubtree(
            key: _infoKey,
            child: _Accordion(
              open: _open,
              onToggle: (id) => setState(() => _open = _open == id ? null : id),
              panels: [
                if (description.isNotEmpty) ('description', l.pdpTabDescription, _Para(description)),
                if (instruction.isNotEmpty)
                  (
                    'instruction',
                    l.pdpTabInstruction,
                    Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (final s in instruction) ...[
                        Text(s.$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        _Para(s.$2),
                        const SizedBox(height: 20),
                      ],
                    ]),
                  ),
              ],
              links: [
                if (page.analogs.isNotEmpty) ('${l.pdpTabAnalogs} ${page.analogs.length}', () => _scrollTo(_analogsKey)),
                if (page.branchesWithStock > 0) ('${l.pdpTabBranches} ${page.branchesWithStock}', () => pushIn(context, '/product/${p.id}/branches')),
              ],
            ),
          )),
          if (page.analogs.isNotEmpty) ...[
            const SizedBox(height: 48),
            KeyedSubtree(
              key: _analogsKey,
              child: _Section(
                title: l.pdpAnalogsTitle,
                more: p.inn.isEmpty ? null : () => pushIn(context, '/substances/${_seg(p.inn)}'),
                items: page.analogs,
              ),
            ),
          ],
          if (page.alsoBought.isNotEmpty) ...[
            const SizedBox(height: 48),
            _Section(
              title: l.pdpAlsoTitle,
              more: page.category == null ? null : () => pushIn(context, '/c/${_seg(page.category!.slug)}'),
              items: page.alsoBought,
            ),
          ],
        ],
      ),
    );
  }
}

class _Para extends StatelessWidget {
  const _Para(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 22 / 14));
}

/// Galereya. Foto bo‘lsa — ramkani to‘ldiradi (cover, oq fon, ingichka chegara), nuqtalarsiz: mahsulotda bitta foto
/// (sayt W-59; fotolar kvadrat, mahsulot atrofida tepa-pastda ≥ 11% oq joy — cover 10% kesadi, mahsulot kesilmaydi).
/// Foto yo‘q — joy egallovchi (CLAUDE.md), ostida nuqtalar (core.py `dots`).
class _Gallery extends StatelessWidget {
  const _Gallery({required this.url, required this.name});
  final String url;
  final String name;

  @override
  Widget build(BuildContext context) => url.isNotEmpty
      ? AspectRatio(
          aspectRatio: 1 / 0.8,
          child: Container(
            key: const ValueKey('pdp-photo'),
            foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: DG.line)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: ColoredBox(
                color: DG.white,
                child: Image.network(url, fit: BoxFit.cover, semanticLabel: name, errorBuilder: (_, _, _) => const ImagePlaceholder(radius: 0)),
              ),
            ),
          ),
        )
      : ExcludeSemantics(
          child: Column(children: [
            const AspectRatio(aspectRatio: 1 / 0.8, child: ImagePlaceholder(radius: 24)),
            const SizedBox(height: 14),
            Row(key: const ValueKey('pdp-dots'), mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Container(
                  width: i == 0 ? 16 : 8,
                  height: 8,
                  decoration: BoxDecoration(color: i == 0 ? DG.primary : DG.line2, borderRadius: BorderRadius.circular(4)),
                ),
              ],
            ]),
          ]),
        );
}

class _Badges extends StatelessWidget {
  const _Badges({required this.p, required this.unit});
  final Product p;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    Widget badge(String text, Color bg, Color fg, {Color? border}) => Container(
          constraints: const BoxConstraints(minHeight: 24),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6), border: border == null ? null : Border.all(color: border)),
          child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
        );
    return Wrap(spacing: 8, runSpacing: 8, children: [
      if (p.isRx) badge(l.pdpBadgeRx, DG.white, DG.danger, border: DG.danger) else badge(l.pdpBadgeOtc, DG.soft, DG.primaryD),
      if (canSplit(p)) badge(l.pdpBadgeSplit(capitalize(unit)), DG.neutral, DG.ink),
      if (p.coldChain) badge(l.pdpBadgeCold, DG.soft, DG.primaryD),
      if (p.discountPercent > 0) badge('−${p.discountPercent}%', DG.ink, DG.white),
    ]);
  }
}

/// Xususiyatlar ro‘yxati: chapda nom (ink2), o‘ngda qiymat; ma’lumotnomaga havola — asosiy rangda.
class _Facts extends StatelessWidget {
  const _Facts({required this.facts});
  final List<(String, String, String?)> facts;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final labelW = (c.maxWidth * 0.42).clamp(110.0, 170.0);
        return Column(children: [
          for (final f in facts)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: labelW, child: Text(f.$1, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13))),
                const SizedBox(width: 12),
                Expanded(
                  child: f.$3 == null
                      ? Text(f.$2, style: const TextStyle(fontSize: 13, color: DG.ink, height: 18 / 13))
                      : Semantics(
                          link: true,
                          child: GestureDetector(
                            onTap: () => pushIn(context, f.$3!),
                            child: Text(f.$2, style: const TextStyle(fontSize: 13, color: DG.primaryD, height: 18 / 13)),
                          ),
                        ),
                ),
              ]),
            ),
        ]);
      });
}

/// Xarid bloki (S13 `buy-box`): rejim, narx, miqdor, «Savatga», «1 bosishda», filial va yetkazish ma’lumoti, sevimlilar.
class _BuyBox extends ConsumerWidget {
  const _BuyBox({
    required this.p,
    required this.mode,
    required this.qty,
    required this.branchesWithStock,
    required this.onMode,
    required this.onQty,
    required this.onAdd,
    required this.onQuick,
  });

  final Product p;
  final CartMode mode;
  final int qty;
  final int branchesWithStock;
  final ValueChanged<CartMode> onMode;
  final ValueChanged<int> onQty;
  final VoidCallback onAdd;
  final VoidCallback onQuick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final branch = ref.watch(branchProvider);
    final settings = ref.watch(publicSettingsProvider);
    final split = canSplit(p);
    final unit = unitName(p, locale);
    final price = mode == CartMode.unit ? p.unitPrice : p.packPrice;
    final sub = mode == CartMode.unit
        ? l.pdpWholePack(formatPrice(p.packPrice, locale))
        : split
            ? l.pdpPackHas(p.unitsPerPack, formatPrice(p.unitPrice, locale), unit)
            : null;
    final inBranch = p.availableInBranch ?? 0;
    final district = branch == null ? '' : branchDistrict(branch.name);
    final packs = inBranch ~/ math.max(1, p.unitsPerPack);
    final fav = watchFavorite(ref, p);

    Widget info(String icon, String title, String text, {bool big = false, Color iconColor = DG.ink}) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: DGIcon(icon, size: 18, color: iconColor)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: big ? 14 : 13, fontWeight: FontWeight.w700, color: DG.ink, height: 18 / 13)),
              const SizedBox(height: 2),
              Text(text, style: const TextStyle(fontSize: 12, color: DG.ink2, height: 16 / 12)),
            ]),
          ),
        ]);

    return Container(
      key: const ValueKey('buy-box'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: DG.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (split) ...[
          DGSegmented<CartMode>(
            key: const ValueKey('mode-segment'),
            semanticsLabel: l.pdpModeAria,
            items: [(CartMode.pack, l.pdpPack), (CartMode.unit, capitalize(unit))],
            value: mode,
            onChanged: onMode,
          ),
          const SizedBox(height: 24),
        ],
        Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.end, children: [
          Text(formatPrice(price, locale),
              key: const ValueKey('pdp-price'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.15, color: DG.ink)),
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(mode == CartMode.unit ? l.pdpOne(unit) : l.pdpOnePack, style: const TextStyle(fontSize: 14, color: DG.ink2)),
          ),
          if (mode == CartMode.pack && p.oldPrice != null && p.oldPrice! > p.packPrice)
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(formatPrice(p.oldPrice!, locale),
                  style: const TextStyle(fontSize: 14, color: DG.ink3, decoration: TextDecoration.lineThrough, decorationColor: DG.ink3)),
            ),
        ]),
        if (sub != null) ...[const SizedBox(height: 4), Text(sub, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13))],
        const SizedBox(height: 20),
        // Tanlagich va «Savatga» bir qatorda; tor ekranda yoki katta shriftda yozuv sig‘masa — tugma tanlagich ostida.
        LayoutBuilder(builder: (context, c) {
          final label = p.inStock ? l.pdpToCart : l.pdpOutOfStock;
          final stepper = QtyStepper(value: qty, onChanged: onQty, height: 48, width: 124, label: l.pdpQtyAria);
          final add = DGButton(key: const ValueKey('pdp-add'), label: label, icon: 'cart', height: 48, expand: true, onPressed: p.inStock ? onAdd : null);
          if (c.maxWidth >= stepper.width + 12 + DGButton.naturalWidth(context, label, icon: true)) {
            return Row(children: [stepper, const SizedBox(width: 12), Expanded(child: add)]);
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Align(alignment: AlignmentDirectional.centerStart, child: stepper),
            const SizedBox(height: 12),
            add,
          ]);
        }),
        const SizedBox(height: 12),
        DGButton(
          key: const ValueKey('quick-buy-open'),
          label: l.pdpQuickBuy,
          kind: ButtonKind.outline,
          height: 48,
          expand: true,
          onPressed: p.inStock ? onQuick : null,
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            KeyedSubtree(
              key: const ValueKey('pdp-branch-stock'),
              child: info(
                'pin',
                inBranch > 0 ? l.pdpInBranch(district) : l.pdpNotInBranch(district),
                inBranch > 0
                    ? split
                        ? l.pdpStockSplit(packs, unit, inBranch)
                        : l.pdpStockPacks(packs)
                    : p.inStock
                        ? l.pdpOtherBranches
                        : l.pdpNowhere,
                big: true,
                iconColor: DG.primaryD,
              ),
            ),
            const SizedBox(height: 16),
            info('box', l.pdpPickupFree, inBranch > 0 ? l.pdpPickupReady(settings?.prepMinutes ?? 10) : l.pdpPickupOther),
            const SizedBox(height: 16),
            p.deliveryAllowed
                ? info('scooter', l.pdpDeliveryFee(formatPrice(settings?.deliveryFee ?? 0, locale)),
                    l.pdpDeliveryFree(formatPrice(settings?.freeDeliveryThreshold ?? 0, locale)))
                : info('scooter', l.pdpNoDelivery, p.isRx ? l.pdpNoDeliveryRx : l.pdpNoDeliveryCold),
            if (branchesWithStock > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  link: true,
                  child: InkWell(
                    onTap: () => pushIn(context, '/product/${p.id}/branches'),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(l.pdpBranchesMap(branchesWithStock),
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: DG.primaryD,
                                decoration: TextDecoration.underline,
                                decorationColor: DG.primaryD)),
                      ),
                    ),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 4),
        Semantics(
          button: true,
          toggled: fav,
          child: InkWell(
            onTap: () => toggleFavorite(context, ref, p, fav),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(children: [
                DGIcon('heart', size: 18, color: fav ? DG.danger : DG.ink, filled: fav),
                const SizedBox(width: 10),
                Text(fav ? l.pdpUnfavorite : l.pdpFavorite, style: const TextStyle(fontSize: 14, color: DG.ink)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

/// I03 paneli: yurak (sevimlilar).
class _AppBarHeart extends ConsumerWidget {
  const _AppBarHeart({required this.p});
  final Product p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final fav = watchFavorite(ref, p);
    return IconButton(
      tooltip: fav ? l.productUnfavorite : l.productFavorite,
      isSelected: fav,
      onPressed: () => toggleFavorite(context, ref, p, fav),
      icon: DGIcon('heart', size: 22, color: fav ? DG.danger : DG.ink, filled: fav),
    );
  }
}

/// Yig‘iladigan bo‘limlar (sayt < 600 px): Tavsif, Yo‘riqnoma; «Analoglar N», «Filiallarda N» — havola qatorlari.
class _Accordion extends StatelessWidget {
  const _Accordion({required this.panels, required this.links, required this.open, required this.onToggle});

  final List<(String, String, Widget)> panels;
  final List<(String, VoidCallback)> links;
  final String? open;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, Widget trailing, VoidCallback onTap, {bool? expanded}) => Semantics(
          button: true,
          expanded: expanded,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(children: [
                Expanded(child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: DG.ink))),
                trailing,
              ]),
            ),
          ),
        );
    return Container(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: DG.line))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (id, label, body) in panels)
          Container(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              row(
                label,
                AnimatedRotation(turns: open == id ? 0.5 : 0, duration: const Duration(milliseconds: 150), child: const DGIcon('chev-d', size: 16, color: DG.ink2)),
                () => onToggle(id),
                expanded: open == id,
              ),
              if (open == id) Padding(padding: const EdgeInsets.only(bottom: 8), child: body),
            ]),
          ),
        for (final (label, onTap) in links)
          Container(
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
            child: row(label, const DGIcon('chev-r', size: 16, color: DG.ink2), onTap),
          ),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.items, this.more});
  final String title;
  final List<Product> items;
  final VoidCallback? more;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: DG.pad),
        child: SectionTitle(title: title, bottom: 18, action: more == null ? null : SeeAllLink(label: l.commonAll, onTap: more!)),
      ),
      ProductCarousel(items: items),
    ]);
  }
}

/// Pastda qotib turadigan panel (I03 `qotirilgan-panel`): narx × miqdor, rejim va miqdor, «Savatga».
class _StickyBar extends ConsumerWidget {
  const _StickyBar({required this.p, required this.mode, required this.qty, required this.onAdd});
  final Product p;
  final CartMode mode;
  final int qty;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final price = (mode == CartMode.unit ? p.unitPrice : p.packPrice) * qty;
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
                  OneLine(Text(formatPrice(price, locale),
                      maxLines: 1, softWrap: false, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: DG.ink))),
                  const SizedBox(height: 2),
                  Text(l.pdpStickySub(modeLabel(l, p, mode, locale).toLowerCase(), qty),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: DG.ink2)),
                ]),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: math.min(220.0, MediaQuery.sizeOf(context).width * 0.48),
                child: DGButton(
                  key: const ValueKey('sticky-add'),
                  label: p.inStock ? l.pdpToCart : l.pdpOutOfStock,
                  height: 48,
                  expand: true,
                  onPressed: p.inStock ? onAdd : null,
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(DG.pad),
        children: const [
          AspectRatio(aspectRatio: 1 / 0.8, child: Skeleton(radius: 24)),
          SizedBox(height: 28),
          Skeleton(height: 24, width: 260),
          SizedBox(height: 14),
          Skeleton(height: 22, width: 160),
          SizedBox(height: 28),
          Skeleton(height: 220, radius: 22),
        ],
      );
}
