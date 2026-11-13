import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../startup/startup.dart';

final appVersionProvider = FutureProvider<String>((ref) async {
  try {
    return (await PackageInfo.fromPlatform()).version;
  } catch (_) {
    return '';
  }
});

/// I04 (kirgan) va I04b (mehmon) — profil tabi. Pastda «Yordam» bo‘limi va ilova versiyasi.
/// Menyudagi sonlar (`GET /me` `counts`) tab qayta ochilganda va ilova qayta ochilganda yangilanadi (saytda — har sahifada).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> with WidgetsBindingObserver {
  GoRouter? _router;
  bool _here = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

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
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _here) ref.read(sessionProvider.notifier).refresh();
  }

  void _onRoute() {
    final here = _router?.state.uri.path == '/profile';
    if (here && !_here) ref.read(sessionProvider.notifier).refresh();
    _here = here;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final session = ref.watch(sessionProvider);
    final me = session.me;
    final version = ref.watch(appVersionProvider).value ?? '';
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 28),
          children: [
            SizedBox(
              height: 60,
              child: Row(children: [
                Expanded(child: Semantics(header: true, child: Text(l.appProfileTitle, style: DGText.pageTitle()))),
                if (session.loggedIn) BellButton(unread: me?.unreadNotifications ?? 0, onTap: () => context.push('/notifications')),
              ]),
            ),
            if (session.loggedIn) ...[
              _UserCard(name: me?.name ?? '', phone: me?.phone ?? ''),
              const SizedBox(height: 16),
              MenuRow(icon: 'box', label: l.accountOrders, count: me?.activeOrders, onTap: () => context.push('/profile/orders')),
              MenuRow(icon: 'pin', label: l.accountAddresses, onTap: () => context.push('/profile/addresses')),
              MenuRow(icon: 'rx', label: l.accountPrescriptions, count: me?.activePrescriptions, onTap: () => context.push('/profile/prescriptions')),
              MenuRow(icon: 'doc', label: l.accountReceipts, onTap: () => context.push('/profile/receipts')),
              MenuRow(icon: 'bell', label: l.accountNotifications, count: me?.unreadNotifications, onTap: () => context.push('/notifications')),
              MenuRow(icon: 'gear', label: l.accountSettings, onTap: () => context.push('/profile/settings')),
            ] else
              _GuestCard(onLogin: () => context.push('/login')),
            const SizedBox(height: 26),
            Text(l.appHelpGroup, style: DGText.groupLabel),
            const SizedBox(height: 8),
            const HelpRows(),
            if (session.loggedIn)
              MenuRow(
                icon: 'logout',
                label: l.appLogout,
                danger: true,
                onTap: () => ref.read(sessionProvider.notifier).logout(),
              ),
            const SizedBox(height: 26),
            if (version.isNotEmpty) Text(l.appVersion(version), textAlign: TextAlign.center, style: DGText.caption),
          ],
        ),
      ),
    );
  }
}

/// «Yordam» bo‘limi qatorlari (I04, I04b): sayt footeridagi havolalar shu yerda (APP_TZ §5).
class HelpRows extends ConsumerWidget {
  const HelpRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final phone = ref.watch(publicSettingsProvider)?.supportPhone ?? '';
    final lang = ref.watch(localeProvider).languageCode;
    return Column(children: [
      MenuRow(icon: 'pin', label: l.appPharmacies, onTap: () => context.push('/profile/pharmacies')),
      MenuRow(icon: 'doc', label: l.appHelpDocs, onTap: () => context.push('/profile/help')),
      MenuRow(icon: 'edit', label: l.appContactUs, onTap: () => context.push('/profile/contacts')),
      if (phone.isNotEmpty)
        MenuRow(icon: 'phone', label: phone, value: l.branchOpen247, onTap: () => launchUrl(Uri.parse(telHref(phone)))),
      MenuRow(
        key: const ValueKey('lang-row'),
        icon: 'grid',
        label: l.appLanguage,
        value: lang == 'ru' ? l.langRuFull : l.langUzFull,
        onTap: () => showLanguageSheet(context, ref),
      ),
    ]);
  }
}

Future<void> showLanguageSheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (ctx) {
      final l = L.of(ctx);
      final cur = ref.read(localeProvider).languageCode;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(DG.pad + 4, 0, DG.pad + 4, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SheetHandle(),
            const SizedBox(height: 10),
            Semantics(header: true, child: Text(l.langLabel, style: DGText.sheetTitle())),
            const SizedBox(height: 8),
            for (final (code, name) in [('uz', l.langUzFull), ('ru', l.langRuFull)])
              Semantics(
                inMutuallyExclusiveGroup: true,
                checked: code == cur,
                button: true,
                child: InkWell(
                  key: ValueKey('lang-$code'),
                  onTap: () {
                    ref.read(localeProvider.notifier).set(code);
                    Navigator.of(ctx).pop();
                  },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
                    child: Row(children: [
                      DGRadioDot(on: code == cur),
                      const SizedBox(width: 12),
                      // Til nomi o‘z tilida ko‘rsatiladi: «O‘zbekcha», «Русский»
                      Text(name, style: const TextStyle(fontSize: 15)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      );
    },
  );
}

class _GuestCard extends StatelessWidget {
  const _GuestCard({required this.onLogin});
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
      decoration: BoxDecoration(gradient: DG.bannerGradient, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.appGuestTitle, style: DGText.pageTitle(20)),
        const SizedBox(height: 10),
        Text(l.appGuestText, style: const TextStyle(fontSize: 14, color: DG.ink, height: 20 / 14)),
        const SizedBox(height: 20),
        DGButton(label: l.appGuestLogin, kind: ButtonKind.dark, height: 46, expand: true, onPressed: onLogin),
      ]),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.name, required this.phone});
  final String name;
  final String phone;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final initial = name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    return Container(
      constraints: const BoxConstraints(minHeight: 84),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(22)),
      child: Row(children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: DG.soft,
          child: Text(initial, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: DG.primaryD)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name.isEmpty ? l.accountNoName : name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(formatPhone(phone), style: const TextStyle(fontSize: 13, color: DG.ink2)),
          ]),
        ),
        IconButton(tooltip: l.accountEditProfile, onPressed: () => context.push('/profile/edit'), icon: const DGIcon('edit', size: 18, color: DG.ink2)),
      ]),
    );
  }
}
