import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/models.dart';
import '../../core/format.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import 'info_data.dart';

/// S37 — ma’lumot sahifasi (sayt mobil mazmuni, footer va chap menyusiz): sarlavha, sana, mundarija, bo‘limlar, sotuvchi.
class InfoPageScreen extends ConsumerStatefulWidget {
  const InfoPageScreen({super.key, required this.slug});
  final String slug;

  @override
  ConsumerState<InfoPageScreen> createState() => _InfoPageScreenState();
}

class _InfoPageScreenState extends ConsumerState<InfoPageScreen> {
  final _keys = <GlobalKey>[];

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final async = ref.watch(pageDocProvider(widget.slug));
    final list = ref.watch(pagesListProvider).value;
    final link = list?.find(widget.slug);

    if (!async.hasValue) {
      final err = async.error;
      return Scaffold(
        appBar: InnerAppBar(title: link?.titleFor(locale) ?? ''),
        body: err == null
            ? ListView(padding: const EdgeInsets.all(DG.pad), children: const [
                Skeleton(width: 240, height: 26),
                SizedBox(height: 12),
                Skeleton(width: 140),
                SizedBox(height: 28),
                Skeleton(height: 180, radius: 20),
              ])
            : (err is ApiException && err.status == 404)
                ? FullState(icon: 'doc', title: l.appNotFoundTitle, text: l.appNotFoundText)
                : FullState(
                    icon: 'wifi',
                    title: l.commonNetworkError,
                    text: l.commonNetworkErrorText,
                    button: l.commonRetry,
                    onPressed: () => ref.invalidate(pageDocProvider(widget.slug)),
                  ),
      );
    }

    final page = async.value!;
    // Backend rus matni bo‘lmasa sarlavhani o‘zbekcha qaytaradi — ro‘yxatdagi title_ru afzal (saytdagidek).
    final title = link?.titleFor(locale) ?? page.title;
    while (_keys.length < page.sections.length) {
      _keys.add(GlobalKey());
    }
    final seller = page.group == 'docs' ? page.seller : null;

    return Scaffold(
      appBar: InnerAppBar(title: title),
      body: RefreshIndicator(
        color: DG.primaryD,
        onRefresh: () => ref.refresh(pageDocProvider(widget.slug).future),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(DG.pad, 20, DG.pad, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text(title, style: DGText.pageTitle())),
              if (page.updatedAt != null) ...[
                const SizedBox(height: 6),
                Text(l.infoPageUpdated(formatDate(page.updatedAt!, locale, year: true)), style: const TextStyle(fontSize: 14, color: DG.ink3)),
              ],
              if (page.sections.isNotEmpty) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
                  decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(20)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.infoPageToc, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    for (var i = 0; i < page.sections.length; i++)
                      InkWell(
                        onTap: () {
                          final ctx = _keys[i].currentContext;
                          if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 300), alignment: 0.02);
                        },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44, minWidth: double.infinity),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(page.sections[i].title, style: const TextStyle(fontSize: 14, color: DG.primaryD)),
                          ),
                        ),
                      ),
                  ]),
                ),
              ],
              const SizedBox(height: 12),
              for (var i = 0; i < page.sections.length; i++) _Section(key: _keys[i], section: page.sections[i]),
              if (seller != null) ...[
                const SizedBox(height: 36),
                _SellerBox(seller: seller),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({super.key, required this.section});
  final PageSection section;

  @override
  Widget build(BuildContext context) {
    final paras = section.body.split(RegExp(r'\n{2,}'));
    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text(section.title, style: DGText.section())),
        for (final p in paras) ...[
          const SizedBox(height: 12),
          Text(p, style: DGText.bodyMuted),
        ],
      ]),
    );
  }
}

class _SellerBox extends StatelessWidget {
  const _SellerBox({required this.seller});
  final Seller seller;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final rows = [
      (l.infoPageSellerName, [seller.name, seller.note].where((e) => e.isNotEmpty).join(' — ')),
      (l.infoPageSellerTin, seller.tin),
      (l.infoPageSellerLicense, seller.license),
      (l.infoPageSellerAddress, seller.address),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 22),
      decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.infoPageSeller, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        for (final (k, v) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 110, child: Text(k, style: const TextStyle(fontSize: 13, color: DG.ink2))),
              const SizedBox(width: 12),
              Expanded(child: Text(v.isEmpty ? l.infoPageEmpty : v, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
            ]),
          ),
      ]),
    );
  }
}
