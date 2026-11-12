// Listing shabloni — sayt `Listing.tsx` porti (screens_a.py `listing()`): S03, S04, S07, S09, S12, S32 va shakl sahifasi.
// Mobil: «Filtrlar (N)» + saralash tepada qotib turadi; M6 — qoralama bilan; tezkor chiplar va saralash darhol qo‘llanadi.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import 'catalog_data.dart';
import 'filter_sheet.dart';
import 'models.dart';
import 'nav.dart';
import 'query.dart';
import 'widgets.dart';

typedef ChipLink = ({String label, String location});

class ListingView extends ConsumerStatefulWidget {
  const ListingView({
    super.key,
    required this.base,
    this.title = '',
    this.head,
    this.hide = const {},
    this.chips,
    this.top,
    this.defaultSort,
    this.initial = Filters.empty,
    this.onData,
  });

  /// Sahifa konteksti (toifa, brend, modda, q…) — foydalanuvchi filtri emas.
  final BaseQuery base;
  final String title;

  /// Sarlavha o‘rniga (S04: «"q" bo‘yicha» va jami natijalar).
  final Widget Function(BuildContext context, ListingData? data)? head;
  final Set<String> hide;

  /// Tezkor havolalar; berilmasa — simptom teglari (filtr sifatida).
  final List<ChipLink>? chips;

  /// Chiplar ostidagi blok (tablar, modda yoki brend kartasi).
  final Widget? top;
  final Sort? defaultSort;

  /// Marshrutdan kelgan filtrlar (`?brand=…`, `?form=…`).
  final Filters initial;
  final ValueChanged<ListingData>? onData;

  @override
  ConsumerState<ListingView> createState() => _ListingViewState();
}

