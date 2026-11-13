// S28 — Dorixonalar: qidiruv (nom, tuman, manzil, kod), «Eng yaqini» (joylashuv → `GET /branches?lat&lng`, masofa bo‘yicha),
// «Tuman» filtri, ro‘yxat yoki xarita, «Yana N ta filial». S29 — `GET /branches/{id}`: ma’lumot, «Shu filialni tanlash»,
// «Yo‘nalish olish», xarita, yaqin filiallar. Sayt `components/branches/Branches.tsx`, `dorixonalar/[id]/page.tsx`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/models.dart';
import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/map_card.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../account/account_data.dart';
import '../account/account_models.dart';
import '../account/account_widgets.dart';
import '../catalog/nav.dart';
import '../catalog/widgets.dart';
import '../checkout/parts.dart';
import 'branch_sheet.dart';
import 'branch_state.dart';

typedef _Coords = ({double lat, double lng});

class PharmaciesScreen extends ConsumerStatefulWidget {
  const PharmaciesScreen({super.key});

  @override
  ConsumerState<PharmaciesScreen> createState() => _PharmaciesScreenState();
}

class _PharmaciesScreenState extends ConsumerState<PharmaciesScreen> {
  String q = '';
  String district = '';
  _Coords? coords;
  String? geoMsg;
  int limit = 6;
  bool map = false;
  int? picked; // xaritada bosilgan belgi — faol va pastda kartasi (sayt S28 bilan bir xil)

  Future<void> _nearest() async {
    if (coords != null) {
      setState(() => coords = null);
      return;
    }
    final l = L.of(context);
    setState(() => geoMsg = l.branchesLocating);
    final r = await ref.read(geoServiceProvider).locate();
    if (!mounted) return;
    switch (r) {
      case GeoOk(:final lat, :final lng):
        setState(() {
          coords = (lat: lat, lng: lng);
          geoMsg = null;
        });
      case GeoFail(:final reason):
        setState(() => geoMsg = reason == GeoFailReason.denied ? l.branchesLocateDenied : l.branchesLocateUnavailable);
    }
  }

