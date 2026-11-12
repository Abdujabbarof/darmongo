// Katalog so‘rovlari va nomlar — sayt `web/lib/catalog.ts`, `web/lib/labels.ts`, `web/lib/format.ts` porti.
import 'models.dart';

const pageSize = 24;

enum Sort { relevance, popular, priceAsc, priceDesc, newest, name }

/// API qiymati (`sort=`); `popular` va `relevance` — standart, so‘rovga yozilmaydi.
extension SortApi on Sort {
  String get api => switch (this) {
        Sort.relevance => 'relevance',
        Sort.popular => 'popular',
        Sort.priceAsc => 'price_asc',
        Sort.priceDesc => 'price_desc',
        Sort.newest => 'new',
        Sort.name => 'name',
      };
}

/// Foydalanuvchi filtrlari — sayt `Filters` (API parametrlari bilan bir xil nomlar).
class Filters {
  const Filters({
    this.inBranch = false,
    this.delivery = false,
    this.rx = '',
    this.partial = false,
    this.tag = const [],
    this.form = const [],
    this.brand = const [],
    this.country = const [],
    this.priceMin,
    this.priceMax,
  });

  final bool inBranch;
  final bool delivery;

  /// '' | 'otc' | 'rx'
  final String rx;
  final bool partial;
  final List<String> tag;
  final List<String> form;
  final List<String> brand;
  final List<String> country;
  final int? priceMin;
  final int? priceMax;

  static const empty = Filters();

  /// Marshrut parametrlaridan (sayt `parseFilters`): `?brand=Bayer&form=sirop&tag=…` — ro‘yxatlar vergul bilan, ko‘pi bilan 30 ta.
  factory Filters.fromQuery(Map<String, String> q) {
    List<String> list(String k) => (q[k] ?? '').split(',').map((x) => x.trim()).where((x) => x.isNotEmpty).take(30).toList();
    int? num(String k) {
      final n = int.tryParse(q[k] ?? '');
      return n != null && n >= 0 ? n : null;
    }

    final rx = q['rx'] ?? '';
    bool flag(String k) => q[k] == '1' || q[k] == 'true';
    return Filters(
      inBranch: flag('in_branch'),
      delivery: flag('delivery'),
      rx: rx == 'otc' || rx == 'rx' ? rx : '',
      partial: flag('partial'),
      tag: list('tag'),
      form: list('form'),
      brand: list('brand'),
      country: list('country'),
      priceMin: num('price_min'),
      priceMax: num('price_max'),
    );
  }

  List<String> group(ListGroup g) => switch (g) {
        ListGroup.tag => tag,
        ListGroup.form => form,
        ListGroup.brand => brand,
        ListGroup.country => country,
      };

  Filters withGroup(ListGroup g, List<String> v) => switch (g) {
        ListGroup.tag => copyWith(tag: v),
        ListGroup.form => copyWith(form: v),
        ListGroup.brand => copyWith(brand: v),
        ListGroup.country => copyWith(country: v),
      };

  Filters copyWith({
    bool? inBranch,
    bool? delivery,
    String? rx,
    bool? partial,
    List<String>? tag,
    List<String>? form,
    List<String>? brand,
    List<String>? country,
    int? Function()? priceMin,
    int? Function()? priceMax,
  }) =>
      Filters(
        inBranch: inBranch ?? this.inBranch,
        delivery: delivery ?? this.delivery,
        rx: rx ?? this.rx,
        partial: partial ?? this.partial,
        tag: tag ?? this.tag,
        form: form ?? this.form,
        brand: brand ?? this.brand,
        country: country ?? this.country,
        priceMin: priceMin != null ? priceMin() : this.priceMin,
        priceMax: priceMax != null ? priceMax() : this.priceMax,
      );

  /// Faol filtrlar soni (M6 tugmasi «Filtrlar (N)»).
  int get count =>
      (inBranch ? 1 : 0) +
      (delivery ? 1 : 0) +
      (rx.isNotEmpty ? 1 : 0) +
      (partial ? 1 : 0) +
      tag.length +
      form.length +
      brand.length +
      country.length +
      (priceMin != null || priceMax != null ? 1 : 0);

  String get key => [inBranch, delivery, rx, partial, tag.join(','), form.join(','), brand.join(','), country.join(','), priceMin, priceMax].join('|');

