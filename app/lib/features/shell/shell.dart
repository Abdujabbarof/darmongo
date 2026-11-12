import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../cart/cart.dart';
import '../catalog/nav.dart';
import 'connectivity.dart';

/// Ilova qobig‘i: pastki 5 ta tab, har biri o‘z stekini saqlaydi (APP_TZ §4, screens_app.py `tab_bar`).
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final cart = ref.watch(cartCountProvider);
    final items = [
      ('mark', l.bottomNavHome),
      ('grid', l.bottomNavCatalog),
      ('cart', l.bottomNavCart),
      ('heart', l.bottomNavFavorites),
      ('user', l.bottomNavProfile),
    ];
    final router = GoRouter.of(context);
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) => Scaffold(
        body: Column(
          children: [
            const OfflineBanner(),
            Expanded(child: shell),
          ],
        ),
        bottomNavigationBar: hidesTabs(router.state.uri.path) ? null : _bar(l, items, cart),
      ),
    );
  }

  Widget _bar(L l, List<(String, String)> items, int cart) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: DG.white,
        border: Border(top: BorderSide(color: DG.line)),
      ),
      child: SafeArea(
        top: false,
        child: Semantics(
          label: l.bottomNavLabel,
          container: true,
          child: SizedBox(
            height: 60,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _Tab(
                      icon: items[i].$1,
                      label: items[i].$2,
                      active: shell.currentIndex == i,
                      badge: i == 2 ? cart : 0,
                      onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.icon, required this.label, required this.active, required this.badge, required this.onTap});

  final String icon;
  final String label;
  final bool active;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final col = active ? DG.primaryD : DG.ink2;
    return Semantics(
      selected: active,
      button: true,
      label: badge > 0 ? '$label, $badge' : label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                DGIcon(icon, size: 20, color: col),
                if (badge > 0) Positioned(right: -12, top: -8, child: CountBadge(badge)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              // Tab yozuvi tizim shrift o‘lchamiga qarab ko‘pi bilan 1,15 marta kattalashadi — 5 ta tab sig‘ishi uchun.
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
              style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w600 : FontWeight.w400, color: col),
            ),
          ],
        ),
      ),
    );
  }
}
