// Katalog vidjetlari — sayt `web/components/catalog/*` (ProductCard, States, Directory) porti.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_state.dart';
import '../cart/cart.dart';
import 'catalog_data.dart';
import 'models.dart';
import 'nav.dart';
import 'query.dart';

const _imgLine = Color(0xFFD5E2E6);

/// Joy egallovchi rasm (sayt `img-placeholder`): fon va ikki diagonal.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, this.radius = 18, this.child});
  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: const _CrossPainter(),
      child: child == null ? const SizedBox.expand() : Center(child: child),
    ),
  );
}

class _CrossPainter extends CustomPainter {
  const _CrossPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = DG.img);
    final p = Paint()
      ..color = _imgLine
      ..strokeWidth = 1;
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), p);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Mahsulot rasmi: `image_url` bo‘lsa — rasm, aks holda joy egallovchi (CLAUDE.md).
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.radius = 18});
  final String url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return ImagePlaceholder(radius: radius);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ColoredBox(
        color: DG.img,
        child: Image.network(url, fit: BoxFit.contain, errorBuilder: (_, _, _) => const _CrossPaintBox()),
      ),
    );
  }
}

class _CrossPaintBox extends StatelessWidget {
  const _CrossPaintBox();
  @override
  Widget build(BuildContext context) => const CustomPaint(painter: _CrossPainter(), child: SizedBox.expand());
}

/// Chegirma / Rx / Yangi / Xit belgisi (sayt `Badge`).
class ProductBadge extends StatelessWidget {
  const ProductBadge({super.key, required this.p});
  final Product p;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final (String text, Color bg, Color fg, Color? border) = p.discountPercent > 0
        ? ('−${p.discountPercent}%', DG.ink, DG.white, null)
        : p.isRx
        ? ('Rx', DG.white, DG.danger, DG.danger)
        : p.isNew
        ? (l.productBadgeNew, DG.white, DG.ink, null)
        : p.isHit
        ? (l.productBadgeHit, DG.white, DG.ink, null)
        : ('', DG.white, DG.ink, null);
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: border == null ? null : Border.all(color: border),
      ),
      child: Text(
        text,
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg, height: 1),
      ),
    );
  }
}

/// Sevimlilar: mehmon → kirish; kirgan mijoz → `PUT/DELETE /me/favorites/{id}` (optimistik, 401 → kirish) — sayt `useFavorite`.
class FavoriteButton extends ConsumerStatefulWidget {
  const FavoriteButton({super.key, required this.p});
  final Product p;

  @override
  ConsumerState<FavoriteButton> createState() => _FavoriteButtonState();
}

/// Sevimli holati: shu sessiyada bosilgan bo‘lsa — o‘sha, aks holda API javobidagi `is_favorite`.
bool watchFavorite(WidgetRef ref, Product p) => ref.watch(favoriteOverridesProvider.select((m) => m[p.id])) ?? p.isFavorite;

/// Yurakni bosish (sayt `useFavorite`): mehmon → kirish; kirgan mijoz → `PUT/DELETE /me/favorites/{id}` (optimistik, xato — qaytariladi).
Future<void> toggleFavorite(BuildContext context, WidgetRef ref, Product p, bool fav) async {
  if (!ref.read(sessionProvider).loggedIn) {
    context.push('/login');
    return;
  }
  final next = !fav;
  final overrides = ref.read(favoriteOverridesProvider.notifier);
  overrides.set(p.id, next);
  try {
    final api = ref.read(apiProvider);
    next ? await api.put('/me/favorites/${p.id}') : await api.delete('/me/favorites/${p.id}');
  } on ApiException catch (e) {
    overrides.set(p.id, !next);
    if (e.isUnauthorized && context.mounted) context.push('/login');
  }
}

class _FavoriteButtonState extends ConsumerState<FavoriteButton> {
  bool busy = false;

