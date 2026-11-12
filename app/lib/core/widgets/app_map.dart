import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/tokens.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Belgi turi (sayt `MapPinKind`): branch — dorixona («+»), home — uy/manzil, courier — kuryer (siyoh doira, skuter), point — nuqta.
enum PinKind { branch, home, courier, point }

class MapPinData {
  const MapPinData({required this.id, required this.lat, required this.lng, this.kind = PinKind.branch, this.active = false, this.label});

  final Object id;
  final double lat;
  final double lng;
  final PinKind kind;
  final bool active;
  final String? label;
}

/// Xarita — OpenStreetMap, kalitsiz (CLAUDE.md). Belgilar saytdagi MapPin bilan bir xil.
/// [fit] — bir nechta belgi bo‘lsa, hammasi ko‘rinadigan qilib yaqinlashtiriladi (sayt `fitBounds`, maxZoom 14);
/// kuryer belgisi siljiganda xarita qayta markazlashmaydi. [labels] — belgilar ustida yorliq (dizayndagi «Filial», «Uy»).
class AppMap extends StatelessWidget {
  const AppMap({super.key, required this.pins, this.focus, this.onPick, this.semanticLabel, this.zoom = 11.5, this.fit = false, this.labels = false});

  final List<MapPinData> pins;
  final LatLng? focus;
  final void Function(double lat, double lng)? onPick;
  final String? semanticLabel;
  final double zoom;
  final bool fit;
  final bool labels;

  /// Testlarda tarmoqqa chiqmaslik uchun (golden va vidjet testlari).
  static bool tilesEnabled = true;

  static const tashkent = LatLng(41.3111, 69.2797);

  @override
  Widget build(BuildContext context) {
    final anchors = pins.where((p) => p.kind != PinKind.courier).toList();
    final fitAll = fit && focus == null && anchors.length > 1;
    final center = focus ?? (anchors.isNotEmpty ? LatLng(anchors.first.lat, anchors.first.lng) : tashkent);
    final key = fitAll ? anchors.map((p) => '${p.lat},${p.lng}').join('|') : '${center.latitude},${center.longitude}';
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
              initialZoom: focus != null || (fit && anchors.length == 1) ? 14 : zoom,
              initialCameraFit: fitAll
                  ? CameraFit.coordinates(
                      coordinates: [for (final p in anchors) LatLng(p.lat, p.lng)],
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
              MarkerLayer(
                markers: [
                  for (final p in ordered)
                    if (p.kind == PinKind.courier)
                      Marker(
                        point: LatLng(p.lat, p.lng),
                        width: 40,
                        height: 40,
                        child: Semantics(label: p.label, child: const _CourierPin()),
                      )
                    else
                      Marker(
                        point: LatLng(p.lat, p.lng),
                        width: labels && p.label != null ? 140 : 28,
                        height: labels && p.label != null ? 34 + 28 : 34,
                        alignment: Alignment.topCenter,
                        child: Semantics(
                          label: p.label,
                          child: labels && p.label != null
                              ? Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                                  _PinLabel(p.label!),
                                  const SizedBox(height: 4),
                                  _Pin(kind: p.kind, active: p.active),
                                ])
                              : _Pin(kind: p.kind, active: p.active),
                        ),
                      ),
                ],
              ),
              if (tilesEnabled)
                const SimpleAttributionWidget(source: Text('OpenStreetMap', style: TextStyle(fontSize: 10)), backgroundColor: Color(0xCCFFFFFF)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Saytdagi belgi (web/components/site/MapView.tsx): tomchi 28×34, faol — asosiy rang, aks holda ink2; ichida «+», uy yoki nuqta.
class _Pin extends StatelessWidget {
  const _Pin({required this.kind, required this.active});
  final PinKind kind;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final fill = active ? '#4DD0E1' : '#52666D';
    final glyph = switch (kind) {
      PinKind.point => '<circle cx="14" cy="13" r="4.5" fill="#fff"/>',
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
