// Katalog ekranlari: S02 (akkordeon, W-16), S03 (toifa), to‘plamlar, S32, S10 + shakl sahifasi, S06, S08, S11 va S07/S09/S12.
// Sayt: `web/app/[locale]/(site)/katalog`, `chegirmalar`, `brendlar`, `ishlab-chiqaruvchilar`, `dori-shakllari`, `moddalar`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import 'catalog_data.dart';
import 'listing.dart';
import 'models.dart';
import 'nav.dart';
import 'query.dart';
import 'widgets.dart';

String _seg(String name) => Uri.encodeComponent(name);

/// Yuklanish / xato / topilmadi — ichki sahifalar uchun umumiy.
Widget _asyncBody<T>(BuildContext context, AsyncValue<T> v, VoidCallback retry, Widget Function(T value) data) {
  if (v.hasValue) return data(v.value as T);
  if (v.hasError) {
    return ListView(padding: const EdgeInsets.all(DG.pad), children: [const SizedBox(height: 20), ErrorState(onRetry: retry)]);
  }
  return ListView(padding: const EdgeInsets.all(DG.pad), children: const [
    SizedBox(height: 20),
    Skeleton(width: 220, height: 26),
    SizedBox(height: 10),
    Skeleton(width: 120),
    SizedBox(height: 28),
    ProductGridSkeleton(count: 4),
  ]);
}

Widget _notFound(BuildContext context) {
  final l = L.of(context);
  return FullState(icon: 'doc', title: l.appNotFoundTitle, text: l.appNotFoundText);
}

// ───────────────────────── S02 ─────────────────────────

/// S02 — Katalog: GET /categories, mobil — ichida ochiladigan ro‘yxat (W-16); pastda ma’lumotnomalar havolalari (APP_TZ §4).
class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final cats = ref.watch(categoriesProvider);
    final dirs = [
      ('grid', l.directoryBrandsTitle, '/brands'),
      ('globe', l.directoryManufacturersTitle, '/makers'),
      ('blister', l.directoryFormsTitle, '/forms'),
      ('doc', l.directorySubstancesTitle, '/substances'),
    ];
    return Scaffold(
      appBar: InnerAppBar(
        title: l.catalogTitle,
        actions: [IconButton(tooltip: l.headerSearch, onPressed: () => pushIn(context, '/search'), icon: const DGIcon('search', size: 22, color: DG.ink))],
      ),
      body: RefreshIndicator(
        color: DG.primaryD,
        onRefresh: () => ref.refresh(categoriesProvider.future),
        child: _asyncBody(context, cats, () => ref.invalidate(categoriesProvider), (items) {
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32),
            children: [
              PageHead(title: l.catalogTitle, note: l.catalogSectionsCount(items.length)),
              for (final c in items) ...[
                CategoryRow(
                  name: categoryName(c, locale),
                  sub: c.children.isNotEmpty ? l.catalogSectionsCount(c.children.length) : l.catalogProductsShort(c.products),
                  allLabel: l.catalogAllProducts,
                  onOpen: () => pushIn(context, '/c/${c.slug}'),
                  items: [for (final s in c.children) (name: categoryName(s, locale), products: s.products, onTap: () => pushIn(context, '/c/${s.slug}'))],
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 14),
              for (final (icon, label, loc) in dirs) ...[
                _DirRow(icon: icon, label: label, onTap: () => pushIn(context, loc)),
                const SizedBox(height: 10),
              ],
            ],
          );
        }),
      ),
    );
  }
}

/// S02 mobil qatori: ichki bo‘limlari bo‘lsa — shu yerda ochiladi, bo‘lmasa — toifa sahifasiga havola (sayt `CategoryRow`).
class CategoryRow extends StatefulWidget {
  const CategoryRow({super.key, required this.name, required this.sub, required this.items, required this.allLabel, required this.onOpen});
  final String name;
  final String sub;
  final List<({String name, int products, VoidCallback onTap})> items;
  final String allLabel;
  final VoidCallback onOpen;

