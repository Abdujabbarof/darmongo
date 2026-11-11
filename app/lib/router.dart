import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/home/home_screen.dart';
import 'features/info/contacts_screen.dart';
import 'features/info/help_screen.dart';
import 'features/info/info_page_screen.dart';
import 'features/placeholder/coming_soon.dart';
import 'features/profile/profile_screen.dart';
import 'features/shell/shell.dart';
import 'l10n/app_localizations.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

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
            GoRoute(path: '/', builder: (c, s) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/catalog', builder: (c, s) => soon(c, (l) => l.catalogTitle, back: false)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/cart', builder: (c, s) => soon(c, (l) => l.cartPageTitle, icon: 'cart', back: false)),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/favorites', builder: (c, s) => soon(c, (l) => l.accountFavorites, icon: 'heart', back: false)),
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
              ],
            ),
          ]),
        ],
      ),
      GoRoute(path: '/search', parentNavigatorKey: rootNavigatorKey, builder: (c, s) => soon(c, (l) => l.searchPageTitleEmpty, icon: 'search')),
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
