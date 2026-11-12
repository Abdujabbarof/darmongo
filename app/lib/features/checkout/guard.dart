// Rasmiylashtirish ekranlari (S16–S18) faqat kirgan mijozga (sayt `private-paths.ts`) va belgilangan savat qatorlari bilan.
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/session.dart';
import '../cart/cart.dart';

/// Sessiya tugasa (401 → token o‘chirildi) — S21; kirmasa — savatga. Savatda belgilangan qator qolmasa — savatga (sayt `router.replace('/savat')`).
/// Faqat ekran ustida boshqa oyna bo‘lmaganda ishlaydi (S18 dan S19 ga o‘tishda eski ekran qayta yo‘naltirmaydi).
class CheckoutGuard extends ConsumerStatefulWidget {
  const CheckoutGuard({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<CheckoutGuard> createState() => _CheckoutGuardState();
}

class _CheckoutGuardState extends ConsumerState<CheckoutGuard> {
  bool _asking = false;

  bool get _current => mounted && (ModalRoute.of(context)?.isCurrent ?? false);

  void _check() {
    if (!_current || _asking) return;
    if (!ref.read(sessionProvider).loggedIn) {
      _asking = true;
      context.push<bool>('/login').then((ok) {
        _asking = false;
        if (mounted && ok != true) context.go('/cart');
      });
      return;
    }
    if (selectedLines(ref.read(cartProvider)).isEmpty) context.go('/cart');
  }

  void _later() => WidgetsBinding.instance.addPostFrameCallback((_) => _check());

  @override
  void initState() {
    super.initState();
    _later();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sessionProvider.select((s) => s.loggedIn), (_, v) {
      if (!v) _later();
    });
    ref.listen(cartProvider.select((c) => selectedLines(c).isEmpty), (_, empty) {
      if (empty) _later();
    });
    return widget.child;
  }
}