  Future<void> _toggle(bool fav) async {
    setState(() => busy = true);
    await toggleFavorite(context, ref, widget.p, fav);
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final fav = watchFavorite(ref, widget.p);
    return Semantics(
      button: true,
      toggled: fav,
      label: fav ? l.productUnfavorite : l.productFavorite,
      excludeSemantics: true,
      child: InkResponse(
        onTap: busy ? null : () => _toggle(fav),
        radius: 22,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                color: DG.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0x0F0F2A33), blurRadius: 2, offset: Offset(0, 1))],
              ),
              alignment: Alignment.center,
              child: DGIcon('heart', size: 16, color: fav ? DG.danger : DG.ink2, filled: fav),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mavjudlik qatori (W-10): Rx → «Retsept bilan, filialda»; yo‘q → «Mavjud emas»; filial qoldig‘i bo‘yicha — «{tuman}da bor» / «Boshqa filiallarda bor».
class Availability extends ConsumerWidget {
  const Availability({super.key, required this.p});
  final Product p;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final branch = ref.watch(branchProvider);
    if (p.isRx) {
      return Row(
        children: [
          const DGIcon('doc', size: 13, strokeWidth: 1.4, color: DG.danger),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              l.productRxInBranch,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: DG.danger),
            ),
          ),
        ],
      );
    }
    final (String text, Color fg, Color dot) = !p.inStock
        ? (l.productOutOfStock, DG.ink3, DG.line2)
        : p.availableInBranch == null || branch == null
        ? (l.productInStock, DG.primaryD, DG.primary)
        : p.availableInBranch! > 0
        ? (l.productInBranch(branchDistrict(branch.name)), DG.primaryD, DG.primary)
        : (l.productOtherBranches, DG.ink3, DG.ink3);
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: fg),
          ),
        ),
      ],
    );
  }
}

/// Mahsulot kartasi — core.py `pcard()`: ustun kengligi < 180 — s (rasm 140), aks holda m (164). O‘lchamni to‘r beradi
/// (karta `IntrinsicHeight` ichida — qatordagi tugmalar bir chiziqda bo‘lishi uchun, u yerda LayoutBuilder ishlamaydi).
class ProductCard extends ConsumerWidget {
  const ProductCard({super.key, required this.p, this.m = false});
  final Product p;
  final bool m;

  /// Ustun kengligi bo‘yicha o‘lcham (sayt: container query 180 px).
  static bool wide(double columnWidth) => columnWidth >= 180;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final name = productName(p, locale);
    final rawUnit = locale == 'ru' ? p.unitNameRu : p.unitNameUz;
    final sub = p.partialSaleAllowed && p.unitsPerPack > 1 && rawUnit.isNotEmpty
        ? l.productPerUnit(formatPrice(p.unitPrice, locale), capitalize(rawUnit))
        : null;
    final oldPrice = p.oldPrice != null && p.oldPrice! > p.packPrice ? formatPrice(p.oldPrice!, locale) : null;
    void open() => openProduct(context, p.id);

