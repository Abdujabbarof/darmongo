import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/tokens.dart';
import 'icon_paths.dart';

// Umumiy UI komponentlari — design/source/core.py (`btn`, `seg`, `radio`, `ic`) va web/components/ui bilan bir xil.

/// Chiziqli ikonka (24×24, chiziq 1,7) — web/components/ui/Icon.tsx dan.
class DGIcon extends StatelessWidget {
  const DGIcon(this.name, {super.key, this.size = 20, this.color, this.strokeWidth = 1.7, this.filled = false});

  final String name;
  final double size;
  final Color? color;
  final double strokeWidth;

  /// Ichi bo‘yalgan (sevimlilardagi yurak — saytda `fill-danger`).
  final bool filled;

  static const _mark =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 77.32 40.814" fill="#000000"><path d="M0 20.545c0-5.278 4.277-9.555 9.555-9.555h15.976L39.238 30.1H9.555C4.277 30.1 0 25.822 0 20.545z"/><path d="M57.047-.014C68.242-.014 77.32 9.205 77.32 20.4c0 11.195-9.078 20.414-20.273 20.414h-10.57L39.238 30.1h17.809a9.555 9.555 0 0 0 0-19.11H25.523L17.664-.014z"/></svg>';

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? DG.ink;
    final filter = ColorFilter.mode(c, BlendMode.srcIn);
    if (name == 'mark') {
      return SizedBox(width: size, height: size, child: Center(child: SvgPicture.string(_mark, width: size, height: size * 0.53, colorFilter: filter)));
    }
    final body = iconPaths[name] ?? '';
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="${filled ? '#000000' : 'none'}" stroke="#000000" stroke-width="$strokeWidth" '
        'stroke-linecap="round" stroke-linejoin="round">$body</svg>';
    return SvgPicture.string(svg, width: size, height: size, colorFilter: filter);
  }
}

/// DarmonGo logotipi (assets/brand — o‘zgartirilmaydi).
class DGLogo extends StatelessWidget {
  const DGLogo({super.key, this.height = 22, this.variant = 'logo', this.semanticLabel = 'DarmonGo'});

  final double height;
  final String variant; // logo | logo-white | logo-ink | mark
  final String semanticLabel;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/brand/$variant.svg', height: height, semanticsLabel: semanticLabel, fit: BoxFit.contain);
}

enum ButtonKind { primary, dark, outline, soft, ghost, danger }

/// Tugma: to‘liq yumaloq, yozuv qalin. Balandlik kamida 44 px (CLAUDE.md tayyorlik mezoni).
/// Matnning bir qatordagi kengligi (tizim shrift o‘lchami bilan) — «yonma-yon sig‘adimi» qarori uchun.
double textWidth(BuildContext context, String text, TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final w = tp.width;
  tp.dispose();
  return w;
}

/// Bir qatorli matn (narx, jami summa): sig‘masa — kichrayadi, so‘z o‘rtasidan bo‘linmaydi va «…» bilan qisqarmaydi.
class OneLine extends StatelessWidget {
  const OneLine(this.child, {super.key, this.alignment = AlignmentDirectional.centerStart});
  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => Align(
        alignment: alignment,
        child: FittedBox(fit: BoxFit.scaleDown, alignment: alignment, child: child),
      );
}

class DGButton extends StatelessWidget {
  const DGButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = ButtonKind.primary,
    this.height = 50,
    this.fontSize = 15,
    this.icon,
    this.expand = false,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final double height;
  final double fontSize;
  final String? icon;
  final bool expand;
  final bool busy;

