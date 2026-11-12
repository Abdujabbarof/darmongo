import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/catalog/catalog_data.dart';
import 'features/catalog/catalog_screens.dart';
import 'features/catalog/search_screen.dart';
import 'features/home/home_screen.dart';
import 'features/info/contacts_screen.dart';
import 'features/info/help_screen.dart';
import 'features/info/info_page_screen.dart';
import 'features/placeholder/coming_soon.dart';
import 'features/profile/profile_screen.dart';
import 'features/shell/shell.dart';
import 'l10n/app_localizations.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Katalog sahifalari — har bir tab ildiziga qo‘shiladi (tab o‘z stekini saqlaydi): `/c/pain`, `/catalog/c/pain`, `/profile/brands/Bayer`…
List<RouteBase> catalogRoutes() {
  String p(GoRouterState s, String k) => s.pathParameters[k] ?? '';
  return [
    GoRoute(path: 'c/:slug', builder: (c, s) => CategoryScreen(slug: p(s, 'slug'), query: s.uri.queryParameters)),
    GoRoute(path: 'collection/:key', builder: (c, s) => CollectionScreen(collection: p(s, 'key'))),
    GoRoute(path: 'discounts', builder: (c, s) => const DiscountsScreen()),
    GoRoute(path: 'search', builder: (c, s) => SearchScreen(initialQuery: s.uri.queryParameters['q'] ?? '')),
    GoRoute(path: 'brands', builder: (c, s) => const BrandsScreen()),
    GoRoute(path: 'brands/:name', builder: (c, s) => DirectoryDetailScreen(kind: DirectoryKind.brands, name: p(s, 'name'), query: s.uri.queryParameters)),
    GoRoute(path: 'makers', builder: (c, s) => const ManufacturersScreen()),
    GoRoute(
        path: 'makers/:name', builder: (c, s) => DirectoryDetailScreen(kind: DirectoryKind.manufacturers, name: p(s, 'name'), query: s.uri.queryParameters)),
    GoRoute(path: 'forms', builder: (c, s) => const FormsScreen()),
    GoRoute(path: 'forms/:name', builder: (c, s) => FormScreen(name: p(s, 'name'), query: s.uri.queryParameters)),
    GoRoute(path: 'substances', builder: (c, s) => const SubstancesScreen()),
    GoRoute(
        path: 'substances/:name', builder: (c, s) => DirectoryDetailScreen(kind: DirectoryKind.substances, name: p(s, 'name'), query: s.uri.queryParameters)),
    GoRoute(path: 'page/:slug', builder: (c, s) => InfoPageScreen(slug: p(s, 'slug'))),
  ];
}

/// Marshrutlar: 5 ta tab — har biri o‘z stekida (StatefulShellRoute). Tabsiz ekranlar — `rootNavigatorKey` da.
GoRouter buildRouter() {
  Widget soon(BuildContext c, String Function(L) title, {String icon = 'grid', bool back = true}) =>
      ComingSoonScreen(title: title(L.of(c)), icon: icon, showBack: back);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/', builder: (c, s) => const HomeScreen(), routes: catalogRoutes()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/catalog', builder: (c, s) => const CatalogScreen(), routes: catalogRoutes()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/cart', builder: (c, s) => soon(c, (l) => l.cartPageTitle, icon: 'cart', back: false), routes: catalogRoutes()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/favorites', builder: (c, s) => soon(c, (l) => l.accountFavorites, icon: 'heart', back: false), routes: catalogRoutes()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/profile',
              builder: (c, s) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'help',
                  builder: (c, s) => const HelpScreen(),
                  routes: [
                    GoRoute(path: ':slug', builder: (c, s) => InfoPageScreen(slug: s.pathParameters['slug']!)),
                  ],
                ),
                GoRoute(path: 'contacts', builder: (c, s) => const ContactsScreen()),
                GoRoute(path: 'soon/:what', builder: (c, s) => soon(c, (l) => _soonTitle(l, s.pathParameters['what']!))),
                ...catalogRoutes(),
              ],
            ),
          ]),
        ],
      ),
      // S13 — mahsulot sahifasi (amal paneli bor, tablarsiz — I03); 3-bosqichda.
      GoRoute(path: '/product/:id', parentNavigatorKey: rootNavigatorKey, builder: (c, s) => soon(c, (l) => l.cartPageSomeItem, icon: 'blister')),
      GoRoute(path: '/notifications', parentNavigatorKey: rootNavigatorKey, builder: (c, s) => soon(c, (l) => l.accountNotifications, icon: 'bell')),
      GoRoute(path: '/login', parentNavigatorKey: rootNavigatorKey, builder: (c, s) => soon(c, (l) => l.loginTitle, icon: 'user')),
    ],
  );
}

String _soonTitle(L l, String what) => switch (what) {
      'orders' => l.accountOrders,
      'addresses' => l.accountAddresses,
      'prescriptions' => l.accountPrescriptions,
      'receipts' => l.accountReceipts,
      'settings' => l.accountSettings,
      'pharmacies' => l.appPharmacies,
      'edit' => l.accountEditProfile,
      _ => l.appComingSoon,
    };