    return Semantics(
      container: true,
      child: Column(
        key: ValueKey('product-card-${p.id}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: open,
                child: ExcludeSemantics(
                  child: SizedBox(
                    height: m ? 164 : 140,
                    child: ProductImage(url: p.imageUrl),
                  ),
                ),
              ),
              Positioned(left: 8, top: 8, child: ProductBadge(p: p)),
              Positioned(right: -2, top: -2, child: FavoriteButton(p: p)),
            ],
          ),
          SizedBox(height: m ? 14 : 12),
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: m ? 38 : 36),
            child: Semantics(
              link: true,
              child: InkWell(
                onTap: open,
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: m ? 14 : 13, height: m ? 19 / 14 : 18 / 13, color: DG.ink),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (p.manufacturer.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () => pushIn(context, '/makers/${Uri.encodeComponent(p.manufacturer)}'),
                child: Text(
                  p.manufacturer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: DG.ink2, decoration: TextDecoration.underline, decorationColor: DG.ink2),
                ),
              ),
            )
          else
            const SizedBox(height: 17),
          const SizedBox(height: 6),
          Availability(p: p),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text(
                formatPrice(p.packPrice, locale),
                style: TextStyle(fontSize: m ? 18 : 16, fontWeight: FontWeight.w700, color: DG.ink, height: 1.3),
              ),
              if (oldPrice != null && m) _OldPrice(oldPrice, size: 12),
            ],
          ),
          if (oldPrice != null && !m) _OldPrice(oldPrice, size: 11),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                children: [
                  const DGIcon('blister', size: 14, strokeWidth: 1.2, color: DG.ink2),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: DG.ink2),
                    ),
                  ),
                ],
              ),
            ),
          const Spacer(),
          const SizedBox(height: 12),
          Semantics(
            label: l.productAddAria(name),
            excludeSemantics: true,
            button: true,
            enabled: p.inStock,
            child: DGButton(
              label: p.inStock ? l.productToCart : l.productOutOfStock,
              height: 44,
              fontSize: m ? 14 : 13,
              expand: true,
              onPressed: p.inStock ? () => addToCart(context, ref, productId: p.id, name: name) : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _OldPrice extends StatelessWidget {
  const _OldPrice(this.text, {required this.size});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(fontSize: size, color: DG.ink3, decoration: TextDecoration.lineThrough, decorationColor: DG.ink3, height: 1.5),
  );
}

/// Mahsulotlar to‘ri — 2 ustun (oraliq 12 / 24), qatordagi kartalar bir xil balandlikda (tugmalar bir chiziqda).
class ProductGridSliver extends StatelessWidget {
  const ProductGridSliver({super.key, required this.items});
  final List<Product> items;

  @override
  Widget build(BuildContext context) {
    final rows = (items.length + 1) ~/ 2;
    return SliverLayoutBuilder(
      builder: (context, c) {
        final m = ProductCard.wide((c.crossAxisExtent - 12) / 2);
        return SliverList.builder(
          itemCount: rows,
          itemBuilder: (context, i) => Padding(
            padding: EdgeInsets.only(bottom: i == rows - 1 ? 0 : 24),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ProductCard(p: items[i * 2], m: m),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i * 2 + 1 < items.length ? ProductCard(p: items[i * 2 + 1], m: m) : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Oddiy (sliver bo‘lmagan) to‘r — bosh sahifadagi 2×2.
class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.items});
  final List<Product> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final m = ProductCard.wide((c.maxWidth - 12) / 2);
      return Column(
        children: [
          for (var i = 0; i < items.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 24),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ProductCard(p: items[i], m: m),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < items.length ? ProductCard(p: items[i + 1], m: m) : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// Mahsulotlar karuseli (S13 «Analoglar», S15 «Siz uchun»): ekranda ikkita karta, qolgani — gorizontal aylantirish.
class ProductCarousel extends StatelessWidget {
  const ProductCarousel({super.key, required this.items});
  final List<Product> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = (c.maxWidth - DG.pad * 2 - 12) / 2;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: DG.pad),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                SizedBox(width: w, child: ProductCard(p: items[i], m: ProductCard.wide(w))),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key, this.count = 4});
  final int count;

  @override
  Widget build(BuildContext context) {
    Widget card() => const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Skeleton(height: 140, radius: 18),
        SizedBox(height: 10),
        FractionallySizedBox(widthFactor: 0.9, child: Skeleton()),
        SizedBox(height: 10),
        FractionallySizedBox(widthFactor: 0.6, child: Skeleton()),
        SizedBox(height: 10),
        FractionallySizedBox(widthFactor: 0.45, child: Skeleton(height: 12)),
        SizedBox(height: 12),
        FractionallySizedBox(widthFactor: 0.5, child: Skeleton(height: 20)),
        SizedBox(height: 14),
        Skeleton(height: 40, radius: 20),
      ],
    );
    return ExcludeSemantics(
      child: Column(
        children: [
          for (var i = 0; i < count; i += 2) ...[
            if (i > 0) const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: card()),
                const SizedBox(width: 12),
                Expanded(child: card()),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// S40 / S40b — bo‘sh holat va xato kartasi (screens_e.py `empty_card()`).
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.icon = 'search', required this.title, this.text, this.actions = const []});
  final String icon;
  final String title;
  final String? text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('empty-state'),
    padding: const EdgeInsets.fromLTRB(20, 32, 20, 32),
    decoration: BoxDecoration(
      border: Border.all(color: DG.line),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(color: DG.soft, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: DGIcon(icon, size: 30, color: DG.primaryD),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: DG.ink, height: 1.3),
        ),
        if (text != null) ...[
          const SizedBox(height: 8),
          Text(
            text!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14),
          ),
        ],
        if (actions.isNotEmpty) ...[const SizedBox(height: 24), Wrap(alignment: WrapAlignment.center, spacing: 10, runSpacing: 10, children: actions)],
      ],
    ),
  );
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return EmptyState(
      icon: 'alert',
      title: l.commonNetworkError,
      text: l.commonNetworkErrorText,
      actions: [DGButton(label: l.commonRetry, kind: ButtonKind.outline, height: 44, fontSize: 14, onPressed: onRetry)],
    );
  }
}

