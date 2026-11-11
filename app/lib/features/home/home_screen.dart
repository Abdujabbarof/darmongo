import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_band.dart';
import '../branch/branch_state.dart';
import '../startup/startup.dart';

/// I02 — bosh sahifa qobig‘i: panel (logotip, qo‘ng‘iroqcha), filial paneli, qidiruv maydoni.
/// S01 mazmuni (bannerlar, maxsus toifalar, brendlar) — 2-bosqichda.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final me = ref.watch(sessionProvider).me;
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
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(DG.pad, 10, DG.pad, 24),
                  children: [
                    _SearchField(hint: l.headerSearchPlaceholderMobile, onTap: () => context.push('/search')),
                    const SizedBox(height: 32),
                    Text(l.appComingSoon, textAlign: TextAlign.center, style: DGText.small),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
