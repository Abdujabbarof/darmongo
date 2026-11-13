// Narx, sana va matn formatlari — web/lib/format.ts bilan bir xil (WEB_TZ §7). Bo‘linmas bo‘shliq — U+00A0.

const nbsp = ' ';

String groupThousands(num n) {
  final s = n.round().abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(nbsp);
    b.write(s[i]);
  }
  return b.toString();
}

String formatPrice(num n, String locale) => '${groupThousands(n)}$nbsp${locale == 'ru' ? 'сум' : 'so‘m'}';

String formatKm(num v, String locale) => '${v.toStringAsFixed(1).replaceAll('.', ',')}$nbsp${locale == 'ru' ? 'км' : 'km'}';

const _uzMonths = ['yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun', 'iyul', 'avgust', 'sentabr', 'oktabr', 'noyabr', 'dekabr'];
const _ruMonths = ['января', 'февраля', 'марта', 'апреля', 'мая', 'июня', 'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'];

/// Hozirgi vaqt — testlarda qotiriladi («Bugun», «Kecha» guruhlari va golden barqarorligi uchun).
DateTime Function() appNow = DateTime.now;

/// Toshkent kuni bo‘yicha: 0 — bugun, 1 — kecha, aks holda null (sayt `relDay`).
int? relDay(DateTime d) {
  DateTime day(DateTime x) {
    final t = tashkent(x);
    return DateTime.utc(t.year, t.month, t.day);
  }

  final diff = day(appNow()).difference(day(d)).inDays;
  return diff == 0 || diff == 1 ? diff : null;
}

/// Toshkent vaqti (UTC+5, yozgi vaqt yo‘q).
DateTime tashkent(DateTime d) => d.toUtc().add(const Duration(hours: 5));

String _two(int v) => v.toString().padLeft(2, '0');

/// «9-noyabr, 14:02» / «9 ноября, 14:02»; year — «9-noyabr 2026».
String formatDate(DateTime d, String locale, {bool time = false, bool year = false}) {
  final t = tashkent(d);
  var out = locale == 'ru' ? '${t.day} ${_ruMonths[t.month - 1]}' : '${t.day}-${_uzMonths[t.month - 1]}';
  if (year) out += ' ${t.year}';
  if (time) out += ', ${_two(t.hour)}:${_two(t.minute)}';
  return out;
}

String formatTime(DateTime d) {
  final t = tashkent(d);
  return '${_two(t.hour)}:${_two(t.minute)}';
}

/// «+998 71 200-00-00» → «tel:+998712000000».
String telHref(String phone) => 'tel:${phone.replaceAll(RegExp(r'[^\d+]'), '')}';

/// Telefon: «+998 90 123-45-67».
String formatPhone(String v) {
  var d = v.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('998')) d = d.substring(3);
  if (d.length > 9) d = d.substring(0, 9);
  if (d.isEmpty) return '';
  return '+998 ${formatPhoneLocal(d)}';
}

/// 9 ta raqam → «90 123-45-67» (maydon ichida, +998 alohida).
String formatPhoneLocal(String digits) {
  final d = digits.length > 9 ? digits.substring(0, 9) : digits;
  final parts = <String>[
    if (d.isNotEmpty) d.substring(0, d.length.clamp(0, 2)),
    if (d.length > 2) d.substring(2, d.length.clamp(2, 5)),
    if (d.length > 5) d.substring(5, d.length.clamp(5, 7)),
    if (d.length > 7) d.substring(7, d.length.clamp(7, 9)),
  ];
  var out = parts.isNotEmpty ? parts[0] : '';
  if (parts.length > 1) out += ' ${parts[1]}';
  if (parts.length > 2) out += '-${parts[2]}';
  if (parts.length > 3) out += '-${parts[3]}';
  return out;
}

/// «DarmonGo — Yunusobod (DG-01)» → «Yunusobod (DG-01)».
String shortBranchName(String name) => name.replaceFirst(RegExp(r'^DarmonGo\s*[—–-]\s*'), '');

/// «DarmonGo — Yunusobod (DG-01)» → «DarmonGo Yunusobod (DG-01)».
String branchDisplayName(String name) => name.replaceFirst(RegExp(r'^DarmonGo\s*[—–-]\s*'), 'DarmonGo ');
