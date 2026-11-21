import 'dart:async';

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
import '../branch/branch_band.dart';
import '../branch/branch_state.dart';
import '../catalog/catalog_data.dart';
import '../catalog/models.dart';
import '../catalog/nav.dart';
import '../catalog/query.dart';
import '../catalog/widgets.dart';
import '../startup/startup.dart';

/// I02 qobig‘i + S01 mazmuni: qidiruv, tezkor chiplar, bannerlar, afzalliklar, «Maxsus toifalar», aksiyalar, brendlar,
/// «Afzalliklarimiz», CTA va SEO matni. Yashirin (D-56): aksiyalar havolasi, maqolalar, sharhlar; S05 (alifbo) ilovada yo‘q.
/// Sayt: `web/app/[locale]/(site)/page.tsx`.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final me = ref.watch(sessionProvider).me;
    final home = ref.watch(homeProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            HomeAppBar(unread: me?.unreadNotifications ?? 0, onBell: () => context.push('/notifications')),
            const BranchBand(),
            Expanded(
              child: RefreshIndicator(
                color: DG.primaryD,
                onRefresh: () async {
                  await ref.read(publicSettingsProvider.notifier).load().catchError((_) => ref.read(publicSettingsProvider)!);
                  ref.invalidate(branchesProvider);
                  ref.invalidate(categoriesProvider);
                  await ref.refresh(homeProvider.future).catchError((_) => const HomeData(tabs: {}));
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 10, bottom: 32),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: DG.pad),
                      child: _SearchField(hint: l.headerSearchPlaceholderMobile, onTap: () => pushIn(context, '/search')),
                    ),
                    // I02: qidiruvdan chiplargacha 58, chiplardan bannergacha 50 px (chip 34 px, bosiladigan joyi 44 px).
                    const SizedBox(height: 9),
                    const _QuickChips(),
                    const SizedBox(height: 11),
                    ..._content(context, ref, home),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, WidgetRef ref, AsyncValue<HomeData> home) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final h = home.value;
    final cond = h?.conditions;
    Widget pad(Widget w) => Padding(padding: const EdgeInsets.symmetric(horizontal: DG.pad), child: w);

    final benefits = <(String, String, String)>[
      if (cond != null)
        ('box', l.homeBenefitDeliveryTitle, l.homeBenefitDeliveryText(formatPrice(cond.deliveryFee, locale), formatPrice(cond.freeDeliveryThreshold, locale))),
      ('pin', l.homeBenefitNearestTitle, l.homeBenefitNearestText),
      if (cond != null && cond.activeBranches > 0) ('clock', l.homeBenefitBranchesTitle(cond.activeBranches), l.homeBenefitBranchesText(cond.prepMinutes)),
      ('blister', l.homeBenefitSplitTitle, l.homeBenefitSplitText),
    ];
    final dirLinks = [
      (l.homeLinkForms, '/forms'),
      (l.homeLinkSubstances, '/substances'),
      (l.homeLinkManufacturers, '/makers'),
      (l.homeLinkBrands, '/brands'),
    ];
    final advantages = [(l.homeAdvQuality, '/page/quality'), (l.homeAdvLicense, '/page/license'), (l.homeAdvDelivery, '/page/delivery')];
    final screenW = MediaQuery.sizeOf(context).width;
    // Afzalliklar kartasi saytdagidek `min(300px, 82vw)` (W-47): matn 2 qatorga sig‘adi, keyingi karta chetdan ~10% ko‘rinadi
    final benefitW = screenW * 0.82 < 300 ? screenW * 0.82 : 300.0;
    // «Mashhur brendlar» saytdagidek (W-52): 8 tasi 4×2. 390 dan tor ekranda yozuv 11, ichki joy 4 — nom so‘z o‘rtasidan bo‘linmaydi
    final brands = h == null ? const <DirectoryEntry>[] : h.brands.take(8).toList();
    final narrow = screenW < 390;

    return [
      if (h == null && !home.hasError) pad(const Skeleton(height: 170, radius: 18)),
      if (h != null && h.heroBanners.isNotEmpty) pad(_HeroSlider(banners: h.heroBanners)),
      const SizedBox(height: 24),
      _HScroll(height: null, gap: 12, children: [
        for (final (icon, title, text) in benefits)
          Container(
            width: benefitW,
            constraints: const BoxConstraints(minHeight: 86),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: DG.white, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: DGIcon(icon, size: 20, color: DG.primaryD),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink, height: 1.3)),
                  const SizedBox(height: 2),
                  Text(text, style: const TextStyle(fontSize: 12, color: DG.ink2, height: 16 / 12)),
                ]),
              ),
            ]),
          ),
      ]),
      if (home.hasError && h == null) ...[
        const SizedBox(height: 32),
        pad(ErrorState(onRetry: () => ref.invalidate(homeProvider))),
      ],
      if (h == null && !home.hasError) ...[const SizedBox(height: 48), pad(const ProductGridSkeleton())],
      if (h != null) ...[
        _SpecialTabs(tabs: h.tabs),
        if (h.promoBanners.isNotEmpty) ...[
          const SizedBox(height: 48),
          Semantics(
            label: l.homePromosAria,
            container: true,
            child: _HScroll(height: 130, gap: 12, children: [
              for (final b in h.promoBanners.take(4)) _PromoBanner(b: b),
            ]),
          ),
        ],
        if (h.brands.isNotEmpty) ...[
          const SizedBox(height: 48),
          pad(SectionTitle(title: l.homeBrands, bottom: 12)),
          ChipsRow(children: [for (final (label, loc) in dirLinks) DGChip(label: label, onTap: () => pushIn(context, loc))]),
          const SizedBox(height: 12),
          pad(Column(key: const ValueKey('home-brands'), children: [
            for (var r = 0; r * 4 < brands.length; r++) ...[
              if (r > 0) const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = r * 4; i < r * 4 + 4; i++) ...[
                    if (i > r * 4) const SizedBox(width: 8),
                    Expanded(child: i < brands.length ? _BrandTile(name: brands[i].name, narrow: narrow) : const SizedBox.shrink()),
                  ],
                ]),
              ),
            ],
          ])),
        ],
      ],
      const SizedBox(height: 48),
      pad(SectionTitle(title: l.homeAdvantages, bottom: 16)),
      _HScroll(height: 130, gap: 12, children: [
        for (final (label, loc) in advantages)
          SizedBox(
            width: 250,
            child: Semantics(
              link: true,
              label: label,
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => pushIn(context, loc),
                child: ImagePlaceholder(
                  radius: 18,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: DG.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [BoxShadow(color: Color(0x0F0F2A33), blurRadius: 2, offset: Offset(0, 1))],
                    ),
                    child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.ink)),
                  ),
                ),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 48),
      pad(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        DGButton(label: l.homeSearchByForm, kind: ButtonKind.outline, height: 48, expand: true, onPressed: () => pushIn(context, '/forms')),
        const SizedBox(height: 12),
        DGButton(label: l.homeCatalogCta, height: 48, expand: true, onPressed: () => context.go('/catalog')),
      ])),
      const SizedBox(height: 56),
      pad(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text(l.homeSeoTitle, style: DGText.section())),
        const SizedBox(height: 16),
        Text(l.homeSeoText1, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 22 / 14)),
        const SizedBox(height: 12),
        Text(
          cond != null
              ? l.homeSeoText2(cond.activeBranches, cond.prepMinutes, formatPrice(cond.freeDeliveryThreshold, locale))
              : l.homeSeoText2Short,
          style: const TextStyle(fontSize: 14, color: DG.ink2, height: 22 / 14),
        ),
      ])),
    ];
  }
}

