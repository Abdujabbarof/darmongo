import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/models.dart';
import '../../core/config.dart';
import '../../core/session.dart';
import '../../core/storage/storage.dart';

enum BranchMode { pickup, delivery }

/// Tanlangan filial — sayt `dg_branch` cookie’si bilan bir xil tuzilma (web/lib/branch.ts).
/// `chosen: false` — foydalanuvchi hali tanlamagan, standart DG-01 ishlatilmoqda (D-60).
class SelectedBranch {
  const SelectedBranch({
    required this.id,
    required this.name,
    required this.is247,
    required this.chosen,
    this.mode = BranchMode.pickup,
    this.lat,
    this.lng,
  });

  final int id;
  final String name;
  final bool is247;
  final bool chosen;
  final BranchMode mode;
  final double? lat;
  final double? lng;

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'is247': is247,
        'mode': mode.name,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      };

  static SelectedBranch? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final v = jsonDecode(raw);
      if (v is! Map<String, dynamic>) return null;
      final id = v['id'];
      final name = v['name'];
      if (id is! int || id <= 0 || name is! String) return null;
      return SelectedBranch(
        id: id,
        name: name.length > 120 ? name.substring(0, 120) : name,
        is247: v['is247'] != false,
        chosen: true,
        mode: v['mode'] == 'delivery' ? BranchMode.delivery : BranchMode.pickup,
        lat: (v['lat'] as num?)?.toDouble(),
        lng: (v['lng'] as num?)?.toDouble(),
      );
    } catch (_) {
      return null;
    }
  }
}

/// `GET /branches` (koordinata berilsa — masofa bo‘yicha saralangan).
final branchesProvider = FutureProvider.autoDispose.family<List<Branch>, ({double lat, double lng})?>((ref, at) async {
  final r = await ref.read(apiProvider).get('/branches', query: at == null ? null : {'lat': at.lat, 'lng': at.lng});
  return ((r as Map<String, dynamic>)['items'] as List).whereType<Map<String, dynamic>>().map(Branch.fromJson).toList();
});

class BranchNotifier extends Notifier<SelectedBranch?> {
  @override
  SelectedBranch? build() => SelectedBranch.decode(ref.read(sharedPreferencesProvider).getString(StorageKeys.branch));

  /// Tanlov yo‘q bo‘lsa — standart DG-01 (`chosen: false`), joylashuv so‘ralmaydi (D-60). Saqlanmaydi.
  Future<void> ensureDefault() async {
    if (state != null) return;
    final items = await ref.read(branchesProvider(null).future);
    Branch? def;
    for (final b in items) {
      if (b.code == AppConfig.defaultBranchCode && b.isActive) def = b;
    }
    def ??= items.where((b) => b.isActive).firstOrNull;
    if (def != null && state == null) {
      state = SelectedBranch(id: def.id, name: def.name, is247: def.is247, chosen: false);
    }
  }

  /// Foydalanuvchi tanlovi — faqat shu yerda saqlanadi (WEB_TZ §8.1: tanlamaguncha `dg_branch` yozilmaydi).
  Future<void> select(Branch b, {BranchMode mode = BranchMode.pickup, double? lat, double? lng}) async {
    final v = SelectedBranch(id: b.id, name: b.name, is247: b.is247, chosen: true, mode: mode, lat: lat, lng: lng);
    state = v;
    await ref.read(sharedPreferencesProvider).setString(StorageKeys.branch, jsonEncode(v.toJson()));
  }
}

final branchProvider = NotifierProvider<BranchNotifier, SelectedBranch?>(BranchNotifier.new);
