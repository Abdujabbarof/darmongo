// Xarid yo‘lining umumiy bloklari — sayt `components/checkout/Parts.tsx`, `components/ui/Controls.tsx`, `components/order/OrderParts.tsx`
// va design/source/core.py (`checkbox`, `qty`, `input`, `summary_box`, `steps_bar`, `state_card`).
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../startup/startup.dart';
import 'models.dart';

/// Belgilash katagi (core.py `checkbox`): 18 px, belgilangani — asosiy rang va siyoh belgi. Butun qator bosiladi (kamida 44 px).
class DGCheck extends StatelessWidget {
  const DGCheck({super.key, required this.value, required this.onChanged, this.child, this.semanticsLabel, this.alignTop = false});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? child;
  final String? semanticsLabel;
  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: value ? DG.primary : DG.white,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: value ? DG.primary : DG.line2, width: 1.4),
      ),
      alignment: Alignment.center,
      child: value ? const DGIcon('check', size: 14, strokeWidth: 2.4, color: DG.ink) : null,
    );
    return Semantics(
      checked: value,
      enabled: onChanged != null,
      label: semanticsLabel,
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Row(
            mainAxisSize: child == null ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: alignTop ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            mainAxisAlignment: child == null ? MainAxisAlignment.center : MainAxisAlignment.start,
            children: [
              Padding(padding: EdgeInsets.only(top: alignTop ? 13 : 0), child: box),
              if (child != null) ...[
                const SizedBox(width: 10),
                Flexible(child: Padding(padding: EdgeInsets.symmetric(vertical: alignTop ? 11 : 6), child: child)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Miqdor tanlagich (core.py `qty`): pilyula, «−» va «+» 44 px, chegarada nofaol (ink3).
class QtyStepper extends StatelessWidget {
  const QtyStepper({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 99, this.height = 44, this.width = 112, this.label});

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final double height;
  final double width;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    Widget btn(String icon, String tip, bool enabled, int next) => SizedBox(
          width: 44,
          height: height,
          child: IconButton(
            tooltip: tip,
            padding: EdgeInsets.zero,
            onPressed: enabled ? () => onChanged(next) : null,
            icon: DGIcon(icon, size: 16, color: enabled ? DG.ink : DG.ink3),
          ),
        );
    return Semantics(
      label: label,
      container: true,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(height), border: Border.all(color: DG.line2, width: 1.2)),
        child: Row(children: [
          btn('minus', l.commonDecrease, value > min, value - 1),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text('$value',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink, fontFeatures: [FontFeature.tabularFigures()])),
            ),
          ),
          btn('plus', l.commonIncrease, value < max, value + 1),
        ]),
      ),
    );
  }
}

/// Matn maydoni yorlig‘i bilan (sayt `Field`): 48 px, chegarasi line2, xato — qizil chegara va pastda matn; nofaol — neytral fon.
/// Qiymat tashqaridan o‘zgarsa (saqlangan manzil tanlandi) — maydonga yoziladi.
class DGField extends StatefulWidget {
  const DGField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.error,
    this.icon,
    this.enabled = true,
    this.multiline = false,
    this.maxLength,
    this.keyboardType,
    this.inputFormatters,
    this.autofillHints,
    this.focusNode,
    this.textInputAction,
    this.fieldKey,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String? label;
  final String? hint;
  final String? error;
  final String? icon;
  final bool enabled;
  final bool multiline;
  final int? maxLength;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final Key? fieldKey;

  @override
  State<DGField> createState() => _DGFieldState();
}