class _ListingViewState extends ConsumerState<ListingView> {
  late Filters filters = widget.initial;
  late Sort sort = widget.defaultSort ?? ((widget.base['q'] ?? '').isNotEmpty ? Sort.relevance : Sort.popular);
  ListingData? data;
  bool loading = true;
  bool error = false;
  bool notFound = false;
  final extra = <Product>[];
  bool loadingMore = false;
  bool moreError = false;
  int _seq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ListingView old) {
    super.didUpdateWidget(old);
    if (old.base.toString() != widget.base.toString()) {
      filters = widget.initial;
      _load();
    }
  }

  Future<void> _load() async {
    final seq = ++_seq;
    setState(() {
      loading = true;
      error = false;
    });
    try {
      final d = await ref.read(catalogRepoProvider).listing(widget.base, filters, sort, ref.read(branchIdProvider));
      if (!mounted || seq != _seq) return;
      setState(() {
        data = d;
        extra.clear();
        moreError = false;
        loading = false;
      });
      widget.onData?.call(d);
    } on ApiException catch (e) {
      if (!mounted || seq != _seq) return;
      setState(() {
        loading = false;
        error = true;
        notFound = e.status == 404;
      });
    }
  }

  void _apply(Filters f, [Sort? s]) {
    filters = f;
    if (s != null) sort = s;
    _load();
  }

  Future<void> _loadMore() async {
    final d = data;
    if (d == null) return;
    setState(() {
      loadingMore = true;
      moreError = false;
    });
    try {
      final items = await ref.read(catalogRepoProvider).more(widget.base, d.filters, d.sort, ref.read(branchIdProvider), d.items.length + extra.length);
      if (!mounted || data != d) return;
      setState(() => extra.addAll(items));
    } on ApiException {
      if (mounted) setState(() => moreError = true);
    } finally {
      if (mounted) setState(() => loadingMore = false);
    }
  }

  Future<void> _openFilters() async {
    final d = data;
    if (d == null) return;
    final f = await showFilterSheet(context, data: d, base: widget.base, hide: widget.hide);
    if (f != null && mounted) _apply(f);
  }

  Future<void> _openSort() async {
    final l = L.of(context);
    final withRelevance = (widget.base['q'] ?? '').isNotEmpty;
    final options = [if (withRelevance) Sort.relevance, Sort.popular, Sort.priceAsc, Sort.priceDesc, Sort.newest, Sort.name];
    final picked = await showModalBottomSheet<Sort>(
      context: context,
      useRootNavigator: true,
      backgroundColor: DG.white,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      // Standart varaq ekranning 9/16 qismi bilan cheklangan — kichik ekranda (568) 6 ta variant sig‘maydi: balandlik kontentga qarab, kerak bo‘lsa aylanadi.
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(DG.pad, 8, DG.pad, 8),
                child: Semantics(header: true, child: Text(l.listingSortAria, style: DGText.sheetTitle(20))),
              ),
              for (final s in options)
                Semantics(
                  selected: s == sort,
                  button: true,
                  child: InkWell(
                    onTap: () => Navigator.of(ctx).pop(s),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.symmetric(horizontal: DG.pad),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              sortLabel(l, s),
                              style: TextStyle(fontSize: 15, color: DG.ink, fontWeight: s == sort ? FontWeight.w700 : FontWeight.w400),
                            ),
                          ),
                          DGRadioDot(on: s == sort),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != sort && mounted) _apply(filters, picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    // Filial yoki kirish holati o‘zgarsa — mavjudlik va sevimlilar qayta so‘raladi.
    ref.listen(branchIdProvider, (_, _) => _load());
    ref.listen(sessionProvider.select((s) => s.loggedIn), (_, _) => _load());

    final d = data;
    final items = [...?d?.items, ...extra];
    final total = d?.total ?? 0;
    final remaining = total - items.length;
    final nFilters = filters.count;
    final tagChips = widget.chips != null || d == null
        ? const <FacetTag>[]
        : d.facets.tags.where((t) => t.count > 0 || filters.tag.contains(t.slug)).take(8).toList();

    if (notFound && d == null) {
      return FullState(icon: 'doc', title: l.appNotFoundTitle, text: l.appNotFoundText);
    }

    final slivers = <Widget>[
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: DG.pad),
        sliver: SliverToBoxAdapter(
          child: widget.head?.call(context, d) ?? PageHead(title: widget.title, note: d == null ? null : l.listingProductsCount(total)),
        ),
      ),
      if (widget.chips != null && widget.chips!.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ChipsRow(
              children: [for (final c in widget.chips!) DGChip(label: c.label, onTap: () => pushIn(context, c.location))],
            ),
          ),
        ),
      if (tagChips.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ChipsRow(
              semanticsLabel: l.filtersSymptom,
              children: [
                for (final t in tagChips)
                  DGChip(
                    label: tagName(t, locale),
                    selected: filters.tag.contains(t.slug),
                    onTap: () => _apply(
                      filters.withGroup(
                        ListGroup.tag,
                        filters.tag.contains(t.slug) ? filters.tag.where((x) => x != t.slug).toList() : [...filters.tag, t.slug],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      if (widget.top != null)
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: DG.pad),
          sliver: SliverToBoxAdapter(child: widget.top),
        ),
      SliverPersistentHeader(
        pinned: true,
        delegate: _BarDelegate(
          child: _ListingBar(
            filtersLabel: l.filtersTitle,
            count: nFilters,
            sortLabel: sortShortLabel(l, sort),
            sortAria: l.listingSortAria,
            onFilters: d == null ? null : _openFilters,
            onSort: _openSort,
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 8)),
    ];

    Widget results;
    if (d == null && loading) {
      results = const SliverToBoxAdapter(child: ProductGridSkeleton(count: 6));
    } else if (error && (d == null || !loading)) {
      results = SliverToBoxAdapter(child: ErrorState(onRetry: _load));
    } else if (items.isEmpty) {
      results = SliverToBoxAdapter(
        child: EmptyState(
          title: l.listingEmptyTitle,
          text: nFilters > 0 ? l.listingEmptyFiltered : l.listingEmptyText,
          actions: [
            nFilters > 0
                ? DGButton(label: l.filtersClear, kind: ButtonKind.outline, height: 44, fontSize: 14, onPressed: () => _apply(Filters.empty))
                : DGButton(label: l.listingToCatalog, height: 44, fontSize: 14, onPressed: () => context.go('/catalog')),
          ],
        ),
      );
    } else {
      results = SliverOpacity(
        opacity: loading ? 0.5 : 1,
        sliver: SliverIgnorePointer(
          ignoring: loading,
          sliver: ProductGridSliver(items: items),
        ),
      );
    }

    slivers.add(
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: DG.pad),
        sliver: results,
      ),
    );
    if (loadingMore) {
      slivers.add(
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(DG.pad, 24, DG.pad, 0),
          sliver: SliverToBoxAdapter(child: ProductGridSkeleton(count: 2)),
        ),
      );
    }
    if (items.isNotEmpty && remaining > 0 && !error) {
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(DG.pad, 36, DG.pad, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: DGButton(
                    key: const ValueKey('load-more'),
                    label: loadingMore ? l.listingLoading : l.listingLoadMore(remaining < pageSize ? remaining : pageSize),
                    kind: ButtonKind.outline,
                    height: 48,
                    expand: true,
                    onPressed: loadingMore ? null : _loadMore,
                  ),
                ),
                if (moreError) ...[const SizedBox(height: 12), Text(l.listingLoadMoreError, style: const TextStyle(fontSize: 14, color: DG.danger))],
              ],
            ),
          ),
        ),
      );
    }
    slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 40)));

    return RefreshIndicator(
      color: DG.primaryD,
      onRefresh: _load,
      child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: slivers),
    );
  }
}

