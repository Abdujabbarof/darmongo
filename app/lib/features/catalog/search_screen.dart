// S04 — Qidiruv: tepada maydon va tavsiyalar (sayt `SearchBox`: 250 ms, kamida 2 belgi), natijalar — tablar Dorilar / Moddalar / Brendlar
// (W-12; «Maqolalar» — yashirin, D-56). Sayt `web/app/[locale]/(site)/qidiruv/page.tsx`.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import 'catalog_data.dart';
import 'listing.dart';
import 'models.dart';
import 'nav.dart';
import 'query.dart';
import 'widgets.dart';

enum SearchTab { products, substances, brands }

/// Moddalar va brendlar (tab sonlari) + filtrsiz mahsulotlar soni — GET /substances?q, /brands?q, /products?q&limit=1.
final searchCountsProvider = FutureProvider.autoDispose.family<({int products, DirectoryList substances, DirectoryList brands}), String>((ref, q) async {
  final repo = ref.watch(catalogRepoProvider);
  final r = await Future.wait<Object>([
    repo.previewCount({'q': q}, Filters.empty, ref.watch(branchIdProvider)),
    repo.directory((kind: DirectoryKind.substances, q: q, letter: '', country: '')),
    repo.directory((kind: DirectoryKind.brands, q: q, letter: '', country: '')),
  ]);
  return (products: r[0] as int, substances: r[1] as DirectoryList, brands: r[2] as DirectoryList);
});

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});
  final String initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final ctrl = TextEditingController(text: widget.initialQuery);
  final focus = FocusNode();
  late String q = _clean(widget.initialQuery);
  String debounced = '';
  SearchTab tab = SearchTab.products;
  int? listingTotal;
  Timer? _timer;

  static String _clean(String s) {
    final t = s.trim();
    return t.length > 100 ? t.substring(0, 100) : t;
  }

  @override
  void initState() {
    super.initState();
    focus.addListener(() => setState(() {}));
    if (q.length < 2) WidgetsBinding.instance.addPostFrameCallback((_) => focus.requestFocus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    ctrl.dispose();
    focus.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 250), () => mounted ? setState(() => debounced = v.trim()) : null);
    setState(() {});
  }

  void _submit([String? v]) {
    final next = _clean(v ?? ctrl.text);
    if (next.isEmpty) return;
    focus.unfocus();
    setState(() {
      q = next;
      tab = SearchTab.products;
      listingTotal = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final typing = focus.hasFocus && ctrl.text.trim().isNotEmpty;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          _bar(l),
          Expanded(child: typing ? _Suggestions(q: debounced, typed: ctrl.text.trim(), onSubmit: _submit) : _results(l)),
        ]),
      ),
    );
  }

  Widget _bar(L l) => Container(
        height: 60,
        padding: const EdgeInsets.only(right: DG.pad),
        decoration: const BoxDecoration(color: DG.white, border: Border(bottom: BorderSide(color: DG.line))),
        child: Row(children: [
          SizedBox(
            width: 52,
            child: IconButton(tooltip: l.commonBack, onPressed: () => Navigator.of(context).maybePop(), icon: const DGIcon('chev-l', size: 22, color: DG.ink)),
          ),
          Expanded(
            child: Container(
              height: 44,
              decoration: const ShapeDecoration(color: DG.neutral, shape: StadiumBorder()),
              child: Row(children: [
                const SizedBox(width: 14),
                const DGIcon('search', size: 18, color: DG.ink2),
                Expanded(
                  child: TextField(
                    key: const ValueKey('search-input'),
                    controller: ctrl,
                    focusNode: focus,
                    textInputAction: TextInputAction.search,
                    onChanged: _onChanged,
                    onSubmitted: _submit,
                    style: const TextStyle(fontSize: 15, color: DG.ink),
                    decoration: InputDecoration(
                      hintText: l.headerSearchPlaceholderMobile,
                      hintStyle: const TextStyle(fontSize: 14, color: DG.ink3),
                      // maydon — kulrang «pilyula»ning o‘zi: mavzudagi oq fon va chegaralar (enabled/focused) o‘chiriladi
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    ),
                  ),
                ),
                if (ctrl.text.isNotEmpty)
                  IconButton(
                    tooltip: l.headerClear,
                    onPressed: () {
                      ctrl.clear();
                      _onChanged('');
                      focus.requestFocus();
                    },
                    icon: const DGIcon('close', size: 14, strokeWidth: 2, color: DG.ink3),
                  ),
              ]),
            ),
          ),
        ]),
      );

  Widget _results(L l) {
    final locale = ref.watch(localeProvider).languageCode;
    if (q.length < 2) {
      return ListView(padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32), children: [
        PageHead(title: l.searchPageTitleEmpty),
        EmptyState(
          title: l.searchPageEnterQuery,
          text: l.searchPageEnterQueryText,
          actions: [DGButton(label: l.searchPageToCatalog, height: 44, fontSize: 14, onPressed: () => context.go('/catalog'))],
        ),
      ]);
    }
    final counts = ref.watch(searchCountsProvider(q));
    final c = counts.value;
    if (c == null) {
      return counts.hasError
          ? ListView(padding: const EdgeInsets.all(DG.pad), children: [ErrorState(onRetry: () => ref.invalidate(searchCountsProvider(q)))])
          : ListView(padding: const EdgeInsets.all(DG.pad), children: const [SizedBox(height: 20), Skeleton(width: 220, height: 26), SizedBox(height: 28), ProductGridSkeleton()]);
    }
    final n = {SearchTab.products: listingTotal ?? c.products, SearchTab.substances: c.substances.count, SearchTab.brands: c.brands.count};
    final total = n.values.fold(0, (a, b) => a + b);
    final head = PageHead(title: l.searchPageTitle(q), note: l.searchPageResultsCount(total));
    if (total == 0 && listingTotal == null) {
      return ListView(padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32), children: [
        head,
        EmptyState(
          title: l.searchPageNothing(q),
          text: l.searchPageNothingText,
          actions: [DGButton(label: l.searchPageToCatalog, height: 44, fontSize: 14, onPressed: () => context.go('/catalog'))],
        ),
      ]);
    }

    final tabs = _Tabs(
      active: tab,
      counts: n,
      labels: {SearchTab.products: l.searchPageTabProducts, SearchTab.substances: l.searchPageTabSubstances, SearchTab.brands: l.searchPageTabBrands},
      label: l.searchPageTabsAria,
      onSelect: (t) => setState(() => tab = t),
    );

    if (tab == SearchTab.products) {
      // Modda kartasi: so‘rovga eng mos modda — aynan teng, so‘ng shu bilan boshlanadigan, so‘ng eng qisqa nom.
      final ql = q.toLowerCase();
      int rank(String s) => s == ql ? 0 : (s.startsWith(ql) ? 1 : 2);
      final subs = [...c.substances.items]..sort((a, b) {
          final r = rank(a.name) - rank(b.name);
          return r != 0 ? r : a.name.length - b.name.length;
        });
      final sub = subs.firstOrNull;
      return ListingView(
        key: ValueKey('search:$q'),
        base: {'q': q},
        head: (_, _) => head,
        onData: (d) => setState(() => listingTotal = d.total),
        top: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          tabs,
          const SizedBox(height: 24),
          if (sub != null)
            InfoCard(
              title: l.searchPageSubstanceCard(substanceLabel(sub.name)),
              text: l.searchPageSubstanceCardText(sub.products),
              onTap: () => pushIn(context, '/substances/${Uri.encodeComponent(sub.name)}'),
            ),
        ]),
      );
    }

    final list = tab == SearchTab.substances ? c.substances : c.brands;
    return ListView(padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32), children: [
      head,
      tabs,
      const SizedBox(height: 24),
      if (list.items.isEmpty)
        EmptyState(title: l.searchPageNothing(q), text: l.searchPageNothingText)
      else
        NameList(items: [
          for (final e in list.items)
            tab == SearchTab.substances
                ? (label: substanceLabel(e.name), count: '${e.products}', onTap: () => pushIn(context, '/substances/${Uri.encodeComponent(e.name)}'))
                : (
                    label: e.country.isNotEmpty ? '${e.name}, ${countryLabel(e.country, locale)}' : e.name,
                    count: '${e.products}',
                    onTap: () => pushIn(context, '/brands/${Uri.encodeComponent(e.name)}'),
                  ),
        ]),
    ]);
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.active, required this.counts, required this.labels, required this.label, required this.onSelect});
  final SearchTab active;
  final Map<SearchTab, int> counts;
  final Map<SearchTab, String> labels;
  final String label;
  final ValueChanged<SearchTab> onSelect;

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
        container: true,
        child: Container(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final t in SearchTab.values) ...[
                if (t != SearchTab.products) const SizedBox(width: 20),
                Semantics(
                  selected: t == active,
                  button: true,
                  child: InkWell(
                    onTap: () => onSelect(t),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: t == active ? DG.primary : Colors.transparent, width: 2))),
                      alignment: Alignment.center,
                      child: Text.rich(TextSpan(children: [
                        TextSpan(text: labels[t], style: TextStyle(fontWeight: t == active ? FontWeight.w700 : FontWeight.w400, color: t == active ? DG.ink : DG.ink2)),
                        TextSpan(text: ' ${counts[t]}', style: TextStyle(color: t == active ? DG.ink : DG.ink3, fontWeight: t == active ? FontWeight.w700 : FontWeight.w400)),
                      ]), style: const TextStyle(fontSize: 14)),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
      );
}

