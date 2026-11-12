import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/api/models.dart';
import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import 'branch_state.dart';

final geoServiceProvider = Provider<GeoService>((ref) => const DeviceGeoService());

/// M2 — «Buyurtmani qayerdan olasiz?» (web/components/site/BranchModal.tsx). Pastdan chiqadigan varaq.
/// Olib ketish: filiallar ro‘yxati (joylashuv bo‘lsa — masofa bo‘yicha); rad etilgan ruxsat — I08.
/// Yetkazib berish: xaritada nuqta → `GET /geo/check` → eng yaqin filial.
Future<void> showBranchSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const BranchSheet(),
  );
}

class BranchSheet extends ConsumerStatefulWidget {
  const BranchSheet({super.key});

  @override
  ConsumerState<BranchSheet> createState() => _BranchSheetState();
}

class _BranchSheetState extends ConsumerState<BranchSheet> {
  late BranchMode tab = ref.read(branchProvider)?.mode ?? BranchMode.pickup;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final h = MediaQuery.sizeOf(context).height;
    return SizedBox(
      height: (h * 0.92).clamp(0, 760).toDouble(),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(DG.pad + 4, 16, DG.pad + 4, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Semantics(header: true, child: Text(l.branchTitle, style: DGText.sheetTitle()))),
                      IconButton(tooltip: l.commonClose, onPressed: () => Navigator.of(context).pop(), icon: const DGIcon('close', size: 20)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DGSegmented<BranchMode>(
                    semanticsLabel: l.branchTitle,
                    items: [(BranchMode.pickup, l.branchPickup), (BranchMode.delivery, l.branchDelivery)],
                    value: tab,
                    onChanged: (v) => setState(() => tab = v),
                  ),
                ],
              ),
            ),
            Expanded(
              child: tab == BranchMode.pickup
                  ? const _PickupTab()
                  : _DeliveryTab(toPickup: () => setState(() => tab = BranchMode.pickup)),
            ),
          ],
        ),
      ),
    );
  }
}

/// «Joylashuvimni aniqlash» tugmasi + I08 holati (ruxsat yo‘q).
class _Locate extends ConsumerStatefulWidget {
  const _Locate({required this.onCoords});
  final void Function(double lat, double lng) onCoords;

  @override
  ConsumerState<_Locate> createState() => _LocateState();
}

class _LocateState extends ConsumerState<_Locate> {
  bool busy = false;
  GeoFailReason? fail;

  Future<void> _go() async {
    setState(() {
      busy = true;
      fail = null;
    });
    final r = await ref.read(geoServiceProvider).locate();
    if (!mounted) return;
    setState(() => busy = false);
    switch (r) {
      case GeoOk(:final lat, :final lng):
        widget.onCoords(lat, lng);
      case GeoFail(:final reason):
        setState(() => fail = reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (fail == GeoFailReason.denied) {
      // I08 — joylashuvga ruxsat berilmagan
      return Container(
        key: const ValueKey('geo-denied'),
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
        decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(16)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(padding: EdgeInsets.only(top: 1), child: DGIcon('locate', size: 18, color: DG.primaryD)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.appLocationDeniedTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 20 / 15)),
                  const SizedBox(height: 2),
                  Text(l.appLocationDeniedText, style: DGText.small),
                  const SizedBox(height: 10),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      DGButton(
                        label: l.appOpenSettings,
                        kind: ButtonKind.outline,
                        height: 40,
                        fontSize: 13,
                        onPressed: () => ref.read(geoServiceProvider).openSettings(),
                      ),
                      IconButton(tooltip: l.commonRetry, onPressed: busy ? null : _go, icon: const DGIcon('locate', size: 18, color: DG.primaryD)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DGButton(
          key: const ValueKey('geo-locate'),
          label: busy ? l.branchLocating : l.branchLocate,
          icon: 'locate',
          kind: ButtonKind.outline,
          height: 46,
          fontSize: 14,
          expand: true,
          onPressed: busy ? null : _go,
        ),
        if (fail == GeoFailReason.unavailable)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(liveRegion: true, child: Text(l.branchLocateUnavailable, style: const TextStyle(fontSize: 13, color: DG.danger))),
          ),
      ],
    );
  }
}

class _PickupTab extends ConsumerStatefulWidget {
  const _PickupTab();