  Future<void> _pickDistrict(List<String> districts) async {
    final l = L.of(context);
    final v = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.8),
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(DG.pad + 4, 0, DG.pad + 4, 16), children: [
            const SheetHandle(),
            const SizedBox(height: 10),
            Semantics(header: true, child: Text(l.branchesDistrict, style: DGText.sheetTitle())),
            const SizedBox(height: 8),
            for (final (value, name) in [('', l.branchesDistrict), for (final d in districts) (d, d)])
              Semantics(
                inMutuallyExclusiveGroup: true,
                checked: value == district,
                button: true,
                child: InkWell(
                  key: ValueKey('district-${value.isEmpty ? 'all' : value}'),
                  onTap: () => Navigator.of(ctx).pop(value),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
                    child: Row(children: [
                      DGRadioDot(on: value == district),
                      const SizedBox(width: 12),
                      Expanded(child: Text(name, style: const TextStyle(fontSize: 15))),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
    if (v != null && mounted) setState(() => district = v);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final initial = ref.watch(branchesProvider(null));
    final near = coords == null ? null : ref.watch(branchesProvider(coords));
    final base = (initial.value ?? const <Branch>[]).where((b) => b.isActive).toList();
    final all = (near?.value ?? base).where((b) => b.isActive).toList();
    final sorted = near?.hasValue ?? false;
    final districts = {for (final b in base) if (b.district.isNotEmpty) b.district}.toList()..sort();
    final s = q.trim().toLowerCase();
    final filtered = [
      for (final b in all)
        if ((district.isEmpty || b.district == district) && (s.isEmpty || [b.name, b.district, b.address, b.code].any((x) => x.toLowerCase().contains(s)))) b,
    ];
    final shown = filtered.take(limit).toList();
    final all247 = base.isNotEmpty && base.every((b) => b.is247);

    Widget content() {
      if (initial.hasError && !initial.hasValue) return ErrorState(onRetry: () => ref.invalidate(branchesProvider(null)));
      if (!initial.hasValue) {
        return Column(children: [for (var i = 0; i < 3; i++) const Padding(padding: EdgeInsets.only(bottom: 12), child: Skeleton(height: 120, radius: 18))]);
      }
      if (filtered.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: DG.line)),
          child: Text(l.branchesNotFound, key: const ValueKey('branches-not-found'), style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14)),
        );
      }
      if (map) {
        // Dizayn S28: «Eng yaqini» yoqilganda eng yaqin filial belgisi faol va nomi yozilgan (ro‘yxatdagi «Eng yaqin» bilan bir xil shart).
        // Joylashuv aniqlansa — «siz shu yerdasiz» nuqtasi; xarita shu nuqta va eng yaqin 3 ta filialni birga ko‘rsatadi (sayt bilan bir xil).
        // Belgi bosilsa — u faol, pastda filial kartasi (bosilsa S29); hech biri faol bo‘lmasa — izoh. Xarita joyida qoladi.
        final c = coords;
        final nearestId = sorted && s.isEmpty && district.isEmpty ? filtered.first.id : null;
        final activeId = picked ?? nearestId;
        final activeB = filtered.where((b) => b.id == activeId).firstOrNull;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            height: 420,
            child: AppMap(
              key: const ValueKey('branches-map'),
              pins: [
                for (final b in filtered)
                  MapPinData(id: b.id, lat: b.lat, lng: b.lng, active: b.id == activeId, label: b.id == activeId ? shortBranchName(b.name) : null),
                if (c != null) MapPinData(id: 'me', lat: c.lat, lng: c.lng, kind: PinKind.point, label: l.branchesYouAreHere),
              ],
              fit: true,
              focus: c == null ? null : LatLng(c.lat, c.lng),
              focusNear: c == null ? null : 3,
              labelActive: true,
              semanticLabel: l.branchesMapLabel,
              onPinTap: (id) {
                if (id is int) setState(() => picked = id);
              },
            ),
          ),
          const SizedBox(height: 12),
          if (activeB != null)
            KeyedSubtree(key: const ValueKey('map-card'), child: PharmacyRow(b: activeB, nearest: activeB.id == nearestId))
          else
            const MapHint(),
        ]);
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < shown.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PharmacyRow(b: shown[i], nearest: sorted && i == 0 && s.isEmpty && district.isEmpty),
          ),
        if (filtered.length > limit) ...[
          const SizedBox(height: 12),
          DGButton(
            key: const ValueKey('branch-more'),
            label: l.branchesMore(filtered.length - limit),
            kind: ButtonKind.outline,
            height: 48,
            expand: true,
            onPressed: () => setState(() => limit = filtered.length),
          ),
        ],
      ]);
    }

    return Scaffold(
      appBar: InnerAppBar(title: l.branchesTitle),
      body: RefreshIndicator(
        color: DG.primaryD,
        onRefresh: () => ref.refresh(branchesProvider(null).future),
        child: ListView(
          key: const ValueKey('s28'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32),
          children: [
            PageHead(title: l.branchesTitle, note: base.isEmpty ? null : (all247 ? l.branchesCount247(base.length) : l.branchesCount(base.length))),
            DGSegmented<bool>(
              key: const ValueKey('branches-view'),
              semanticsLabel: l.branchesView,
              value: map,
              items: [(false, l.branchesList), (true, l.branchesMap)],
              onChanged: (v) => setState(() => map = v),
            ),
            const SizedBox(height: 14),
            DGSearchField(
              fieldKey: const ValueKey('branch-search'),
              hint: l.branchesSearch,
              onChanged: (v) => setState(() {
                q = v;
                limit = 6;
              }),
            ),
            const SizedBox(height: 4),
            Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              DGChip(
                key: const ValueKey('chip-nearest'),
                label: l.branchesNearestChip,
                selected: coords != null,
                height: 36,
                leading: DGIcon('locate', size: 14, color: coords != null ? DG.white : DG.ink),
                onTap: _nearest,
              ),
              DGChip(
                key: const ValueKey('chip-district'),
                label: district.isEmpty ? l.branchesDistrict : district,
                selected: district.isNotEmpty,
                height: 36,
                trailing: '▾',
                onTap: () => _pickDistrict(districts),
              ),
              if (geoMsg != null) Text(geoMsg!, style: const TextStyle(fontSize: 12, color: DG.ink2)),
            ]),
            const SizedBox(height: 16),
            content(),
          ],
        ),
      ),
    );
  }
}

/// Filial qatori (screens_a.py `branch_row`): nom, «Eng yaqin», masofa, manzil, ish vaqti, xizmatlar. Bosilsa — S29.
class PharmacyRow extends ConsumerWidget {
  const PharmacyRow({super.key, required this.b, this.nearest = false});
  final Branch b;
  final bool nearest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    return Semantics(
      button: true,
      child: Material(
        key: ValueKey('branch-row-${b.id}'),
        color: DG.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: DG.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => pushIn(context, '/pharmacies/${b.id}'),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(branchDisplayName(b.name), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DG.ink)),
                if (nearest) Tag(l.branchesNearest),
              ]),
              const SizedBox(height: 4),
              Text(b.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: DG.ink2)),
              const SizedBox(height: 12),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Wrap(spacing: 24, runSpacing: 4, children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      const DGIcon('clock', size: 14, color: DG.primaryD),
                      const SizedBox(width: 6),
                      Text(b.is247 ? l.branchesOpen247 : l.branchesOpen, style: const TextStyle(fontSize: 13, color: DG.primaryD)),
                    ]),
                    Text(l.branchesServices, style: const TextStyle(fontSize: 13, color: DG.ink)),
                  ]),
                ),
                if (b.distanceKm != null) ...[
                  const SizedBox(width: 12),
                  Text(formatKm(b.distanceKm!, locale), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.ink)),
                ],
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

