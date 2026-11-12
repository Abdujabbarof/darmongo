// Savat — sayt `web/lib/cart.ts` porti: telefonda (`dg_cart`) faqat mahsulot, rejim va miqdor saqlanadi.
// Narx va jami — faqat `POST /checkout/quote` dan (3-bosqich).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/storage.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../../router.dart';

enum CartMode { pack, unit }

class CartItem {
  const CartItem({required this.productId, required this.mode, required this.qty, this.selected = true});

  final int productId;
  final CartMode mode;
  final int qty;
  final bool selected;

  CartItem copyWith({CartMode? mode, int? qty, bool? selected}) =>
      CartItem(productId: productId, mode: mode ?? this.mode, qty: qty ?? this.qty, selected: selected ?? this.selected);

  Map<String, Object> toJson() => {'product_id': productId, 'mode': mode.name, 'qty': qty, 'selected': selected};

  static CartItem? fromJson(Object? v) {
    if (v is! Map) return null;
    final id = v['product_id'];
    final mode = v['mode'];
    final qty = v['qty'];
    if (id is! int || qty is! int || qty <= 0 || (mode != 'pack' && mode != 'unit')) return null;
    return CartItem(productId: id, mode: mode == 'unit' ? CartMode.unit : CartMode.pack, qty: qty, selected: v['selected'] != false);
  }
}

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    try {
      final raw = ref.read(sharedPreferencesProvider).getString(StorageKeys.cart);
      final v = raw == null ? const [] : jsonDecode(raw);
      return v is List ? [for (final x in v) ?CartItem.fromJson(x)] : const [];
    } catch (_) {
      return const [];
    }
  }

  void _write(List<CartItem> items) {
    state = List.unmodifiable(items);
    ref.read(sharedPreferencesProvider).setString(StorageKeys.cart, jsonEncode([for (final x in items) x.toJson()]));
  }

  /// Qo‘shish: shu mahsulot va rejimdagi qator bo‘lsa — miqdor qo‘shiladi (sayt `cart.add`).
  void add(int productId, {CartMode mode = CartMode.pack, int qty = 1}) {
    final i = state.indexWhere((x) => x.productId == productId && x.mode == mode);
    _write(i >= 0
        ? [for (var j = 0; j < state.length; j++) j == i ? state[j].copyWith(qty: state[j].qty + qty) : state[j]]
        : [...state, CartItem(productId: productId, mode: mode, qty: qty)]);
  }

  void remove(int productId, CartMode mode) => _write(state.where((x) => !(x.productId == productId && x.mode == mode)).toList());

  void clear() => _write(const []);

  /// Miqdor (1…99).
  void setQty(int productId, CartMode mode, int qty) =>
      _write([for (final x in state) x.productId == productId && x.mode == mode ? x.copyWith(qty: qty.clamp(1, 99)) : x]);

  /// Qadoq ↔ blister: shu rejimdagi qator bo‘lsa — miqdorlar qo‘shiladi (sayt `cart.setMode`).
  void setMode(int productId, CartMode from, CartMode to) {
    if (from == to) return;
    final src = state.where((x) => x.productId == productId && x.mode == from).firstOrNull;
    if (src == null) return;
    final dst = state.where((x) => x.productId == productId && x.mode == to).firstOrNull;
    _write(dst != null
        ? [
            for (final x in state)
              if (!identical(x, src)) identical(x, dst) ? x.copyWith(qty: (x.qty + src.qty).clamp(1, 99)) : x,
          ]
        : [for (final x in state) identical(x, src) ? x.copyWith(mode: to) : x]);
  }

  void setSelected(int productId, CartMode mode, bool selected) =>
      _write([for (final x in state) x.productId == productId && x.mode == mode ? x.copyWith(selected: selected) : x]);

  void selectAll(bool selected) => _write([for (final x in state) x.copyWith(selected: selected)]);

  /// «Tanlanganlarni o‘chirish».
  void removeSelected() => _write(state.where((x) => !x.selected).toList());

  /// Mahsulotning ikkala rejimdagi qatorlari (S15 — yetishmagan dori).
  void removeProduct(int productId) => _write(state.where((x) => x.productId != productId).toList());

  /// Yetishmagan dorini analog bilan almashtirish: eski qatorlar o‘chiriladi, analog — 1 qadoq.
  void replace(int productId, int analogId) {
    removeProduct(productId);
    add(analogId);
  }

  /// Buyurtma berilgach: buyurtmaga kirgan qatorlarni olib tashlash (sayt `cart.removeLines`).
  void removeLines(List<CartItem> lines) =>
      _write(state.where((x) => !lines.any((l) => l.productId == x.productId && l.mode == x.mode)).toList());
}

/// Buyurtmaga ketadigan qatorlar — belgilanganlari (sayt `selectedItems`).
List<CartItem> selectedLines(List<CartItem> items) => items.where((x) => x.selected).toList();

/// `POST /checkout/quote` va `POST /orders` uchun qatorlar.
List<Map<String, Object>> quoteItems(List<CartItem> lines) => [
      for (final x in lines) {'product_id': x.productId, 'mode': x.mode.name, 'qty': x.qty},
    ];

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

/// Tab nishoni — savatdagi qatorlar soni (sayt `useCart().length`).
final cartCountProvider = Provider<int>((ref) => ref.watch(cartProvider).length);

/// Savatga qo‘shish + M5 (mobil): siyoh fonda xabar va «Savatni ochish», 4 soniya (sayt `CartToast`).
void addToCart(BuildContext context, WidgetRef ref, {required int productId, required String name, CartMode mode = CartMode.pack, int qty = 1}) {
  ref.read(cartProvider.notifier).add(productId, mode: mode, qty: qty);
  final l = L.of(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    key: const ValueKey('cart-toast'),
    behavior: SnackBarBehavior.floating,
    backgroundColor: DG.ink,
    elevation: 6,
    duration: const Duration(seconds: 4),
    margin: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 16),
    padding: const EdgeInsets.fromLTRB(20, 2, 8, 2),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    content: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          const DGIcon('check', size: 18, strokeWidth: 2.4, color: DG.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(l.cartAddedShort(name),
                maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: DG.white)),
          ),
          TextButton(
            onPressed: () {
              messenger.hideCurrentSnackBar();
              final ctx = rootNavigatorKey.currentContext;
              if (ctx != null) GoRouter.of(ctx).go('/cart');
            },
            style: TextButton.styleFrom(foregroundColor: DG.primary, minimumSize: const Size(44, 44), padding: const EdgeInsets.symmetric(horizontal: 12)),
            child: Text(l.cartOpenCart, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    ),
  ));
}
