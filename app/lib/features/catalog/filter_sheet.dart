// M6 — filtrlar: to‘liq ekran, sarlavha «Filtrlar», «Tozalash», faol chiplar, guruhlar, «Ko‘rsatish — N ta».
// Sayt `Listing.tsx` (FilterSheet) va `FilterPanel.tsx` porti: panel qoralama bilan ishlaydi, natija soni 300 ms dan keyin oldindan so‘raladi.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_state.dart';
import 'catalog_data.dart';
import 'models.dart';
import 'query.dart';

/// M6 ni ochadi; «Ko‘rsatish» bosilsa — qo‘llanadigan filtrlar, yopilsa — null.
Future<Filters?> showFilterSheet(BuildContext context, {required ListingData data, required BaseQuery base, required Set<String> hide}) =>
    Navigator.of(context, rootNavigator: true).push<Filters>(MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => FilterSheet(data: data, base: base, hide: hide),
    ));

/// Faol filtr chiplari (sayt `useActiveChips`).
List<({String key, String label, Filters next})> activeChips(Filters f, Facets facets, L l, String locale, SelectedBranch? branch) {
  final out = <({String key, String label, Filters next})>[];
  if (f.rx.isNotEmpty) out.add((key: 'rx', label: f.rx == 'otc' ? l.filtersOtc : l.filtersRxOnly, next: f.copyWith(rx: '')));
  if (f.inBranch) {
    out.add((
      key: 'in_branch',
      label: branch != null ? l.filtersInBranchShort(branchDistrict(branch.name)) : l.filtersInBranchAny,
      next: f.copyWith(inBranch: false),
    ));
  }
  if (f.delivery) out.add((key: 'delivery', label: l.filtersDeliveryAllowed, next: f.copyWith(delivery: false)));
  if (f.partial) out.add((key: 'partial', label: l.filtersPartialLabel, next: f.copyWith(partial: false)));
  for (final g in ListGroup.values) {
    for (final v in f.group(g)) {
      final label = switch (g) {
        ListGroup.tag => facets.tags.where((t) => t.slug == v).map((t) => tagName(t, locale)).firstOrNull ?? v,
        ListGroup.form => formLabel(v, locale),
        ListGroup.country => countryLabel(v, locale),
        ListGroup.brand => v,
      };
      out.add((key: '${g.name}:$v', label: label, next: f.withGroup(g, f.group(g).where((x) => x != v).toList())));
    }
  }
  if (f.priceMin != null || f.priceMax != null) {
    final label = f.priceMin != null && f.priceMax != null
        ? '${formatPrice(f.priceMin!, locale)} – ${formatPrice(f.priceMax!, locale)}'
        : f.priceMin != null
            ? l.filtersPriceFromChip(formatPrice(f.priceMin!, locale))
            : l.filtersPriceToChip(formatPrice(f.priceMax ?? 0, locale));
    out.add((key: 'price', label: label, next: f.copyWith(priceMin: () => null, priceMax: () => null)));
  }
  return out;
}

class FilterSheet extends ConsumerStatefulWidget {
  const FilterSheet({super.key, required this.data, required this.base, required this.hide});
  final ListingData data;
  final BaseQuery base;
  final Set<String> hide;

