import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_client.dart';
import '../../core/format.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/app_map.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../branch/branch_state.dart';
import '../startup/startup.dart';

/// S38 — Kontaktlar (saytdagidek): aloqa markazi (`GET /settings/public`), filiallar xaritasi (`GET /branches`), murojaat (`POST /feedback`).
class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final phone = ref.watch(publicSettingsProvider)?.supportPhone ?? '';
    final branches = ref.watch(branchesProvider(null)).value ?? const [];
    final pins = [
      for (final b in branches.where((b) => b.isActive)) MapPinData(id: b.id, lat: b.lat, lng: b.lng, label: shortBranchName(b.name)),
    ];
    return Scaffold(
      appBar: InnerAppBar(title: l.contactsTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(DG.pad, 20, DG.pad, 40),
        children: [
          Semantics(header: true, child: Text(l.contactsTitle, style: DGText.pageTitle())),
          const SizedBox(height: 20),
          if (phone.isNotEmpty)
            Material(
              color: DG.neutral,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => launchUrl(Uri.parse(telHref(phone))),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const DGIcon('phone', size: 18, color: DG.primaryD),
                      const SizedBox(width: 10),
                      Text(l.contactsCallCenter, style: const TextStyle(fontSize: 13, color: DG.ink2)),
                    ]),
                    const SizedBox(height: 12),
                    Text(phone, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(l.contactsCallCenterSub, style: DGText.caption),
                  ]),
                ),
              ),
            ),
          const SizedBox(height: 14),
          SizedBox(height: 240, child: AppMap(pins: pins, semanticLabel: l.contactsMapLabel)),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 44), foregroundColor: DG.primaryD),
              onPressed: () => context.push('/profile/soon/pharmacies'),
              child: Text(
                l.contactsAllPharmacies,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: DG.primaryD),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const ContactForm(),
        ],
      ),
    );
  }
}

const _topics = ['order', 'quality', 'delivery', 'partnership', 'other'];

class ContactForm extends ConsumerStatefulWidget {
  const ContactForm({super.key});

  @override
  ConsumerState<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends ConsumerState<ContactForm> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final order = TextEditingController();
  final message = TextEditingController();
  final _focus = {for (final f in ['name', 'phone', 'message']) f: FocusNode()};
  String? topic;
  bool consent = false;
  Map<String, String> errors = {};
  bool sending = false;
  bool failed = false;
  int? sentId;

