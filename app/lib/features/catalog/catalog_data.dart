// Katalog ma’lumotlari — sayt `web/lib/catalog-server.ts` porti: toifalar, bosh sahifa, listing (disjunktiv facet’lar),
// ma’lumotnomalar va qidiruv tavsiyalari.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../branch/branch_state.dart';
import 'models.dart';
import 'query.dart';

/// Listing ma’lumoti (S03, S04, S07, S09, S12, S32, shakl sahifasi) — sayt `ListingData`.
class ListingData {
  const ListingData({
    required this.items,
    required this.total,
    required this.facets,
    required this.priceRange,
    required this.filters,
    required this.sort,
  });

  final List<Product> items;
  final int total;
  final Facets facets;

  /// Kontekst bo‘yicha narx oralig‘i (filtrlarsiz) — slayder chegaralari.
  final PriceRangeData priceRange;
  final Filters filters;
  final Sort sort;
}

enum DirectoryKind { brands, manufacturers, forms, substances }

typedef DirectoryQuery = ({DirectoryKind kind, String q, String letter, String country});

class CatalogRepo {
  CatalogRepo(this.api);
  final ApiClient api;

  /// Kirgan mijozga `is_favorite` bilan; token eskirgan bo‘lsa (401 — sessiya o‘chiriladi) — ochiq so‘rov bilan qayta (sayt `getProducts`).
  Future<Map<String, dynamic>> _get(String path, [Map<String, Object?>? query]) async {
    try {
      return await api.get(path, query: query) as Map<String, dynamic>;
    } on ApiException catch (e) {
      if (!e.isUnauthorized) rethrow;
      return await api.get(path, query: query) as Map<String, dynamic>;
    }
  }

  Future<List<Category>> categories() async {
    final r = await _get('/categories');
    return (r['items'] as List? ?? const []).whereType<Map<String, dynamic>>().map(Category.fromJson).toList();
  }

  Future<HomeData> home(String lang, int? branchId) async =>
      HomeData.fromJson(await _get('/home', {'lang': lang, if (branchId != null && branchId > 0) 'branch_id': branchId}));

  Future<ProductList> products(Map<String, Object> query) async => ProductList.fromJson(await _get('/products', query));

  /// Har bir faol ko‘p tanlovli guruh (va retsept) shu guruhsiz alohida so‘raladi (limit=1), shunda tanlangan guruh variantlari yo‘qolmaydi.
  Future<ListingData> listing(BaseQuery base, Filters f, Sort sort, int? branchId) async {
    final active = f.count > 0;
    final omitGroups = [
      for (final g in ListGroup.values)
        if (f.group(g).isNotEmpty && !(g != ListGroup.tag && (base[g.name] ?? '').isNotEmpty)) g.name,
      if (f.rx.isNotEmpty) 'rx',
    ];
    final results = await Future.wait([
      products(productQuery(base, f, sort: sort, branchId: branchId)),
      if (active) products(productQuery(base, Filters.empty, branchId: branchId, limit: 1)),
      for (final g in omitGroups) products(productQuery(base, f, branchId: branchId, limit: 1, omit: g)),
    ]);
    final main = results[0];
    final cur = main.facets ?? Facets.empty;
    final all = (active ? results[1].facets : main.facets) ?? Facets.empty;
    final byOmit = {for (var i = 0; i < omitGroups.length; i++) omitGroups[i]: results[i + (active ? 2 : 1)].facets ?? Facets.empty};

    List<FacetValue> mergeValues(List<FacetValue> opts, List<FacetValue> counts) {
      final m = {for (final c in counts) c.value: c.count};
      return [for (final o in opts) o.withCount(m[o.value] ?? 0)];
    }

    final tagCounts = {for (final t in (byOmit['tag'] ?? cur).tags) t.slug: t.count};
    final facets = cur.copyWith(
      tags: [for (final t in all.tags) t.withCount(tagCounts[t.slug] ?? 0)],
      forms: mergeValues(all.forms, (byOmit['form'] ?? cur).forms),
      brands: mergeValues(all.brands, (byOmit['brand'] ?? cur).brands),
      countries: mergeValues(all.countries, (byOmit['country'] ?? cur).countries),
      otc: (byOmit['rx'] ?? cur).otc,
      rx: (byOmit['rx'] ?? cur).rx,
    );
    return ListingData(items: main.items, total: main.total, facets: facets, priceRange: all.price, filters: f, sort: sort);
  }

