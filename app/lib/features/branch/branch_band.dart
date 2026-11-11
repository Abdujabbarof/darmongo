import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/format.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import 'branch_sheet.dart';
import 'branch_state.dart';

/// Filial paneli (layout.py `branch_band`, saytdagi BranchPill): «Toshkent» + tanlangan filial; bosilsa — M2.
class BranchBand extends ConsumerWidget {
  const BranchBand({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final b = ref.watch(branchProvider);
    final label = b != null && b.chosen
        ? (b.mode == BranchMode.delivery ? l.branchSelectedDelivery(shortBranchName(b.name)) : '${shortBranchName(b.name)}${b.is247 ? l.branchAround : ''}')
        : l.branchChoose;
    final notChosen = b == null || !b.chosen;
    return Container(
      color: DG.soft,
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: DG.pad),
      child: Row(
        children: [
          const DGIcon('pin', size: 16, strokeWidth: 1.6, color: DG.primaryD),
          const SizedBox(width: 6),
          Text(l.headerCity, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(width: 10),
          Flexible(
            child: Semantics(
              button: true,
              label: l.branchChangeAria(label),
              excludeSemantics: true,
              child: InkWell(
                key: const ValueKey('branch-pill'),
                borderRadius: BorderRadius.circular(20),
                onTap: () => showBranchSheet(context),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Center(
                    widthFactor: 1,
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 4, 10, 4),
                      decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(20)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: notChosen ? FontWeight.w600 : FontWeight.w400,
                                color: notChosen ? DG.primaryD : DG.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CustomPaint(size: const Size(8, 5), painter: _Caret(notChosen ? DG.primaryD : DG.ink)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Caret extends CustomPainter {
  const _Caret(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Caret old) => old.color != color;
}
