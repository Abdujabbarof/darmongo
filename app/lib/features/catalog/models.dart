// Katalog modellari — sayt `web/lib/api/types.ts` (backend v0.2.2, faqat UI ishlatadigan maydonlar).

int _int(Object? v) => v is num ? v.toInt() : 0;
String _str(Object? v) => v is String ? v : '';
bool _bool(Object? v) => v == true;
List<Map<String, dynamic>> _maps(Object? v) => v is List ? v.whereType<Map<String, dynamic>>().toList() : const [];

class Product {
  const Product({
    required this.id,
    required this.name,
    this.nameRu = '',
    this.inn = '',
    this.form = '',
    this.manufacturer = '',
    this.categorySlug = '',
    this.isRx = false,
    this.packPrice = 0,
    this.unitsPerPack = 1,
    this.unitPrice = 0,
    this.unitNameUz = '',
    this.unitNameRu = '',
    this.partialSaleAllowed = false,
    this.coldChain = false,
    this.inStock = true,
    this.brand = '',
    this.country = '',
    this.isHit = false,
    this.isNew = false,
    this.oldPrice,
    this.discountPercent = 0,
    this.imageUrl = '',
    this.deliveryAllowed = true,
    this.availableInBranch,
    this.isFavorite = false,
  });

  final int id;
  final String name;
  final String nameRu;
  final String inn;
  final String form;
  final String manufacturer;
  final String categorySlug;
  final bool isRx;
  final int packPrice;
  final int unitsPerPack;
  final int unitPrice;
  final String unitNameUz;
  final String unitNameRu;
  final bool partialSaleAllowed;

  /// Sovuq zanjir — faqat filialdan olib ketish (S13 belgisi).
  final bool coldChain;
  final bool inStock;
  final String brand;
  final String country;
  final bool isHit;
  final bool isNew;
  final int? oldPrice;
  final int discountPercent;
  final String imageUrl;
  final bool deliveryAllowed;

  /// Tanlangan filialdagi qoldiq (`branch_id` bilan so‘ralganda) — W-10.
  final int? availableInBranch;
  final bool isFavorite;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: _int(j['id']),
        name: _str(j['name']),
        nameRu: _str(j['name_ru']),
        inn: _str(j['inn']),
        form: _str(j['form']),
        manufacturer: _str(j['manufacturer']),
        categorySlug: _str(j['category_slug']),
        isRx: _bool(j['is_rx']),
        packPrice: _int(j['pack_price']),
        unitsPerPack: _int(j['units_per_pack']),
        unitPrice: _int(j['unit_price']),
        unitNameUz: _str(j['unit_name_uz']),
        unitNameRu: _str(j['unit_name_ru']),
        partialSaleAllowed: _bool(j['partial_sale_allowed']),
        coldChain: _bool(j['cold_chain']),
        inStock: j['in_stock'] != false,
        brand: _str(j['brand']),
        country: _str(j['country']),
        isHit: _bool(j['is_hit']),
        isNew: _bool(j['is_new']),
        oldPrice: j['old_price'] is num ? (j['old_price'] as num).toInt() : null,
        discountPercent: _int(j['discount_percent']),
        imageUrl: _str(j['image_url']),
        deliveryAllowed: j['delivery_allowed'] != false,
        availableInBranch: j['available_in_branch'] is num ? (j['available_in_branch'] as num).toInt() : null,
        isFavorite: _bool(j['is_favorite']),
      );
}

class FacetValue {
  const FacetValue(this.value, this.count);
  final String value;
  final int count;
  factory FacetValue.fromJson(Map<String, dynamic> j) => FacetValue(_str(j['value']), _int(j['count']));
  FacetValue withCount(int c) => FacetValue(value, c);
}

class FacetTag {
  const FacetTag({required this.slug, required this.nameUz, required this.nameRu, required this.count});
  final String slug;
  final String nameUz;
  final String nameRu;
  final int count;
  factory FacetTag.fromJson(Map<String, dynamic> j) =>
      FacetTag(slug: _str(j['slug']), nameUz: _str(j['name_uz']), nameRu: _str(j['name_ru']), count: _int(j['count']));
  FacetTag withCount(int c) => FacetTag(slug: slug, nameUz: nameUz, nameRu: nameRu, count: c);
}

class PriceRangeData {
  const PriceRangeData(this.min, this.max);
  final int min;
  final int max;
}

class Facets {
  const Facets({
    this.brands = const [],
    this.countries = const [],
    this.forms = const [],
    this.tags = const [],
    this.otc = 0,
    this.rx = 0,
    this.partialSale = 0,
    this.deliveryAllowed = 0,
    this.price = const PriceRangeData(0, 0),
  });