  @override
  ConsumerState<_PickupTab> createState() => _PickupTabState();
}

class _PickupTabState extends ConsumerState<_PickupTab> {
  ({double lat, double lng})? coords;
  String q = '';
  int? selected;
  String autoPicked = '';

  @override
  void initState() {
    super.initState();
    final b = ref.read(branchProvider);
    if (b != null && b.chosen && b.mode == BranchMode.pickup) selected = b.id;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final async = ref.watch(branchesProvider(coords));
    final data = async.value;

    // Joylashuv aniqlanganda eng yaqin faol filial avtomatik belgilanadi (saytdagidek)
    final key = coords == null ? '' : '${coords!.lat},${coords!.lng}';
    if (coords != null && data != null && autoPicked != key && data.isNotEmpty && data.first.distanceKm != null) {
      autoPicked = key;
      final nearest = data.where((b) => b.isActive).firstOrNull;
      if (nearest != null) selected = nearest.id;
    }

    final s = q.trim().toLowerCase();
    final items = (data ?? const <Branch>[])
        .where((b) => b.isActive)
        .where((b) => s.isEmpty || '${b.name} ${b.address} ${b.district} ${b.code}'.toLowerCase().contains(s))
        .toList();
    final chosen = (data ?? const <Branch>[]).where((b) => b.id == selected).firstOrNull;

    final header = <Widget>[
      _Locate(onCoords: (lat, lng) => setState(() => coords = (lat: lat, lng: lng))),
      const SizedBox(height: 12),
      TextField(
        onChanged: (v) => setState(() => q = v),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l.branchSearchPlaceholder,
          prefixIcon: const Padding(padding: EdgeInsets.only(left: 14, right: 8), child: DGIcon('search', size: 18, color: DG.ink2)),
          prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 24),
          isDense: true,
        ),
      ),
      const SizedBox(height: 6),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Semantics(
            label: l.branchListLabel,
            container: true,
            child: CustomScrollView(
              key: const ValueKey('branch-list'),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(DG.pad + 4, 16, DG.pad + 4, 0),
                  sliver: SliverList.list(children: header),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: DG.pad + 4),
                  sliver: _list(context, async, items, locale),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(DG.pad + 4, 12, DG.pad + 4, 12 + MediaQuery.paddingOf(context).bottom),
          child: DGButton(
            key: const ValueKey('branch-select'),
            label: l.branchSelect,
            expand: true,
            onPressed: chosen == null
                ? null
                : () {
                    ref.read(branchProvider.notifier).select(chosen);
                    Navigator.of(context).pop();
                  },
          ),
        ),
      ],
    );
  }

  Widget _list(BuildContext context, AsyncValue<List<Branch>> async, List<Branch> items, String locale) {
    final l = L.of(context);
    if (async.isLoading && !async.hasValue) {
      return SliverList.list(children: [
        for (var i = 0; i < 4; i++)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Row(children: [
              Skeleton(width: 20, height: 20, radius: 10),
              SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Skeleton(width: 160), SizedBox(height: 8), Skeleton(height: 10)])),
            ]),
          ),
      ]);
    }
    if (async.hasError && !async.hasValue) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(children: [
            Text(l.commonNetworkError, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            DGButton(label: l.commonRetry, kind: ButtonKind.outline, height: 44, fontSize: 13, onPressed: () => ref.invalidate(branchesProvider(coords))),
          ]),
        ),
      );
    }
    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text(l.branchEmpty, textAlign: TextAlign.center, style: DGText.small)),
      );
    }
    return SliverList.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final b = items[i];
        final on = b.id == selected;
        return Semantics(
          inMutuallyExclusiveGroup: true,
          checked: on,
          button: true,
          child: InkWell(
            onTap: () => setState(() => selected = b.id),
            child: Container(
              constraints: const BoxConstraints(minHeight: 62),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(border: i == items.length - 1 ? null : const Border(bottom: BorderSide(color: DG.line))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 1), child: DGRadioDot(on: on)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: Text(shortBranchName(b.name), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
                            if (b.distanceKm != null)
                              Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: Text(formatKm(b.distanceKm!, locale), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${b.address}${b.is247 ? ' · ${l.branchOpen247}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: DG.ink2, height: 16 / 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

final geoCheckProvider = FutureProvider.autoDispose.family<GeoCheck, ({double lat, double lng})>((ref, at) async {
  final r = await ref.read(apiProvider).get('/geo/check', query: {'lat': at.lat, 'lng': at.lng});
  return GeoCheck.fromJson(r as Map<String, dynamic>);
});

class _DeliveryTab extends ConsumerStatefulWidget {
  const _DeliveryTab({required this.toPickup});
  final VoidCallback toPickup;

  @override
  ConsumerState<_DeliveryTab> createState() => _DeliveryTabState();
}

class _DeliveryTabState extends ConsumerState<_DeliveryTab> {
  ({double lat, double lng})? coords;

  @override
  void initState() {
    super.initState();
    final b = ref.read(branchProvider);
    if (b != null && b.mode == BranchMode.delivery && b.lat != null && b.lng != null) coords = (lat: b.lat!, lng: b.lng!);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final check = coords == null ? null : ref.watch(geoCheckProvider(coords!));
    final data = check?.value;
    final nearest = data != null && data.inZone ? data.nearest : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(DG.pad + 4, 16, DG.pad + 4, 0),
            children: [
              Text(l.branchDeliveryHint, style: DGText.small),
              const SizedBox(height: 12),
              _Locate(onCoords: (lat, lng) => setState(() => coords = (lat: lat, lng: lng))),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AppMap(
                        semanticLabel: l.branchDeliveryPin,
                        pins: coords == null ? const [] : [MapPinData(id: 'me', lat: coords!.lat, lng: coords!.lng, kind: PinKind.point, active: true)],
                        focus: coords == null ? null : LatLng(coords!.lat, coords!.lng),
                        onPick: (lat, lng) => setState(() => coords = (lat: lat, lng: lng)),
                      ),
                    ),
                    if (coords == null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: 12,
                        child: IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(color: const Color(0xF2FFFFFF), borderRadius: BorderRadius.circular(12)),
                            child: Text(l.branchDeliveryPin, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: DG.ink2)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: _result(context, check, data, nearest, locale),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(DG.pad + 4, 12, DG.pad + 4, 12 + MediaQuery.paddingOf(context).bottom),
          child: DGButton(
            label: l.branchSelect,
            expand: true,
            onPressed: nearest == null || coords == null
                ? null
                : () {
                    ref.read(branchProvider.notifier).select(nearest, mode: BranchMode.delivery, lat: coords!.lat, lng: coords!.lng);
                    Navigator.of(context).pop();
                  },
          ),
        ),
      ],
    );
  }

  Widget _result(BuildContext context, AsyncValue<GeoCheck>? check, GeoCheck? data, Branch? nearest, String locale) {
    final l = L.of(context);
    if (check == null) return const SizedBox.shrink();
    if (check.isLoading) return Text(l.branchChecking, style: const TextStyle(fontSize: 14, color: DG.ink2));
    if (check.hasError) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: DG.dangerT, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          Expanded(child: Text(l.commonNetworkError, style: const TextStyle(fontSize: 14))),
          DGButton(label: l.commonRetry, kind: ButtonKind.outline, height: 40, fontSize: 13, onPressed: () => ref.invalidate(geoCheckProvider(coords!))),
        ]),
      );
    }
    if (data == null) return const SizedBox.shrink();
    if (nearest != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const DGIcon('check', size: 16, color: DG.primaryD, strokeWidth: 2.4),
            const SizedBox(width: 6),
            Text(l.branchInZone, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 4),
          Text(
            l.branchInZoneText(shortBranchName(nearest.name), nearest.distanceKm == null ? '' : formatKm(nearest.distanceKm!, locale)),
            style: const TextStyle(fontSize: 14, color: DG.ink2),
          ),
          const SizedBox(height: 2),
          Text(
            l.branchDeliveryFee(formatPrice(data.deliveryFee, locale), formatPrice(data.freeDeliveryThreshold, locale)),
            style: const TextStyle(fontSize: 12, color: DG.primaryD),
          ),
        ]),
      );
    }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const DGIcon('alert', size: 16, color: DG.danger),
          const SizedBox(width: 6),
          Expanded(child: Text(l.branchOutOfZone, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 4),
        Text(l.branchOutOfZoneText, style: const TextStyle(fontSize: 14, color: DG.ink2)),
        const SizedBox(height: 10),
        DGButton(label: l.branchToPickup, kind: ButtonKind.soft, height: 40, fontSize: 13, onPressed: widget.toPickup),
      ]),
    );
  }
}
