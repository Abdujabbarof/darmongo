// Kabinet sahifalarining umumiy bloklari — sayt `components/account/AccountFrame.tsx`, `OrderCard.tsx`, `Settings.tsx` (Toggle).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../cart/cart.dart';
import '../catalog/nav.dart';
import '../catalog/widgets.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import 'account_models.dart';

/// Kabinet sahifasi: I03 paneli, sarlavha sahifada ham (A-07). Kirmagan (yoki token eskirgan) bo‘lsa — kirish taklifi (sayt `requireMe`).
class AccountScaffold extends ConsumerWidget {
  const AccountScaffold({super.key, required this.title, required this.body, this.bottom, this.actions = const []});
  final String title;
  final Widget body;
  final Widget? bottom;

  /// Sarlavha o‘ngidagi tugma (S27b — «Hammasini o‘qilgan deb belgilash»); faqat kirgan foydalanuvchiga.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loggedIn = ref.watch(sessionProvider.select((s) => s.loggedIn));
    return Scaffold(
      appBar: InnerAppBar(title: title, actions: loggedIn ? actions : const []),
      body: loggedIn ? body : const LoginPrompt(),
      bottomNavigationBar: loggedIn ? bottom : null,
    );
  }
}

/// «Kirish» taklifi (kabinet sahifalari, S20/S24 da 401).
class LoginPrompt extends StatelessWidget {
  const LoginPrompt({super.key, this.icon = 'user', this.onDone});
  final String icon;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return FullState(
      icon: icon,
      title: l.loginTitle,
      text: l.loginSubtitle,
      button: l.loginGetCode,
      kind: ButtonKind.primary,
      onPressed: () async {
        final ok = await context.push<bool>('/login');
        if (ok == true) onDone?.call();
      },
    );
  }
}

/// Sarlavha + mazmun, pastga tortib yangilash.
class AccountList extends StatelessWidget {
  const AccountList({super.key, required this.title, required this.children, required this.onRefresh, this.note, this.listKey, this.action});
  final String title;
  final String? note;
  final List<Widget> children;
  final Future<void> Function() onRefresh;
  final Key? listKey;

  /// Sarlavha o‘ngidagi havola (S27b «Hammasini o‘qilgan deb belgilash» — planshetda).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: DG.primaryD,
      onRefresh: onRefresh,
      child: ListView(
        key: listKey,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32),
        children: [
          if (action == null)
            PageHead(title: title, note: note)
          else
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: PageHead(title: title, note: note)), action!]),
          ...children,
        ],
      ),
    );
  }
}

/// Yuklanish / xato / ma’lumot. Xato 401 bo‘lsa — sessiya o‘chiriladi va [AccountScaffold] kirish taklifini ko‘rsatadi.
List<Widget> asyncBlock<T>(AsyncValue<T> a, {required List<Widget> Function(T v) data, required VoidCallback onRetry, List<Widget>? loading}) {
  if (a.hasValue) return data(a.value as T);
  if (a.hasError) {
    final e = a.error;
    if (e is ApiException && e.isUnauthorized) return const [];
    return [ErrorState(onRetry: onRetry)];
  }
  return loading ?? const [Skeleton(height: 180, radius: 22), SizedBox(height: 16), Skeleton(height: 180, radius: 22)];
}

/// Kichik belgi (core.py `badge`): «Asosiy», «Hududdan tashqarida», «Eng yaqin», retsept holati.
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.bg = DG.soft, this.fg = DG.primaryD});
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
        child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg, height: 16 / 11)),
      );
}

/// «Bugun, 14:02» / «Kecha, 18:40» / «2-noyabr, 19:20» (sayt `useWhen`).
String whenText(L l, String locale, DateTime d) => switch (relDay(d)) {
      0 => l.accountToday(formatTime(d)),
      1 => l.accountYesterday(formatTime(d)),
      _ => formatDate(d, locale, time: true),
    };