  @override
  void dispose() {
    for (final c in [name, phone, order, message]) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  String _digits() => phone.text.replaceAll(RegExp(r'\D'), '');

  String _topicLabel(L l, String k) => switch (k) {
        'order' => l.contactsTopicOrder,
        'quality' => l.contactsTopicQuality,
        'delivery' => l.contactsTopicDelivery,
        'partnership' => l.contactsTopicPartnership,
        _ => l.contactsTopicOther,
      };

  Future<void> _submit() async {
    final l = L.of(context);
    final e = <String, String>{};
    if (name.text.trim().isEmpty) e['name'] = l.contactsErrName;
    if (_digits().length != 9) e['phone'] = l.contactsErrPhone;
    if (topic == null) e['topic'] = l.contactsErrTopic;
    if (message.text.trim().length < 5) e['message'] = l.contactsErrMessage;
    if (!consent) e['consent'] = l.contactsErrConsent;
    setState(() {
      errors = e;
      failed = false;
    });
    if (e.isNotEmpty) {
      for (final f in ['name', 'phone', 'message']) {
        if (e.containsKey(f)) {
          _focus[f]!.requestFocus();
          break;
        }
      }
      return;
    }
    setState(() => sending = true);
    try {
      final r = await ref.read(apiProvider).post('/feedback', body: {
        'name': name.text.trim(),
        'phone': '+998${_digits()}',
        'topic': topic,
        'order_number': order.text.trim(),
        'message': message.text.trim(),
        'consent': true,
      });
      setState(() => sentId = (r as Map<String, dynamic>)['id'] as int?);
    } on ApiException catch (err) {
      setState(() {
        if (err.code == 'consent_required') {
          errors = {'consent': l.contactsErrConsent};
        } else {
          failed = true;
        }
      });
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _pickTopic() async {
    final l = L.of(context);
    final v = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true, // kichik ekranda 9/16 cheklovi 5 ta mavzuga yetmaydi — kontent balandligida, kerak bo‘lsa aylanadi
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(DG.pad + 4, 0, DG.pad + 4, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SheetHandle(),
            const SizedBox(height: 10),
            Text(l.contactsTopic, style: DGText.sheetTitle()),
            const SizedBox(height: 6),
            for (final k in _topics)
              InkWell(
                onTap: () => Navigator.of(ctx).pop(k),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: DG.line))),
                  child: Row(children: [DGRadioDot(on: k == topic), const SizedBox(width: 12), Text(_topicLabel(l, k), style: const TextStyle(fontSize: 15))]),
                ),
              ),
          ]),
        ),
      ),
    );
    if (v != null) {
      setState(() {
        topic = v;
        errors.remove('topic');
      });
    }
  }

  Widget _label(String t) =>
      Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.ink2)));

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final box = BoxDecoration(borderRadius: BorderRadius.circular(24), border: Border.all(color: DG.line));
    if (sentId != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        decoration: box,
        child: Semantics(
          liveRegion: true,
          child: Column(children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: DG.soft, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const DGIcon('check', size: 30, color: DG.primaryD, strokeWidth: 2.2),
            ),
            const SizedBox(height: 20),
            Text(l.contactsSent, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(l.contactsSentText(sentId!), textAlign: TextAlign.center, style: DGText.small),
            const SizedBox(height: 24),
            DGButton(
              label: l.contactsSendAnother,
              kind: ButtonKind.outline,
              onPressed: () => setState(() {
                sentId = null;
                message.clear();
                order.clear();
                topic = null;
              }),
            ),
          ]),
        ),
      );
    }
    InputDecoration deco(String hint, String field) => InputDecoration(hintText: hint, errorText: errors[field]);
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
      decoration: box,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, child: Text(l.contactsFormTitle, style: DGText.sheetTitle())),
        const SizedBox(height: 8),
        Text(l.contactsFormSub, style: const TextStyle(fontSize: 14, color: DG.ink2)),
        const SizedBox(height: 24),
        _label(l.contactsName),
        TextField(
          controller: name,
          focusNode: _focus['name'],
          autofillHints: const [AutofillHints.name],
          textInputAction: TextInputAction.next,
          decoration: deco(l.contactsNamePh, 'name'),
        ),
        const SizedBox(height: 20),
        _label(l.contactsPhone),
        TextField(
          controller: phone,
          focusNode: _focus['phone'],
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, _PhoneFormatter()],
          textInputAction: TextInputAction.next,
          decoration: deco('90 123-45-67', 'phone').copyWith(
            prefixIcon: const Padding(padding: EdgeInsets.only(left: 16, right: 6), child: Text('+998', style: TextStyle(fontSize: 14))),
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          ),
        ),
        const SizedBox(height: 20),
        _label(l.contactsTopic),
        Semantics(
          button: true,
          label: '${l.contactsTopic}: ${topic == null ? l.contactsTopicPh : _topicLabel(l, topic!)}',
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _pickTopic,
            child: InputDecorator(
              isEmpty: topic == null,
              decoration: deco(l.contactsTopicPh, 'topic').copyWith(
                suffixIcon: const Padding(padding: EdgeInsets.only(right: 12), child: DGIcon('chev-d', size: 18)),
                suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
              ),
              child: Text(topic == null ? '' : _topicLabel(l, topic!), style: const TextStyle(fontSize: 14)),
            ),
          ),
        ),
        const SizedBox(height: 20),
        _label(l.contactsOrderNumber),
        TextField(controller: order, textInputAction: TextInputAction.next, decoration: deco(l.contactsOrderNumberPh, 'order')),
        const SizedBox(height: 20),
        _label(l.contactsMessage),
        TextField(controller: message, focusNode: _focus['message'], minLines: 4, maxLines: 8, decoration: deco(l.contactsMessagePh, 'message')),
        const SizedBox(height: 16),
        Semantics(
          checked: consent,
          child: InkWell(
            onTap: () => setState(() {
              consent = !consent;
              errors.remove('consent');
            }),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: Checkbox(
                    value: consent,
                    side: BorderSide(color: errors.containsKey('consent') ? DG.danger : DG.line2, width: 1.4),
                    onChanged: (v) => setState(() {
                      consent = v ?? false;
                      errors.remove('consent');
                    }),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(l.contactsConsent, style: const TextStyle(fontSize: 13, height: 18 / 13)),
                  ),
                ),
              ]),
            ),
          ),
        ),
        if (errors['consent'] != null)
          Padding(padding: const EdgeInsets.only(top: 4), child: Text(errors['consent']!, style: const TextStyle(fontSize: 13, color: DG.danger))),
        if (failed) ...[
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: DG.dangerT, borderRadius: BorderRadius.circular(12)),
              child: Text(l.contactsErrGeneric, style: const TextStyle(fontSize: 14, color: DG.danger)),
            ),
          ),
        ],
        const SizedBox(height: 24),
        DGButton(
          key: const ValueKey('contact-submit'),
          label: sending ? l.contactsSending : l.contactsSubmit,
          expand: true,
          busy: sending,
          onPressed: _submit,
        ),
      ]),
    );
  }
}

/// Raqamlar → «90 123-45-67» (9 ta raqamgacha; 998 bilan boshlansa — olib tashlanadi).
class _PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var d = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 9 && d.startsWith('998')) d = d.substring(3);
    if (d.length > 9) d = d.substring(0, 9);
    final t = formatPhoneLocal(d);
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  }
}