  final List<FacetValue> brands;
  final List<FacetValue> countries;
  final List<FacetValue> forms;
  final List<FacetTag> tags;
  final int otc;
  final int rx;
  final int partialSale;
  final int deliveryAllowed;
  final PriceRangeData price;

  static const empty = Facets();

  factory Facets.fromJson(Map<String, dynamic>? j) {
    if (j == null) return empty;
    final rx = j['rx'] is Map ? j['rx'] as Map : const {};
    final price = j['price'] is Map ? j['price'] as Map : const {};
    return Facets(
      brands: _maps(j['brands']).map(FacetValue.fromJson).toList(),
      countries: _maps(j['countries']).map(FacetValue.fromJson).toList(),
      forms: _maps(j['forms']).map(FacetValue.fromJson).toList(),
      tags: _maps(j['tags']).map(FacetTag.fromJson).toList(),
      otc: _int(rx['otc']),
      rx: _int(rx['rx']),
      partialSale: _int(j['partial_sale']),
      deliveryAllowed: _int(j['delivery_allowed']),
      price: PriceRangeData(_int(price['min']), _int(price['max'])),
    );
  }

  Facets copyWith({List<FacetValue>? brands, List<FacetValue>? countries, List<FacetValue>? forms, List<FacetTag>? tags, int? otc, int? rx}) =>
      Facets(
        brands: brands ?? this.brands,
        countries: countries ?? this.countries,
        forms: forms ?? this.forms,
        tags: tags ?? this.tags,
        otc: otc ?? this.otc,
        rx: rx ?? this.rx,
        partialSale: partialSale,
        deliveryAllowed: deliveryAllowed,
        price: price,
      );
}

class ProductList {
  const ProductList({required this.items, required this.total, this.facets});
  final List<Product> items;
  final int total;
  final Facets? facets;

  factory ProductList.fromJson(Map<String, dynamic> j) => ProductList(
        items: _maps(j['items']).map(Product.fromJson).toList(),
        total: _int(j['total']),
        facets: j['facets'] is Map<String, dynamic> ? Facets.fromJson(j['facets'] as Map<String, dynamic>) : null,
      );
}

class Category {
  const Category({required this.id, required this.slug, required this.nameUz, required this.nameRu, required this.products, this.children = const []});
  final int id;
  final String slug;
  final String nameUz;
  final String nameRu;
  final int products;
  final List<Category> children;

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: _int(j['id']),
        slug: _str(j['slug']),
        nameUz: _str(j['name_uz']),
        nameRu: _str(j['name_ru']),
        products: _int(j['products']),
        children: _maps(j['children']).map(Category.fromJson).toList(),
      );
}

/// Toifa va uning otasi (2-daraja) — sayt `findCategory`.
({Category cat, Category? parent})? findCategory(List<Category> items, String slug) {
  for (final c in items) {
    if (c.slug == slug) return (cat: c, parent: null);
    for (final ch in c.children) {
      if (ch.slug == slug) return (cat: ch, parent: c);
    }
  }
  return null;
}

/// Toifa nomlari (ma’lumotnoma o‘zbekcha nom beradi) → toifalar — sayt `categoriesByName`.
List<Category> categoriesByName(List<Category> all, List<String> names) {
  final flat = [for (final c in all) ...[c, ...c.children]];
  return [
    for (final n in names)
      ?flat.where((c) => c.nameUz == n).firstOrNull,
  ];
}

class HomeBanner {
  const HomeBanner({required this.id, required this.title, this.subtitle = '', this.imageUrl = '', required this.linkType, required this.linkValue});
  final int id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String linkType;
  final String linkValue;

  factory HomeBanner.fromJson(Map<String, dynamic> j) => HomeBanner(
        id: _int(j['id']),
        title: _str(j['title']),
        subtitle: _str(j['subtitle']),
        imageUrl: _str(j['image_url']),
        linkType: _str(j['link_type']),
        linkValue: _str(j['link_value']),
      );
}

class DirectoryEntry {
  const DirectoryEntry({required this.name, this.country = '', required this.products, this.minPrice = 0});
  final String name;
  final String country;
  final int products;
  final int minPrice;
  factory DirectoryEntry.fromJson(Map<String, dynamic> j) =>
      DirectoryEntry(name: _str(j['name']), country: _str(j['country']), products: _int(j['products']), minPrice: _int(j['min_price']));
}

