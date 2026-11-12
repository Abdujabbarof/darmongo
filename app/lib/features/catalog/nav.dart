// Katalog sahifalari har bir tab ichida ochiladi (tab o‘z stekini saqlaydi, APP_TZ §4):
// bosh sahifadan — `/c/pain`, katalogdan — `/catalog/c/pain`, profildan — `/profile/c/pain`.
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

const tabRoots = ['/catalog', '/cart', '/favorites', '/profile'];

/// Joriy tab ildizi: '' (bosh sahifa) yoki '/catalog', '/cart', '/favorites', '/profile'.
String tabPrefix(BuildContext context) {
  final path = GoRouter.of(context).state.uri.path;
  for (final p in tabRoots) {
    if (path == p || path.startsWith('$p/')) return p;
  }
  return '';
}

/// Katalog sahifasini joriy tab stekiga qo‘shish. `location` — '/c/pain', '/brands/Bayer' va h.k.
Future<T?> pushIn<T extends Object?>(BuildContext context, String location) => context.push<T>('${tabPrefix(context)}$location');

/// Mahsulot sahifasi (S13) — tablarsiz (I03, amal paneli bor), 3-bosqich.
void openProduct(BuildContext context, int id) => context.push('/product/$id');

/// Banner havolasi (GET /home: link_type → ilova marshruti) — sayt `bannerHref`.
String bannerLocation(String linkType, String linkValue) {
  if (linkType == 'category') return '/c/${Uri.encodeComponent(linkValue)}';
  if (linkType == 'page') return '/page/${Uri.encodeComponent(linkValue)}';
  if (linkValue == 'price_drops') return '/discounts';
  return '/collection/${Uri.encodeComponent(linkValue)}';
}