/// «Oldingi» / «Keyingi» (sayt sahifalash).
class Pager extends StatelessWidget {
  const Pager({super.key, required this.page, required this.hasMore, required this.onPage});
  final int page;
  final bool hasMore;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (page <= 1 && !hasMore) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Row(children: [
        Expanded(
          child: page > 1
              ? DGButton(key: const ValueKey('page-prev'), label: l.accountPrev, kind: ButtonKind.outline, height: 46, fontSize: 14, expand: true, onPressed: () => onPage(page - 1))
              : const SizedBox.shrink(),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: hasMore
              ? DGButton(key: const ValueKey('page-next'), label: l.accountNext, kind: ButtonKind.outline, height: 46, fontSize: 14, expand: true, onPressed: () => onPage(page + 1))
              : const SizedBox.shrink(),
        ),
      ]),
    );
  }
}

/// Almashtirgich (core.py `toggle`): 40×24, yoqilganda firuza; bosiladigan joy 44 px.
class DGToggle extends StatelessWidget {
  const DGToggle({super.key, required this.on, required this.onChanged, required this.label});
  final bool on;
  final ValueChanged<bool>? onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: on,
        label: label,
        button: true,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onChanged == null ? null : () => onChanged!(!on),
          radius: 24,
          child: SizedBox(
            width: 48,
            height: 44,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 40,
                height: 24,
                decoration: BoxDecoration(color: on ? DG.primary : DG.line2, borderRadius: BorderRadius.circular(12)),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 150),
                  alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    width: 18,
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: const BoxDecoration(
                      color: DG.white,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Color(0x290F2A33), blurRadius: 2, offset: Offset(0, 1))],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Qayta buyurtma (§8.9): qatorlar savatga qo‘shiladi (narx savatda qayta hisoblanadi) va savat ochiladi. Xato — false.
Future<bool> reorder(BuildContext context, WidgetRef ref, int orderId, {List<OrderItem>? items}) async {
  try {
    final lines = items ?? (await ref.read(checkoutRepoProvider).order(orderId))?.items;
    if (lines == null) return false;
    final cart = ref.read(cartProvider.notifier);
    for (final it in lines) {
      cart.add(it.productId, mode: it.mode, qty: it.qty);
    }
    if (context.mounted) context.go('/cart');
    return true;
  } catch (_) {
    return false;
  }
}

/// Profil tabidagi sahifa (S27 cheklar, S38 kontaktlar): profil stekida — ustiga, boshqa joyda (S27b) — profil tabiga o‘tib.
void openProfilePage(BuildContext context, String sub) {
  if (tabPrefix(context) == '/profile') {
    context.push('/profile/$sub');
  } else {
    context.go('/profile/$sub');
  }
}

/// Buyurtma kartasi (S23; screens_c.py `order_card`): raqam, holat, sana, usul, mahsulot o‘rinlari, jami, tugmalar.
class OrderCard extends ConsumerStatefulWidget {
  const OrderCard({super.key, required this.order});
  final OrderSummary order;

