import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/tokens.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Belgi turi (sayt `MapPinKind`): branch — dorixona («+»), home — uy/manzil, courier — kuryer (siyoh doira, skuter),
/// point — foydalanuvchi joylashuvi («siz shu yerdasiz» doirasi, tomchi emas).
enum PinKind { branch, home, courier, point }

class MapPinData {
  const MapPinData({required this.id, required this.lat, required this.lng, this.kind = PinKind.branch, this.active = false, this.muted = false, this.label});

  final Object id;
  final double lat;
  final double lng;
  final PinKind kind;
  final bool active;

  /// Och kulrang belgi (S16: hamma dori bo‘lmagan, tanlab bo‘lmaydigan filial; sayt `muted`).
  final bool muted;
  final String? label;
}

/// Xarita — OpenStreetMap, kalitsiz (CLAUDE.md). Belgilar saytdagi MapPin bilan bir xil.
/// [fit] — bir nechta belgi bo‘lsa, hammasi ko‘rinadigan qilib yaqinlashtiriladi (sayt `fitBounds`, maxZoom 14);
/// kuryer belgisi siljiganda xarita qayta markazlashmaydi. [labels] — belgilar ustida yorliq (dizayndagi «Filial», «Uy»).
/// [route] — S20 kuryer yo‘li (ko‘chalar bo‘ylab; sayt `route`): firuza chiziq to‘q firuza hoshiya bilan, ko‘rinadigan sohaga kiradi.
class AppMap extends StatelessWidget {
  const AppMap({
    super.key,
    required this.pins,
    this.route,
    this.focus,
    this.focusNear,
    this.onPick,
    this.onPinTap,
    this.semanticLabel,
    this.zoom = 11.5,
    this.fit = false,
    this.labels = false,
    this.labelActive = false,
  });

  final List<MapPinData> pins;
  final List<LatLng>? route;
  final LatLng? focus;

  /// [focus] bilan: markaz atrofidagi shuncha eng yaqin belgi ham ko‘rinadigan masshtab (sayt `focusNear`, S16).
  final int? focusNear;
  final void Function(double lat, double lng)? onPick;

  /// Belgini bosish (S16 — xaritadan filial tanlash; sayt `onPinClick`). Belgi kaliti — `map-pin-<id>`.
  final void Function(Object id)? onPinTap;
  final String? semanticLabel;
  final double zoom;
  final bool fit;
  final bool labels;

  /// Faqat faol belgi ustida yorliq (dizayn S16: tanlangan filial nomi; sayt `labelActive`).
  final bool labelActive;

  /// Testlarda tarmoqqa chiqmaslik uchun (golden va vidjet testlari).
  static bool tilesEnabled = true;

  static const tashkent = LatLng(41.3111, 69.2797);

