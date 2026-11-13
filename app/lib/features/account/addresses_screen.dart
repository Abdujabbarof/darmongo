// S22b — Manzillarim (`GET /me/addresses`, o‘chirish — `DELETE /me/addresses/{id}` tasdiq bilan) va
// S22c — yangi manzil / tahrirlash (`POST` yoki `PATCH /me/addresses`). Sayt `components/account/Addresses.tsx`.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/geo.dart';
import '../../core/locale.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_sheet.dart';
import '../catalog/nav.dart';
import '../catalog/widgets.dart';
import '../checkout/checkout_data.dart';
import '../checkout/models.dart';
import '../checkout/parts.dart';
import 'account_data.dart';
import 'account_widgets.dart';

const addressLabels = ['home', 'work', 'other'];

String addressLabelName(L l, String label) => switch (label) {
      'home' => l.accountLabelHome,
      'work' => l.accountLabelWork,
      _ => l.accountLabelOther,
    };

/// «45-xonadon, 2-podyezd, 7-qavat, domofon 45K».
String addressExtra(L l, Address a) => [
      if (a.apartment.isNotEmpty) l.accountApartmentN(a.apartment),
      if (a.entrance.isNotEmpty) l.accountEntrance(a.entrance),
      if (a.floor.isNotEmpty) l.accountFloor(a.floor),
      if (a.intercom.isNotEmpty) l.accountIntercomN(a.intercom),
    ].join(', ');

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final async = ref.watch(addressesProvider);
    final items = async.value ?? const <Address>[];
    Widget add({bool primary = false}) => DGButton(
          key: const ValueKey('address-add'),
          label: l.accountAddAddress,
          icon: 'plus',
          kind: primary ? ButtonKind.primary : ButtonKind.outline,
          height: 50,
          expand: true,
          onPressed: () => pushIn(context, '/addresses/new'),
        );
    return AccountScaffold(
      title: l.accountAddresses,
      body: AccountList(
        listKey: const ValueKey('s22b'),
        title: l.accountAddresses,
        note: items.isNotEmpty ? l.accountAddressCount(items.length) : null,
        onRefresh: () => ref.refresh(addressesProvider.future),
        children: asyncBlock(
          async,
          onRetry: () => ref.invalidate(addressesProvider),
          data: (list) => list.isEmpty
              ? [EmptyState(icon: 'pin', title: l.accountNoAddresses, text: l.accountNoAddressesText, actions: [SizedBox(width: 280, child: add(primary: true))])]
              : [
                  for (final a in list) Padding(padding: const EdgeInsets.only(bottom: 14), child: _AddressCard(a: a)),
                  const SizedBox(height: 10),
                  add(),
                ],
        ),
      ),
    );
  }
}

class _AddressCard extends ConsumerWidget {
  const _AddressCard({required this.a});
  final Address a;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final extra = addressExtra(l, a);
    return Container(
      key: ValueKey('address-card-${a.id}'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      decoration: BoxDecoration(
        color: DG.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: a.isDefault ? DG.primary : DG.line, width: a.isDefault ? 1.6 : 1),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(color: DG.soft, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: const DGIcon('pin', size: 18, color: DG.primaryD),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 10, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(addressLabelName(l, a.label), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: DG.ink)),
              if (a.isDefault) Tag(l.accountDefault),
              if (!a.inZone) Tag(l.accountOutOfZone, bg: DG.dangerT, fg: DG.danger),
            ]),
            const SizedBox(height: 6),
            Text(a.address, style: const TextStyle(fontSize: 14, color: DG.ink, height: 20 / 14)),
            if (extra.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(extra, style: const TextStyle(fontSize: 13, color: DG.ink3, height: 18 / 13)),
            ],
            Wrap(spacing: 8, children: [
              _LinkButton(key: ValueKey('address-edit-${a.id}'), label: l.accountEdit, color: DG.primaryD, bold: true, onTap: () => pushIn(context, '/addresses/${a.id}')),
              _LinkButton(key: ValueKey('address-delete-${a.id}'), label: l.accountDelete, color: DG.danger, onTap: () => _confirmDelete(context, ref, a)),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({super.key, required this.label, required this.color, required this.onTap, this.bold = false});
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool bold;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          foregroundColor: color,
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        child: Text(label, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.w600 : FontWeight.w400)),
      );
}