String sortLabel(L l, Sort s) => switch (s) {
  Sort.relevance => l.listingSortRelevance,
  Sort.popular => l.listingSortPopular,
  Sort.priceAsc => l.listingSortPriceAsc,
  Sort.priceDesc => l.listingSortPriceDesc,
  Sort.newest => l.listingSortNew,
  Sort.name => l.listingSortName,
};

String sortShortLabel(L l, Sort s) => switch (s) {
  Sort.relevance => l.listingSortShortRelevance,
  Sort.popular => l.listingSortShortPopular,
  Sort.priceAsc => l.listingSortShortPriceAsc,
  Sort.priceDesc => l.listingSortShortPriceDesc,
  Sort.newest => l.listingSortShortNew,
  Sort.name => l.listingSortShortName,
};

class _BarDelegate extends SliverPersistentHeaderDelegate {
  const _BarDelegate({required this.child});
  final Widget child;

  @override
  double get minExtent => 60;
  @override
  double get maxExtent => 60;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => child;

  @override
  bool shouldRebuild(covariant _BarDelegate old) => true;
}

/// «Filtrlar (N)» + saralash (mobil, qotib turadi).
class _ListingBar extends StatelessWidget {
  const _ListingBar({
    required this.filtersLabel,
    required this.count,
    required this.sortLabel,
    required this.sortAria,
    required this.onFilters,
    required this.onSort,
  });
  final String filtersLabel;
  final int count;
  final String sortLabel;
  final String sortAria;
  final VoidCallback? onFilters;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    Widget pill({required Widget child, required VoidCallback? onTap, required String semantics, Key? key}) => Expanded(
      child: Semantics(
        button: true,
        label: semantics,
        excludeSemantics: true,
        child: Material(
          key: key,
          color: DG.white,
          shape: const StadiumBorder(side: BorderSide(color: DG.line2)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(height: 44, child: child),
          ),
        ),
      ),
    );
    // Matn kattalashsa ham panel 60 px da qoladi — yozuv ko‘pi bilan 1,15 marta.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: Container(
        color: DG.white,
        padding: const EdgeInsets.symmetric(horizontal: DG.pad, vertical: 8),
        child: Row(
          children: [
            pill(
              key: const ValueKey('filters-open'),
              onTap: onFilters,
              semantics: count > 0 ? '$filtersLabel, $count' : filtersLabel,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    const DGIcon('filter', size: 18, color: DG.ink),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        filtersLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: DG.ink),
                      ),
                    ),
                    if (count > 0) ...[const SizedBox(width: 10), CountBadge(count, size: 20)],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            pill(
              key: const ValueKey('sort-open'),
              onTap: onSort,
              semantics: '$sortAria: $sortLabel',
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        sortLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: DG.ink),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CustomPaint(size: const Size(8, 5), painter: _Caret()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Caret extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width / 2, size.height)
        ..close(),
      Paint()..color = DG.ink,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
