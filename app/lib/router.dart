import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/account/addresses_screen.dart';
import 'features/account/favorites_screen.dart';
import 'features/account/notifications_screen.dart';
import 'features/account/order_detail_screen.dart';
import 'features/account/orders_screen.dart';
import 'features/account/prescriptions_screen.dart';
import 'features/account/profile_edit_screen.dart';
import 'features/account/receipts_screen.dart';
import 'features/account/settings_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/branch/pharmacies_screen.dart';
import 'features/cart/cart_screen.dart';
import 'features/catalog/catalog_data.dart';
import 'features/catalog/catalog_screens.dart';
import 'features/catalog/search_screen.dart';
import 'features/checkout/checkout_method_screen.dart';
import 'features/checkout/payment_screen.dart';
import 'features/home/home_screen.dart';
import 'features/info/contacts_screen.dart';
import 'features/info/help_screen.dart';
import 'features/info/info_page_screen.dart';
import 'features/order/order_accepted_screen.dart';
import 'features/order/order_track_screen.dart';
import 'features/product/branch_stock_screen.dart';
import 'features/product/product_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/shell/shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Katalog, mahsulot va buyurtma sahifalari — har bir tab ildiziga qo‘shiladi (tab o‘z stekini saqlaydi):
/// `/c/pain`, `/catalog/c/pain`, `/profile/brands/Bayer`, `/cart/product/1`, `/cart/order/5/accepted`…
/// S14 va S19 — alohida (ota sahifasiz) marshrut: `go` bilan ochilganda stekka S13/S20 qo‘shilmaydi.
List<RouteBase> catalogRoutes() {
  String p(GoRouterState s, String k) => s.pathParameters[k] ?? '';
  int id(GoRouterState s) => int.tryParse(p(s, 'id')) ?? 0;
  return [
    // Pastki panelli sahifalar (S13, S15) — o‘z ScaffoldMessenger’i: M5 xabari panel ustida chiqadi, uni yopmaydi.
    GoRoute(
      path: 'product/:id',
      builder: (c, s) => ScaffoldMessenger(child: ProductScreen(key: ValueKey('product-${id(s)}'), id: id(s))),
    ),
    GoRoute(
      path: 'product/:id/branches',
      builder: (c, s) => BranchStockScreen(id: id(s)),
    ),
    GoRoute(
      path: 'order/:id',
      builder: (c, s) => OrderTrackScreen(key: ValueKey('order-${id(s)}'), id: id(s)),
    ),
    GoRoute(
      path: 'order/:id/accepted',
      builder: (c, s) => OrderAcceptedScreen(id: id(s)),
    ),
    GoRoute(
      path: 'c/:slug',
      builder: (c, s) => CategoryScreen(slug: p(s, 'slug'), query: s.uri.queryParameters),
    ),
    GoRoute(
      path: 'collection/:key',
      builder: (c, s) => CollectionScreen(collection: p(s, 'key')),
    ),
    GoRoute(path: 'discounts', builder: (c, s) => const DiscountsScreen()),
    GoRoute(
      path: 'search',
      builder: (c, s) => SearchScreen(initialQuery: s.uri.queryParameters['q'] ?? ''),
    ),
    GoRoute(path: 'brands', builder: (c, s) => const BrandsScreen()),
    GoRoute(
      path: 'brands/:name',
      builder: (c, s) => DirectoryDetailScreen(kind: DirectoryKind.brands, name: p(s, 'name'), query: s.uri.queryParameters),
    ),
    GoRoute(path: 'makers', builder: (c, s) => const ManufacturersScreen()),
    GoRoute(
      path: 'makers/:name',
      builder: (c, s) => DirectoryDetailScreen(kind: DirectoryKind.manufacturers, name: p(s, 'name'), query: s.uri.queryParameters),
    ),
    GoRoute(path: 'forms', builder: (c, s) => const FormsScreen()),
    GoRoute(
      path: 'forms/:name',
      builder: (c, s) => FormScreen(name: p(s, 'name'), query: s.uri.queryParameters),
    ),
    GoRoute(path: 'substances', builder: (c, s) => const SubstancesScreen()),
    GoRoute(
      path: 'substances/:name',
      builder: (c, s) => DirectoryDetailScreen(kind: DirectoryKind.substances, name: p(s, 'name'), query: s.uri.queryParameters),
    ),
    GoRoute(
      path: 'page/:slug',
      builder: (c, s) => InfoPageScreen(slug: p(s, 'slug')),
    ),
  ];
}

