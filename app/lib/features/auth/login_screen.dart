// S21 → S21b → S21c: telefon → SMS kod → (yangi yoki ismsiz mijozga) «Tanishib olaylik». Sayt `components/auth/LoginFlow.tsx`.
// POST /auth/otp/request, POST /auth/otp/verify (token — secure storage, D-62), PATCH /me {name, lang}, PATCH /me/settings.
// Ekran `context.push<bool>('/login')` bilan ochiladi: muvaffaqiyatli kirishda `true` qaytaradi (chaqirgan joy davom etadi).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/api/models.dart';
import '../../core/format.dart';
import '../../core/locale.dart';
import '../../core/session.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_bars.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/app_localizations.dart';
import '../checkout/checkout_data.dart';
import '../checkout/parts.dart';

enum _Step { phone, code, profile }

const _resend = 60;

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  _Step step = _Step.phone;
  String phone = '';
  bool terms = true;
  String code = '';
  int left = 0;
  String? error;
  bool busy = false;
  String name = '';
  late String lang = ref.read(localeProvider).languageCode;
  bool marketing = false;
  Timer? _timer;
  final _codeController = TextEditingController();
  final _codeFocus = FocusNode();

  String get e164 => '+998${phoneDigits(phone)}';

  @override
  void initState() {
    super.initState();
    _codeFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  String _fail(Object e) {
    final l = L.of(context);
    final c = e is ApiException ? e.code : 'network_error';
    return switch (c) {
      'otp_invalid' => l.loginCodeWrong,
      'terms_required' => l.loginTermsRequired,
      'rate_limited' => l.loginRateLimited,
      'validation_error' => l.loginPhoneInvalid,
      _ => l.loginNetworkError,
    };
  }

  void _startTimer() {
    _timer?.cancel();
    left = _resend;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => left = left > 0 ? left - 1 : 0);
      if (left == 0) t.cancel();
    });
  }

  Future<void> _requestCode() async {
    final l = L.of(context);
    setState(() => error = null);
    if (!isValidPhone(phone)) return setState(() => error = l.loginPhoneInvalid);
    if (!terms) return setState(() => error = l.loginTermsRequired);
    setState(() => busy = true);
    try {
      await ref.read(apiProvider).post('/auth/otp/request', body: {'phone': e164});
      if (!mounted) return;
      setState(() {
        step = _Step.code;
        code = '';
        _codeController.clear();
        busy = false;
      });
      _startTimer();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _codeFocus.requestFocus();
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = _fail(e);
        });
      }
    }
  }

  Future<void> _verify() async {
    final l = L.of(context);
    if (code.length != 4) return setState(() => error = l.loginCodeIncomplete);
    if (busy) return;
    setState(() {
      error = null;
      busy = true;
    });
    try {
      final r =
          await ref
                  .read(apiProvider)
                  .post('/auth/otp/verify', body: {'phone': e164, 'code': code, 'lang': ref.read(localeProvider).languageCode, 'accept_terms': terms})
              as Map<String, dynamic>;
      final token = r['access_token'];
      if (token is! String || token.isEmpty) throw const ApiException(0, 'unknown');
      final session = ref.read(sessionProvider.notifier);
      await session.signIn(token);
      final customer = r['customer'] is Map<String, dynamic> ? r['customer'] as Map<String, dynamic> : const <String, dynamic>{};
      final customerName = customer['name'] is String ? customer['name'] as String : '';
      unawaited(_loadMe());
      if (!mounted) return;
      if (r['profile_complete'] == true && customerName.isNotEmpty) {
        context.pop(true);
        return;
      }
      setState(() {
        name = customerName;
        step = _Step.profile;
        busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = _fail(e);
        code = '';
        _codeController.clear();
      });
      _codeFocus.requestFocus();
    }
  }

  /// To‘liq profil (hisoblagichlar bilan) — sessiyaga; xato bo‘lsa jim (keyingi ekranlar o‘zi so‘raydi).
  Future<void> _loadMe() async {
    try {
      final me = Me.fromJson(await ref.read(apiProvider).get('/me') as Map<String, dynamic>);
      if (mounted) ref.read(sessionProvider.notifier).updateMe(me);
    } catch (_) {}
  }

  Future<void> _saveProfile() async {
    final l = L.of(context);
    final n = name.trim();
    if (n.isEmpty || n.length > 60) return setState(() => error = l.loginNameRequired);
    setState(() {
      error = null;
      busy = true;
    });
    try {
      final api = ref.read(apiProvider);
      await api.patch('/me', body: {'name': n, 'lang': lang});
      if (marketing) await api.patch('/me/settings', body: {'marketing_opt_in': true});
      await ref.read(localeProvider.notifier).set(lang, sync: false);
      await _loadMe();
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = _fail(e);
        });
      }
    }
  }

  void _back() {
    if (step == _Step.code) {
      setState(() {
        step = _Step.phone;
        error = null;
      });
    } else {
      context.pop(step == _Step.profile);
    }
  }

  void _onCode(String v) {
    final d = v.replaceAll(RegExp(r'\D'), '');
    setState(() {
      code = d.length > 4 ? d.substring(0, 4) : d;
      error = null;
    });
    if (code.length == 4) _verify();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return PopScope(
      canPop: step == _Step.phone,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: InnerAppBar(title: l.loginMetaTitle, onBack: _back),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(DG.pad, 8, DG.pad, 32),
            children: switch (step) {
              _Step.phone => _phoneStep(l),
              _Step.code => _codeStep(l),
              _Step.profile => _profileStep(l),
            },
          ),
        ),
      ),
    );
  }

  static const _h1 = TextStyle(fontSize: 26, fontWeight: FontWeight.w800, height: 32 / 26, color: DG.ink);
  static const _sub = TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14);
  static const _label = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: DG.ink2);

  Widget _error() => error == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Semantics(
            liveRegion: true,
            child: Row(
              key: const ValueKey('login-error'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: DGIcon('alert', size: 16, color: DG.danger),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    error!,
                    style: const TextStyle(fontSize: 13, color: DG.danger, height: 18 / 13),
                  ),
                ),
              ],
            ),
          ),
        );

  List<Widget> _phoneStep(L l) => [
    const SizedBox(height: 16),
    Semantics(header: true, child: Text(l.loginTitle, style: _h1)),
    const SizedBox(height: 4),
    Text(l.loginSubtitle, style: _sub),
    const SizedBox(height: 20),
    Text(l.loginPhone, style: _label),
    const SizedBox(height: 10),
    _PhoneInput(
      value: phone,
      error: error != null,
      label: l.loginPhone,
      onChanged: (v) => setState(() {
        phone = v;
        error = null;
      }),
      onSubmit: _requestCode,
    ),
    const SizedBox(height: 16),
    DGCheck(
      key: const ValueKey('login-terms'),
      value: terms,
      alignTop: true,
      onChanged: (v) => setState(() => terms = v),
      child: LinkText(
        l.loginTerms,
        style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14),
        onTap: () => context.push('/doc/offer'),
      ),
    ),
    _error(),
    const SizedBox(height: 20),
    DGButton(key: const ValueKey('login-request'), label: l.loginGetCode, height: 54, fontSize: 16, expand: true, busy: busy, onPressed: _requestCode),
    const SizedBox(height: 20),
    Text(
      l.loginAutoRegister,
      style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13),
    ),
  ];

  List<Widget> _codeStep(L l) {
    final mm = left ~/ 60;
    final ss = (left % 60).toString().padLeft(2, '0');
    Widget link(String text, VoidCallback onTap, {Key? key}) => Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        key: key,
        onPressed: onTap,
        style: TextButton.styleFrom(minimumSize: const Size(44, 44), padding: EdgeInsets.zero, foregroundColor: DG.primaryD),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: DG.primaryD),
        ),
      ),
    );
    return [
      const SizedBox(height: 16),
      Semantics(header: true, child: Text(l.loginCodeTitle, style: _h1)),
      const SizedBox(height: 4),
      Text(l.loginCodeSent(formatPhone(e164)), style: _sub),
      link(l.loginChangePhone, _back),
      const SizedBox(height: 8),
      _CodeBoxes(controller: _codeController, focus: _codeFocus, code: code, error: error != null, label: l.loginCodeLegend, onChanged: _onCode),
      _error(),
      const SizedBox(height: 20),
      if (left > 0)
        Text(
          l.loginResendIn('$mm:$ss'),
          key: const ValueKey('login-resend-in'),
          style: const TextStyle(fontSize: 14, color: DG.ink3),
        )
      else
        link(l.loginResend, _requestCode, key: const ValueKey('login-resend')),
      const SizedBox(height: 16),
      DGButton(key: const ValueKey('login-verify'), label: l.loginConfirm, height: 54, fontSize: 16, expand: true, busy: busy, onPressed: _verify),
      const SizedBox(height: 20),
      Text(
        l.loginNoCode,
        style: const TextStyle(fontSize: 13, color: DG.ink2, height: 18 / 13),
      ),
    ];
  }

  List<Widget> _profileStep(L l) => [
    const SizedBox(height: 16),
    Semantics(header: true, child: Text(l.loginProfileTitle, style: _h1)),
    const SizedBox(height: 4),
    Text(l.loginProfileText, style: _sub),
    const SizedBox(height: 24),
    DGField(
      fieldKey: const ValueKey('login-name'),
      label: l.loginName,
      hint: l.loginNamePlaceholder,
      value: name,
      maxLength: 60,
      autofillHints: const [AutofillHints.givenName],
      textInputAction: TextInputAction.done,
      onChanged: (v) => setState(() {
        name = v;
        error = null;
      }),
    ),
    const SizedBox(height: 24),
    Text(l.loginLangLabel, style: _label),
    const SizedBox(height: 12),
    DGSegmented<String>(
      key: const ValueKey('login-lang'),
      semanticsLabel: l.loginLangLabel,
      height: 52,
      items: const [('uz', 'O‘zbekcha'), ('ru', 'Русский')],
      value: lang,
      onChanged: (v) => setState(() => lang = v),
    ),
    const SizedBox(height: 20),
    DGCheck(
      value: marketing,
      alignTop: true,
      onChanged: (v) => setState(() => marketing = v),
      child: Text(
        l.loginMarketing,
        style: const TextStyle(fontSize: 14, color: DG.ink2, height: 20 / 14),
      ),
    ),
    _error(),
    const SizedBox(height: 20),
    DGButton(key: const ValueKey('login-profile-save'), label: l.loginContinue, height: 54, fontSize: 16, expand: true, busy: busy, onPressed: _saveProfile),
  ];
}

