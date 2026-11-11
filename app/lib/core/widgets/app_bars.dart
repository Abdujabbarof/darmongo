import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'ui.dart';

/// I03 — ichki sahifa paneli: orqaga, markazda sarlavha, o‘ngda amallar, pastda chiziq (52 px).
class InnerAppBar extends StatelessWidget implements PreferredSizeWidget {
  const InnerAppBar({super.key, required this.title, this.actions = const [], this.onBack});

  final String title;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(53);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final canPop = onBack != null || GoRouter.of(context).canPop() || Navigator.of(context).canPop();
    return Material(
      color: DG.white,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: 53,
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                child: canPop
                    ? IconButton(
                        tooltip: l.commonBack,
                        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                        icon: const DGIcon('chev-l', size: 22, color: DG.ink),
                      )
                    : null,
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: DG.ink)),
                ),
              ),
              SizedBox(width: 56, child: Row(mainAxisAlignment: MainAxisAlignment.end, children: actions)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Qo‘ng‘iroqcha (I02, I04): o‘qilmaganlar soni bilan.
class BellButton extends StatelessWidget {
  const BellButton({super.key, required this.unread, required this.onTap});

  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return IconButton(
      tooltip: unread > 0 ? l.appNotificationsCount(unread) : l.appNotifications,
      onPressed: onTap,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const DGIcon('bell', size: 22, color: DG.ink),
          if (unread > 0) Positioned(right: -6, top: -6, child: CountBadge(unread)),
        ],
      ),
    );
  }
}

/// I02 — bosh sahifa paneli: logotip va qo‘ng‘iroqcha (52 px).
class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key, required this.unread, required this.onBell});

  final int unread;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          const SizedBox(width: DG.pad),
          const DGLogo(height: 22),
          const Spacer(),
          BellButton(unread: unread, onTap: onBell),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}
