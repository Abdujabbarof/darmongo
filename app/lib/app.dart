import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/locale.dart';
import 'core/theme/theme.dart';
import 'features/notify/notify_watcher.dart';
import 'features/startup/startup.dart';
import 'features/startup/startup_screens.dart';
import 'l10n/app_localizations.dart';
import 'router.dart';

class DarmonGoApp extends ConsumerStatefulWidget {
  const DarmonGoApp({super.key, this.router});

  /// Testlar uchun (boshqa boshlang‘ich manzil).
  final GoRouter? router;

  @override
  ConsumerState<DarmonGoApp> createState() => _DarmonGoAppState();
}

class _DarmonGoAppState extends ConsumerState<DarmonGoApp> {
  late final GoRouter router = widget.router ?? buildRouter();

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'DarmonGo',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: locale,
      supportedLocales: L.supportedLocales,
      localizationsDelegates: const [
        L.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        // Tizim shrift o‘lchami 1,3 gacha qo‘llab-quvvatlanadi (APP_TZ §5).
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.3)),
          child: _StartupGate(router: router, child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}

/// I01 → (I06 | ilova). Ochilish tugaguncha marshrutlar ko‘rsatilmaydi. Ilova tayyor bo‘lgach — bildirishnoma kuzatuvchisi (D-63).
class _StartupGate extends ConsumerWidget {
  const _StartupGate({required this.router, required this.child});
  final GoRouter router;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(startupProvider)) {
      StartupStatus.loading => const SplashScreen(),
      StartupStatus.offline => OfflineScreen(onRetry: () => ref.read(startupProvider.notifier).run()),
      StartupStatus.ready => NotifyWatcher(router: router, child: child),
    };
  }
}