  @override
  State<CategoryRow> createState() => _CategoryRowState();
}

class _CategoryRowState extends State<CategoryRow> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    final has = widget.items.isNotEmpty;
    final head = Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(children: [
        const SizedBox(width: 40, height: 40, child: ImagePlaceholder(radius: 12)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink)),
            Text(widget.sub, style: const TextStyle(fontSize: 12, color: DG.ink3)),
          ]),
        ),
        const SizedBox(width: 8),
        DGIcon(has ? (open ? 'chev-u' : 'chev-d') : 'chev-r', size: 16, color: DG.ink2),
      ]),
    );
    return Material(
      color: DG.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: DG.line)),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(
          button: true,
          expanded: has ? open : null,
          child: InkWell(onTap: has ? () => setState(() => open = !open) : widget.onOpen, child: head),
        ),
        if (has && open)
          Container(
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: DG.line))),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _SubRow(label: widget.allLabel, strong: true, onTap: widget.onOpen),
              for (final s in widget.items) _SubRow(label: s.name, count: '${s.products}', onTap: s.onTap),
            ]),
          ),
      ]),
    );
  }
}

class _SubRow extends StatelessWidget {
  const _SubRow({required this.label, required this.onTap, this.count, this.strong = false});
  final String label;
  final String? count;
  final bool strong;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        link: true,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(children: [
              Expanded(
                child: Text(label,
                    style: TextStyle(fontSize: 14, color: strong ? DG.primaryD : DG.ink, fontWeight: strong ? FontWeight.w600 : FontWeight.w400)),
              ),
              if (count != null) Text(count!, style: const TextStyle(fontSize: 12, color: DG.ink3)),
            ]),
          ),
        ),
      );
}

class _DirRow extends StatelessWidget {
  const _DirRow({required this.icon, required this.label, required this.onTap});
  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: DG.neutral,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          link: true,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(color: DG.white, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: DGIcon(icon, size: 20, color: DG.primaryD),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink))),
                const DGIcon('chev-r', size: 16, color: DG.ink2),
              ]),
            ),
          ),
        ),
      );
}

// ───────────────────────── S03, to‘plamlar, S32 ─────────────────────────

/// S03 — toifa sahifasi: GET /products?category={slug} (ota toifa bolalarini ham qamraydi). Ota toifada bolalari chip bo‘lib chiqadi.
class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key, required this.slug, this.query = const {}});
  final String slug;
  final Map<String, String> query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).languageCode;
    final cats = ref.watch(categoriesProvider);
    final found = cats.hasValue ? findCategory(cats.value!, slug) : null;
    return Scaffold(
      appBar: InnerAppBar(title: found == null ? '' : categoryName(found.cat, locale)),
      body: _asyncBody(context, cats, () => ref.invalidate(categoriesProvider), (all) {
        if (found == null) return _notFound(context);
        final cat = found.cat;
        return ListingView(
          base: {'category': slug},
          title: categoryName(cat, locale),
          initial: Filters.fromQuery(query),
          chips: cat.children.isEmpty
              ? null
              : [for (final c in cat.children.where((c) => c.products > 0)) (label: categoryName(c, locale), location: '/c/${c.slug}')],
        );
      }),
    );
  }
}

/// To‘plam listingi (bosh sahifa bannerlari): hits | new | partial — sayt `/katalog?collection=`.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key, required this.collection});
  final String collection;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final title = switch (collection) {
      'hits' => l.catalogCollectionHits,
      'new' => l.catalogCollectionNew,
      'partial' => l.catalogCollectionPartial,
      _ => null,
    };
    return Scaffold(
      appBar: InnerAppBar(title: title ?? ''),
      body: title == null ? _notFound(context) : ListingView(base: {'collection': collection}, title: title),
    );
  }
}

/// S32 — Chegirmalar: S03 shablonida, GET /products?collection=price_drops.
class DiscountsScreen extends StatelessWidget {
  const DiscountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      appBar: InnerAppBar(title: l.catalogDiscountsTitle),
      body: ListingView(base: const {'collection': 'price_drops'}, title: l.catalogDiscountsTitle),
    );
  }
}