  /// «Yana N ta ko‘rsatish» — keyingi sahifa (facet’larsiz).
  Future<List<Product>> more(BaseQuery base, Filters f, Sort sort, int? branchId, int offset) async =>
      (await products(productQuery(base, f, sort: sort, branchId: branchId, offset: offset, facets: false))).items;

  /// M6 qoralamasi: natija soni oldindan (limit=1, facet’larsiz).
  Future<int> previewCount(BaseQuery base, Filters f, int? branchId) async =>
      (await products(productQuery(base, f, branchId: branchId, limit: 1, facets: false))).total;

  Future<DirectoryList> directory(DirectoryQuery q) async => DirectoryList.fromJson(await _get('/${q.kind.name}', {
        if (q.q.isNotEmpty) 'q': q.q,
        if (q.letter.isNotEmpty) 'letter': q.letter,
        if (q.country.isNotEmpty) 'country': q.country,
      }));

  /// Topilmasa — null (sahifa «Topilmadi»).
  Future<DirectoryItem?> directoryItem(DirectoryKind kind, String name) async {
    try {
      return DirectoryItem.fromJson(await _get('/${kind.name}/${Uri.encodeComponent(name)}'));
    } on ApiException catch (e) {
      if (e.status == 404 || e.status == 400) return null;
      rethrow;
    }
  }

  Future<SearchSuggest> suggest(String q) async => SearchSuggest.fromJson(await _get('/search/suggest', {'q': q}));
}

final catalogRepoProvider = Provider<CatalogRepo>((ref) => CatalogRepo(ref.watch(apiProvider)));

/// Joriy filial (mavjudlik va `available_in_branch` uchun) — sayt `getCurrentBranch`.
final branchIdProvider = Provider<int?>((ref) => ref.watch(branchProvider.select((b) => b?.id)));

/// Kirish holati o‘zgarsa (`is_favorite`) ro‘yxatlar qayta so‘raladi.
final _loggedInProvider = Provider<bool>((ref) => ref.watch(sessionProvider.select((s) => s.loggedIn)));

/// `GET /categories` — ilova ochiq turganda kesh; pastga tortib yangilashda qayta so‘raladi.
final categoriesProvider = FutureProvider<List<Category>>((ref) => ref.watch(catalogRepoProvider).categories());

/// `GET /home?lang&branch_id` — S01.
final homeProvider = FutureProvider.autoDispose<HomeData>((ref) {
  ref.watch(_loggedInProvider);
  return ref.watch(catalogRepoProvider).home(ref.watch(localeProvider).languageCode, ref.watch(branchIdProvider));
});

final directoryProvider = FutureProvider.autoDispose.family<DirectoryList, DirectoryQuery>((ref, q) => ref.watch(catalogRepoProvider).directory(q));

final directoryItemProvider =
    FutureProvider.autoDispose.family<DirectoryItem?, ({DirectoryKind kind, String name})>((ref, a) => ref.watch(catalogRepoProvider).directoryItem(a.kind, a.name));

final suggestProvider = FutureProvider.autoDispose.family<SearchSuggest, String>((ref, q) => ref.watch(catalogRepoProvider).suggest(q));

/// Sevimlilar: shu sessiyada bosilgan yuraklar (mahsulot id → holat) — boshqa ro‘yxatlarda ham darhol ko‘rinsin.
class FavoriteOverrides extends Notifier<Map<int, bool>> {
  @override
  Map<int, bool> build() {
    ref.watch(_loggedInProvider);
    return const {};
  }

  void set(int id, bool fav) => state = {...state, id: fav};
}

final favoriteOverridesProvider = NotifierProvider<FavoriteOverrides, Map<int, bool>>(FavoriteOverrides.new);
