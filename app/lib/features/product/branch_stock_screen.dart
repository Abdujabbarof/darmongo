// S14 — Filiallarda mavjudlik: sayt `mahsulot/[id]/filiallar/page.tsx` + `components/product/BranchStockList.tsx`.
// GET /products/{id}/availability?lat&lng (yetkazish manzili tanlangan bo‘lsa — masofa bilan, saralangan).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/map_card.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_state.dart';
import '../catalog/models.dart';
import '../catalog/query.dart';
import '../catalog/widgets.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import 'product_screen.dart';

const _page = 6;

/// Qoldiq matni: qadoqda (bo‘lib sotilsa — qadoq va blister) — sayt `stockText`.
String stockText(L l, int units, int upp, String unit, bool split) {
  final packs = units ~/ (upp < 1 ? 1 : upp);
  return split ? l.pdpStockSplit(packs, unit, units) : l.pdpStockPacks(packs);
}

class BranchStockScreen extends ConsumerStatefulWidget {
  const BranchStockScreen({super.key, required this.id});
  final int id;

  @override
  ConsumerState<BranchStockScreen> createState() => _BranchStockScreenState();
}

class _BranchStockScreenState extends ConsumerState<BranchStockScreen> {
  String q = '';
  bool only247 = false;
  bool map = false;
  int limit = _page;
  int? focus; // qator bosilgan — xarita shu filialga markazlanadi
  int? picked; // xaritada belgi bosilgan — faol belgi va karta (xarita joyida qoladi)
  bool card = false; // planshet: belgi bosilgan — karta ochiq (× bilan yopiladi)

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final page = ref.watch(productPageProvider(widget.id));
    final b = ref.watch(branchProvider);
    final avail = ref.watch(availabilityProvider((id: widget.id, lat: b?.lat, lng: b?.lng)));
    final p = page.value?.product;

    Widget body;
    if (page.hasError && !page.hasValue || avail.hasError && !avail.hasValue) {
      body = ListView(padding: const EdgeInsets.all(DG.pad), children: [
        const SizedBox(height: 20),
        ErrorState(onRetry: () {
          ref.invalidate(productPageProvider(widget.id));
          ref.invalidate(availabilityProvider((id: widget.id, lat: b?.lat, lng: b?.lng)));
        }),
      ]);
    } else if (page.hasValue && p == null) {
      body = FullState(icon: 'search', title: l.appNotFoundTitle, text: l.appNotFoundText);
    } else if (p == null || !avail.hasValue) {
      body = ListView(padding: const EdgeInsets.all(DG.pad), children: const [
        Skeleton(height: 26, width: 220),
        SizedBox(height: 20),
        Skeleton(height: 56),
        SizedBox(height: 20),
        Skeleton(height: 140, radius: 18),
        SizedBox(height: 12),
        Skeleton(height: 140, radius: 18),
      ]);
    } else {
      body = _content(context, l, locale, p, avail.value!, b);
    }
    return Scaffold(appBar: InnerAppBar(title: l.branchStockCrumb), body: body);
  }

  Widget _content(BuildContext context, L l, String locale, Product product, List<BranchStock> items, SelectedBranch? current) {
    final split = canSplit(product);
    final unit = unitName(product, locale);
    final name = productName(product, locale);
    final s = q.trim().toLowerCase();
    final inStock = items.where((x) => x.availableUnits > 0).toList();
    final filtered = inStock
        .where((x) => (!only247 || x.branch.is247) && (s.isEmpty || '${x.branch.name} ${x.branch.district} ${x.branch.address}'.toLowerCase().contains(s)))
        .toList();
    final shown = filtered.take(limit).toList();
    final nearestId = filtered.isNotEmpty && filtered.first.branch.distanceKm != null ? filtered.first.branch.id : null;
    final wide = MediaQuery.sizeOf(context).width >= 600;

    // Faol belgi — bosilgan belgi yoki qator filiali, aks holda tanlangan filial (sayt bilan bir xil). Karta — shu filial haqida.
    final activeId = picked ?? focus ?? current?.id;
    final pins = [
      for (final x in filtered)
        MapPinData(id: x.branch.id, lat: x.branch.lat, lng: x.branch.lng, label: shortBranchName(x.branch.name), active: x.branch.id == activeId),
    ];
    final focusB = filtered.where((x) => x.branch.id == focus).firstOrNull;
    final activeB = filtered.where((x) => x.branch.id == activeId).firstOrNull;
    final mapBox = Container(
      key: const ValueKey('branch-stock-map'),
      height: wide ? 320 : 360,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: DG.map),
      clipBehavior: Clip.antiAlias,
      child: AppMap(
        pins: pins,
        fit: true,
        semanticLabel: l.branchStockMapLabel,
        focus: focusB == null ? null : LatLng(focusB.branch.lat, focusB.branch.lng),
        onPinTap: (id) {
          if (id is! int) return;
          setState(() {
            picked = id;
            card = true;
          });
        },
      ),
    );

    Future<void> pick(BranchStock x) async {
      await ref.read(branchProvider.notifier).select(x.branch);
      if (context.mounted) context.pop();
    }

    String stockOf(BranchStock x) => stockText(l, x.availableUnits, product.unitsPerPack, unit, split);

    // S14 dizayn izohi: «Pin bosilganda filial kartasi ochiladi»; mobil — «Xarita» tabida pastda tanlangan filial kartasi
    // (sayt `components/site/MapCard.tsx`). Telefonda karta doim (faol filial yoki izoh), planshetda — belgi bosilganda, × bilan.
    final List<Widget> mapCard;
    if (activeB != null && (!wide || card)) {
      mapCard = [
        const SizedBox(height: 12),
        _BranchRow(
          key: const ValueKey('map-card'),
          x: activeB,
          nearest: activeB.branch.id == nearestId,
          stock: stockOf(activeB),
          onPick: () => pick(activeB),
          onClose: wide ? () => setState(() => card = false) : null,
        ),
      ];
    } else if (activeB == null && !wide) {
      mapCard = const [SizedBox(height: 12), MapHint()];
    } else {
      mapCard = const [];
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(DG.pad, 20, DG.pad, 40),
      children: [
        Semantics(header: true, child: Text(l.branchStockTitle(inStock.length), style: DGText.pageTitle(24))),
        const SizedBox(height: 16),
        Row(children: [
          const SizedBox(width: 56, height: 56, child: ImagePlaceholder(radius: 12)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink)),
              const SizedBox(height: 2),
              Text(
                split
                    ? l.branchStockPrices(formatPrice(product.packPrice, locale), unit, formatPrice(product.unitPrice, locale))
                    : l.branchStockPackPrice(formatPrice(product.packPrice, locale)),
                style: const TextStyle(fontSize: 13, color: DG.ink2),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 24),
        if (!wide) ...[
          DGSegmented<bool>(
            key: const ValueKey('branch-stock-view'),
            semanticsLabel: l.branchStockViewAria,
            items: [(false, l.branchStockList), (true, l.branchStockMap)],
            value: map,
            onChanged: (v) => setState(() => map = v),
          ),
          const SizedBox(height: 14),
        ],
        DGSearchField(
          hint: l.branchStockSearch,
          onChanged: (v) => setState(() {
            q = v;
            limit = _page;
          }),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Semantics(
            button: true,
            toggled: only247,
            child: InkWell(
              key: const ValueKey('chip-247'),
              borderRadius: BorderRadius.circular(22),
              onTap: () => setState(() => only247 = !only247),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: only247 ? DG.ink : DG.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: only247 ? DG.ink : DG.line2),
                ),
                child: Text('24/7', style: TextStyle(fontSize: 13, fontWeight: only247 ? FontWeight.w700 : FontWeight.w400, color: only247 ? DG.white : DG.ink)),
              ),
            ),
          ),
          if (wide) ...[
            const Spacer(),
            Text(l.branchStockNearestFirst, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: DG.ink)),
          ],
        ]),
        const SizedBox(height: 20),
        if (filtered.isEmpty)
          Container(
            key: const ValueKey('branch-stock-empty'),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(16)),
            child: Text(l.branchStockEmpty, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: DG.ink2)),
          )
        else ...[
          if (wide || map) ...[mapBox, ...mapCard, const SizedBox(height: 24)],
          if (wide || !map)
            Column(key: const ValueKey('branch-stock-list'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final x in shown) ...[
                _BranchRow(
                  x: x,
                  nearest: x.branch.id == nearestId,
                  stock: stockOf(x),
                  onPick: () => pick(x),
                  onFocus: () => setState(() {
                    focus = x.branch.id;
                    picked = null;
                  }),
                ),
                const SizedBox(height: 12),
              ],
              if (filtered.length > limit)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: DGButton(
                        label: l.branchStockMore(filtered.length - limit),
                        kind: ButtonKind.outline,
                        expand: true,
                        onPressed: () => setState(() => limit += 12),
                      ),
                    ),
                  ),
                ),
            ]),
        ],
      ],
    );
  }
}