class _DGFieldState extends State<DGField> {
  late final ctrl = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(covariant DGField old) {
    super.didUpdateWidget(old);
    if (widget.value != ctrl.text) {
      ctrl.value = TextEditingValue(text: widget.value, selection: TextSelection.collapsed(offset: widget.value.length));
    }
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final err = widget.error;
    OutlineInputBorder border(Color c, [double w = 1.2]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c, width: w));
    final field = TextField(
      key: widget.fieldKey,
      controller: ctrl,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      onChanged: widget.onChanged,
      maxLength: widget.maxLength,
      minLines: widget.multiline ? 3 : 1,
      maxLines: widget.multiline ? 5 : 1,
      keyboardType: widget.multiline ? TextInputType.multiline : widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction ?? (widget.multiline ? TextInputAction.newline : TextInputAction.next),
      style: TextStyle(fontSize: 15, color: widget.enabled ? DG.ink : DG.ink2, height: 20 / 15),
      decoration: InputDecoration(
        counterText: '',
        hintText: widget.hint,
        hintStyle: const TextStyle(fontSize: 15, color: DG.ink3),
        hintMaxLines: widget.multiline ? 3 : 1,
        isDense: true,
        filled: true,
        fillColor: widget.enabled ? DG.white : DG.neutral,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: widget.multiline ? 14 : 14),
        prefixIcon: widget.icon == null
            ? null
            : Padding(padding: const EdgeInsets.only(left: 14, right: 10), child: DGIcon(widget.icon!, size: 18, color: DG.ink2)),
        prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 46),
        enabledBorder: border(err != null ? DG.danger : DG.line2),
        disabledBorder: border(DG.line2),
        focusedBorder: border(err != null ? DG.danger : DG.primaryD, 1.4),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.ink2)),
          const SizedBox(height: 6),
        ],
        Semantics(textField: true, label: widget.label ?? widget.hint, child: field),
        if (err != null) ...[
          const SizedBox(height: 6),
          Semantics(liveRegion: true, child: Text(err, style: const TextStyle(fontSize: 12, color: DG.danger, height: 16 / 12))),
        ],
      ],
    );
  }
}

enum ProblemKind { danger, info, cold, net }

typedef ProblemAction = ({String label, VoidCallback onTap, bool primary});

/// Xato va ogohlantirish kartasi (S40b `state_card`): oq kartada rangli blok (ikonka, sarlavha, matn), ostida tugmalar.
class ProblemCard extends StatelessWidget {
  const ProblemCard({super.key, required this.kind, required this.title, this.text, this.actions = const [], this.child, this.testKey});

  final ProblemKind kind;
  final String title;
  final String? text;
  final List<ProblemAction> actions;
  final Widget? child;
  final Key? testKey;

  @override
  Widget build(BuildContext context) {
    final (String icon, Color box, Color ic) = switch (kind) {
      ProblemKind.danger => ('alert', DG.dangerT, DG.danger),
      ProblemKind.info => ('alert', DG.soft, DG.primaryD),
      ProblemKind.cold => ('snow', DG.soft, DG.primaryD),
      ProblemKind.net => ('wifi', DG.neutral, DG.ink2),
    };
    Widget button(ProblemAction a) => DGButton(
          label: a.label,
          kind: a.primary ? ButtonKind.primary : ButtonKind.outline,
          height: 44,
          fontSize: 14,
          expand: true,
          onPressed: a.onTap,
        );
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        key: testKey,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: DG.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: box, borderRadius: BorderRadius.circular(16)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.only(top: 1), child: DGIcon(icon, size: 20, color: ic)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: DG.ink, height: 20 / 15)),
                  if (text != null) ...[
                    const SizedBox(height: 4),
                    Text(text!, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13)),
                  ],
                ]),
              ),
            ]),
          ),
          if (child != null) ...[const SizedBox(height: 16), child!],
          if (actions.length == 1) ...[const SizedBox(height: 16), button(actions.first)],
          if (actions.length > 1) ...[
            const SizedBox(height: 16),
            // Yonma-yon (S40b) — har bir yozuv o‘z yarmiga bir qatorda sig‘sa; aks holda ustma-ust, to‘liq kenglikda.
            LayoutBuilder(builder: (context, c) {
              final half = (c.maxWidth - 10 * (actions.length - 1)) / actions.length;
              if (actions.every((a) => DGButton.naturalWidth(context, a.label, fontSize: 14) <= half)) {
                return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var i = 0; i < actions.length; i++) ...[if (i > 0) const SizedBox(width: 10), Expanded(child: button(actions[i]))],
                ]);
              }
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var i = 0; i < actions.length; i++) ...[if (i > 0) const SizedBox(height: 10), button(actions[i])],
              ]);
            }),
          ],
        ]),
      ),
    );
  }
}