  /// Yozuv bir qatorga sig‘adigan kenglik (ichki chekinish 2 × 20, ikonka 18 + 8).
  static double naturalWidth(BuildContext context, String label, {double fontSize = 15, bool icon = false}) =>
      textWidth(context, label, TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, height: 1.15)) + 40 + (icon ? 26 : 0) + 1;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (kind) {
      ButtonKind.primary => (DG.primary, DG.ink, null),
      ButtonKind.dark => (DG.ink, DG.white, null),
      ButtonKind.outline => (DG.white, DG.ink, DG.line2),
      ButtonKind.soft => (DG.soft, DG.primaryD, null),
      ButtonKind.ghost => (Colors.transparent, DG.primaryD, null),
      ButtonKind.danger => (DG.dangerT, DG.danger, null),
    };
    final enabled = onPressed != null && !busy;
    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[DGIcon(icon!, size: 18, color: fg), const SizedBox(width: 8)],
        Flexible(
          child: Text(label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: fg, height: 1.15)),
        ),
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height < 44 ? 44 : height, minWidth: expand ? double.infinity : 0),
          child: Material(
            color: bg,
            shape: StadiumBorder(side: border == null ? BorderSide.none : BorderSide(color: border, width: 1.2)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onPressed : null,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), child: Center(widthFactor: 1, heightFactor: 1, child: child)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmentli tanlov (core.py `seg`): neytral fon, faol bo‘lak — oq, chegarali.
class DGSegmented<T> extends StatelessWidget {
  const DGSegmented({super.key, required this.items, required this.value, required this.onChanged, this.height = 44, this.semanticsLabel});

  final List<(T, String)> items;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      container: true,
      child: Container(
        constraints: BoxConstraints(minHeight: height),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(height), border: Border.all(color: DG.line)),
        child: Row(
          children: [
            for (final (v, label) in items)
              Expanded(
                child: Semantics(
                  selected: v == value,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(height),
                    onTap: () => onChanged(v),
                    child: Container(
                      constraints: BoxConstraints(minHeight: height - 8),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                      decoration: v == value
                          ? BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(height), border: Border.all(color: DG.line2))
                          : null,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, fontWeight: v == value ? FontWeight.w700 : FontWeight.w400, color: v == value ? DG.ink : DG.ink2),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Radio belgisi (core.py `radio`): 20 px doira, tanlangani — ichida asosiy rangli nuqta.
class DGRadioDot extends StatelessWidget {
  const DGRadioDot({super.key, required this.on, this.disabled = false});
  final bool on;

  /// Tanlab bo‘lmaydigan variant (S16 — dorisi yetmaydigan filial, S18 — ruxsat etilmagan to‘lov): och chegara.
  final bool disabled;

  @override
  Widget build(BuildContext context) => Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: DG.white,
            border: Border.all(
                color: on
                    ? DG.primary
                    : disabled
                        ? DG.line
                        : DG.line2,
                width: 1.6)),
        alignment: Alignment.center,
        child: on ? Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: DG.primary)) : null,
      );
}

/// Son belgisi (qo‘ng‘iroqcha, savat): asosiy rang, yozuv siyoh.
class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key, this.size = 16});
  final int count;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        constraints: BoxConstraints(minWidth: size, minHeight: size),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(color: DG.primary, borderRadius: BorderRadius.circular(size)),
        alignment: Alignment.center,
        child: Text(count > 99 ? '99+' : '$count',
            textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: DG.ink, height: 1)),
      );
}

/// Pastki varaq tutqichi (I08: 44×5, line2).
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          margin: const EdgeInsets.only(top: 10, bottom: 6),
          width: 44,
          height: 5,
          decoration: BoxDecoration(color: DG.line2, borderRadius: BorderRadius.circular(3)),
        ),
      );
}

/// Yuklanish skeleti.
class Skeleton extends StatelessWidget {
  const Skeleton({super.key, this.width, this.height = 14, this.radius = 6});
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) =>
      Container(width: width, height: height, decoration: BoxDecoration(color: DG.line, borderRadius: BorderRadius.circular(radius)));
}

/// Menyu qatori (screens_app.py `menu_rows`): 52 px, ikonka, matn, qiymat yoki son, o‘ng strelka.
class MenuRow extends StatelessWidget {
  const MenuRow({super.key, required this.icon, required this.label, this.value, this.count, this.danger = false, this.onTap});

  final String icon;
  final String label;
  final String? value;
  final int? count;
  final bool danger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final col = danger ? DG.danger : DG.ink;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
          // Yozuv qolgan joyni egallaydi; qiymat o‘z kengligida o‘ng chetda (ko‘pi bilan qatorning yarmi, so‘ng «…»).
          child: LayoutBuilder(
            builder: (context, c) => Row(
              children: [
                const SizedBox(width: 5),
                DGIcon(icon, size: 18, color: danger ? DG.danger : DG.ink2),
                const SizedBox(width: 17),
                Expanded(child: Text(label, style: TextStyle(fontSize: 15, color: col))),
                if (count != null && count! > 0) ...[CountBadge(count!, size: 22), const SizedBox(width: 12)],
                if (value != null) ...[
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: c.maxWidth / 2),
                    child: Text(value!,
                        textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: DG.ink3)),
                  ),
                  const SizedBox(width: 8),
                ],
                if (!danger) const DGIcon('chev-r', size: 14, color: DG.ink3),
                const SizedBox(width: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// To‘liq ekran holati (screens_app.py `full_state`): doira ichida ikonka, sarlavha, matn, tugma — I06, I07, S40.
class FullState extends StatelessWidget {
  const FullState({
    super.key,
    required this.title,
    required this.text,
    this.icon,
    this.logo = false,
    this.button,
    this.onPressed,
    this.kind = ButtonKind.outline,
  });

  final String? icon;
  final bool logo;
  final String title;
  final String text;
  final String? button;
  final VoidCallback? onPressed;
  final ButtonKind kind;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: DG.pad + 20, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (logo)
              const DGLogo(variant: 'mark', height: 38)
            else if (icon != null)
              Container(
                width: 88,
                height: 88,
                decoration: const BoxDecoration(color: DG.soft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: DGIcon(icon!, size: 38, color: DG.primaryD),
              ),
            const SizedBox(height: 36),
            Text(title, textAlign: TextAlign.center, style: DGText.pageTitle(22)),
            const SizedBox(height: 14),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: DG.ink2, height: 22 / 15)),
            if (button != null) ...[
              const SizedBox(height: 28),
              SizedBox(width: double.infinity, child: DGButton(label: button!, onPressed: onPressed, kind: kind, expand: true)),
            ],
          ],
        ),
      ),
    );
  }
}