/// O‘chirish tasdig‘i (sayt Dialog): «Ha, o‘chirish» / «Ortga».
Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Address a) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _DeleteSheet(a: a),
    );

class _DeleteSheet extends ConsumerStatefulWidget {
  const _DeleteSheet({required this.a});
  final Address a;

  @override
  ConsumerState<_DeleteSheet> createState() => _DeleteSheetState();
}

class _DeleteSheetState extends ConsumerState<_DeleteSheet> {
  bool busy = false;
  bool err = false;

  Future<void> _delete() async {
    setState(() {
      busy = true;
      err = false;
    });
    try {
      await ref.read(accountRepoProvider).deleteAddress(widget.a.id);
      ref.invalidate(addressesProvider);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          err = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DG.pad + 4, 0, DG.pad + 4, 16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SheetHandle(),
          const SizedBox(height: 12),
          Semantics(header: true, child: Text(l.accountDeleteTitle, style: DGText.sheetTitle())),
          const SizedBox(height: 8),
          Text(widget.a.address, style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14)),
          if (err) ...[
            const SizedBox(height: 12),
            Semantics(liveRegion: true, child: Text(l.accountSaveFailed, style: const TextStyle(fontSize: 13, color: DG.danger))),
          ],
          const SizedBox(height: 20),
          DGButton(key: const ValueKey('address-delete-confirm'), label: l.accountDeleteYes, kind: ButtonKind.danger, height: 52, expand: true, busy: busy, onPressed: _delete),
          const SizedBox(height: 12),
          DGButton(label: l.accountBack, kind: ButtonKind.outline, height: 52, expand: true, onPressed: () => Navigator.of(context).pop()),
        ]),
      ),
    );
  }
}

/// S22c — manzil matni, xaritada pin (bosish yoki «Joylashuvim») → `GET /geo/check`, nomi (Uy / Ish / Boshqa),
/// xonadon, podyezd, qavat, domofon, «Asosiy manzil qilish». [id] — tahrirlash (manzil ro‘yxatdan topiladi, alohida GET yo‘q).
class AddressFormScreen extends ConsumerWidget {
  const AddressFormScreen({super.key, this.id});
  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final title = id == null ? l.accountNewAddress : l.accountEditAddress;
    final async = ref.watch(addressesProvider);
    Widget body;
    if (async.hasValue) {
      final list = async.value!;
      final a = id == null ? null : list.where((x) => x.id == id).firstOrNull;
      body = id != null && a == null
          ? FullState(icon: 'pin', title: l.appNotFoundTitle, text: l.appNotFoundText)
          : _AddressForm(key: ValueKey('address-form-${a?.id}'), title: title, initial: a, first: list.isEmpty);
    } else if (async.hasError) {
      final e = async.error;
      body = e is ApiException && e.isUnauthorized
          ? const SizedBox.shrink()
          : ListView(padding: const EdgeInsets.all(DG.pad), children: [const SizedBox(height: 20), ErrorState(onRetry: () => ref.invalidate(addressesProvider))]);
    } else {
      body = ListView(padding: const EdgeInsets.all(DG.pad), children: const [
        Skeleton(height: 48, radius: 14),
        SizedBox(height: 14),
        Skeleton(height: 220, radius: 22),
      ]);
    }
    return AccountScaffold(title: title, body: body);
  }
}

class _AddressForm extends ConsumerStatefulWidget {
  const _AddressForm({super.key, required this.title, this.initial, this.first = false});
  final String title;
  final Address? initial;
  final bool first;

