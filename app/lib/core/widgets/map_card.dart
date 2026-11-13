// Xaritadagi belgi bosilganda filial kartasi (S14, S28) — sayt `web/components/site/MapCard.tsx` bilan bir xil:
// telefonda «Xarita» tabida pastda faol filial kartasi, faol belgi bo‘lmasa — izoh; planshetda karta belgi bosilganda, × bilan.
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'ui.dart';

/// Faol belgi yo‘q — kartaning o‘rnida izoh.
class MapHint extends StatelessWidget {
  const MapHint({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('map-hint'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(18)),
      child: Text(
        L.of(context).commonMapPinHint,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13),
      ),
    );
  }
}

/// × — kartani yopish (44×44, izoh va ekran o‘quvchi uchun «Yopish»).
class MapCardClose extends StatelessWidget {
  const MapCardClose({super.key, required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        key: const ValueKey('map-card-close'),
        padding: EdgeInsets.zero,
        tooltip: L.of(context).commonClose,
        onPressed: onClose,
        icon: const DGIcon('close', size: 18, color: DG.ink2),
      ),
    );
  }
}
