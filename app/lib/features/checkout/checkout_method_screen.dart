// S16 (olib ketish) / S17 (yetkazib berish) — «Buyurtmani qanday olasiz?». Sayt `components/checkout/CheckoutMethod.tsx`.
// Olib ketish: har bir mahsulot qoldig‘i (GET /products/{id}/availability) → hammasi bor filiallar; yetkazish: manzil, xaritada nuqta,
// saqlangan manzillar (GET /me/addresses). Narx — POST /checkout/quote. Qabul qiluvchi — mijoz yoki boshqa odam.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_sheet.dart';
import '../cart/cart.dart';
import '../catalog/models.dart';
import '../catalog/query.dart';
import '../catalog/widgets.dart';
import '../startup/startup.dart';
import 'checkout_data.dart';
import 'guard.dart';
import 'models.dart';
import 'parts.dart';

/// Savatdagi (belgilangan) retseptli mahsulotlar — S16 eslatmasi, S17 xatosi.
final rxProductsProvider = Provider.autoDispose<List<Product>>((ref) {
  final map = ref.watch(cartProductsProvider).value;
  if (map == null) return const [];
  final ids = {for (final x in selectedLines(ref.watch(cartProvider))) x.productId};
  return [
    for (final id in ids)
      if (map[id] case final p? when p.isRx) p,
  ];
});

class CheckoutMethodScreen extends ConsumerStatefulWidget {
  const CheckoutMethodScreen({super.key});

  @override
  ConsumerState<CheckoutMethodScreen> createState() => _CheckoutMethodScreenState();
}

class _CheckoutMethodScreenState extends ConsumerState<CheckoutMethodScreen> {
  String q = '';
  int limit = 6;
  // Xarita markazi: ro‘yxatdan tanlansa — shu filial; xaritadagi belgi bosilsa xarita joyida qoladi (sayt `focusId`).
  int? _focusId;
  String? geoMsg;
  Map<String, String> errors = {};
  final _addressFocus = FocusNode();
  final _branchKey = GlobalKey();
  final _addressKey = GlobalKey();
  final _pinKey = GlobalKey();
  final _recipientKey = GlobalKey();

  @override
  void dispose() {
    _addressFocus.dispose();
    super.dispose();
  }

  CheckoutDraftNotifier get _draft => ref.read(checkoutDraftProvider.notifier);

  void _changeF(Fulfillment f) => _draft.update((d) => d.copyWith(fulfillment: f));

  void _clearError(String k) {
    if (errors.containsKey(k)) setState(() => errors = {...errors}..remove(k));
  }

  /// Filial tanlash — ro‘yxatdan yoki xaritadagi belgidan. Hamma dori bo‘lmagan filial tanlanmaydi (D-38). Sayt `chooseBranch`.
  void _chooseBranch(int id, List<BranchOption> filtered, BranchOption? chosen, {bool fromMap = false}) {
    final i = filtered.indexWhere((o) => o.branch.id == id);
    if (i < 0 || filtered[i].missing > 0) return;
    setState(() {
      _focusId = fromMap ? (_focusId ?? chosen?.branch.id) : id;
      if (i >= limit) limit = i + 1; // tanlangan filial ro‘yxatda ham ko‘rinsin
    });
    _draft.update((d) => d.copyWith(branchId: id));
    _clearError('branch');
  }

  Future<void> _myLocation() async {
    final l = L.of(context);
    setState(() => geoMsg = l.checkoutLocating);
    final r = await ref.read(geoServiceProvider).locate();
    if (!mounted) return;
    switch (r) {
      case GeoOk(:final lat, :final lng):
        _draft.update((d) => d.copyWith(lat: lat, lng: lng, clearAddressId: true));
        setState(() => geoMsg = null);
        _clearError('pin');
      case GeoFail(:final reason):
        setState(() => geoMsg = reason == GeoFailReason.denied ? l.checkoutLocateDenied : l.checkoutLocateUnavailable);
    }
  }

