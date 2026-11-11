import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';

/// I01 — ochilish ekrani: markazda logotip, ostida yuklanish chizig‘i (120×4).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dizayn (screens_app.i01): logotip markazi — ekran o‘rtasidan 20 px yuqorida, chiziq — 40 px pastda.
    // Native ochilish ekrani (assets/launcher/splash.png) logotipni xuddi shu nuqtaga qo‘yadi — o‘tishda sakrash yo‘q.
    return Scaffold(
      body: LayoutBuilder(builder: (context, c) {
        final cy = c.maxHeight / 2;
        return Stack(children: [
          Positioned(left: 0, right: 0, top: cy - 20 - 15, child: const Center(child: DGLogo(height: 30))),
          Positioned(
            left: 0,
            right: 0,
            top: cy + 40,
            child: const Center(
              child: SizedBox(
                width: 120,
                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                  child: LinearProgressIndicator(minHeight: 4, color: DG.primary, backgroundColor: DG.line),
                ),
              ),
            ),
          ),
        ]);
      }),
    );
  }
}

/// I06 — internet yo‘q (ishga tushishda). «Qayta urinish» — ochilish qaytadan.
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      body: SafeArea(
        child: FullState(icon: 'wifi', title: l.appOfflineTitle, text: l.appOfflineText, button: l.commonRetry, onPressed: onRetry),
      ),
    );
  }
}

/// I07 — ilovani yangilang. Backend eng kichik versiyani qaytarmaguncha ko‘rsatilmaydi (AppConfig.forceUpdateEnabled).
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key, required this.onUpdate});
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      body: SafeArea(
        child: FullState(
          logo: true,
          title: l.appUpdateTitle,
          text: l.appUpdateText,
          button: l.appUpdateButton,
          kind: ButtonKind.primary,
          onPressed: onUpdate,
        ),
      ),
    );
  }
}