// ───────────────────────── S10 ─────────────────────────

const _pillForms = {'tabletka', 'kapsula', 'draje', 'chaynaladigan tabletka', 'shipuchi tabletka', 'pastilka'};
const DirectoryQuery _allForms = (kind: DirectoryKind.forms, q: '', letter: '', country: '');

/// S10 — Dori shakllari: plitkalar (2 ustun), GET /forms (mahsuloti borlari).
class FormsScreen extends ConsumerWidget {
  const FormsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final forms = ref.watch(directoryProvider(_allForms));
    return Scaffold(
      appBar: InnerAppBar(title: l.directoryFormsTitle),
      body: RefreshIndicator(
        color: DG.primaryD,
        onRefresh: () => ref.refresh(directoryProvider(_allForms).future),
        child: _asyncBody(context, forms, () => ref.invalidate(directoryProvider(_allForms)), (list) {
          final items = list.items.where((f) => f.products > 0).toList();
          return CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: DG.pad),
              sliver: SliverToBoxAdapter(child: PageHead(title: l.directoryFormsTitle, note: l.directoryFormsCount(items.length))),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32),
              // 2 ustun, qatordagi plitkalar teng balandlikda (kamida 136) — shrift kattalashsa ham sig‘adi.
              sliver: SliverList.builder(
                itemCount: (items.length + 1) ~/ 2,
                itemBuilder: (context, r) => Padding(
                  padding: EdgeInsets.only(top: r == 0 ? 0 : 10),
                  child: IntrinsicHeight(
                    child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (var j = r * 2; j < r * 2 + 2; j++) ...[
                        if (j > r * 2) const SizedBox(width: 10),
                        Expanded(child: j < items.length ? _FormTile(f: items[j], locale: locale) : const SizedBox.shrink()),
                      ],
                    ]),
                  ),
                ),
              ),
            ),
          ]);
        }),
      ),
    );
  }
}

class _FormTile extends StatelessWidget {
  const _FormTile({required this.f, required this.locale});
  final DirectoryEntry f;
  final String locale;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 136),
        child: Material(
          color: DG.neutral,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            link: true,
            child: InkWell(
              onTap: () => pushIn(context, '/forms/${_seg(f.name)}'),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(color: DG.white, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: DGIcon(_pillForms.contains(f.name) ? 'blister' : 'box', size: 22, color: DG.primaryD),
                  ),
                  const Spacer(),
                  const SizedBox(height: 12),
                  Text(formLabel(f.name, locale),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DG.ink)),
                  Text(L.of(context).directoryProductsCount(f.products),
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: DG.ink3)),
                ]),
              ),
            ),
          ),
        ),
      );
}

/// Dori shakli sahifasi — S03 shablonida, GET /products?form={shakl}.
class FormScreen extends ConsumerWidget {
  const FormScreen({super.key, required this.name, this.query = const {}});
  final String name;
  final Map<String, String> query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).languageCode;
    final forms = ref.watch(directoryProvider(_allForms));
    final exists = forms.value?.items.any((f) => f.name == name);
    return Scaffold(
      appBar: InnerAppBar(title: exists == false ? '' : formLabel(name, locale)),
      body: _asyncBody(context, forms, () => ref.invalidate(directoryProvider(_allForms)), (_) {
        if (exists != true) return _notFound(context);
        return ListingView(base: {'form': name}, title: formLabel(name, locale), hide: const {'form'}, initial: Filters.fromQuery(query));
      }),
    );
  }
}

// ───────────────────────── S06, S08, S11 ─────────────────────────

/// S06 — Brendlar: qidiruv, «Mashhur brendlar» (GET /brands → popular), alifbo + nomlar (GET /brands?letter&q). «Barchasi» — W-14.
class BrandsScreen extends ConsumerStatefulWidget {
  const BrandsScreen({super.key});

  @override
  ConsumerState<BrandsScreen> createState() => _BrandsScreenState();
}