typedef SummaryRow = ({String label, String value});

/// Buyurtma xulosasi (core.py `summary_box`): qatorlar, bepul yetkazishgacha progress, «Jami», tugma (ixtiyoriy), izoh.
class SummaryBox extends ConsumerWidget {
  const SummaryBox({
    super.key,
    required this.rows,
    required this.total,
    this.button,
    this.onSubmit,
    this.busy = false,
    this.note,
    this.progress,
    this.testKey,
  });

  final List<SummaryRow> rows;
  final int? total;
  final String? button;
  final VoidCallback? onSubmit;
  final bool busy;
  final String? note;
  final ({int left, double ratio})? progress;
  final Key? testKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    return Container(
      key: testKey,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, child: Text(l.checkoutSummaryTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: DG.ink))),
        const SizedBox(height: 12),
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(r.label, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14))),
              const SizedBox(width: 12),
              Text(r.value, textAlign: TextAlign.end, style: const TextStyle(fontSize: 14, color: DG.ink, height: 20 / 14)),
            ]),
          ),
        if (progress != null) ...[
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: progress!.ratio.clamp(0, 1).toDouble(), minHeight: 8, color: DG.primary, backgroundColor: DG.line),
          ),
          const SizedBox(height: 10),
          Text(l.checkoutUntilFree(formatPrice(progress!.left, locale)), style: const TextStyle(fontSize: 12, color: DG.primaryD, height: 16 / 12)),
        ],
        const SizedBox(height: 8),
        const Divider(color: DG.line2, height: 1),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Text(l.checkoutTotal, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: DG.ink))),
          Text(total == null ? '…' : formatPrice(total!, locale),
              key: const ValueKey('summary-total'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: DG.ink)),
        ]),
        if (button != null) ...[
          const SizedBox(height: 16),
          DGButton(
            key: const ValueKey('summary-submit'),
            label: busy ? l.checkoutSending : button!,
            height: 50,
            expand: true,
            busy: busy,
            onPressed: onSubmit,
          ),
        ],
        if (note != null) ...[
          const SizedBox(height: 16),
          Text(note!, style: const TextStyle(fontSize: 12, color: DG.ink2, height: 17 / 12)),
        ],
      ]),
    );
  }
}

/// Rasmiylashtirish qadamlari (core.py `steps_bar`): 4 bo‘lak; telefon kengligida faqat joriy qadam yoziladi.
class StepsBar extends StatelessWidget {
  const StepsBar({super.key, required this.active});
  final int active;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final items = [l.checkoutStepCart, l.checkoutStepMethod, l.checkoutStepPay, l.checkoutStepDone];
    return Semantics(
      label: '${l.checkoutStepsAria}: ${l.checkoutStepOf(items[active], active + 1)}, ${l.checkoutStepsTotal(items.length)}',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Container(height: 4, decoration: BoxDecoration(color: i <= active ? DG.primary : DG.line, borderRadius: BorderRadius.circular(2))),
            ),
          ],
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: Text(l.checkoutStepOf(items[active], active + 1), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: DG.ink))),
          Text(l.checkoutStepsTotal(items.length), style: const TextStyle(fontSize: 13, color: DG.ink3)),
        ]),
      ]),
    );
  }
}

