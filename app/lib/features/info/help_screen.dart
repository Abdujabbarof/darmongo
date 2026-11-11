import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import 'info_data.dart';

/// I05 — «Yordam va hujjatlar»: guruhlar `GET /pages` dan; «Kompaniya» oxirida — «Kontaktlar» (saytdagidek).
class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final async = ref.watch(pagesListProvider);
    final labels = {'help': l.infoPageGroupHelp, 'docs': l.infoPageGroupDocs, 'company': l.infoPageGroupCompany};

    Widget body;
    if (async.hasValue) {
      final list = async.value!;
      body = RefreshIndicator(
        color: DG.primaryD,
        onRefresh: () => ref.refresh(pagesListProvider.future),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(DG.pad, 24, DG.pad, 32),
          children: [
            for (final g in pageGroups)
              if ((list.groups[g] ?? const []).isNotEmpty || g == 'company') ...[
                Text(labels[g]!, style: DGText.groupLabel),
                const SizedBox(height: 8),
                for (final p in list.groups[g] ?? const [])
                  _Row(label: p.titleFor(locale), onTap: () => context.push('/profile/help/${p.slug}')),
                if (g == 'company') _Row(label: l.infoPageContacts, onTap: () => context.push('/profile/contacts')),
                const SizedBox(height: 26),
              ],
          ],
        ),
      );
    } else if (async.hasError) {
      body = FullState(
        icon: 'wifi',
        title: l.commonNetworkError,
        text: l.commonNetworkErrorText,
        button: l.commonRetry,
        onPressed: () => ref.invalidate(pagesListProvider),
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.fromLTRB(DG.pad, 24, DG.pad, 32),
        children: [
          for (var i = 0; i < 8; i++) const Padding(padding: EdgeInsets.symmetric(vertical: 19), child: Skeleton(width: 220)),
        ],
      );
    }
    return Scaffold(appBar: InnerAppBar(title: l.appHelpDocs), body: body);
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
            child: Row(children: [
              Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
              const DGIcon('chev-r', size: 14, color: DG.ink3),
              const SizedBox(width: 3),
            ]),
          ),
        ),
      );
}