/// Tavsiyalar ro‘yxati (sayt `SearchBox` paneli): 6 ta mahsulot (nom + narx), 3 ta bo‘lim, «Barcha natijalar · N».
class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.q, required this.typed, required this.onSubmit});
  final String q;
  final String typed;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    Widget note(String text, [Color color = DG.ink3]) =>
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), child: Text(text, style: TextStyle(fontSize: 13, color: color)));
    Widget group(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.24, color: DG.ink3)),
        );

    final enabled = q.length >= 2 && typed.length >= 2;
    if (!enabled) return ListView(children: [note(l.searchMinChars)]);
    final s = ref.watch(suggestProvider(q));
    final data = s.value;
    return ListView(key: const ValueKey('suggestions'), padding: const EdgeInsets.only(top: 4, bottom: 24), children: [
      if (data == null && s.hasError) note(l.searchNothing, DG.danger),
      if (data == null && !s.hasError)
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FractionallySizedBox(widthFactor: 0.75, child: Skeleton(height: 16)),
            SizedBox(height: 8),
            FractionallySizedBox(widthFactor: 0.5, child: Skeleton(height: 16)),
          ]),
        ),
      if (data != null && data.products.isEmpty && data.categories.isEmpty) note(l.searchNothing, DG.ink2),
      if (data != null && data.products.isNotEmpty) group(l.searchProducts),
      if (data != null)
        for (final p in data.products.take(6))
          InkWell(
            onTap: () => openProduct(context, p.id),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(children: [
                Expanded(
                  child: Text(locale == 'ru' && p.nameRu.isNotEmpty ? p.nameRu : p.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: DG.ink)),
                ),
                const SizedBox(width: 16),
                Text(formatPrice(p.packPrice, locale), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: DG.ink)),
              ]),
            ),
          ),
      if (data != null && data.categories.isNotEmpty) group(l.searchCategories),
      if (data != null)
        for (final c in data.categories.take(3))
          InkWell(
            onTap: () => pushIn(context, '/c/${c.slug}'),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              alignment: Alignment.centerLeft,
              child: Text(catName((nameUz: c.nameUz, nameRu: c.nameRu), locale), style: const TextStyle(fontSize: 14, color: DG.ink)),
            ),
          ),
      if (data != null && data.productsCount > 0)
        Container(
          margin: const EdgeInsets.only(top: 4),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: DG.line))),
          child: InkWell(
            onTap: () => onSubmit(typed),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                Text('${l.searchShowAll} · ${data.productsCount}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: DG.primaryD)),
                const SizedBox(width: 4),
                const DGIcon('chev-r', size: 14, color: DG.primaryD),
              ]),
            ),
          ),
        ),
    ]);
  }
}