/// Rasmiylashtirish paneli (S16–S19, I03): orqaga, «Rasmiylashtirish», yordam telefoni.
class CheckoutAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const CheckoutAppBar({super.key, this.onBack});
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(53);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final phone = ref.watch(publicSettingsProvider.select((s) => s?.supportPhone ?? ''));
    return InnerAppBar(
      title: l.checkoutHeaderTitle,
      onBack: onBack,
      actions: [
        if (phone.isNotEmpty)
          IconButton(
            tooltip: l.checkoutHeaderHelp(phone),
            onPressed: () => launchUrl(Uri.parse(telHref(phone))),
            icon: const DGIcon('phone', size: 20, color: DG.ink),
          ),
      ],
    );
  }
}

/// Kod kataklari (S19): olish kodi yoki kuryerga topshirish kodi.
class CodeBoxes extends StatelessWidget {
  const CodeBoxes({super.key, required this.code, this.large = true});
  final String code;
  final bool large;

  @override
  Widget build(BuildContext context) => Semantics(
        label: code.split('').join(' '),
        excludeSemantics: true,
        child: Wrap(spacing: 10, runSpacing: 10, children: [
          for (final d in code.split(''))
            Container(
              width: large ? 52 : 40,
              height: large ? 62 : 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(14)),
              child: Text(d,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(fontSize: large ? 28 : 24, fontWeight: FontWeight.w700, color: DG.ink)),
            ),
        ]),
      );
}

/// Joriy joydan filialgacha yo‘l — Yandex Xaritalar (sayt `yandexRouteUrl`).
String yandexRouteUrl(double lat, double lng) => 'https://yandex.uz/maps/?rtext=~$lat,$lng&rtt=auto';

/// «Yandex’da yo‘l» (S19, S20, S24 — olib ketish; sayt W-57, W-60). Yandex Xaritalar ilovasi o‘rnatilgan bo‘lsa — unda ochiladi,
/// aks holda brauzerda. Bosish maydoni 44 px.
class RouteLink extends StatelessWidget {
  const RouteLink({super.key, required this.lat, required this.lng});
  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          key: const ValueKey('route-link'),
          onPressed: () => launchUrl(Uri.parse(yandexRouteUrl(lat, lng)), mode: LaunchMode.externalApplication),
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: DG.primaryD,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const DGIcon('pin', size: 16, color: DG.primaryD),
            const SizedBox(width: 6),
            Flexible(
              child: Text(L.of(context).orderYandexRoute,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: DG.primaryD)),
            ),
          ]),
        ),
      );
}

String orderStatusLabel(L l, OrderStatus s, Fulfillment f) => switch (s) {
      OrderStatus.awaitingPayment => l.orderStatusAwaitingPayment,
      OrderStatus.confirmed => l.orderStatusConfirmed,
      OrderStatus.picking => l.orderStatusPicking,
      OrderStatus.ready => f == Fulfillment.pickup ? l.orderStatusReadyPickup : l.orderStatusReady,
      OrderStatus.inTransit => l.orderStatusInTransit,
      OrderStatus.delivered => f == Fulfillment.pickup ? l.orderStatusDeliveredPickup : l.orderStatusDelivered,
      OrderStatus.cancelled => l.orderStatusCancelled,
      OrderStatus.failed => l.orderStatusFailed,
      OrderStatus.returned => l.orderStatusReturned,
    };

String paymentName(L l, PaymentMethod? m) => switch (m) {
      PaymentMethod.payme => l.orderPmPayme,
      PaymentMethod.click => l.orderPmClick,
      PaymentMethod.card => l.orderPmCard,
      _ => l.orderPmCash,
    };