/// Gorizontal aylantiriladigan qator (chetlardan 16 px).
class _HScroll extends StatelessWidget {
  const _HScroll({required this.children, required this.gap, this.height});
  final List<Widget> children;
  final double gap;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final row = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: DG.pad),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: gap), children[i]],
        ]),
      ),
    );
    return height == null ? row : SizedBox(height: height, child: row);
  }
}

/// Tezkor havolalar (sayt `useQuickLinks`): Chegirmalar, Bepul yetkazish, so‘ng API’dagi dori bo‘limlari («Aksiyalar» — yashirin, D-56).
class _QuickChips extends ConsumerWidget {
  const _QuickChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final cats = ref.watch(categoriesProvider).value ?? const <Category>[];
    final med = cats.where((c) => c.slug == 'medicines').firstOrNull;
    final subs = (med?.children ?? const <Category>[]).where((c) => c.products > 0);
    return ChipsRow(semanticsLabel: l.headerQuickLinks, children: [
      DGChip(label: l.headerDiscounts, onTap: () => pushIn(context, '/discounts')),
      DGChip(label: l.headerFreeDelivery, onTap: () => pushIn(context, '/page/delivery')),
      for (final c in subs) DGChip(label: categoryName(c, locale), onTap: () => pushIn(context, '/c/${c.slug}')),
    ]);
  }
}

