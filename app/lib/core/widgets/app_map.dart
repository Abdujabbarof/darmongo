import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/tokens.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum PinKind { branch, point }

class MapPinData {
  const MapPinData({required this.id, required this.lat, required this.lng, this.kind = PinKind.branch, this.active = false, this.label});

  final Object id;
  final double lat;
  final double lng;
  final PinKind kind;
  final bool active;
  final String? label;
}

/// Xarita — OpenStreetMap, kalitsiz (CLAUDE.md). Belgilar saytdagi MapPin bilan bir xil: `branch` (tomchi, «+»), `point` (nuqta).
class AppMap extends StatelessWidget {
  const AppMap({super.key, required this.pins, this.focus, this.onPick, this.semanticLabel, this.zoom = 11.5});

  final List<MapPinData> pins;
  final LatLng? focus;
  final void Function(double lat, double lng)? onPick;
  final String? semanticLabel;
  final double zoom;

  /// Testlarda tarmoqqa chiqmaslik uchun (golden va vidjet testlari).
  static bool tilesEnabled = true;

  static const tashkent = LatLng(41.3111, 69.2797);

  @override
  Widget build(BuildContext context) {
    final center = focus ?? (pins.isNotEmpty ? LatLng(pins.first.lat, pins.first.lng) : tashkent);
    return Semantics(
      label: semanticLabel,
      container: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ColoredBox(
          color: DG.map,
          child: FlutterMap(
            key: ValueKey('${center.latitude},${center.longitude}'),
            options: MapOptions(
              initialCenter: center,
              initialZoom: focus != null ? 14 : zoom,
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
                  for (final p in pins)
                    Marker(
                      point: LatLng(p.lat, p.lng),
                      width: 28,
                      height: 34,
                      alignment: Alignment.topCenter,
                      child: Semantics(label: p.label, child: _Pin(kind: p.kind, active: p.active)),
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

/// Saytdagi belgi (web/components/site/MapView.tsx): tomchi 28×34, faol — asosiy rang, aks holda ink2; ichida «+» yoki nuqta.
class _Pin extends StatelessWidget {
  const _Pin({required this.kind, required this.active});
  final PinKind kind;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final fill = active ? '#4DD0E1' : '#52666D';
    final glyph = kind == PinKind.point
        ? '<circle cx="14" cy="13" r="4.5" fill="#fff"/>'
        : '<path d="M14 7.5v11M8.5 13h11" stroke="#fff" stroke-width="3.2" stroke-linecap="round"/>';
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="34" viewBox="0 0 28 34"><path d="M14 33C6 25 1.5 19 1.5 13a12.5 12.5 0 0 1 25 0c0 6-4.5 12-12.5 20z" fill="$fill" stroke="#fff" stroke-width="2"/>$glyph</svg>',
      width: 28,
      height: 34,
    );
  }
}
