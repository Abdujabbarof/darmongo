// S22 «Shaxsiy ma’lumotlar»: ism, telefon (o‘zgartirilmaydi), til → `PATCH /me`. Til o‘zgarsa — ilova shu tilga o‘tadi.
// Sayt `components/account/ProfileForm.tsx` (mobilda I04 kartasidagi qalam bosilganda ochiladi).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../checkout/parts.dart';
import 'account_data.dart';
import 'account_widgets.dart';

class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  late String name = ref.read(sessionProvider).me?.name ?? '';
  late String lang = ref.read(localeProvider).languageCode;
  bool busy = false;
  String? error;

  /// Saqlash natijasi: true — «Saqlandi», false — xato (matn joriy tilda chiziladi).
  bool? saved;

  Future<void> _save() async {
    final l = L.of(context);
    final n = name.trim();
    if (n.isEmpty || n.length > 60) {
      setState(() => error = l.accountNameRequired);
      return;
    }
    setState(() {
      error = null;
      saved = null;
      busy = true;
    });
    try {
      final me = await ref.read(accountRepoProvider).updateMe({'name': n, 'lang': lang});
      final session = ref.read(sessionProvider.notifier);
      final cur = ref.read(sessionProvider).me;
      if (me != null) {
        session.updateMe(me);
      } else if (cur != null) {
        session.updateMe(cur.copyWith(name: n, lang: lang));
      }
      if (lang != ref.read(localeProvider).languageCode) await ref.read(localeProvider.notifier).set(lang, sync: false);
      if (mounted) setState(() => saved = true);
    } catch (_) {
      if (mounted) setState(() => saved = false);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final phone = ref.watch(sessionProvider.select((s) => s.me?.phone)) ?? '';
    return AccountScaffold(
      title: l.accountEditProfile,
      body: AccountList(
        listKey: const ValueKey('s22'),
        title: l.accountPersonal,
        onRefresh: () => ref.read(sessionProvider.notifier).refresh(),
        children: [
          DGField(
            fieldKey: const ValueKey('profile-name'),
            label: l.accountName,
            value: name,
            maxLength: 60,
            error: error,
            autofillHints: const [AutofillHints.givenName],
            textInputAction: TextInputAction.done,
            onChanged: (v) => setState(() {
              name = v;
              error = null;
            }),
          ),
          const SizedBox(height: 16),
          DGField(label: l.accountPhone, value: formatPhone(phone), enabled: false, onChanged: (_) {}),
          const SizedBox(height: 6),
          Text(l.accountPhoneHint, style: const TextStyle(fontSize: 12, color: DG.ink3, height: 16 / 12)),
          const SizedBox(height: 18),
          Text(l.accountLang, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.ink2)),
          const SizedBox(height: 8),
          DGSegmented<String>(
            key: const ValueKey('profile-lang'),
            semanticsLabel: l.accountLang,
            value: lang,
            items: [('uz', l.langUzFull), ('ru', l.langRuFull)],
            onChanged: (v) => setState(() => lang = v),
          ),
          const SizedBox(height: 28),
          DGButton(key: const ValueKey('profile-save'), label: l.accountSave, height: 52, expand: true, busy: busy, onPressed: _save),
          if (saved != null) ...[
            const SizedBox(height: 12),
            Semantics(
              liveRegion: true,
              child: Text(saved! ? l.accountSaved : l.accountSaveFailed,
                  key: const ValueKey('profile-msg'), style: TextStyle(fontSize: 13, color: saved! ? DG.primaryD : DG.danger)),
            ),
          ],
        ],
      ),
    );
  }
}
