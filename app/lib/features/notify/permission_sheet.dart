// M9 — bildirishnomaga ruxsat (screens_c.py `m9`): birinchi buyurtmadan keyin (S19) bir marta, ilova ochilishida emas (APP_TZ §7).
// Tizim ruxsati allaqachon bo‘lsa — ko‘rsatilmaydi. «Keyinroq» — keyin S27c dagi «push» almashtirgichi ruxsat so‘raydi.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/storage.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import 'local_notifications.dart';

Future<void> maybeAskNotifyPermission(BuildContext context, WidgetRef ref) async {
  final prefs = ref.read(sharedPreferencesProvider);
  if (prefs.getBool(StorageKeys.notifyAsked) ?? false) return;
  final local = ref.read(localNotifierProvider);
  await prefs.setBool(StorageKeys.notifyAsked, true);
  if (await local.enabled() || !context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => const NotifyPermissionSheet(),
  );
}

class NotifyPermissionSheet extends ConsumerWidget {
  const NotifyPermissionSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('m9'),
        padding: const EdgeInsets.fromLTRB(DG.pad + 4, 0, DG.pad + 4, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SheetHandle(),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(color: DG.soft, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const DGIcon('bell', size: 28, color: DG.primaryD),
            ),
          ),
          const SizedBox(height: 18),
          Semantics(header: true, child: Text(l.appNotifyTitle, style: DGText.sheetTitle())),
          const SizedBox(height: 8),
          Text(l.appNotifyText, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14)),
          const SizedBox(height: 22),
          DGButton(
            key: const ValueKey('notify-allow'),
            label: l.appNotifyAllow,
            height: 50,
            expand: true,
            onPressed: () async {
              await ref.read(localNotifierProvider).requestPermission();
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
          const SizedBox(height: 12),
          DGButton(
            key: const ValueKey('notify-later'),
            label: l.appNotifyLater,
            kind: ButtonKind.outline,
            height: 50,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ]),
      ),
    );
  }
}
