// S23 — Buyurtmalarim: tablar (faol / yakunlangan / bekor qilingan) va sonlar — `GET /orders?group=` `counts`.
// Sayt `app/[locale]/(site)/profil/buyurtmalar/page.tsx`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../catalog/widgets.dart';
import 'account_data.dart';
import 'account_models.dart';
import 'account_widgets.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key, this.group = OrderGroup.active});
  final OrderGroup group;

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  late OrderGroup group = widget.group;
  int page = 1;

  /// Boshqa tab yuklanayotganda sonlar sakramasin — oxirgi javobdagi sonlar.
  Map<OrderGroup, int>? counts;

  OrdersKey get key => (group: group, page: page);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final async = ref.watch(ordersProvider(key));
    final c = async.value?.counts ?? counts;
    if (async.hasValue) counts = async.value!.counts;
    final labels = {OrderGroup.active: l.accountTabActive, OrderGroup.completed: l.accountTabCompleted, OrderGroup.cancelled: l.accountTabCancelled};
    final empty = {OrderGroup.active: l.accountEmptyActive, OrderGroup.completed: l.accountEmptyCompleted, OrderGroup.cancelled: l.accountEmptyCancelled};

    return AccountScaffold(
      title: l.accountOrders,
      body: AccountList(
        listKey: const ValueKey('s23'),
        title: l.accountOrders,
        onRefresh: () => ref.refresh(ordersProvider(key).future),
        children: [
          _Tabs(
            items: [for (final g in OrderGroup.values) (g, labels[g]!, c?[g])],
            value: group,
            label: l.accountOrderTabs,
            onChanged: (g) => setState(() {
              group = g;
              page = 1;
            }),
          ),
          const SizedBox(height: 24),
          ...asyncBlock(
            async,
            onRetry: () => ref.invalidate(ordersProvider(key)),
            data: (p) => [
              if (p.items.isEmpty)
                EmptyState(
                  icon: 'box',
                  title: empty[group]!,
                  text: group == OrderGroup.active ? l.accountEmptyActiveText : null,
                  actions: [
                    if (group == OrderGroup.active) DGButton(label: l.accountToCatalog, height: 46, fontSize: 14, onPressed: () => context.go('/catalog')),
                  ],
                )
              else
                for (final o in p.items) Padding(padding: const EdgeInsets.only(bottom: 16), child: OrderCard(order: o)),
              Pager(page: page, hasMore: p.count(group) > page * AccountRepo.pageSize, onPage: (v) => setState(() => page = v)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tagiga chizilgan tablar (sayt S23): faol — qalin va firuza chiziq; son yonida. Sig‘masa — gorizontal aylanadi.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.items, required this.value, required this.onChanged, required this.label});
  final List<(OrderGroup, String, int?)> items;
  final OrderGroup value;
  final ValueChanged<OrderGroup> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      container: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(width: 18),
              _Tab(
                key: ValueKey('tab-${items[i].$1.name}'),
                label: items[i].$2,
                count: items[i].$3,
                active: items[i].$1 == value,
                onTap: () => onChanged(items[i].$1),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({super.key, required this.label, required this.count, required this.active, required this.onTap});
  final String label;
  final int? count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        selected: active,
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: active ? DG.primary : Colors.transparent, width: 2))),
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: label),
                if (count != null) TextSpan(text: ' $count', style: TextStyle(color: active ? DG.ink : DG.ink3, fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
              ]),
              style: TextStyle(fontSize: 14, fontWeight: active ? FontWeight.w700 : FontWeight.w400, color: active ? DG.ink : DG.ink2),
            ),
          ),
        ),
      );
}