  @override
  bool operator ==(Object other) => other is Filters && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// «Ko‘p tanlovli» guruhlar — disjunktiv facet uchun alohida so‘raladi.
enum ListGroup { tag, form, brand, country }

/// Sahifaning o‘zgarmas konteksti (toifa, brend, modda, q…) — API parametrlari nomi bilan.
typedef BaseQuery = Map<String, String>;

/// Backend so‘rovi: kontekst + filtrlar — sayt `apiProductQuery`. `omit` — bitta guruhsiz (disjunktiv facet): 'tag' | 'form' | 'brand' | 'country' | 'rx' | 'price'.
Map<String, Object> productQuery(
  BaseQuery base,
  Filters f, {
  Sort? sort,
  int? branchId,
  int limit = pageSize,
  int offset = 0,
  bool facets = true,
  String? omit,
}) {
  final p = <String, Object>{};
  base.forEach((k, v) {
    if (v.isNotEmpty) p[k] = v;
  });
  if (branchId != null && branchId > 0) p['branch_id'] = branchId;
  if (f.inBranch && branchId != null) p['in_branch'] = 'true';
  if (f.delivery) p['delivery'] = 'true';
  if (f.rx.isNotEmpty && omit != 'rx') p['rx'] = f.rx;
  if (f.partial) p['partial'] = 'true';
  for (final g in ListGroup.values) {
    final v = f.group(g);
    if (g.name == omit || v.isEmpty || (g != ListGroup.tag && (base[g.name] ?? '').isNotEmpty)) continue;
    p[g.name] = v.join(',');
  }
  if (omit != 'price') {
    if (f.priceMin != null) p['price_min'] = f.priceMin!;
    if (f.priceMax != null) p['price_max'] = f.priceMax!;
  }
  if (sort != null && sort != Sort.popular && sort != Sort.relevance) p['sort'] = sort.api;
  p['limit'] = limit;
  if (offset > 0) p['offset'] = offset;
  if (!facets) p['facets'] = 'false';
  return p;
}

/// Bosh harf: «paracetamol» → «Paracetamol» (moddalar va dori shakllari API’da kichik harfda).
String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

String catName(({String nameUz, String nameRu}) c, String locale) => locale == 'ru' && c.nameRu.isNotEmpty ? c.nameRu : c.nameUz;
String categoryName(Category c, String locale) => catName((nameUz: c.nameUz, nameRu: c.nameRu), locale);
String tagName(FacetTag t, String locale) => catName((nameUz: t.nameUz, nameRu: t.nameRu), locale);

String productName(Product p, String locale) => locale == 'ru' && p.nameRu.isNotEmpty ? p.nameRu : p.name;

/// Filial tumani — «DarmonGo — Yunusobod (DG-01)» → «Yunusobod».
String branchDistrict(String name) =>
    name.replaceFirst(RegExp(r'^DarmonGo\s*[—–-]\s*'), '').replaceFirst(RegExp(r'\s*\([^)]*\)\s*$'), '').trim();

const _formsRu = {
  'chaynaladigan tabletka': 'жевательные таблетки',
  'draje': 'драже',
  'eritma': 'раствор',
  'gel': 'гель',
  'gigiyena': 'гигиена',
  'in’eksiya': 'инъекции',
  'kapsula': 'капсулы',
  'kukun': 'порошок',
  'pasta': 'паста',
  'pastilka': 'пастилки',
  'shamcha': 'свечи',
  'shipuchi tabletka': 'шипучие таблетки',
  'sirop': 'сироп',
  'sprey': 'спрей',
  'suspenziya': 'суспензия',
  'tabletka': 'таблетки',
  'tibbiy buyum': 'медицинские изделия',
  'tomchi': 'капли',
};

const _countriesRu = {
  'AQSh': 'США',
  'Avstriya': 'Австрия',
  'Belgiya': 'Бельгия',
  'Bosniya va Gertsegovina': 'Босния и Герцеговина',
  'Buyuk Britaniya': 'Великобритания',
  'Finlyandiya': 'Финляндия',
  'Fransiya': 'Франция',
  'Germaniya': 'Германия',
  'Hindiston': 'Индия',
  'Isroil': 'Израиль',
  'Polsha': 'Польша',
  'Rossiya': 'Россия',
  'Shveytsariya': 'Швейцария',
  'Sloveniya': 'Словения',
  'Vengriya': 'Венгрия',
  'Xorvatiya': 'Хорватия',
  'Yaponiya': 'Япония',
  'O‘zbekiston': 'Узбекистан',
  'Turkiya': 'Турция',
  'Italiya': 'Италия',
  'Ispaniya': 'Испания',
  'Xitoy': 'Китай',
};

/// Dori shakli (API o‘zbekcha beradi) — rus tilida lug‘atdan; lug‘atda yo‘q bo‘lsa asl nomi.
String formLabel(String name, String locale) => capitalize(locale == 'ru' ? (_formsRu[name] ?? name) : name);
String countryLabel(String name, String locale) => locale == 'ru' ? (_countriesRu[name] ?? name) : name;
String substanceLabel(String name) => capitalize(name);

/// Bir dona/blister nomi — sayt `unitName`.
String unitName(Product p, String locale) =>
    (locale == 'ru' ? p.unitNameRu : p.unitNameUz).isNotEmpty ? (locale == 'ru' ? p.unitNameRu : p.unitNameUz) : (locale == 'ru' ? 'блистер' : 'blister');

const letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z'];

/// Harflar (bosh harf) — alifboda bo‘sh harflarni o‘chirish uchun.
Set<String> lettersOf(Iterable<String> names) => {for (final n in names) if (n.isNotEmpty) n[0].toUpperCase()};