int _id(GoRouterState s) => int.tryParse(s.pathParameters['id'] ?? '') ?? 0;

/// S24 — kabinetda (`/profile/orders/5`) va S27b dan (`/notifications/orders/5`).
GoRoute _orderDetail(String path) => GoRoute(path: path, builder: (c, s) => OrderDetailScreen(key: ValueKey('order-detail-${_id(s)}'), id: _id(s)));

/// Marshrutlar: 5 ta tab — har biri o‘z stekida (StatefulShellRoute). Tabsiz ekranlar — `rootNavigatorKey` da.
GoRouter buildRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: '/', builder: (c, s) => const HomeScreen(), routes: catalogRoutes())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: '/catalog', builder: (c, s) => const CatalogScreen(), routes: catalogRoutes())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                builder: (c, s) => const ScaffoldMessenger(child: CartScreen()),
                routes: [
                  // S16/S17 → S18: tab ichida, pastki tablarsiz (I03, AppShell).
                  GoRoute(
                    path: 'checkout',
                    builder: (c, s) => const CheckoutMethodScreen(),
                    routes: [GoRoute(path: 'pay', builder: (c, s) => const PaymentScreen())],
                  ),
                  ...catalogRoutes(),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/favorites', builder: (c, s) => const FavoritesScreen(), routes: catalogRoutes()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (c, s) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'help',
                    builder: (c, s) => const HelpScreen(),
                    routes: [
                      GoRoute(
                        path: ':slug',
                        builder: (c, s) => InfoPageScreen(slug: s.pathParameters['slug']!),
                      ),
                    ],
                  ),
                  GoRoute(path: 'contacts', builder: (c, s) => const ContactsScreen()),
                  // S22–S27c — kabinet; S28, S29 — dorixonalar.
                  GoRoute(path: 'edit', builder: (c, s) => const ProfileEditScreen()),
                  GoRoute(path: 'orders', builder: (c, s) => const OrdersScreen(), routes: [_orderDetail(':id')]),
                  GoRoute(
                    path: 'addresses',
                    builder: (c, s) => const AddressesScreen(),
                    routes: [
                      GoRoute(path: 'new', builder: (c, s) => const AddressFormScreen()),
                      GoRoute(path: ':id', builder: (c, s) => AddressFormScreen(key: ValueKey('address-${_id(s)}'), id: _id(s))),
                    ],
                  ),
                  GoRoute(path: 'prescriptions', builder: (c, s) => const PrescriptionsScreen()),
                  GoRoute(path: 'receipts', builder: (c, s) => const ReceiptsScreen()),
                  GoRoute(path: 'settings', builder: (c, s) => const SettingsScreen()),
                  GoRoute(
                    path: 'pharmacies',
                    builder: (c, s) => const PharmaciesScreen(),
                    routes: [GoRoute(path: ':id', builder: (c, s) => PharmacyScreen(key: ValueKey('pharmacy-${_id(s)}'), id: _id(s)))],
                  ),
                  ...catalogRoutes(),
                ],
              ),
            ],
          ),
        ],
      ),
      // S27b — qo‘ng‘iroqchadan (I02, I04), tablarsiz; undan ochilgan S24, S20 va mahsulot sahifalari shu stekda.
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => const NotificationsScreen(),
        routes: [
          _orderDetail('orders/:id'),
          ...catalogRoutes(),
        ],
      ),
      // S21–S21c: `push<bool>('/login')` — kirilsa `true` qaytaradi.
      GoRoute(path: '/login', parentNavigatorKey: rootNavigatorKey, builder: (c, s) => const LoginScreen()),
      // Kirish va to‘lov ekranlaridagi oferta havolasi (tablarsiz, ustida ochiladi).
      GoRoute(
        path: '/doc/:slug',
        parentNavigatorKey: rootNavigatorKey,
        builder: (c, s) => InfoPageScreen(slug: s.pathParameters['slug']!),
      ),
    ],
  );
}
