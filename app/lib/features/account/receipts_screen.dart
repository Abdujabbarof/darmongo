// S27 — Elektron cheklar: `GET /me/receipts`. `fiscal_url` kassa dasturi ulangach keladi — hozircha «Tez orada».
// Sayt `profil/cheklar/page.tsx` (mobil kartalar).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/nav.dart';
import '../catalog/widgets.dart';
import 'account_data.dart';
import 'account_models.dart';
import 'account_widgets.dart';

class ReceiptsScreen extends ConsumerStatefulWidget {
  const ReceiptsScreen({super.key});

  @override
  ConsumerState<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends ConsumerState<ReceiptsScreen> {
  int page = 1;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final async = ref.watch(receiptsProvider(page));
    final items = async.value ?? const <Receipt>[];
    final full = items.length == AccountRepo.pageSize;
    return AccountScaffold(
      title: l.accountReceipts,
      body: AccountList(
        listKey: const ValueKey('s27'),
        title: l.accountReceipts,
        note: page == 1 && items.isNotEmpty && !full ? l.accountReceiptCount(items.length) : null,
        onRefresh: () => ref.refresh(receiptsProvider(page).future),
        children: asyncBlock(
          async,
          onRetry: () => ref.invalidate(receiptsProvider(page)),
          data: (list) => list.isEmpty
              ? [
                  EmptyState(
                    icon: 'doc',
                    title: l.accountNoReceipts,
                    text: l.accountNoReceiptsText,
                    actions: [DGButton(label: l.accountOrders, kind: ButtonKind.outline, height: 46, fontSize: 14, onPressed: () => pushIn(context, '/orders'))],
                  ),
                ]
              : [
                  for (final r in list) Padding(padding: const EdgeInsets.only(bottom: 12), child: _ReceiptCard(r: r)),
                  const SizedBox(height: 4),
                  Text(list.any((r) => r.fiscalUrl == null) ? l.accountReceiptPendingNote : l.accountReceiptNote, style: DGText.caption),
                  Pager(page: page, hasMore: full, onPage: (v) => setState(() => page = v)),
                ],
        ),
      ),
    );
  }
}

class _ReceiptCard extends ConsumerWidget {
  const _ReceiptCard({required this.r});
  final Receipt r;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    return Container(
      key: ValueKey('receipt-${r.orderId}'),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: DG.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(
          onTap: () => pushIn(context, '/orders/${r.orderId}'),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text('№ ${r.orderNumber}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: DG.ink))),
            const SizedBox(width: 12),
            Text(formatPrice(r.total, locale), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: DG.ink)),
          ]),
        ),
        const SizedBox(height: 6),
        Text('${formatDate(r.date, locale, year: true)}, ${shortBranchName(r.branchName)}', style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13)),
        Align(
          alignment: Alignment.centerLeft,
          child: r.fiscalUrl != null
              ? TextButton(
                  onPressed: () => launchUrl(Uri.parse(r.fiscalUrl!), mode: LaunchMode.externalApplication),
                  style: TextButton.styleFrom(minimumSize: const Size(44, 44), padding: EdgeInsets.zero, foregroundColor: DG.primaryD),
                  child: Text(l.accountOpenReceipt, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1,
                    child: Text(l.accountReceiptSoon, key: const ValueKey('receipt-soon'), style: const TextStyle(fontSize: 13, color: DG.ink3)),
                  ),
                ),
        ),
      ]),
    );
  }
}