  @override
  ConsumerState<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<FilterSheet> {
  late Filters draft = widget.data.filters;
  ({String key, int total})? preview;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void set(Filters f) {
    setState(() => draft = f);
    _timer?.cancel();
    if (f == widget.data.filters) return;
    final key = f.key;
    _timer = Timer(const Duration(milliseconds: 300), () async {
      try {
        final total = await ref.read(catalogRepoProvider).previewCount(widget.base, f, ref.read(branchIdProvider));
        if (mounted) setState(() => preview = (key: key, total: total));
      } catch (_) {
        // oldindan so‘rov muvaffaqiyatsiz — tugma «Ko‘rsatish» bo‘lib qoladi
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final branch = ref.watch(branchProvider);
    final dirty = draft != widget.data.filters;
    final count = !dirty ? widget.data.total : (preview?.key == draft.key ? preview!.total : null);
    final chips = activeChips(draft, widget.data.facets, l, locale, branch);

    return Scaffold(
      key: const ValueKey('filter-sheet'),
      backgroundColor: DG.white,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
            child: Row(children: [
              IconButton(tooltip: l.commonClose, onPressed: () => Navigator.of(context).pop(), icon: const DGIcon('close', size: 20, color: DG.ink)),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l.filtersTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: DG.ink)),
                ),
              ),
              TextButton(
                onPressed: () => set(Filters.empty),
                style: TextButton.styleFrom(foregroundColor: DG.danger, minimumSize: const Size(44, 44), padding: const EdgeInsets.symmetric(horizontal: 10)),
                child: Text(l.filtersClearShort, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ]),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(DG.pad, 20, DG.pad, 24),
              children: [
                if (chips.isNotEmpty) ...[
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final c in chips)
                      Semantics(
                        button: true,
                        label: l.filtersRemoveChip(c.label),
                        excludeSemantics: true,
                        child: InkWell(
                          onTap: () => set(c.next),
                          borderRadius: BorderRadius.circular(22),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 44),
                            alignment: Alignment.center,
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 36),
                              padding: const EdgeInsets.fromLTRB(12, 6, 14, 6),
                              decoration: BoxDecoration(color: DG.ink, borderRadius: BorderRadius.circular(20)),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                const DGIcon('close', size: 12, strokeWidth: 2, color: DG.white),
                                const SizedBox(width: 6),
                                Flexible(child: Text(c.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: DG.white))),
                              ]),
                            ),
                          ),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 12),
                ],
                FilterPanel(draft: draft, set: set, facets: widget.data.facets, priceRange: widget.data.priceRange, hide: widget.hide),
              ],
            ),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(color: DG.white, border: Border(top: BorderSide(color: DG.line))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(DG.pad, 12, DG.pad, 12),
                child: DGButton(
                  key: const ValueKey('filters-apply'),
                  label: count == null ? l.listingShow : l.listingShowCount(count),
                  expand: true,
                  height: 50,
                  onPressed: () => Navigator.of(context).pop(draft),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Filtr guruhlari — screens_a.py `filter_sidebar()`: guruhlar yig‘iladi, 4 tadan ortig‘i «Yana ko‘rsatish» ostida.
class FilterPanel extends ConsumerWidget {
  const FilterPanel({super.key, required this.draft, required this.set, required this.facets, required this.priceRange, required this.hide});
  final Filters draft;
  final ValueChanged<Filters> set;
  final Facets facets;
  final PriceRangeData priceRange;
  final Set<String> hide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final branch = ref.watch(branchProvider);
    final place = branch == null ? '' : branchDistrict(branch.name);
    ValueChanged<(String, bool)> toggleIn(ListGroup g) => (e) {
          final cur = draft.group(g);
          set(draft.withGroup(g, e.$2 ? [...cur, e.$1] : cur.where((x) => x != e.$1).toList()));
        };

    return Column(
      key: const ValueKey('filter-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Group(title: l.filtersAvailability, first: true, children: [
          _Toggle(
            checked: draft.inBranch,
            onChanged: (v) => set(draft.copyWith(inBranch: v)),
            label: place.isNotEmpty ? l.filtersInBranch(place) : l.filtersInBranchAny,
            disabled: branch == null,
          ),
          _Toggle(checked: draft.delivery, onChanged: (v) => set(draft.copyWith(delivery: v)), label: l.filtersDeliveryAllowed),
        ]),
        if (!hide.contains('rx'))
          _Group(title: l.filtersRx, children: [
            _Check(checked: draft.rx == 'otc', onChanged: (on) => set(draft.copyWith(rx: on ? 'otc' : '')), label: l.filtersOtc, count: facets.otc),
            _Check(checked: draft.rx == 'rx', onChanged: (on) => set(draft.copyWith(rx: on ? 'rx' : '')), label: l.filtersRxOnly, count: facets.rx),
          ]),
        _Group(title: l.filtersPartial, children: [
          _Check(checked: draft.partial, onChanged: (on) => set(draft.copyWith(partial: on)), label: l.filtersPartialLabel, count: facets.partialSale),
        ]),
        if (!hide.contains('tag') && facets.tags.isNotEmpty)
          _Group(title: l.filtersSymptom, children: [
            _CheckList(
              options: [for (final t in facets.tags) (value: t.slug, label: tagName(t, locale), count: t.count)],
              selected: draft.tag,
              onToggle: toggleIn(ListGroup.tag),
            ),
          ]),
        if (!hide.contains('form') && facets.forms.isNotEmpty)
          _Group(title: l.filtersForm, children: [
            _CheckList(
              options: [for (final f in facets.forms) (value: f.value, label: formLabel(f.value, locale), count: f.count)],
              selected: draft.form,
              onToggle: toggleIn(ListGroup.form),
            ),
          ]),
        if (priceRange.max > 0) _Group(title: l.filtersPrice, children: [_PriceRange(draft: draft, set: set, range: priceRange)]),
        if (!hide.contains('brand') && facets.brands.isNotEmpty)
          _Group(title: l.filtersBrand, children: [
            _CheckList(
              options: [for (final b in facets.brands) (value: b.value, label: b.value, count: b.count)],
              selected: draft.brand,
              onToggle: toggleIn(ListGroup.brand),
            ),
          ]),
        if (!hide.contains('country') && facets.countries.isNotEmpty)
          _Group(title: l.filtersCountry, children: [
            _CheckList(
              options: [for (final c in facets.countries) (value: c.value, label: countryLabel(c.value, locale), count: c.count)],
              selected: draft.country,
              onToggle: toggleIn(ListGroup.country),
            ),
          ]),
      ],
    );
  }
}