/// Sahifa boshi (sayt `PageTop`, non bo‘laklarisiz — ilovada orqaga tugmasi bor): sarlavha + son.
class PageHead extends StatelessWidget {
  const PageHead({super.key, required this.title, this.note});
  final String title;
  final String? note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: DGText.pageTitle())),
        if (note != null) ...[const SizedBox(height: 4), Text(note!, style: const TextStyle(fontSize: 14, color: DG.ink3))],
      ],
    ),
  );
}

/// Bo‘lim sarlavhasi (sayt `SectionTitle`): matn + ixtiyoriy izoh, o‘ngda havola.
class SectionTitle extends StatelessWidget {
  const SectionTitle({super.key, required this.title, this.note, this.action, this.bottom = 20});
  final String title;
  final String? note;
  final Widget? action;
  final double bottom;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: bottom),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Semantics(header: true, child: Text(title, style: DGText.section())),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(note!, style: const TextStyle(fontSize: 14, color: DG.ink3)),
                ),
            ],
          ),
        ),
        ?action,
      ],
    ),
  );
}

/// «Barchasi ›» havolasi (I02 `section_head`).
class SeeAllLink extends StatelessWidget {
  const SeeAllLink({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, color: DG.primaryD)),
            const SizedBox(width: 4),
            const DGIcon('chev-r', size: 14, color: DG.primaryD),
          ],
        ),
      ),
    ),
  );
}

/// Chip (34 px pill, bosiladigan joy 44 px): tanlangani — siyoh fonda.
class DGChip extends StatelessWidget {
  const DGChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.trailing,
    this.leading,
    this.semanticsLabel,
    this.height = 34,
  });
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final String? trailing;
  final Widget? leading;
  final String? semanticsLabel;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: semanticsLabel,
    excludeSemantics: semanticsLabel != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          widthFactor: 1,
          child: Container(
            constraints: BoxConstraints(minHeight: height),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? DG.ink : DG.white,
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: selected ? DG.ink : DG.line2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 6)],
                Text(
                  label,
                  style: TextStyle(fontSize: 13, color: selected ? DG.white : DG.ink, fontWeight: selected ? FontWeight.w600 : FontWeight.w400, height: 1.2),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 6),
                  Text(trailing!, style: TextStyle(fontSize: 12, color: selected ? DG.white.withValues(alpha: 0.7) : DG.ink3)),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Gorizontal chiplar qatori (chetlardan 16 px).
class ChipsRow extends StatelessWidget {
  const ChipsRow({super.key, required this.children, this.semanticsLabel});
  final List<Widget> children;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticsLabel,
    container: semanticsLabel != null,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: DG.pad),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(width: 8), children[i]],
        ],
      ),
    ),
  );
}

/// Alifbo (S06, S11): faol harf — siyoh fonda, bo‘sh harf — o‘chiq; `null` — «Barchasi».
class AlphabetNav extends StatelessWidget {
  const AlphabetNav({super.key, required this.active, required this.onSelect, this.available, this.allLabel, required this.label});
  final String? active;
  final ValueChanged<String?> onSelect;
  final Set<String>? available;
  final String? allLabel;
  final String label;