/// Holat belgisi (S20 sarlavhasi ostida).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final s = order.status;
    final (Color bg, Color fg) = s.isCancelled
        ? (DG.dangerT, DG.danger)
        : s == OrderStatus.delivered
            ? (DG.neutral, DG.ink)
            : (DG.soft, DG.primaryD);
    return Container(
      key: const ValueKey('order-status'),
      constraints: const BoxConstraints(minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(orderStatusLabel(l, s, order.fulfillment), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

/// Holat sarlavhasi (S20): «Taxminan 12 daqiqada yetib keladi», «Buyurtma tayyor — filialdan olib keting» … (sayt `useOrderHead`).
String orderHead(L l, Order o) {
  final s = o.status;
  if (s.isCancelled) return l.orderHeadCancelled;
  if (s == OrderStatus.delivered) return o.isDelivery ? l.orderHeadDelivered : l.orderHeadHanded;
  if (s == OrderStatus.awaitingPayment) return l.orderHeadAwaiting;
  if (o.isDelivery && s == OrderStatus.inTransit) {
    final m = (o.courier?.remainingMinutes ?? o.etaMinutes.toDouble()).round();
    return l.orderHeadMinutes(m < 1 ? 1 : m);
  }
  if (s == OrderStatus.ready) return o.isDelivery ? l.orderHeadReadyCourier : l.orderHeadReadyPickup;
  return o.isDelivery ? l.orderHeadArrive(formatTime(o.eta)) : l.orderHeadReadyAt(formatTime(o.eta));
}

/// Holatlar shkalasi (screens_b.py `timeline`): bajarilgan — asosiy rangli doira va belgi, joriy — halqa, keyingilari — kulrang.
class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final o = order;
    final steps = <(OrderStatus, String, DateTime?)>[
      (OrderStatus.confirmed, l.orderStepAccepted, o.at(OrderStatus.confirmed) ?? o.createdAt),
      (OrderStatus.picking, l.orderStepPicking, o.at(OrderStatus.picking)),
      (OrderStatus.ready, o.isDelivery ? l.orderStepReady : l.orderStatusReadyPickup, o.readyAt ?? o.at(OrderStatus.ready)),
      if (o.isDelivery) (OrderStatus.inTransit, l.orderStepTransit, o.inTransitAt ?? o.at(OrderStatus.inTransit)),
      (OrderStatus.delivered, o.isDelivery ? l.orderStepDelivered : l.orderStatusDeliveredPickup, o.deliveredAt ?? o.at(OrderStatus.delivered)),
    ];
    final idx = o.status == OrderStatus.awaitingPayment ? 0 : steps.indexWhere((s) => s.$1 == o.status);
    final finished = o.status == OrderStatus.delivered;
    // Taxminiy vaqt: yetkazishda — yetib kelish (oxirgi qadam), olib ketishda — «Olishga tayyor» (S24 dizayni).
    final etaStep = o.isDelivery ? steps.length - 1 : 2;
    return Column(key: const ValueKey('timeline'), children: [
      for (var i = 0; i < steps.length; i++)
        Builder(builder: (context) {
          final done = i < idx || (finished && i == idx);
          final cur = i == idx && !finished;
          final last = i == steps.length - 1;
          final time = steps[i].$3 != null && (done || cur)
              ? formatTime(steps[i].$3!)
              : i == etaStep && !finished
                  ? l.orderApprox(formatTime(o.eta))
                  : '';
          return Semantics(
            label: '${steps[i].$2}${time.isEmpty ? '' : ', $time'}',
            selected: cur,
            excludeSemantics: true,
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SizedBox(
                  width: 24,
                  child: Column(children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? DG.primary : DG.white,
                        border: done ? null : Border.all(color: cur ? DG.primary : DG.line2, width: cur ? 3 : 2),
                      ),
                      alignment: Alignment.center,
                      child: done
                          ? const DGIcon('check', size: 14, strokeWidth: 2.4, color: DG.ink)
                          : cur
                              ? Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: DG.primary))
                              : null,
                    ),
                    if (!last) Expanded(child: Container(width: 2, color: i < idx ? DG.primary : DG.line2)),
                  ]),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: last ? 30 : 58),
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(
                          child: Text(steps[i].$2,
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: cur ? FontWeight.w700 : FontWeight.w400,
                                  color: done || cur ? DG.ink : DG.ink3,
                                  height: 20 / 15)),
                        ),
                        const SizedBox(width: 12),
                        Text(time, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 20 / 13)),
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
          );
        }),
    ]);
  }
}