/// Banner slayderi: balandlik 170, nuqtalar; avtomatik almashinadi (7 s), «kamroq harakat» sozlamasida to‘xtaydi (sayt `HeroSlider`).
class _HeroSlider extends StatefulWidget {
  const _HeroSlider({required this.banners});
  final List<HomeBanner> banners;

  @override
  State<_HeroSlider> createState() => _HeroSliderState();
}

class _HeroSliderState extends State<_HeroSlider> {
  final ctrl = PageController();
  int index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 7), (_) {
      final n = widget.banners.length;
      if (n < 2 || !ctrl.hasClients || !mounted || MediaQuery.of(context).disableAnimations) return;
      ctrl.animateToPage((index + 1) % n, duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final n = widget.banners.length;
    return Semantics(
      label: l.homeBannersAria,
      container: true,
      child: Column(children: [
        SizedBox(
          height: 170,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: PageView.builder(
              controller: ctrl,
              itemCount: n,
              onPageChanged: (i) => setState(() => index = i),
              itemBuilder: (context, i) {
                final b = widget.banners[i];
                return Semantics(
                  link: true,
                  label: '${l.homeSlideOf(i + 1, n)}: ${b.title}',
                  excludeSemantics: true,
                  child: GestureDetector(
                    onTap: () => pushIn(context, bannerLocation(b.linkType, b.linkValue)),
                    child: Stack(fit: StackFit.expand, children: [
                      if (b.imageUrl.isNotEmpty)
                        Image.network(b.imageUrl, fit: BoxFit.cover, errorBuilder: (_, _, _) => const DecoratedBox(decoration: BoxDecoration(gradient: DG.bannerGradient)))
                      else
                        const DecoratedBox(decoration: BoxDecoration(gradient: DG.bannerGradient)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(b.title,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 22 * -0.02, color: DG.ink, height: 1.25)),
                          if (b.subtitle.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(b.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: DG.ink.withValues(alpha: 0.8))),
                          ],
                        ]),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
        ),
        if (n > 1)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < n; i++)
                Semantics(
                  button: true,
                  selected: i == index,
                  label: l.homeSlideOf(i + 1, n),
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ctrl.animateToPage(i, duration: const Duration(milliseconds: 400), curve: Curves.easeOut),
                    child: SizedBox(
                      height: 32,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: i == index ? 16 : 8,
                            height: 8,
                            decoration: BoxDecoration(color: i == index ? DG.primary : DG.line2, borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
      ]),
    );
  }
}

/// «Maxsus toifalar»: Xitlar / Narxi tushdi / Yangi / Kun mahsuloti (GET /home → tabs), mobil — 2×2 to‘r va «Barchasini ko‘rish».
class _SpecialTabs extends StatefulWidget {
  const _SpecialTabs({required this.tabs});
  final Map<String, List<Product>> tabs;

  @override
  State<_SpecialTabs> createState() => _SpecialTabsState();
}

class _SpecialTabsState extends State<_SpecialTabs> {
  static const keys = ['hits', 'price_drops', 'new', 'product_of_day'];
  static const allLoc = {'hits': '/collection/hits', 'price_drops': '/discounts', 'new': '/collection/new', 'product_of_day': '/collection/hits'};
  String? active;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final avail = keys.where((k) => (widget.tabs[k] ?? const []).isNotEmpty).toList();
    if (avail.isEmpty) return const SizedBox.shrink();
    final cur = avail.contains(active) ? active! : avail.first;
    final items = widget.tabs[cur] ?? const <Product>[];
    void openAll() => cur == 'product_of_day' && items.isNotEmpty ? openProduct(context, items.first.id) : pushIn(context, allLoc[cur]!);
    String label(String k) => switch (k) {
          'hits' => l.homeTabHits,
          'price_drops' => l.homeTabPriceDrops,
          'new' => l.homeTabNew,
          _ => l.homeTabProductOfDay,
        };
    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DG.pad),
          child: SectionTitle(title: l.homeSpecial, bottom: 8, action: SeeAllLink(label: l.homeAll, onTap: openAll)),
        ),
        ChipsRow(semanticsLabel: l.homeSpecial, children: [
          for (final k in avail) DGChip(label: label(k), selected: k == cur, onTap: () => setState(() => active = k)),
        ]),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DG.pad),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ProductGrid(items: items.take(4).toList()),
            const SizedBox(height: 20),
            DGButton(label: l.homeSeeAll, kind: ButtonKind.outline, height: 48, expand: true, onPressed: openAll),
          ]),
        ),
      ]),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.b});
  final HomeBanner b;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 280,
        child: Semantics(
          link: true,
          label: b.title,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => pushIn(context, bannerLocation(b.linkType, b.linkValue)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(fit: StackFit.expand, children: [
                if (b.imageUrl.isNotEmpty)
                  Image.network(b.imageUrl, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox.shrink())
                else
                  const Opacity(opacity: 0.7, child: DecoratedBox(decoration: BoxDecoration(gradient: DG.bannerGradient))),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(b.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: DG.ink, height: 1.25)),
                    if (b.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(b.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: DG.ink.withValues(alpha: 0.8))),
                    ],
                  ]),
                ),
              ]),
            ),
          ),
        ),
      );
}

/// Brend katagi: 48 px (sayt `h-12`), nom 2 qatorgacha.
class _BrandTile extends StatelessWidget {
  const _BrandTile({required this.name, required this.narrow});
  final String name;
  final bool narrow;

  @override
  Widget build(BuildContext context) => Material(
        color: DG.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: DG.line)),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          link: true,
          child: InkWell(
            onTap: () => pushIn(context, '/brands/${Uri.encodeComponent(name)}'),
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: EdgeInsets.symmetric(horizontal: narrow ? 4 : 6, vertical: 4),
              alignment: Alignment.center,
              child: Text(name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: narrow ? 11 : 12, fontWeight: FontWeight.w600, color: DG.ink2, height: 1.3)),
            ),
          ),
        ),
      );
}

/// Qidiruv maydoni (I02: 44 px, neytral fon, to‘liq yumaloq). Bosilganda — S04.
class _SearchField extends StatelessWidget {
  const _SearchField({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: hint,
      excludeSemantics: true,
      child: Material(
        color: DG.neutral,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              const DGIcon('search', size: 18, color: DG.ink2),
              const SizedBox(width: 10),
              Expanded(child: Text(hint, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: DG.ink3))),
            ]),
          ),
        ),
      ),
    );
  }
}
