// S27c — Sozlamalar: til (`PATCH /me`, ilova shu tilga o‘tadi), bildirishnomalar (`PATCH /me/settings`, darhol saqlanadi,
// xato bo‘lsa qaytariladi), tizimdan chiqish. Sayt `components/account/Settings.tsx`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/models.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../notify/local_notifications.dart';
import 'account_data.dart';
import 'account_widgets.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool err = false;

  Future<void> _lang(String v) async {
    final cur = ref.read(localeProvider).languageCode;
    if (v == cur) return;
    setState(() => err = false);
    try {
      final me = await ref.read(accountRepoProvider).updateMe({'lang': v});
      if (me != null) ref.read(sessionProvider.notifier).updateMe(me);
      await ref.read(localeProvider.notifier).set(v, sync: false);
    } catch (_) {
      if (mounted) setState(() => err = true);
    }
  }

  Future<void> _toggle(String key, bool v) async {
    final notifier = ref.read(sessionProvider.notifier);
    final me = ref.read(sessionProvider).me;
    if (me == null) return;
    setState(() => err = false);
    notifier.updateMe(me.copyWith(settings: me.settings.copyWith(key, v)));
    // Ilova bildirishnomasi yoqilsa — tizim ruxsati (M9 da «Keyinroq» bosilgan bo‘lishi mumkin).
    if (key == 'notify_push' && v) {
      final local = ref.read(localNotifierProvider);
      if (!await local.enabled()) await local.requestPermission();
    }
    try {
      final saved = await ref.read(accountRepoProvider).updateSettings(key, v);
      if (saved != null) notifier.updateMe(saved);
    } catch (_) {
      final now = ref.read(sessionProvider).me;
      if (now != null) notifier.updateMe(now.copyWith(settings: now.settings.copyWith(key, !v)));
      if (mounted) setState(() => err = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final lang = ref.watch(localeProvider).languageCode;
    final settings = ref.watch(sessionProvider.select((s) => s.me?.settings)) ?? const MeSettings();
    final rows = [
      ('notify_sms', l.accountSetSms, l.accountSetSmsSub),
      ('notify_push', l.accountSetPush, l.accountSetPushSub),
      ('marketing_opt_in', l.accountSetMarketing, l.accountSetMarketingSub),
    ];
    return AccountScaffold(
      title: l.accountSettings,
      body: AccountList(
        listKey: const ValueKey('s27c'),
        title: l.accountSettings,
        onRefresh: () => ref.read(sessionProvider.notifier).refresh(),
        children: [
          Semantics(header: true, child: Text(l.accountLang, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: DG.ink))),
          const SizedBox(height: 12),
          DGSegmented<String>(
            key: const ValueKey('settings-lang'),
            height: 48,
            semanticsLabel: l.accountLang,
            value: lang,
            items: [('uz', l.langUzFull), ('ru', l.langRuFull)],
            onChanged: _lang,
          ),
          const SizedBox(height: 32),
          Semantics(header: true, child: Text(l.accountNotifications, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: DG.ink))),
          const SizedBox(height: 12),
          for (final (key, title, sub) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
                decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: DG.ink, height: 20 / 15)),
                      const SizedBox(height: 4),
                      Text(sub, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13)),
                    ]),
                  ),
                  const SizedBox(width: 12),
                  DGToggle(key: ValueKey('toggle-$key'), on: settings[key], label: title, onChanged: (v) => _toggle(key, v)),
                ]),
              ),
            ),
          if (err)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Semantics(liveRegion: true, child: Text(l.accountSaveFailed, style: const TextStyle(fontSize: 13, color: DG.danger))),
            ),
          const SizedBox(height: 28),
          // Dizayn S27c: chapda, kengligi 240 (yozuv uzun bo‘lsa — kengayadi).
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 240),
              child: DGButton(
                key: const ValueKey('logout'),
                label: l.accountLogoutFull,
                icon: 'logout',
                kind: ButtonKind.danger,
                height: 48,
                onPressed: () => logoutAndLeave(context, ref),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