  @override
  ConsumerState<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends ConsumerState<OrderCard> {
  bool busy = false;
  bool failed = false;

  Future<void> _reorder() async {
    setState(() {
      busy = true;
      failed = false;
    });
    final ok = await reorder(context, ref, widget.order.id);
    if (mounted && !ok) {
      setState(() {
        busy = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final o = widget.order;
    final how = o.fulfillment == Fulfillment.delivery
        ? l.accountCardDelivery(o.address)
        : o.pickupCode.isNotEmpty && o.status == OrderStatus.ready
            ? l.accountCardPickupCode(shortBranchName(o.branchName), o.pickupCode)
            : l.accountCardPickup(shortBranchName(o.branchName));
    final thumbs = o.itemsCount.clamp(0, 3);
    final completed = o.status == OrderStatus.delivered;
    void details() => pushIn(context, '/orders/${o.id}');

    // (yozuv, tugma): kenglik hisobi uchun yozuv ham kerak.
    final buttons = <(String, Widget)>[
      if (o.canTrack)
        (
          l.accountTrack,
          DGButton(
            key: const ValueKey('card-track'),
            label: l.accountTrack,
            height: 44,
            fontSize: 14,
            expand: true,
            onPressed: () => pushIn(context, '/order/${o.id}'),
          ),
        ),
      if (completed && o.canReorder)
        (l.accountReorder, DGButton(key: const ValueKey('reorder'), label: l.accountReorder, height: 44, fontSize: 14, expand: true, busy: busy, onPressed: _reorder)),
      if (completed)
        (
          l.accountReceipt,
          DGButton(label: l.accountReceipt, kind: ButtonKind.outline, height: 44, fontSize: 14, expand: true, onPressed: () => openProfilePage(context, 'receipts')),
        )
      else
        (
          l.accountDetails,
          DGButton(key: const ValueKey('card-details'), label: l.accountDetails, kind: ButtonKind.outline, height: 44, fontSize: 14, expand: true, onPressed: details),
        ),
    ];

    return Container(
      key: ValueKey('order-card-${o.id}'),
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
      decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: DG.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: details,
                child: Text('№ ${o.number}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DG.ink, height: 22 / 16)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          _SummaryBadge(order: o),
        ]),
        const SizedBox(height: 4),
        Text(whenText(l, locale, o.createdAt), style: const TextStyle(fontSize: 13, color: DG.ink3)),
        const SizedBox(height: 10),
        Text(how, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14)),
        const SizedBox(height: 16),
        ExcludeSemantics(
          child: Row(children: [
            for (var i = 0; i < thumbs; i++) ...[
              ClipRRect(borderRadius: BorderRadius.circular(12), child: const SizedBox(width: 50, height: 50, child: ImagePlaceholder())),
              const SizedBox(width: 10),
            ],
            if (o.itemsCount > 3)
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(12)),
                alignment: Alignment.center,
                child: Text('+${o.itemsCount - 3}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: DG.ink2)),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Text(l.accountTotal, style: const TextStyle(fontSize: 13, color: DG.ink2))),
          Text(formatPrice(o.total, locale), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: DG.ink)),
        ]),
        const SizedBox(height: 16),
        // Ikkita tugma — yonma-yon (sig‘masa — ustma-ust); bitta bo‘lsa — to‘liq kenglikda (sayt `col-span-2`).
        LayoutBuilder(builder: (context, c) {
          if (buttons.length == 1) return buttons.first.$2;
          final half = (c.maxWidth - 12) / 2;
          final fits = buttons.every((b) => DGButton.naturalWidth(context, b.$1, fontSize: 14) <= half);
          if (!fits) {
            return Column(children: [
              for (var i = 0; i < buttons.length; i++) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 10), child: buttons[i].$2),
            ]);
          }
          return Row(children: [
            for (var i = 0; i < buttons.length; i++) ...[if (i > 0) const SizedBox(width: 12), Expanded(child: buttons[i].$2)],
          ]);
        }),
        if (failed) ...[
          const SizedBox(height: 12),
          Semantics(liveRegion: true, child: Text(l.accountReorderFailed, style: const TextStyle(fontSize: 13, color: DG.danger))),
        ],
      ]),
    );
  }
}

/// Ro‘yxatdagi holat belgisi (S23) — [StatusBadge] bilan bir xil ranglar.
class _SummaryBadge extends StatelessWidget {
  const _SummaryBadge({required this.order});
  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = order.status;
    final (Color bg, Color fg) = s.isCancelled
        ? (DG.dangerT, DG.danger)
        : s == OrderStatus.delivered
            ? (DG.neutral, DG.ink)
            : (DG.soft, DG.primaryD);
    return Tag(orderStatusLabel(l, s, order.fulfillment), bg: bg, fg: fg);
  }
}

/// Tizimdan chiqish (S27c): token o‘chiriladi, profil tabi ildiziga (I04b) qaytiladi.
Future<void> logoutAndLeave(BuildContext context, WidgetRef ref) async {
  await ref.read(sessionProvider.notifier).logout();
  if (context.mounted) context.go('/profile');
}