class DirectoryList {
  const DirectoryList({required this.items, required this.count, this.popular = const [], this.countries = const []});
  final List<DirectoryEntry> items;
  final int count;
  final List<DirectoryEntry> popular;
  final List<DirectoryEntry> countries;

  factory DirectoryList.fromJson(Map<String, dynamic> j) => DirectoryList(
        items: _maps(j['items']).map(DirectoryEntry.fromJson).toList(),
        count: _int(j['count']),
        popular: _maps(j['popular']).map(DirectoryEntry.fromJson).toList(),
        countries: _maps(j['countries']).map(DirectoryEntry.fromJson).toList(),
      );
}

class DirectoryItem {
  const DirectoryItem({
    required this.name,
    this.country = '',
    this.categories = const [],
    this.forms = const [],
    this.minPrice = 0,
    this.maxPrice = 0,
    this.products = 0,
  });
  final String name;
  final String country;
  final List<String> categories;
  final List<String> forms;
  final int minPrice;
  final int maxPrice;
  final int products;

  factory DirectoryItem.fromJson(Map<String, dynamic> j) => DirectoryItem(
        name: _str(j['name']),
        country: _str(j['country']),
        categories: (j['categories'] is List ? j['categories'] as List : const []).whereType<String>().toList(),
        forms: (j['forms'] is List ? j['forms'] as List : const []).whereType<String>().toList(),
        minPrice: _int(j['min_price']),
        maxPrice: _int(j['max_price']),
        products: _int(j['products']),
      );
}

class HomeConditions {
  const HomeConditions({required this.activeBranches, required this.deliveryFee, required this.freeDeliveryThreshold, required this.prepMinutes});
  final int activeBranches;
  final int deliveryFee;
  final int freeDeliveryThreshold;
  final int prepMinutes;
}

/// `GET /home` — S01.
class HomeData {
  const HomeData({
    required this.tabs,
    this.heroBanners = const [],
    this.promoBanners = const [],
    this.brands = const [],
    this.conditions,
  });

  /// hits, price_drops, new, product_of_day.
  final Map<String, List<Product>> tabs;
  final List<HomeBanner> heroBanners;
  final List<HomeBanner> promoBanners;
  final List<DirectoryEntry> brands;
  final HomeConditions? conditions;

  factory HomeData.fromJson(Map<String, dynamic> j) {
    final tabs = j['tabs'] is Map ? j['tabs'] as Map : const {};
    final c = j['conditions'] is Map ? j['conditions'] as Map : null;
    return HomeData(
      tabs: {
        for (final k in ['hits', 'price_drops', 'new', 'product_of_day']) k: _maps(tabs[k]).map(Product.fromJson).toList(),
      },
      heroBanners: _maps(j['hero_banners']).map(HomeBanner.fromJson).toList(),
      promoBanners: _maps(j['promo_banners']).map(HomeBanner.fromJson).toList(),
      brands: _maps(j['brands']).map(DirectoryEntry.fromJson).toList(),
      conditions: c == null
          ? null
          : HomeConditions(
              activeBranches: _int(c['active_branches']),
              deliveryFee: _int(c['delivery_fee']),
              freeDeliveryThreshold: _int(c['free_delivery_threshold']),
              prepMinutes: _int(c['prep_minutes']),
            ),
    );
  }
}

class SuggestProduct {
  const SuggestProduct({required this.id, required this.name, this.nameRu = '', this.packPrice = 0});
  final int id;
  final String name;
  final String nameRu;
  final int packPrice;
}

class SuggestCategory {
  const SuggestCategory({required this.slug, required this.nameUz, required this.nameRu});
  final String slug;
  final String nameUz;
  final String nameRu;
}

/// `GET /search/suggest?q=` — qidiruv maydoni tavsiyalari.
class SearchSuggest {
  const SearchSuggest({this.products = const [], this.categories = const [], this.productsCount = 0});
  final List<SuggestProduct> products;
  final List<SuggestCategory> categories;

  /// `counts.products` — «Barcha natijalar · N».
  final int productsCount;

  factory SearchSuggest.fromJson(Map<String, dynamic> j) => SearchSuggest(
        productsCount: _int((j['counts'] is Map ? j['counts'] as Map : const {})['products']),
        products: _maps(j['products'])
            .map((p) => SuggestProduct(id: _int(p['id']), name: _str(p['name']), nameRu: _str(p['name_ru']), packPrice: _int(p['pack_price'])))
            .toList(),
        categories: _maps(j['categories']).map((c) => SuggestCategory(slug: _str(c['slug']), nameUz: _str(c['name_uz']), nameRu: _str(c['name_ru']))).toList(),
      );
}

