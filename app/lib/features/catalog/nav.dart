// Katalog sahifalari har bir tab ichida ochiladi (tab o‘z stekini saqlaydi, APP_TZ §4):
// bosh sahifadan — `/c/pain`, katalogdan — `/catalog/c/pain`, profildan — `/profile/c/pain`.
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

const tabRoots = ['/catalog', '/cart', '/favorites', '/profile'];

/// Tabsiz stek ildizi: S27b (`/notifications`) — undan ochilgan S24, S20 va mahsulot sahifalari shu stekda qoladi.
const _stackRoots = [...tabRoots, '/notifications'];

/// Joriy stek ildizi: '' (bosh sahifa) yoki '/catalog', '/cart', '/favorites', '/profile', '/notifications'.
String tabPrefix(BuildContext context) {
  final path = GoRouter.of(context).state.uri.path;
  for (final p in _stackRoots) {
    if (path == p || path.startsWith('$p/')) return p;
  }
  return '';
}

/// Katalog sahifasini joriy tab stekiga qo‘shish. `location` — '/c/pain', '/brands/Bayer' va h.k.
Future<T?> pushIn<T extends Object?>(BuildContext context, String location) => context.push<T>('${tabPrefix(context)}$location');

/// Mahsulot sahifasi (S13) — joriy tab stekida; amal paneli bor, shuning uchun pastki tablar yashiriladi (I03, AppShell).
void openProduct(BuildContext context, int id) => pushIn(context, '/product/$id');

/// Pastki tablar ko‘rinmaydigan sahifalar (APP_TZ §4: amal paneli bor S13, S16–S18 va S19). S15 — tab ildizi, tablar qoladi.
final _noTabs = RegExp(r'(^|/)(product/\d+|checkout(/pay)?|order/\d+/accepted)$');

bool hidesTabs(String path) => _noTabs.hasMatch(path);

/// Banner havolasi (GET /home: link_type → ilova marshruti) — sayt `bannerHref`.
String bannerLocation(String linkType, String linkValue) {
  if (linkType == 'category') return '/c/${Uri.encodeComponent(linkValue)}';
  if (linkType == 'page') return '/page/${Uri.encodeComponent(linkValue)}';
  if (linkValue == 'price_drops') return '/discounts';
  return '/collection/${Uri.encodeComponent(linkValue)}';
}