/// Filial qatori (screens_b.py `branch_row`). Xarita kartasi ham shu; [onClose] — yuqori o‘ng burchakda × (planshet).
class _BranchRow extends ConsumerWidget {
  const _BranchRow({super.key, required this.x, required this.nearest, required this.stock, required this.onPick, this.onFocus, this.onClose});
  final BranchStock x;
  final bool nearest;
  final String stock;
  final VoidCallback onPick;
  final VoidCallback? onFocus;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final b = x.branch;
    final row = GestureDetector(
      onTap: onFocus,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: DG.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(shortBranchName(b.name), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: DG.ink)),
                if (nearest)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(6)),
                    child: Text(l.branchStockNearest, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DG.primaryD)),
                  ),
              ]),
            ),
            if (b.distanceKm != null) ...[
              const SizedBox(width: 12),
              Text(formatKm(b.distanceKm!, locale), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: DG.ink)),
            ],
            if (onClose != null) const SizedBox(width: 36), // × uchun joy
          ]),
          const SizedBox(height: 4),
          Text(b.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: DG.ink2)),
          const SizedBox(height: 12),
          Wrap(spacing: 16, runSpacing: 4, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              const DGIcon('clock', size: 14, color: DG.primaryD),
              const SizedBox(width: 6),
              Text(b.is247 ? l.branchStockOpen247 : l.branchStockOpen, style: const TextStyle(fontSize: 13, color: DG.primaryD)),
            ]),
            Text(l.branchStockStock(stock), style: const TextStyle(fontSize: 13, color: DG.ink)),
          ]),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: DGButton(label: l.branchStockPickHere, kind: ButtonKind.outline, height: 44, fontSize: 14, onPressed: onPick),
          ),
        ]),
      ),
    );
    if (onClose == null) return row;
    return Stack(children: [
      row,
      Positioned(top: 2, right: 2, child: MapCardClose(onClose: onClose!)),
    ]);
  }
}