  void _next(BranchOption? chosen, Coords? coords) {
    final l = L.of(context);
    final d = ref.read(checkoutDraftProvider.notifier).current;
    final f = d.fulfillment;
    final e = <String, String>{};
    if (f == Fulfillment.pickup && chosen == null) e['branch'] = l.checkoutChooseBranch;
    if (f == Fulfillment.delivery) {
      if (coords == null) e['pin'] = l.checkoutPinRequired;
      if ((d.address ?? '').trim().isEmpty) e['address'] = l.checkoutAddressRequired;
    }
    if (d.otherRecipient) {
      if ((d.recipientName ?? '').trim().isEmpty) e['name'] = l.checkoutNameRequired;
      if (!isValidPhone(d.recipientPhone ?? '')) e['phone'] = l.checkoutPhoneInvalid;
    }
    setState(() => errors = e);
    if (e.isNotEmpty) {
      final key = e.containsKey('branch')
          ? _branchKey
          : e.containsKey('address')
              ? _addressKey
              : e.containsKey('pin')
                  ? _pinKey
                  : _recipientKey;
      final c = key.currentContext;
      if (c != null) Scrollable.ensureVisible(c, duration: const Duration(milliseconds: 250), alignment: 0.1);
      return;
    }
    // Filial va yetkazish nuqtasi qoralamaga qotiriladi (sayt filialidan kelgan bo‘lsa ham).
    _draft.update((d) => f == Fulfillment.pickup ? d.copyWith(branchId: chosen!.branch.id) : d.copyWith(lat: coords!.lat, lng: coords.lng));
    context.push('/cart/checkout/pay');
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final draft = ref.watch(checkoutDraftProvider) ?? const CheckoutDraft();
    final f = draft.fulfillment;
    final settings = ref.watch(publicSettingsProvider);
    final sel = selectedLines(ref.watch(cartProvider));
    final coords = ref.watch(checkoutCoordsProvider);
    final options = ref.watch(branchOptionsProvider);
    final chosenId = ref.watch(chosenBranchIdProvider);
    final opts = options.value ?? const <BranchOption>[];
    final chosen = opts.where((o) => o.branch.id == chosenId && o.missing == 0).firstOrNull;
    final rx = ref.watch(rxProductsProvider);
    final quote = ref.watch(methodQuoteProvider);
    final loading = quote.isLoading;
    final err = quote.hasError && !loading ? apiError(quote.error!) : null;
    final qd = err == null && quote.value?.fulfillment == f ? quote.value : null;
    final units = sel.fold(0, (s, x) => s + x.qty);
    final threshold = qd?.freeDeliveryThreshold ?? settings?.freeDeliveryThreshold ?? 0;
    final progress = f == Fulfillment.delivery && qd != null && qd.deliveryFee > 0 && threshold > 0
        ? (left: threshold - qd.subtotal, ratio: qd.subtotal / threshold)
        : null;
    final shortages = err?.code == 'insufficient_stock' ? Shortage.fromError(err) : const <Shortage>[];
    final wide = MediaQuery.sizeOf(context).width >= 600;

    final rows = <SummaryRow>[
      (label: l.cartPageGoods(units), value: qd == null ? '…' : formatPrice(qd.subtotal, locale)),
      f == Fulfillment.pickup
          ? (label: l.checkoutPickup, value: l.checkoutFree)
          : (label: l.checkoutDelivery, value: qd == null ? '…' : qd.deliveryFee == 0 ? l.checkoutFree : formatPrice(qd.deliveryFee, locale)),
    ];

    final gap = const SizedBox(height: 24);
    return CheckoutGuard(
      child: Scaffold(
        appBar: const CheckoutAppBar(),
        body: sel.isEmpty
            ? const SizedBox.shrink()
            : ListView(
                key: const ValueKey('checkout-method'),
                padding: const EdgeInsets.fromLTRB(DG.pad, 16, DG.pad, 32),
                children: [
                  const StepsBar(active: 1),
                  const SizedBox(height: 28),
                  Semantics(header: true, child: Text(l.checkoutMethodTitle, style: DGText.pageTitle(22))),
                  const SizedBox(height: 20),
                  DGSegmented<Fulfillment>(
                    key: const ValueKey('checkout-fulfillment'),
                    semanticsLabel: l.checkoutMethodAria,
                    height: 48,
                    items: [(Fulfillment.delivery, l.checkoutDelivery), (Fulfillment.pickup, l.checkoutPickup)],
                    value: f,
                    onChanged: _changeF,
                  ),
                  if (f == Fulfillment.pickup)
                    ..._pickup(l, locale, options, chosen, rx, qd, wide)
                  else
                    ..._delivery(l, locale, draft, coords, qd, settings?.deliveryFee),
                  if (err?.code == 'delivery_out_of_zone') ...[
                    gap,
                    ProblemCard(
                      testKey: const ValueKey('out-of-zone'),
                      kind: ProblemKind.danger,
                      title: l.checkoutOutOfZoneTitle,
                      text: l.checkoutOutOfZoneText,
                      actions: [
                        (label: l.checkoutToPickup, onTap: () => _changeF(Fulfillment.pickup), primary: true),
                        (label: l.checkoutOtherAddress, onTap: () => _addressFocus.requestFocus(), primary: false),
                      ],
                    ),
                  ],
                  if (err?.code == 'rx_delivery_not_allowed' || err?.code == 'cold_chain_pickup_only') ...[
                    gap,
                    ProblemCard(
                      testKey: const ValueKey('delivery-blocked'),
                      kind: err!.code == 'cold_chain_pickup_only' ? ProblemKind.cold : ProblemKind.danger,
                      title: err.code == 'rx_delivery_not_allowed' ? l.cartPageRxTitle : l.orderErrorsColdChainPickupOnly,
                      text: err.code == 'rx_delivery_not_allowed' ? l.cartPageRxText(rx.isEmpty ? '—' : rx.map((p) => productName(p, locale)).join(', ')) : null,
                      actions: [(label: l.cartPageChoosePickup, onTap: () => _changeF(Fulfillment.pickup), primary: true)],
                    ),
                  ],
                  if (shortages.isNotEmpty) ...[
                    gap,
                    ProblemCard(
                      testKey: const ValueKey('checkout-shortage'),
                      kind: ProblemKind.danger,
                      title: l.cartPageShortTitle(shortages.map((s) => s.name).join(', ')),
                      text: l.cartPageShortText,
                      actions: [(label: l.checkoutBackToCart, onTap: () => context.go('/cart'), primary: false)],
                    ),
                  ],
                  if (err != null && !const ['delivery_out_of_zone', 'rx_delivery_not_allowed', 'cold_chain_pickup_only', 'insufficient_stock'].contains(err.code)) ...[
                    gap,
                    ProblemCard(
                      testKey: const ValueKey('checkout-error'),
                      kind: err.isNetwork ? ProblemKind.net : ProblemKind.danger,
                      title: orderErrorText(l, err),
                      actions: [(label: l.checkoutRetry, onTap: () => ref.invalidate(methodQuoteProvider), primary: false)],
                    ),
                  ],
                  const SizedBox(height: 36),
                  KeyedSubtree(key: _recipientKey, child: _Recipient(errors: errors, onEdit: () => setState(() => errors = {...errors}..remove('name')..remove('phone')))),
                  const SizedBox(height: 28),
                  SummaryBox(
                    testKey: const ValueKey('method-summary'),
                    rows: rows,
                    total: qd?.total,
                    button: l.checkoutToPayment,
                    onSubmit: qd == null || err != null || loading ? null : () => _next(chosen, coords),
                    progress: progress,
                    note: f == Fulfillment.pickup
                        ? (rx.isNotEmpty ? l.checkoutRxNote : l.checkoutPickupNote(qd?.pickupHoldHours ?? 24))
                        : l.checkoutDeliveryNote,
                  ),
                ],
              ),
      ),
    );
  }