class PharmacyScreen extends ConsumerWidget {
  const PharmacyScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final async = ref.watch(branchDetailProvider(id));
    final d = async.value;
    Widget body;
    if (d != null) {
      body = _PharmacyBody(d: d);
    } else if (async.hasError) {
      body = ListView(padding: const EdgeInsets.all(DG.pad), children: [const SizedBox(height: 20), ErrorState(onRetry: () => ref.invalidate(branchDetailProvider(id)))]);
    } else if (async.isLoading) {
      body = ListView(padding: const EdgeInsets.all(DG.pad), children: const [
        Skeleton(height: 28, width: 240),
        SizedBox(height: 20),
        Skeleton(height: 240, radius: 24),
        SizedBox(height: 20),
        Skeleton(height: 260, radius: 22),
      ]);
    } else {
      body = FullState(icon: 'pin', title: l.appNotFoundTitle, text: l.appNotFoundText);
    }
    return Scaffold(appBar: InnerAppBar(title: d == null ? l.branchesTitle : branchDisplayName(d.branch.name)), body: body);
  }
}

class _PharmacyBody extends ConsumerWidget {
  const _PharmacyBody({required this.d});
  final BranchDetail d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final b = d.branch;
    final chosen = ref.watch(branchProvider.select((s) => s != null && s.chosen && s.id == b.id));
    // BE-35: telefon va ish vaqti — filialning o‘z qiymatlari (telefon bo‘sh bo‘lsa backend umumiy raqamni beradi).
    final hours = d.hours == '24/7' || b.is247 ? l.branchesHours247 : (d.hours.isEmpty ? '—' : d.hours);
    final rows = <(String, String, String, VoidCallback?)>[
      ('pin', l.branchesAddress, b.address, null),
      ('clock', l.branchesHours, hours, null),
      if (d.phone.isNotEmpty) ('phone', l.branchesPhone, formatPhone(d.phone), () => launchUrl(Uri.parse(telHref(d.phone)))),
      if (d.services.contains('delivery')) ('scooter', l.branchesDelivery, l.branchesDeliveryText, null),
    ];
    final pins = [
      MapPinData(id: b.id, lat: b.lat, lng: b.lng, label: branchDisplayName(b.name).replaceFirst(RegExp(r'^DarmonGo\s*'), ''), active: true),
      for (final n in d.nearby) MapPinData(id: n.id, lat: n.lat, lng: n.lng),
    ];

    return RefreshIndicator(
      color: DG.primaryD,
      onRefresh: () => ref.refresh(branchDetailProvider(b.id).future),
      child: ListView(
        key: const ValueKey('s29'),
        padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32),
        children: [
          PageHead(title: branchDisplayName(b.name)),
          Transform.translate(
            offset: const Offset(0, -12),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              if (b.is247) Tag(l.branchesOpen247),
              if (d.services.contains('pickup')) Tag(l.branchesPickup, bg: DG.neutral, fg: DG.ink),
              if (d.services.contains('delivery')) Tag(l.branchesDeliveryBadge, bg: DG.neutral, fg: DG.ink),
            ]),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(24)),
            child: Semantics(
              label: l.branchesInfo,
              container: true,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final (icon, label, value, onTap) in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: InkWell(
                      onTap: onTap,
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Padding(padding: const EdgeInsets.only(top: 2), child: DGIcon(icon, size: 18, color: DG.primaryD)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(label, style: const TextStyle(fontSize: 13, color: DG.ink2)),
                            const SizedBox(height: 4),
                            Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: DG.ink, height: 20 / 15)),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                const SizedBox(height: 8),
                DGButton(
                  key: const ValueKey('branch-choose'),
                  label: chosen ? l.branchesChosen : l.branchesChoose,
                  kind: chosen ? ButtonKind.soft : ButtonKind.primary,
                  height: 50,
                  expand: true,
                  onPressed: chosen ? null : () => ref.read(branchProvider.notifier).select(b),
                ),
                const SizedBox(height: 12),
                DGButton(
                  key: const ValueKey('branch-directions'),
                  label: l.branchesDirections,
                  kind: ButtonKind.outline,
                  height: 50,
                  expand: true,
                  onPressed: () => launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${b.lat},${b.lng}'), mode: LaunchMode.externalApplication),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 260,
            child: AppMap(key: const ValueKey('branch-map'), pins: pins, focus: LatLng(b.lat, b.lng), zoom: 13, labels: true, semanticLabel: l.branchesMapLabel),
          ),
          if (d.nearby.isNotEmpty) ...[
            const SizedBox(height: 32),
            Semantics(header: true, child: Text(l.branchesNearby, style: DGText.section(22))),
            const SizedBox(height: 16),
            for (final n in d.nearby) Padding(padding: const EdgeInsets.only(bottom: 10), child: PharmacyRow(b: n)),
          ],
        ],
      ),
    );
  }
}