/// Buyurtma tafsilotlari (S20): manzil yoki filial, to‘lov, qatorlar, yetkazish narxi, jami.
class OrderDetails extends ConsumerWidget {
  const OrderDetails({super.key, required this.order, this.names = const {}});
  final Order order;
  final Map<int, String> names;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final o = order;
    final place = o.isDelivery
        ? [o.address, if (o.apartment.isNotEmpty) l.orderApartment(o.apartment)].where((s) => s.isNotEmpty).join(', ')
        : '${branchDisplayName(o.branch.name)}, ${o.branch.address}';
    // Bekor qilinganda backend to‘lov holatini o‘zgartiradi: onlayn `paid` → `refunded`, naqd `cash_on_delivery` → `not_charged` (jurnal §30).
    final method = paymentName(l, o.paymentMethod);
    final pay = o.paid
        ? l.orderPaid(method)
        : o.paymentStatus == 'refunded'
            ? l.orderRefunded(method)
            : o.paymentMethod == PaymentMethod.cash && o.paymentStatus != 'not_charged'
                ? l.orderPayAtBranch
                : l.orderUnpaid(method);
    // `extra` — qiymat ostidagi havola (44 px, o‘zining ichki joyi bor — pastki oraliq qo‘shilmaydi)
    Widget dt(String label, String value, {Widget? extra}) => Padding(
          padding: EdgeInsets.only(bottom: extra == null ? 12 : 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 12, color: DG.ink2)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 14, color: DG.ink, height: 20 / 14)),
            ?extra,
          ]),
        );
    Widget line(String a, String b, {bool muted = false}) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(a, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: muted ? DG.ink2 : DG.ink, height: 17 / 13))),
            const SizedBox(width: 12),
            Text(b, style: TextStyle(fontSize: 13, fontWeight: muted ? FontWeight.w400 : FontWeight.w700, color: muted ? DG.ink2 : DG.ink)),
          ]),
        );
    return Container(
      key: const ValueKey('order-details'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: DG.line)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, child: Text(l.orderDetails, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
        const SizedBox(height: 16),
        // Olib ketish, buyurtma yakunlanmagan — filialgacha yo‘l (sayt W-57)
        dt(o.isDelivery ? l.orderAddress : l.orderBranch, place,
            extra: !o.isDelivery && !o.status.isFinal ? RouteLink(lat: o.branch.lat, lng: o.branch.lng) : null),
        dt(l.orderPayment, pay),
        const SizedBox(height: 4),
        for (final it in o.items) line('${names[it.productId] ?? it.name} × ${it.qty}', formatPrice(it.lineTotal, locale)),
        if (o.isDelivery) line(l.orderDeliveryFee, o.deliveryFee == 0 ? l.orderFree : formatPrice(o.deliveryFee, locale), muted: true),
        const SizedBox(height: 8),
        const Divider(height: 1),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(child: Text(l.orderTotal, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          Text(formatPrice(o.total, locale), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }
}

/// `<link>…</link>` / `<offer>…</offer>` bo‘lgan matn (sayt `t.rich`): teg ichi — bosiladigan havola (tagiga chizilgan).
class LinkText extends StatefulWidget {
  const LinkText(this.source, {super.key, required this.onTap, this.style = const TextStyle(fontSize: 13, color: DG.ink, height: 18 / 13)});
  final String source;
  final VoidCallback onTap;
  final TextStyle style;

  @override
  State<LinkText> createState() => _LinkTextState();
}

class _LinkTextState extends State<LinkText> {
  final _tap = TapGestureRecognizer();

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _tap.onTap = widget.onTap;
    final m = RegExp(r'<(\w+)>(.*?)</\1>').firstMatch(widget.source);
    if (m == null) return Text(widget.source, style: widget.style);
    return Text.rich(TextSpan(style: widget.style, children: [
      TextSpan(text: widget.source.substring(0, m.start)),
      TextSpan(
        text: m.group(2),
        recognizer: _tap,
        style: const TextStyle(decoration: TextDecoration.underline),
        semanticsLabel: m.group(2),
      ),
      TextSpan(text: widget.source.substring(m.end)),
    ]));
  }
}

/// Backend xato kodi → foydalanuvchi matni (sayt `components/checkout/errors.ts`). Noma’lum kod — umumiy matn.
String orderErrorText(L l, Object? e) => switch (e == null ? 'unknown' : apiError(e).code) {
      'network_error' => l.orderErrorsNetworkError,
      'rx_delivery_not_allowed' => l.orderErrorsRxDeliveryNotAllowed,
      'insufficient_stock' => l.orderErrorsInsufficientStock,
      'delivery_out_of_zone' => l.orderErrorsDeliveryOutOfZone,
      'cold_chain_pickup_only' => l.orderErrorsColdChainPickupOnly,
      'partial_sale_not_allowed' => l.orderErrorsPartialSaleNotAllowed,
      'erx_required' => l.orderErrorsErxRequired,
      'payment_method_not_allowed' => l.orderErrorsPaymentMethodNotAllowed,
      'validation_error' => l.orderErrorsValidationError,
      'unauthorized' => l.orderErrorsUnauthorized,
      'not_found' => l.orderErrorsNotFound,
      'rate_limited' => l.orderErrorsRateLimited,
      _ => l.orderErrorsUnknown,
    };

/// Xato qatori (sayt `role="alert"` bloki): xavf foni, ogohlantirish belgisi.
class AlertLine extends StatelessWidget {
  const AlertLine(this.text, {super.key, this.testKey});
  final String text;
  final String? testKey;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: Container(
          key: testKey == null ? null : ValueKey<String>(testKey!),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: DG.dangerT, borderRadius: BorderRadius.circular(12)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(padding: EdgeInsets.only(top: 1), child: DGIcon('alert', size: 16, color: DG.danger)),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: DG.ink, height: 18 / 13))),
          ]),
        ),
      );
}