  @override
  Widget build(BuildContext context) {
    final anchors = pins.where((p) => p.kind != PinKind.courier).toList();
    final path = route != null && route!.length > 1 ? route! : null;
    final fitPoints = [for (final p in anchors) LatLng(p.lat, p.lng), ...?path];
    final fitAll = fit && focus == null && fitPoints.length > 1;
    // Markaz va unga eng yaqin [focusNear] ta belgi birga ko‘rinadi (yuqorida yorliq uchun joy)
    List<LatLng>? fitNear;
    final f = focus;
    if (f != null && focusNear != null) {
      const d = Distance();
      // Avval tanlasa bo‘ladigan (muted emas) belgilar
      final live = anchors.where((p) => !p.muted).toList();
      final near = [for (final p in live.length > 1 ? live : anchors) if (p.lat != f.latitude || p.lng != f.longitude) LatLng(p.lat, p.lng)]
        ..sort((a, b) => d.distance(f, a).compareTo(d.distance(f, b)));
      if (near.isNotEmpty) fitNear = [f, ...near.take(focusNear!)];
    }
    final center = focus ?? (anchors.isNotEmpty ? LatLng(anchors.first.lat, anchors.first.lng) : tashkent);
    // Ko‘rinish o‘zgarganda (masalan, S28 da tuman filtri) xarita qayta o‘rnatiladi — kalit ko‘rinadigan nuqtalardan
    final key = fitNear != null
        ? fitNear.map((c) => '${c.latitude},${c.longitude}').join('|')
        : fitAll
            ? anchors.map((p) => '${p.lat},${p.lng}').join('|') + (path != null ? '|r${path.length}' : '')
            : '${center.latitude},${center.longitude}';
    final ordered = [...pins.where((p) => p.kind != PinKind.courier), ...pins.where((p) => p.kind == PinKind.courier)];
    return Semantics(
      label: semanticLabel,
      container: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ColoredBox(
          color: DG.map,
          child: FlutterMap(
            key: ValueKey(key),
            options: MapOptions(
              initialCenter: center,
              initialZoom: focus != null || (fit && fitPoints.length == 1) ? 14 : zoom,
              initialCameraFit: fitNear != null
                  ? CameraFit.coordinates(coordinates: fitNear, padding: const EdgeInsets.fromLTRB(36, 72, 36, 24), maxZoom: 14)
                  : fitAll
                      ? CameraFit.coordinates(
                          coordinates: fitPoints,
                          padding: EdgeInsets.fromLTRB(40, labels ? 64 : 48, 40, 28),
                          maxZoom: 14,
                        )
                      : null,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
              onTap: onPick == null ? null : (_, p) => onPick!(p.latitude, p.longitude),
            ),
            children: [
              if (tilesEnabled)
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'uz.darmongo.app',
                  maxZoom: 19,
                ),
              if (path != null)
                PolylineLayer(polylines: [
                  // Dizayn: firuza (#4DD0E1) chiziq; haqiqiy xarita fonida ko‘rinishi uchun to‘q firuza hoshiya (sayt bilan bir xil, jurnal §26)
                  Polyline(
                    points: path,
                    color: DG.primary,
                    strokeWidth: 5,
                    borderColor: const Color(0xE600838F),
                    borderStrokeWidth: 1.5,
                    strokeCap: StrokeCap.round,
                    strokeJoin: StrokeJoin.round,
                  ),
                ]),
              MarkerLayer(markers: [for (final p in ordered) _marker(p)]),
              if (tilesEnabled)
                SimpleAttributionWidget(
                  source: Text(path != null ? 'OpenStreetMap, OSRM' : 'OpenStreetMap', style: const TextStyle(fontSize: 10)),
                  backgroundColor: const Color(0xCCFFFFFF),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Marker _marker(MapPinData p) {
    if (p.kind == PinKind.courier) {
      return Marker(
        point: LatLng(p.lat, p.lng),
        width: 40,
        height: 40,
        child: Semantics(label: p.label, child: const _CourierPin()),
      );
    }
    if (p.kind == PinKind.point) {
      return Marker(
        point: LatLng(p.lat, p.lng),
        width: 32,
        height: 32,
        child: Semantics(label: p.label, child: KeyedSubtree(key: ValueKey('map-pin-${p.id}'), child: const _MePin())),
      );
    }
    final showLabel = p.label != null && (labels || (labelActive && p.active));
    final Widget pin = Semantics(
      label: p.label,
      button: onPinTap != null,
      child: showLabel
          ? Column(mainAxisAlignment: MainAxisAlignment.end, children: [
              _PinLabel(p.label!),
              const SizedBox(height: 4),
              _Pin(kind: p.kind, active: p.active, muted: p.muted),
            ])
          : _Pin(kind: p.kind, active: p.active, muted: p.muted),
    );
    return Marker(
      point: LatLng(p.lat, p.lng),
      width: showLabel ? 140 : 28,
      height: showLabel ? 34 + 28 : 34,
      alignment: Alignment.topCenter,
      child: onPinTap == null
          ? KeyedSubtree(key: ValueKey('map-pin-${p.id}'), child: pin)
          : GestureDetector(key: ValueKey('map-pin-${p.id}'), onTap: () => onPinTap!(p.id), child: pin),
    );
  }
}

/// Foydalanuvchi joylashuvi (sayt `point`): to‘q firuza doira, oq hoshiya va och firuza halqa — filial tomchilaridan ajralib turadi.
class _MePin extends StatelessWidget {
  const _MePin();

  @override
  Widget build(BuildContext context) => SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 32 32"><circle cx="16" cy="16" r="15" fill="#4DD0E1" fill-opacity=".3"/>'
        '<circle cx="16" cy="16" r="8" fill="#00838F" stroke="#fff" stroke-width="3"/></svg>',
        width: 32,
        height: 32,
      );
}

/// Saytdagi belgi (web/components/site/MapView.tsx): tomchi 28×34, faol — asosiy rang, tanlab bo‘lmaydigan (muted) — ink3, aks holda ink2; ichida «+» yoki uy.
class _Pin extends StatelessWidget {
  const _Pin({required this.kind, required this.active, this.muted = false});
  final PinKind kind;
  final bool active;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final fill = active ? '#4DD0E1' : (muted ? '#8FA1A7' : '#52666D'); // primary / ink3 / ink2
    final glyph = switch (kind) {
      PinKind.home =>
        '<path d="M8 12.6 14 7.6l6 5V19a.8.8 0 0 1-.8.8H8.8A.8.8 0 0 1 8 19z" fill="#fff"/><rect x="12.3" y="15" width="3.4" height="4.8" rx=".6" fill="$fill"/>',
      _ => '<path d="M14 7.5v11M8.5 13h11" stroke="#fff" stroke-width="3.2" stroke-linecap="round"/>',
    };
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="34" viewBox="0 0 28 34"><path d="M14 33C6 25 1.5 19 1.5 13a12.5 12.5 0 0 1 25 0c0 6-4.5 12-12.5 20z" fill="$fill" stroke="#fff" stroke-width="2"/>$glyph</svg>',
      width: 28,
      height: 34,
    );
  }
}

/// Kuryer (map_box `courier`): siyoh doira r 18 va oq skuter.
class _CourierPin extends StatelessWidget {
  const _CourierPin();

  @override
  Widget build(BuildContext context) => SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" width="40" height="40" viewBox="0 0 40 40"><circle cx="20" cy="20" r="18" fill="#0F2A33" stroke="#fff" stroke-width="2"/>'
        '<g transform="translate(10 10) scale(.8333)" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
        '<circle cx="6.5" cy="17" r="2.6"/><circle cx="18" cy="17" r="2.6"/><path d="M6.5 17h8.5l2-10.5h3"/><rect x="3" y="7" width="8" height="5.5" rx="1.4"/></g></svg>',
        width: 40,
        height: 40,
      );
}

/// Belgi yorlig‘i (dizayndagi oq «pilyula»).
class _PinLabel extends StatelessWidget {
  const _PinLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: DG.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Color(0x1F0F2A33), blurRadius: 4, offset: Offset(0, 1))],
        ),
        child: Text(text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textScaler: TextScaler.noScaling,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: DG.ink)),
      );
}