  @override
  Widget build(BuildContext context) {
    Widget cell(String text, String? value, {bool wide = false}) {
      final on = active == value;
      final off = value != null && available != null && !available!.contains(value);
      return Semantics(
        button: !off,
        selected: on,
        enabled: !off,
        child: GestureDetector(
          onTap: off ? null : () => onSelect(value),
          child: Opacity(
            opacity: off ? 0.6 : 1,
            child: Container(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              padding: EdgeInsets.symmetric(horizontal: wide ? 14 : 0),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: on ? DG.ink : DG.neutral, borderRadius: BorderRadius.circular(10)),
              child: Text(
                text,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: on ? DG.white : (off ? DG.ink3 : DG.ink)),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: label,
      container: true,
      child: Wrap(spacing: 6, runSpacing: 6, children: [if (allLabel != null) cell(allLabel!, null, wide: true), for (final ch in letters) cell(ch, ch)]),
    );
  }
}

/// Nomlar ro‘yxati (sayt `NameColumns`, mobil — 1 ustun): havola rangida nom, o‘ngda son.
class NameList extends StatelessWidget {
  const NameList({super.key, required this.items});
  final List<({String label, String count, VoidCallback onTap})> items;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('name-columns'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final i in items)
        Semantics(
          link: true,
          child: InkWell(
            onTap: i.onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      i.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, color: DG.primaryD),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(i.count, style: const TextStyle(fontSize: 13, color: DG.ink3)),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

/// Ma’lumot kartasi: «Ta’sir qiluvchi modda: Paratsetamol», «Brend — Germaniya» (sayt `InfoCard`).
class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.title, required this.text, this.icon = 'blister', this.onTap});
  final String title;
  final String text;
  final String icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: DG.white, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: DGIcon(icon, size: 20, color: DG.primaryD),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: DG.ink, height: 1.3),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: const TextStyle(fontSize: 12, color: DG.ink2, height: 16 / 12),
                ),
              ],
            ),
          ),
          if (onTap != null) ...[const SizedBox(width: 8), const DGIcon('chev-r', size: 16, color: DG.primaryD)],
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Material(
        key: const ValueKey('info-card'),
        color: DG.neutral,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? body
            : Semantics(
                link: true,
                child: InkWell(onTap: onTap, child: body),
              ),
      ),
    );
  }
}

/// Qidiruv maydoni (ma’lumotnomalar — sayt `DirectorySearch`): kiritib «Qidirish» bosilganda qo‘llanadi.
class DirectorySearchField extends StatefulWidget {
  const DirectorySearchField({super.key, required this.initial, required this.hint, required this.onSubmit});
  final String initial;
  final String hint;
  final ValueChanged<String> onSubmit;

  @override
  State<DirectorySearchField> createState() => _DirectorySearchFieldState();
}

class _DirectorySearchFieldState extends State<DirectorySearchField> {
  late final ctrl = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return TextField(
      controller: ctrl,
      maxLength: 80,
      textInputAction: TextInputAction.search,
      onSubmitted: (v) => widget.onSubmit(v.trim()),
      onChanged: (_) => setState(() {}),
      style: const TextStyle(fontSize: 15, color: DG.ink),
      decoration: InputDecoration(
        counterText: '',
        hintText: widget.hint,
        hintStyle: const TextStyle(fontSize: 15, color: DG.ink3),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 14, right: 10),
          child: DGIcon('search', size: 18, color: DG.ink2),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 44),
        suffixIcon: ctrl.text.isEmpty
            ? null
            : IconButton(
                tooltip: l.headerClear,
                onPressed: () {
                  ctrl.clear();
                  setState(() {});
                  widget.onSubmit('');
                },
                icon: const DGIcon('close', size: 14, strokeWidth: 2, color: DG.ink3),
              ),
        filled: true,
        fillColor: DG.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DG.line2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: DG.primaryD),
        ),
      ),
    );
  }
}
