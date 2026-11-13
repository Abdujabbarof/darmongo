// S25 — Sevimlilar (tab): `GET /me/favorites?branch_id` (mavjudlik tanlangan filial bo‘yicha), «Hammasini savatga».
// Mehmon — kirish taklifi (screens_app.py: «sevimlilar — kirishni so‘raydi»). Sayt `profil/sevimlilar/page.tsx`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../cart/cart.dart';
import '../catalog/catalog_data.dart';
import '../catalog/models.dart';
import '../catalog/widgets.dart';
import 'account_data.dart';
import 'account_widgets.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  int? added;
  GoRouter? _router;
  bool _here = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final r = GoRouter.of(context);
    if (r != _router) {
      _router?.routerDelegate.removeListener(_onRoute);
      _router = r..routerDelegate.addListener(_onRoute);
    }
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onRoute);
    super.dispose();
  }

  /// Tab qayta ochilganda ro‘yxat yangilanadi (boshqa sahifada yurakcha bosilgan bo‘lishi mumkin) — saytda sahifa qayta yuklanadi.
  void _onRoute() {
    final here = _router?.state.uri.path == '/favorites';
    if (here && !_here && mounted) {
      ref.invalidate(favoritesProvider);
      setState(() => added = null);
    }
    _here = here;
  }

  void _addAll(List<Product> items) {
    final available = items.where((p) => p.inStock).toList();
    final cart = ref.read(cartProvider.notifier);
    for (final p in available) {
      cart.add(p.id);
    }
    setState(() => added = available.length);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final loggedIn = ref.watch(sessionProvider.select((s) => s.loggedIn));
    final async = ref.watch(favoritesProvider);
    // Shu yerda yurakchasi olingan mahsulot darhol ro‘yxatdan chiqadi (keyingi so‘rovgacha).
    final overrides = ref.watch(favoriteOverridesProvider);
    final items = (async.value ?? const <Product>[]).where((p) => overrides[p.id] != false).toList();

    // Tab ildizi (S15 savat sarlavhasi kabi): sarlavha, ostida mahsulotlar soni (dizayn S25).
    Widget header(String? note) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Semantics(header: true, child: Text(l.accountFavorites, style: DGText.pageTitle())),
            if (note != null) ...[const SizedBox(height: 4), Text(note, style: const TextStyle(fontSize: 14, color: DG.ink3))],
          ]),
        );

    if (!loggedIn) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListView(padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 28), children: [
            header(null),
            Container(
              key: const ValueKey('favorites-guest'),
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
              decoration: BoxDecoration(gradient: DG.bannerGradient, borderRadius: BorderRadius.circular(24)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Align(alignment: Alignment.centerLeft, child: DGIcon('heart', size: 28, color: DG.ink)),
                const SizedBox(height: 14),
                Text(l.appGuestTitle, style: DGText.pageTitle(20)),
                const SizedBox(height: 10),
                Text(l.appFavoritesGuestText, style: const TextStyle(fontSize: 14, color: DG.ink, height: 20 / 14)),
                const SizedBox(height: 20),
                DGButton(label: l.appGuestLogin, kind: ButtonKind.dark, height: 46, expand: true, onPressed: () => context.push('/login')),
              ]),
            ),
          ]),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: DG.primaryD,
          onRefresh: () => ref.refresh(favoritesProvider.future),
          child: ListView(
            key: const ValueKey('s25'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32),
            children: [
              header(items.isNotEmpty ? l.accountProductCount(items.length) : null),
              ...asyncBlock(
                async,
                onRetry: () => ref.invalidate(favoritesProvider),
                loading: const [ProductGridSkeleton()],
                data: (_) => items.isEmpty
                    ? [
                        EmptyState(
                          icon: 'heart',
                          title: l.accountNoFavorites,
                          text: l.accountNoFavoritesText,
                          actions: [DGButton(label: l.accountToCatalog, height: 46, fontSize: 14, onPressed: () => context.go('/catalog'))],
                        ),
                      ]
                    : [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 240),
                            child: DGButton(
                              key: const ValueKey('fav-add-all'),
                              label: l.accountAddAllToCart,
                              icon: 'cart',
                              kind: ButtonKind.outline,
                              height: 44,
                              fontSize: 14,
                              onPressed: items.any((p) => p.inStock) ? () => _addAll(items) : null,
                            ),
                          ),
                        ),
                        if (added != null) ...[
                          const SizedBox(height: 10),
                          Semantics(
                            liveRegion: true,
                            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                              Text(l.accountAddedToCart(added!), key: const ValueKey('fav-added'), style: const TextStyle(fontSize: 13, color: DG.ink2)),
                              TextButton(
                                onPressed: () => context.go('/cart'),
                                style: TextButton.styleFrom(minimumSize: const Size(44, 44), padding: const EdgeInsets.symmetric(horizontal: 6), foregroundColor: DG.primaryD),
                                child: Text(l.accountToCart,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: DG.primaryD)),
                              ),
                            ]),
                          ),
                        ],
                        const SizedBox(height: 20),
                        ProductGrid(key: const ValueKey('fav-grid'), items: items),
                      ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