class _BrandsScreenState extends ConsumerState<BrandsScreen> {
  String q = '';
  String? letter;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Harf tanlanganda «Mashhur brendlar» yashiriladi — sahifa tepaga qaytadi (saytda havola yangi sahifani tepadan ochadi).
  void _setLetter(String? v) {
    setState(() => letter = v);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    const allQ = (kind: DirectoryKind.brands, q: '', letter: '', country: '');
    final all = ref.watch(directoryProvider(allQ));
    final filtered = q.isNotEmpty || letter != null ? ref.watch(directoryProvider((kind: DirectoryKind.brands, q: q, letter: letter ?? '', country: ''))) : null;
    return Scaffold(
      appBar: InnerAppBar(title: l.directoryBrandsTitle),
      body: RefreshIndicator(
        color: DG.primaryD,
        onRefresh: () => ref.refresh(directoryProvider(allQ).future),
        child: _asyncBody(context, all, () => ref.invalidate(directoryProvider(allQ)), (a) {
          final list = filtered?.value ?? (filtered == null ? a : null);
          return ListView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32),
            children: [
              PageHead(title: l.directoryBrandsTitle, note: l.directoryBrandsCount(a.count)),
              DirectorySearchField(initial: q, hint: l.directoryBrandSearchPh, onSubmit: (v) => setState(() => q = v)),
              if (q.isEmpty && letter == null && a.popular.isNotEmpty) ...[
                const SizedBox(height: 32),
                SectionTitle(title: l.directoryPopularBrands),
                // 2 ustun, qatordagi plitkalar teng balandlikda (sayt `grid … h-full`) — shrift kattalashsa ham sig‘adi.
                for (var i = 0; i < a.popular.length; i += 2)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                    child: IntrinsicHeight(
                      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        for (var j = i; j < i + 2; j++) ...[
                          if (j > i) const SizedBox(width: 12),
                          Expanded(
                            child: j < a.popular.length
                                ? _PopularBrand(
                                    name: a.popular[j].name,
                                    count: l.directoryProductsCount(a.popular[j].products),
                                    onTap: () => pushIn(context, '/brands/${_seg(a.popular[j].name)}'))
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ]),
                    ),
                  ),
              ],
              const SizedBox(height: 32),
              SectionTitle(
                title: l.directoryAllBrands,
                note: q.isNotEmpty ? l.directorySearchNote(q) : (letter != null ? l.directoryLetterNote(letter!) : null),
              ),
              AlphabetNav(
                active: letter,
                onSelect: _setLetter,
                available: lettersOf(a.items.map((b) => b.name)),
                allLabel: l.commonAll,
                label: l.directoryAlphabet,
              ),
              const SizedBox(height: 24),
              _names(context, filtered, list, (b) => (label: b.name, count: '${b.products}', onTap: () => pushIn(context, '/brands/${_seg(b.name)}'))),
            ],
          );
        }),
      ),
    );
  }
}

/// Nomlar ro‘yxati yoki «Hech narsa topilmadi» / yuklanish / xato (filtrlangan so‘rov uchun).
Widget _names(BuildContext context, AsyncValue<DirectoryList>? filtered, DirectoryList? list,
    ({String label, String count, VoidCallback onTap}) Function(DirectoryEntry e) row) {
  final l = L.of(context);
  if (list == null) {
    if (filtered?.hasError ?? false) return ErrorState(onRetry: () => ProviderScope.containerOf(context).invalidate(directoryProvider));
    return const Column(children: [Skeleton(), SizedBox(height: 16), Skeleton(), SizedBox(height: 16), Skeleton()]);
  }
  if (list.items.isEmpty) return EmptyState(title: l.directoryNothingFound, text: l.directoryNothingFoundText);
  return NameList(items: [for (final e in list.items) row(e)]);
}