  List<Widget> _pickup(L l, String locale, AsyncValue<List<BranchOption>> options, BranchOption? chosen, List<Product> rx, Quote? qd, bool wide) {
    final settings = ref.watch(publicSettingsProvider);
    final s = q.trim().toLowerCase();
    final all = options.value ?? const <BranchOption>[];
    final filtered = all.where((o) => s.isEmpty || '${o.branch.name} ${o.branch.district} ${o.branch.address}'.toLowerCase().contains(s)).toList();
    final focusB = all.where((o) => o.branch.id == (_focusId ?? chosen?.branch.id)).firstOrNull;
    final pins = [
      for (final o in filtered.take(30))
        MapPinData(
          id: o.branch.id,
          lat: o.branch.lat,
          lng: o.branch.lng,
          // Tanlab bo‘lmaydigan filial belgisida sababi ham (ekran o‘quvchi uchun)
          label: o.missing > 0 ? '${shortBranchName(o.branch.name)} · ${l.checkoutMissing(o.missing)}' : shortBranchName(o.branch.name),
          active: o.branch.id == chosen?.branch.id,
          muted: o.missing > 0,
        ),
    ];
    return [
      if (rx.isNotEmpty) ...[
        const SizedBox(height: 20),
        Container(
          key: const ValueKey('rx-note'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: DG.dangerT, borderRadius: BorderRadius.circular(14)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const DGIcon('rx', size: 22, color: DG.danger),
            const SizedBox(width: 12),
            Expanded(
              child: Text(l.checkoutRxPickupNote(rx.map((p) => productName(p, locale)).join(', ')),
                  style: const TextStyle(fontSize: 13, color: DG.ink, height: 18 / 13)),
            ),
          ]),
        ),
      ],
      const SizedBox(height: 32),
      KeyedSubtree(
        key: _branchKey,
        child: Wrap(spacing: 16, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.end, children: [
          Semantics(header: true, child: Text(l.checkoutChooseBranchTitle, style: DGText.section())),
          Padding(padding: const EdgeInsets.only(bottom: 3), child: Text(l.checkoutOnlyFull, style: const TextStyle(fontSize: 12, color: DG.ink2))),
        ]),
      ),
      if (wide) ...[
        const SizedBox(height: 16),
        SizedBox(
          height: 260,
          child: AppMap(
            key: const ValueKey('checkout-branch-map'),
            pins: pins,
            fit: true,
            semanticLabel: l.checkoutMapBranches,
            focus: focusB == null ? null : LatLng(focusB.branch.lat, focusB.branch.lng),
            focusNear: 4,
            labelActive: true,
            onPinTap: (id) => _chooseBranch(id as int, filtered, chosen, fromMap: true),
          ),
        ),
      ],
      const SizedBox(height: 16),
      DGSearchField(
        hint: l.checkoutBranchSearch,
        onChanged: (v) => setState(() {
          q = v;
          limit = 6;
        }),
      ),
      if (errors['branch'] != null) ...[
        const SizedBox(height: 8),
        Text(errors['branch']!, key: const ValueKey('branch-error'), style: const TextStyle(fontSize: 12, color: DG.danger)),
      ],
      const SizedBox(height: 12),
      Semantics(
        container: true,
        label: l.checkoutChooseBranchTitle,
        child: Column(key: const ValueKey('branch-options'), crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (options.hasError && !options.hasValue)
            ErrorState(onRetry: () => ref.invalidate(availabilityProvider))
          else if (!options.hasValue)
            for (var i = 0; i < 3; i++) const Padding(padding: EdgeInsets.only(bottom: 10), child: Skeleton(height: 110, radius: 18))
          else if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(16)),
              child: Text(l.checkoutNoBranches, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: DG.ink2)),
            )
          else ...[
            for (final (i, o) in filtered.take(limit).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _BranchOptionCard(
                  o: o,
                  on: chosen?.branch.id == o.branch.id,
                  nearest: i == 0 && o.missing == 0 && o.branch.distanceKm != null,
                  prepMinutes: settings?.prepMinutes ?? 10,
                  onTap: () => _chooseBranch(o.branch.id, filtered, chosen),
                ),
              ),
            if (filtered.length > limit)
              Center(
                child: DGButton(
                  label: l.checkoutMoreBranches(filtered.length - limit),
                  kind: ButtonKind.outline,
                  onPressed: () => setState(() => limit += 10),
                ),
              ),
          ],
        ]),
      ),
      if (chosen != null) ...[
        const SizedBox(height: 20),
        Container(
          key: const ValueKey('chosen-branch'),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: DG.neutral, borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(shortBranchName(chosen.branch.name), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: DG.ink)),
            const SizedBox(height: 4),
            Text(chosen.branch.address, style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13)),
            const SizedBox(height: 12),
            Wrap(spacing: 24, runSpacing: 8, children: [
              _IconText(icon: 'clock', text: chosen.branch.is247 ? l.checkoutOpen247 : l.checkoutOpen),
              _IconText(icon: 'box', text: l.checkoutHoldHours(qd?.pickupHoldHours ?? settings?.pickupHoldHours ?? 24)),
            ]),
          ]),
        ),
      ],
    ];
  }

  List<Widget> _delivery(L l, String locale, CheckoutDraft draft, Coords? coords, Quote? qd, int? settingsFee) {
    final addresses = ref.watch(addressesProvider);
    final saved = addresses.value ?? const <Address>[];
    String chip(Address a) => switch (a.label) {
          'home' => l.accountLabelHome,
          'work' => l.accountLabelWork,
          'other' => l.accountLabelOther,
          _ => a.label.isNotEmpty ? a.label : a.address,
        };
    final pins = [
      if (coords != null) MapPinData(id: 'dest', lat: coords.lat, lng: coords.lng, label: l.checkoutPinLabel, active: true, kind: PinKind.home),
      if (coords != null && qd != null) MapPinData(id: 'branch', lat: qd.branch.lat, lng: qd.branch.lng, label: shortBranchName(qd.branch.name)),
    ];
    Widget small(String label, String? value, String hint, int max, ValueChanged<String> on) =>
        DGField(label: label, hint: hint, value: value ?? '', maxLength: max, onChanged: on);

    return [
      const SizedBox(height: 32),
      Semantics(header: true, child: Text(l.checkoutAddressTitle, style: DGText.section())),
      if (saved.isNotEmpty) ...[
        const SizedBox(height: 16),
        Semantics(
          container: true,
          label: l.checkoutSavedAddresses,
          child: Wrap(spacing: 8, runSpacing: 8, children: [
            for (final a in saved)
              _AddressChip(
                label: chip(a),
                on: draft.addressId == a.id,
                enabled: a.inZone,
                onTap: () {
                  _draft.update((d) => d.copyWith(
                        addressId: a.id,
                        address: a.address,
                        lat: a.lat,
                        lng: a.lng,
                        apartment: a.apartment,
                        entrance: a.entrance,
                        floor: a.floor,
                        intercom: a.intercom,
                        courierComment: a.comment,
                      ));
                  _clearError('address');
                  _clearError('pin');
                },
              ),
          ]),
        ),
      ],
      const SizedBox(height: 16),
      KeyedSubtree(
        key: _addressKey,
        child: Semantics(
          label: l.checkoutAddressTitle,
          child: DGField(
            fieldKey: const ValueKey('address-input'),
            icon: 'pin',
            hint: l.checkoutAddressPlaceholder,
            value: draft.address ?? '',
            error: errors['address'],
            focusNode: _addressFocus,
            autofillHints: const [AutofillHints.fullStreetAddress],
            onChanged: (v) {
              _draft.update((d) => d.copyWith(address: v, clearAddressId: true));
              _clearError('address');
            },
          ),
        ),
      ),
      const SizedBox(height: 16),
      KeyedSubtree(
        key: _pinKey,
        child: SizedBox(
          height: 220,
          child: Stack(children: [
            Positioned.fill(
              child: AppMap(
                key: const ValueKey('address-map'),
                pins: pins,
                labels: true,
                semanticLabel: l.checkoutMapAddress,
                focus: coords == null ? null : LatLng(coords.lat, coords.lng),
                onPick: (lat, lng) {
                  _draft.update((d) => d.copyWith(lat: lat, lng: lng, clearAddressId: true));
                  _clearError('pin');
                },
              ),
            ),
            Positioned(
              left: 12,
              right: 56,
              bottom: 12,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xE6FFFFFF), borderRadius: BorderRadius.circular(8)),
                  child: Text(coords == null ? l.checkoutPinSet : l.checkoutPinMove, style: const TextStyle(fontSize: 12, color: DG.ink2)),
                ),
              ),
            ),
          ]),
        ),
      ),
      const SizedBox(height: 4),
      Wrap(spacing: 16, crossAxisAlignment: WrapCrossAlignment.center, children: [
        TextButton.icon(
          key: const ValueKey('my-location'),
          onPressed: _myLocation,
          style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: DG.primaryD, padding: const EdgeInsets.symmetric(horizontal: 4)),
          icon: const DGIcon('locate', size: 16, color: DG.primaryD),
          label: Text(l.checkoutMyLocation, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ),
        if (geoMsg != null) Text(geoMsg!, style: const TextStyle(fontSize: 12, color: DG.ink2)),
        if (errors['pin'] != null) Text(errors['pin']!, key: const ValueKey('pin-error'), style: const TextStyle(fontSize: 12, color: DG.danger)),
      ]),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, c) {
        final cols = c.maxWidth >= 900 ? 4 : 2;
        final w = (c.maxWidth - 14 * (cols - 1)) / cols;
        return Wrap(spacing: 14, runSpacing: 14, children: [
          SizedBox(width: w, child: small(l.checkoutApartment, draft.apartment, l.checkoutApartmentPh, 20, (v) => _draft.update((d) => d.copyWith(apartment: v)))),
          SizedBox(width: w, child: small(l.checkoutEntrance, draft.entrance, '2', 10, (v) => _draft.update((d) => d.copyWith(entrance: v)))),
          SizedBox(width: w, child: small(l.checkoutFloor, draft.floor, '7', 10, (v) => _draft.update((d) => d.copyWith(floor: v)))),
          SizedBox(width: w, child: small(l.checkoutIntercom, draft.intercom, '45K', 20, (v) => _draft.update((d) => d.copyWith(intercom: v)))),
        ]);
      }),
      const SizedBox(height: 16),
      DGField(
        label: l.checkoutComment,
        hint: l.checkoutCommentPh,
        value: draft.courierComment ?? '',
        multiline: true,
        maxLength: 300,
        onChanged: (v) => _draft.update((d) => d.copyWith(courierComment: v)),
      ),
      if (qd != null) ...[
        const SizedBox(height: 24),
        Container(
          key: const ValueKey('delivery-info'),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: DG.soft, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _IconText(
              icon: 'pin',
              iconColor: DG.primaryD,
              bold: true,
              text: l.checkoutCollectsKm(formatKm(qd.distanceKm, locale), shortBranchName(qd.branch.name)),
            ),
            const SizedBox(height: 12),
            _IconText(icon: 'clock', text: l.checkoutEta(qd.etaMinutes)),
            const SizedBox(height: 10),
            _IconText(
              icon: 'scooter',
              text: l.checkoutFeeLine(formatPrice(settingsFee ?? qd.deliveryFee, locale), formatPrice(qd.freeDeliveryThreshold, locale)),
            ),
          ]),
        ),
      ],
    ];
  }
}

