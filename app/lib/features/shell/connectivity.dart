import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Aloqa holati (connectivity_plus). true — internet bor (yoki aniqlab bo‘lmadi).
final onlineProvider = StreamProvider<bool>((ref) async* {
  final c = Connectivity();
  bool on(List<ConnectivityResult> r) => r.isEmpty || r.any((e) => e != ConnectivityResult.none);
  try {
    yield on(await c.checkConnectivity());
  } catch (_) {
    yield true;
  }
  yield* c.onConnectivityChanged.map(on);
});

/// Ish paytida aloqa uzilsa — tepada ingichka «Aloqa uzildi» xabari (I06 izohi).
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(onlineProvider).value ?? true;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: online
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true,
              child: Container(
                width: double.infinity,
                color: DG.ink,
                padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 6, 16, 6),
                child: Text(L.of(context).appOfflineBanner,
                    textAlign: TextAlign.center, style: const TextStyle(color: DG.white, fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
    );
  }
}