class _PopularBrand extends StatelessWidget {
  const _PopularBrand({required this.name, required this.count, required this.onTap});
  final String name;
  final String count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: DG.neutral,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          link: true,
          label: name,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ExcludeSemantics(
                  child: Container(
                    width: 80,
                    height: 48,
                    decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(12)),
                    alignment: Alignment.center,
                    child: Text(name.length > 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase(),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: DG.ink3)),
                  ),
                ),
                const SizedBox(height: 12),
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink)),
                const SizedBox(height: 2),
                Text(count, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: DG.ink3)),
              ]),
            ),
          ),
        ),
      );
}

/// S08 — Ishlab chiqaruvchilar: qidiruv, mamlakat chiplari (GET /manufacturers → countries), nomlar.
class ManufacturersScreen extends ConsumerStatefulWidget {
  const ManufacturersScreen({super.key});

  @override
  ConsumerState<ManufacturersScreen> createState() => _ManufacturersScreenState();
}

class _ManufacturersScreenState extends ConsumerState<ManufacturersScreen> {
  String q = '';
  String country = '';

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    const allQ = (kind: DirectoryKind.manufacturers, q: '', letter: '', country: '');
    final all = ref.watch(directoryProvider(allQ));
    final filtered =
        q.isNotEmpty || country.isNotEmpty ? ref.watch(directoryProvider((kind: DirectoryKind.manufacturers, q: q, letter: '', country: country))) : null;
    return Scaffold(
      appBar: InnerAppBar(title: l.directoryManufacturersTitle),
      body: RefreshIndicator(
        color: DG.primaryD,
        onRefresh: () => ref.refresh(directoryProvider(allQ).future),
        child: _asyncBody(context, all, () => ref.invalidate(directoryProvider(allQ)), (a) {
          final list = filtered?.value ?? (filtered == null ? a : null);
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 32),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DG.pad),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PageHead(title: l.directoryManufacturersTitle, note: l.directoryCountShort(a.count)),
                  DirectorySearchField(initial: q, hint: l.directoryManufacturerSearchPh, onSubmit: (v) => setState(() => q = v)),
                ]),
              ),
              if (a.countries.isNotEmpty) ...[
                const SizedBox(height: 20),
                ChipsRow(semanticsLabel: l.directoryCountries, children: [
                  DGChip(label: l.directoryAllCountries, selected: country.isEmpty, onTap: () => setState(() => country = '')),
                  for (final c in a.countries)
                    DGChip(
                      label: countryLabel(c.name, locale),
                      trailing: '${c.products}',
                      selected: country == c.name,
                      onTap: () => setState(() => country = c.name),
                    ),
                ]),
              ],
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DG.pad),
                child: _names(
                  context,
                  filtered,
                  list,
                  (m) => (
                    label: m.country.isNotEmpty ? '${m.name}, ${countryLabel(m.country, locale)}' : m.name,
                    count: '${m.products}',
                    onTap: () => pushIn(context, '/makers/${_seg(m.name)}'),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// S11 — Ta’sir qiluvchi moddalar: qidiruv, alifbo («Barchasi» — W-14), izoh, nomlar (GET /substances?letter&q).
class SubstancesScreen extends ConsumerStatefulWidget {
  const SubstancesScreen({super.key});

  @override
  ConsumerState<SubstancesScreen> createState() => _SubstancesScreenState();
}

class _SubstancesScreenState extends ConsumerState<SubstancesScreen> {
  String q = '';
  String? letter;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    const allQ = (kind: DirectoryKind.substances, q: '', letter: '', country: '');
    final all = ref.watch(directoryProvider(allQ));
    final filtered =
        q.isNotEmpty || letter != null ? ref.watch(directoryProvider((kind: DirectoryKind.substances, q: q, letter: letter ?? '', country: ''))) : null;
    return Scaffold(
      appBar: InnerAppBar(title: l.directorySubstancesTitle),
      body: RefreshIndicator(
        color: DG.primaryD,
        onRefresh: () => ref.refresh(directoryProvider(allQ).future),
        child: _asyncBody(context, all, () => ref.invalidate(directoryProvider(allQ)), (a) {
          final list = filtered?.value ?? (filtered == null ? a : null);
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32),
            children: [
              PageHead(title: l.directorySubstancesTitle, note: l.directorySubstancesCount(a.count)),
              DirectorySearchField(initial: q, hint: l.directorySubstanceSearchPh, onSubmit: (v) => setState(() => q = v)),
              const SizedBox(height: 24),
              AlphabetNav(
                active: letter,
                onSelect: (v) => setState(() => letter = v),
                available: lettersOf(a.items.map((s) => s.name)),
                allLabel: l.commonAll,
                label: l.directoryAlphabet,
              ),
              const SizedBox(height: 24),
              Text(l.directorySubstancesIntro, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14)),
              const SizedBox(height: 20),
              _names(context, filtered, list,
                  (s) => (label: substanceLabel(s.name), count: '${s.products}', onTap: () => pushIn(context, '/substances/${_seg(s.name)}'))),
            ],
          );
        }),
      ),
    );
  }
}