class _Group extends StatefulWidget {
  const _Group({required this.title, required this.children, this.first = false});
  final String title;
  final List<Widget> children;
  final bool first;

  @override
  State<_Group> createState() => _GroupState();
}

class _GroupState extends State<_Group> {
  bool open = true;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.only(top: widget.first ? 0 : 12, bottom: 12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: () => setState(() => open = !open),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(children: [
                  Expanded(child: Text(widget.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink))),
                  DGIcon(open ? 'chev-u' : 'chev-d', size: 16, color: DG.ink2),
                ]),
              ),
            ),
          ),
          if (open) ...[const SizedBox(height: 2), ...widget.children],
        ]),
      );
}

/// Kalit (sayt `Toggle`): 40×24, yoqilgani — asosiy rang.
class _Toggle extends StatelessWidget {
  const _Toggle({required this.checked, required this.onChanged, required this.label, this.disabled = false});
  final bool checked;
  final ValueChanged<bool> onChanged;
  final String label;
  final bool disabled;

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: checked,
        enabled: !disabled,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: disabled ? null : () => onChanged(!checked),
          child: Opacity(
            opacity: disabled ? 0.5 : 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 40,
                  height: 24,
                  padding: const EdgeInsets.all(3),
                  alignment: checked ? Alignment.centerRight : Alignment.centerLeft,
                  decoration: BoxDecoration(color: checked ? DG.primary : DG.line2, borderRadius: BorderRadius.circular(12)),
                  child: Container(width: 18, height: 18, decoration: const BoxDecoration(color: DG.white, shape: BoxShape.circle)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: DG.ink, height: 18 / 14))),
              ]),
            ),
          ),
        ),
      );
}

/// Belgilash katagi (sayt `Check`): 18 px, belgilangani — asosiy rang, ichida siyoh rangli belgi; yonida son.
class _Check extends StatelessWidget {
  const _Check({required this.checked, required this.onChanged, required this.label, this.count});
  final bool checked;
  final ValueChanged<bool> onChanged;
  final String label;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final muted = count == 0 && !checked;
    return Semantics(
      checked: checked,
      label: count == null ? label : '$label, $count',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onChanged(!checked),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: checked ? DG.primary : DG.white,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: checked ? DG.primary : DG.line2, width: 1.4),
              ),
              alignment: Alignment.center,
              child: checked ? const DGIcon('check', size: 14, strokeWidth: 2.4, color: DG.ink) : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: label, style: TextStyle(fontSize: 14, color: muted ? DG.ink3 : DG.ink)),
                if (count != null) TextSpan(text: '  $count', style: const TextStyle(fontSize: 12, color: DG.ink3)),
              ])),
            ),
          ]),
        ),
      ),
    );
  }
}

class _CheckList extends StatefulWidget {
  const _CheckList({required this.options, required this.selected, required this.onToggle});
  final List<({String value, String label, int count})> options;
  final List<String> selected;
  final ValueChanged<(String, bool)> onToggle;

  @override
  State<_CheckList> createState() => _CheckListState();
}

class _CheckListState extends State<_CheckList> {
  static const visible = 4;
  bool all = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    // Tanlanganlar har doim ko‘rinadi; qolganlari — API tartibida (soni bo‘yicha).
    final sorted = [...widget.options]..sort((a, b) => (widget.selected.contains(b.value) ? 1 : 0) - (widget.selected.contains(a.value) ? 1 : 0));
    final limit = visible > widget.selected.length ? visible : widget.selected.length;
    final shown = all ? sorted : sorted.take(limit).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final o in shown)
        _Check(checked: widget.selected.contains(o.value), onChanged: (on) => widget.onToggle((o.value, on)), label: o.label, count: o.count),
      if (sorted.length > limit)
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            button: true,
            expanded: all,
            child: InkWell(
              onTap: () => setState(() => all = !all),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Align(
                  widthFactor: 1,
                  child: Text(all ? l.filtersShowLess : l.filtersShowMore(sorted.length - shown.length),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: DG.primaryD)),
                ),
              ),
            ),
          ),
        ),
    ]);
  }
}