/// Telefon maydoni (S21): chapda «+998», ajratgich, raqam «90 123-45-67».
class _PhoneInput extends StatefulWidget {
  const _PhoneInput({required this.value, required this.error, required this.label, required this.onChanged, required this.onSubmit});
  final String value;
  final bool error;
  final String label;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  State<_PhoneInput> createState() => _PhoneInputState();
}

class _PhoneInputState extends State<_PhoneInput> {
  late final _c = TextEditingController(text: widget.value);
  final _f = FocusNode();

  @override
  void initState() {
    super.initState();
    _f.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _c.dispose();
    _f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = widget.error
        ? DG.danger
        : _f.hasFocus
        ? DG.primaryD
        : DG.line2;
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: DG.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: _f.hasFocus ? 1.4 : 1),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 18, right: 16),
            child: Text(
              '+998',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DG.ink),
            ),
          ),
          Container(width: 1, height: 26, color: DG.line2),
          Expanded(
            child: Semantics(
              label: widget.label,
              child: TextField(
                key: const ValueKey('login-phone'),
                controller: _c,
                focusNode: _f,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [PhoneFormatter()],
                textInputAction: TextInputAction.done,
                onChanged: widget.onChanged,
                onSubmitted: (_) => widget.onSubmit(),
                style: const TextStyle(fontSize: 16, color: DG.ink),
                decoration: const InputDecoration(
                  hintText: '90 123-45-67',
                  hintStyle: TextStyle(fontSize: 16, color: DG.ink3),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// SMS kod (S21b): bitta yashirin maydon (SMS’dan avtomatik to‘ldirish va nusxa qo‘yish uchun) va 4 ta katak.
class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({required this.controller, required this.focus, required this.code, required this.error, required this.label, required this.onChanged});
  final TextEditingController controller;
  final FocusNode focus;
  final String code;
  final bool error;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final active = code.length.clamp(0, 3);
    return SizedBox(
      height: 72,
      child: Stack(
        children: [
          // Kataklar forma markazida (sayt W-55); sarlavha va matnlar chapda qoladi
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 68),
                    child: Container(
                      key: ValueKey('login-cell-$i'),
                      height: 72,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: DG.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: error
                              ? DG.danger
                              : focus.hasFocus && i == active
                              ? DG.primary
                              : DG.line2,
                          width: focus.hasFocus && i == active ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        i < code.length ? code[i] : '',
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600, color: DG.ink),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          Positioned.fill(
            child: TextField(
              key: const ValueKey('login-code'),
              controller: controller,
              focusNode: focus,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
              onChanged: onChanged,
              showCursor: false,
              enableInteractiveSelection: false,
              style: const TextStyle(color: Colors.transparent, fontSize: 1),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: const TextStyle(color: Colors.transparent, fontSize: 1),
                floatingLabelBehavior: FloatingLabelBehavior.never,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                counterText: '',
                filled: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