// ───────────────────────── S07, S09, S12 ─────────────────────────

/// S07 (brend), S09 (ishlab chiqaruvchi), S12 (modda): GET /{kind}/{name} — ma’lumot kartasi va chiplar, mahsulotlar — listing.
class DirectoryDetailScreen extends ConsumerWidget {
  const DirectoryDetailScreen({super.key, required this.kind, required this.name, this.query = const {}});
  final DirectoryKind kind;
  final String name;
  final Map<String, String> query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final item = ref.watch(directoryItemProvider((kind: kind, name: name)));
    final cats = ref.watch(categoriesProvider).value ?? const <Category>[];
    String display(String n) => kind == DirectoryKind.substances ? substanceLabel(n) : n;
    final it = item.value;
    return Scaffold(
      appBar: InnerAppBar(title: it == null ? '' : display(it.name)),
      body: _asyncBody(context, item, () => ref.invalidate(directoryItemProvider((kind: kind, name: name))), (DirectoryItem? it) {
        if (it == null) return _notFound(context);
        final title = display(it.name);
        final forms = it.forms.map((f) => formLabel(f, locale).toLowerCase()).join(', ');
        final price = it.minPrice == it.maxPrice ? formatPrice(it.minPrice, locale) : '${formatPrice(it.minPrice, locale)} – ${formatPrice(it.maxPrice, locale)}';
        final card = kind == DirectoryKind.substances
            ? InfoCard(title: l.directorySubstanceCard(title), text: l.directorySubstanceCardText(it.products, forms))
            : InfoCard(
                icon: kind == DirectoryKind.brands ? 'grid' : 'globe',
                title: it.country.isNotEmpty ? '$title — ${countryLabel(it.country, locale)}' : title,
                text: l.directoryItemCardText(it.products, forms, price),
              );
        final route = switch (kind) { DirectoryKind.brands => '/brands', DirectoryKind.manufacturers => '/makers', _ => '/substances' };
        final List<ChipLink> chips = kind == DirectoryKind.substances
            ? [for (final f in it.forms) (label: formLabel(f, locale), location: '$route/${_seg(it.name)}?form=${Uri.encodeQueryComponent(f)}')]
            : [
                for (final c in categoriesByName(cats, it.categories))
                  (
                    label: categoryName(c, locale),
                    location: kind == DirectoryKind.brands ? '/c/${c.slug}?brand=${Uri.encodeQueryComponent(it.name)}' : '/c/${c.slug}',
                  ),
              ];
        return ListingView(
          base: {
            switch (kind) { DirectoryKind.brands => 'brand', DirectoryKind.manufacturers => 'manufacturer', _ => 'inn' }: it.name,
          },
          title: title,
          hide: switch (kind) { DirectoryKind.brands => const {'brand'}, DirectoryKind.manufacturers => const {'country'}, _ => const <String>{} },
          chips: chips,
          top: card,
          defaultSort: kind == DirectoryKind.substances ? Sort.priceAsc : null,
          initial: Filters.fromQuery(query),
        );
      }),
    );
  }
}