/// Narx: ikki maydon + ikki tomonlama slayder (qadam 1000 yoki 100) — sayt `PriceRange`.
class _PriceRange extends StatelessWidget {
  const _PriceRange({required this.draft, required this.set, required this.range});
  final Filters draft;
  final ValueChanged<Filters> set;
  final PriceRangeData range;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lo = (draft.priceMin ?? range.min).clamp(range.min, range.max);
    final hi = (draft.priceMax ?? range.max).clamp(range.min, range.max);
    final span = range.max - range.min < 1 ? 1 : range.max - range.min;
    final step = span > 100000 ? 1000 : 100;
    int? norm(int v, int edge) => v == edge ? null : v;

    return Column(children: [
      const SizedBox(height: 6),
      Row(children: [
        Expanded(
          child: _PriceField(
            value: draft.priceMin,
            hint: l.filtersPriceFrom,
            label: l.filtersPriceFromAria,
            onChanged: (v) => set(draft.copyWith(priceMin: () => v)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PriceField(
            value: draft.priceMax,
            hint: l.filtersPriceTo,
            label: l.filtersPriceToAria,
            onChanged: (v) => set(draft.copyWith(priceMax: () => v)),
          ),
        ),
      ]),
      if (range.max > range.min) ...[
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: DG.primary,
            inactiveTrackColor: DG.line,
            overlayColor: DG.primary.withValues(alpha: 0.12),
            rangeThumbShape: const _RingThumb(),
            showValueIndicator: ShowValueIndicator.never,
            rangeTickMarkShape: const RoundRangeSliderTickMarkShape(tickMarkRadius: 0),
          ),
          child: RangeSlider(
            min: range.min.toDouble(),
            max: range.max.toDouble(),
            divisions: (span / step).ceil().clamp(1, 1000),
            values: RangeValues(lo.toDouble(), (hi < lo ? lo : hi).toDouble()),
            semanticFormatterCallback: (v) => groupThousands(v),
            onChanged: (v) {
              final a = v.start.round().clamp(range.min, range.max);
              final b = v.end.round().clamp(range.min, range.max);
              set(draft.copyWith(priceMin: () => norm(a, range.min), priceMax: () => norm(b, range.max)));
            },
          ),
        ),
      ],
    ]);
  }
}

class _RingThumb extends RangeSliderThumbShape {
  const _RingThumb();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) => const Size.fromRadius(10);

  @override
  void paint(PaintingContext context, Offset center,
      {required Animation<double> activationAnimation,
      required Animation<double> enableAnimation,
      bool isDiscrete = false,
      bool isEnabled = false,
      bool? isOnTop,
      required SliderThemeData sliderTheme,
      TextDirection? textDirection,
      Thumb? thumb,
      bool? isPressed}) {
    final c = context.canvas;
    c.drawCircle(center, 9, Paint()..color = DG.white);
    c.drawCircle(
        center,
        8,
        Paint()
          ..color = DG.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
  }
}

/// Narx maydoni: faqat raqamlar, ming xonalari bo‘shliq bilan (sayt `groupThousands`).
class _PriceField extends StatefulWidget {
  const _PriceField({required this.value, required this.hint, required this.label, required this.onChanged});
  final int? value;
  final String hint;
  final String label;
  final ValueChanged<int?> onChanged;

  @override
  State<_PriceField> createState() => _PriceFieldState();
}

class _PriceFieldState extends State<_PriceField> {
  late final ctrl = TextEditingController(text: _fmt(widget.value));

  static String _fmt(int? v) => v == null ? '' : groupThousands(v);

  @override
  void didUpdateWidget(covariant _PriceField old) {
    super.didUpdateWidget(old);
    final t = _fmt(widget.value);
    if (ctrl.text != t) ctrl.value = TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: widget.label,
        child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)],
        onChanged: (s) => widget.onChanged(s.isEmpty ? null : int.tryParse(s)),
        style: const TextStyle(fontSize: 14, color: DG.ink),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(fontSize: 14, color: DG.ink3),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: DG.line2)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: DG.primaryD)),
        ),
      ));
}