  @override
  ConsumerState<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends ConsumerState<_AddressForm> {
  late String address = widget.initial?.address ?? '';
  late ({double lat, double lng})? coords = widget.initial == null ? null : (lat: widget.initial!.lat, lng: widget.initial!.lng);
  late String label = addressLabels.contains(widget.initial?.label) ? widget.initial!.label : 'home';
  late String apartment = widget.initial?.apartment ?? '';
  late String entrance = widget.initial?.entrance ?? '';
  late String floor = widget.initial?.floor ?? '';
  late String intercom = widget.initial?.intercom ?? '';
  late bool isDefault = widget.initial?.isDefault ?? true;
  Map<String, String> errors = {};
  String? geoMsg;
  bool busy = false;

  final _addressKey = GlobalKey();
  final _pinKey = GlobalKey();

  Future<void> _myLocation() async {
    final l = L.of(context);
    setState(() => geoMsg = l.accountLocating);
    final r = await ref.read(geoServiceProvider).locate();
    if (!mounted) return;
    switch (r) {
      case GeoOk(:final lat, :final lng):
        setState(() {
          coords = (lat: lat, lng: lng);
          geoMsg = null;
          errors = {...errors}..remove('pin');
        });
      case GeoFail(:final reason):
        setState(() => geoMsg = reason == GeoFailReason.denied ? l.accountLocateDenied : l.accountLocateUnavailable);
    }
  }

  Future<void> _save() async {
    final l = L.of(context);
    final e = <String, String>{
      if (address.trim().isEmpty) 'address': l.accountAddressRequired,
      if (coords == null) 'pin': l.accountPinRequired,
    };
    setState(() => errors = e);
    if (e.isNotEmpty) {
      final target = e.containsKey('address') ? _addressKey : _pinKey;
      final ctx = target.currentContext;
      if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 250), alignment: 0.2);
      return;
    }
    setState(() => busy = true);
    try {
      await ref.read(accountRepoProvider).saveAddress(widget.initial?.id, {
        'label': label,
        'address': address.trim(),
        'lat': coords!.lat,
        'lng': coords!.lng,
        'apartment': apartment,
        'entrance': entrance,
        'floor': floor,
        'intercom': intercom,
        'is_default': isDefault,
      });
      ref.invalidate(addressesProvider);
      if (mounted) Navigator.of(context).maybePop();
    } catch (err) {
      if (!mounted) return;
      setState(() {
        busy = false;
        errors = {'form': err is ApiException && err.code == 'limit_reached' ? l.accountLimitReached : l.accountSaveFailed};
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final locale = ref.watch(localeProvider).languageCode;
    final c = coords;
    final check = c == null ? null : ref.watch(geoCheckProvider(c));
    final g = check?.value;
    Widget small(String lbl, String value, String hint, int max, ValueChanged<String> on) =>
        DGField(label: lbl, hint: hint, value: value, maxLength: max, onChanged: on);

    return ListView(
      key: const ValueKey('s22c'),
      padding: const EdgeInsets.fromLTRB(DG.pad, 0, DG.pad, 32),
      children: [
        PageHead(title: widget.title),
        KeyedSubtree(
          key: _addressKey,
          child: DGField(
            fieldKey: const ValueKey('address-text'),
            icon: 'search',
            hint: l.accountAddressPlaceholder,
            value: address,
            maxLength: 200,
            error: errors['address'],
            autofillHints: const [AutofillHints.fullStreetAddress],
            onChanged: (v) => setState(() {
              address = v;
              errors = {...errors}..remove('address');
            }),
          ),
        ),
        const SizedBox(height: 14),
        // Xarita (mobil 220, planshet 300): pastki chapda «Joylashuvim» va izoh — xarita ustida (dizayn S22c, sayt `Addresses.tsx`).
        KeyedSubtree(
          key: _pinKey,
          child: SizedBox(
            height: MediaQuery.sizeOf(context).width >= 600 ? 300 : 220,
            child: Stack(children: [
              Positioned.fill(
                child: AppMap(
                  key: const ValueKey('address-map'),
                  pins: [if (c != null) MapPinData(id: 'pin', lat: c.lat, lng: c.lng, label: l.accountHere, active: true, kind: PinKind.home)],
                  labels: true,
                  semanticLabel: l.accountMapLabel,
                  focus: c == null ? null : LatLng(c.lat, c.lng),
                  onPick: (lat, lng) => setState(() {
                    coords = (lat: lat, lng: lng);
                    errors = {...errors}..remove('pin');
                  }),
                ),
              ),
              Positioned(
                left: 12,
                right: 56,
                bottom: 12,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [BoxShadow(color: Color(0x1A0F2A33), blurRadius: 3, offset: Offset(0, 1))],
                    ),
                    child: DGButton(
                      key: const ValueKey('my-location'),
                      label: l.accountMyLocation,
                      icon: 'locate',
                      kind: ButtonKind.outline,
                      height: 44,
                      fontSize: 13,
                      onPressed: _myLocation,
                    ),
                  ),
                  const SizedBox(height: 6),
                  IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(color: const Color(0xD9FFFFFF), borderRadius: BorderRadius.circular(6)),
                      child: Text(c == null ? l.accountPinSet : l.accountPinMove, style: const TextStyle(fontSize: 11, color: DG.ink3, height: 16 / 11)),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
        if (errors['pin'] != null || geoMsg != null) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              errors['pin'] ?? geoMsg!,
              key: errors['pin'] != null ? const ValueKey('pin-error') : null,
              style: TextStyle(fontSize: 12, color: errors['pin'] != null ? DG.danger : DG.ink2, height: 16 / 12),
            ),
          ),
        ],
        if (g != null) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Container(
              key: const ValueKey('zone-status'),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(color: g.inZone ? DG.soft : DG.dangerT, borderRadius: BorderRadius.circular(14)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: DGIcon(g.inZone ? 'check' : 'alert', size: 16, strokeWidth: 2, color: g.inZone ? DG.primaryD : DG.danger),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    g.inZone && g.nearest != null
                        ? l.accountInZone(shortBranchName(g.nearest!.name), formatKm(g.nearest!.distanceKm ?? 0, locale))
                        : l.accountNotInZone,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: DG.ink, height: 18 / 13),
                  ),
                ),
              ]),
            ),
          ),
        ] else if (check != null && check.hasError) ...[
          const SizedBox(height: 12),
          AlertLine(l.commonNetworkError),
        ],
        const SizedBox(height: 24),
        Text(l.accountAddressName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.ink2)),
        const SizedBox(height: 4),
        Semantics(
          label: l.accountAddressName,
          container: true,
          child: Wrap(spacing: 8, children: [
            for (final v in addressLabels)
              DGChip(key: ValueKey('label-$v'), label: addressLabelName(l, v), selected: v == label, height: 36, onTap: () => setState(() => label = v)),
          ]),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(builder: (context, box) {
          final cols = box.maxWidth >= 900 ? 4 : 2;
          final w = (box.maxWidth - 14 * (cols - 1)) / cols;
          return Wrap(spacing: 14, runSpacing: 14, children: [
            SizedBox(width: w, child: small(l.accountApartment, apartment, '45', 20, (v) => apartment = v)),
            SizedBox(width: w, child: small(l.accountEntranceL, entrance, '2', 10, (v) => entrance = v)),
            SizedBox(width: w, child: small(l.accountFloorL, floor, '7', 10, (v) => floor = v)),
            SizedBox(width: w, child: small(l.accountIntercom, intercom, '45K', 20, (v) => intercom = v)),
          ]);
        }),
        const SizedBox(height: 12),
        // Asosiy manzilni o‘chirib bo‘lmaydi (boshqasini asosiy qilish kerak); birinchi manzil — doim asosiy (sayt).
        DGCheck(
          key: const ValueKey('make-default'),
          value: isDefault,
          onChanged: (widget.initial?.isDefault ?? false) || widget.first ? null : (v) => setState(() => isDefault = v),
          child: Text(l.accountMakeDefault, style: const TextStyle(fontSize: 14, color: DG.ink2)),
        ),
        if (errors['form'] != null) ...[
          const SizedBox(height: 8),
          AlertLine(errors['form']!, testKey: 'address-form-error'),
        ],
        const SizedBox(height: 16),
        DGButton(key: const ValueKey('address-save'), label: l.accountSaveAddress, height: 52, expand: true, busy: busy, onPressed: _save),
      ],
    );
  }
}