/// Raqamlar → «90 123-45-67» (9 ta raqamgacha; 998 bilan boshlansa — olib tashlanadi). S21, S16 (qabul qiluvchi), S38.
/// [withCode] — «+998 90 123-45-67» ko‘rinishida (S16 qabul qiluvchi, sayt `formatPhone`).
class PhoneFormatter extends TextInputFormatter {
  PhoneFormatter({this.withCode = false});
  final bool withCode;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (withCode && newValue.text.startsWith('+998')) {
      d = d.substring(3);
    } else if (d.length > 9 && d.startsWith('998')) {
      d = d.substring(3);
    }
    if (d.length > 9) d = d.substring(0, 9);
    final t = withCode ? (d.isEmpty ? '' : '+998 ${formatPhoneLocal(d)}') : formatPhoneLocal(d);
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}

/// Qidiruv maydoni (S14, S16): lupa belgisi, 46 px, chegarali.
class DGSearchField extends StatelessWidget {
  const DGSearchField({super.key, required this.hint, required this.onChanged, this.fieldKey});
  final String hint;
  final ValueChanged<String> onChanged;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 46,
        child: TextField(
          key: fieldKey,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: const TextStyle(fontSize: 14, color: DG.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 14, color: DG.ink3),
            prefixIcon: const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: DGIcon('search', size: 18, color: DG.ink2)),
            prefixIconConstraints: const BoxConstraints(minWidth: 42),
            filled: true,
            fillColor: DG.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DG.line2)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: DG.primaryD, width: 1.4)),
          ),
        ),
      );
}