class _IconText extends StatelessWidget {
  const _IconText({required this.icon, required this.text, this.iconColor = DG.primaryD, this.bold = false});
  final String icon;
  final String text;
  final Color iconColor;
  final bool bold;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(top: 1), child: DGIcon(icon, size: bold ? 18 : 16, color: iconColor)),
        const SizedBox(width: 10),
        Flexible(
          child: Text(text,
              style: TextStyle(fontSize: bold ? 14 : 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: DG.ink, height: 18 / 13)),
        ),
      ]);
}

/// Filial varianti (S16 `branch_option`): radio, nom, «Eng yaqin», masofa, manzil, ish vaqti, tayyor bo‘lish yoki yetishmovchilik.
class _BranchOptionCard extends ConsumerWidget {
  const _BranchOptionCard({required this.o, required this.on, required this.nearest, required this.prepMinutes, required this.onTap});
  final BranchOption o;
  final bool on;
  final bool nearest;
  final int prepMinutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final b = o.branch;
    final off = o.missing > 0;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: on,
      enabled: !off,
      button: true,
      child: Material(
        color: on ? DG.soft : DG.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: on ? DG.primary : DG.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('branch-option-${b.id}'),
          onTap: off ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.only(top: 2), child: DGRadioDot(on: on, disabled: off)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                        Text(shortBranchName(b.name), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: off ? DG.ink3 : DG.ink)),
                        if (nearest)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(color: DG.white, borderRadius: BorderRadius.circular(6)),
                            child: Text(l.checkoutNearest, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: DG.primaryD)),
                          ),
                      ]),
                    ),
                    if (b.distanceKm != null) ...[
                      const SizedBox(width: 12),
                      Text(formatKm(b.distanceKm!, locale), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: off ? DG.ink3 : DG.ink)),
                    ],
                  ]),
                  const SizedBox(height: 4),
                  Text(b.address, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: off ? DG.ink3 : DG.ink2)),
                  const SizedBox(height: 8),
                  Wrap(spacing: 16, runSpacing: 4, children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      DGIcon('clock', size: 14, color: off ? DG.ink3 : DG.primaryD),
                      const SizedBox(width: 6),
                      Text(b.is247 ? l.checkoutOpen247 : l.checkoutOpen, style: TextStyle(fontSize: 13, color: off ? DG.ink3 : DG.primaryD)),
                    ]),
                    off
                        ? Text(l.checkoutMissing(o.missing), style: const TextStyle(fontSize: 13, color: DG.danger))
                        : Text(l.checkoutReadyIn(prepMinutes), style: const TextStyle(fontSize: 13, color: DG.ink)),
                  ]),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _AddressChip extends StatelessWidget {
  const _AddressChip({required this.label, required this.on, required this.enabled, required this.onTap});
  final String label;
  final bool on;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        toggled: on,
        enabled: enabled,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: Material(
            color: on ? DG.ink : DG.white,
            shape: StadiumBorder(side: BorderSide(color: on ? DG.ink : DG.line2)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled ? onTap : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    DGIcon('pin', size: 14, color: on ? DG.white : DG.ink),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(label,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13, color: on ? DG.white : DG.ink)),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}

/// Qabul qiluvchi (S16/S17): standart — mijozning o‘zi; «boshqa odam» belgilansa — ism va telefon kiritiladi (sayt `Recipient`).
class _Recipient extends ConsumerWidget {
  const _Recipient({required this.errors, required this.onEdit});
  final Map<String, String> errors;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final d = ref.watch(checkoutDraftProvider) ?? const CheckoutDraft();
    final me = ref.watch(meProvider).value;
    final draft = ref.read(checkoutDraftProvider.notifier);
    final other = d.otherRecipient;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Semantics(header: true, child: Text(l.checkoutRecipient, style: DGText.section())),
      const SizedBox(height: 16),
      DGField(
        fieldKey: const ValueKey('recipient-name'),
        label: l.checkoutName,
        value: other ? d.recipientName ?? '' : me?.name ?? '',
        enabled: other,
        error: other ? errors['name'] : null,
        maxLength: 60,
        autofillHints: const [AutofillHints.name],
        onChanged: (v) {
          draft.update((x) => x.copyWith(recipientName: v));
          onEdit();
        },
      ),
      const SizedBox(height: 16),
      DGField(
        fieldKey: const ValueKey('recipient-phone'),
        label: l.checkoutPhone,
        hint: '+998 90 123-45-67',
        value: other ? d.recipientPhone ?? '' : formatPhone(me?.phone ?? ''),
        enabled: other,
        error: other ? errors['phone'] : null,
        keyboardType: TextInputType.phone,
        inputFormatters: [PhoneFormatter(withCode: true)],
        autofillHints: const [AutofillHints.telephoneNumber],
        onChanged: (v) {
          draft.update((x) => x.copyWith(recipientPhone: v));
          onEdit();
        },
      ),
      const SizedBox(height: 8),
      DGCheck(
        key: const ValueKey('other-recipient'),
        value: other,
        onChanged: (v) {
          draft.update((x) => x.copyWith(otherRecipient: v));
          onEdit();
        },
        child: Text(l.checkoutOtherRecipient, style: const TextStyle(fontSize: 14, color: DG.ink)),
      ),
    ]);
  }
}

