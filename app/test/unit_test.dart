import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:darmongo/core/api/models.dart';
import 'package:darmongo/core/format.dart';
import 'package:darmongo/core/locale.dart';
import 'package:darmongo/features/branch/branch_state.dart';

void main() {
  group('format (web/lib/format.ts bilan bir xil)', () {
    test('narx: bo‘linmas bo‘shliq, uz/ru', () {
      expect(formatPrice(150000, 'uz'), '150 000 so‘m');
      expect(formatPrice(7300, 'ru'), '7 300 сум');
      expect(formatPrice(999, 'uz'), '999 so‘m');
      expect(formatPrice(1234567, 'uz'), '1 234 567 so‘m');
    });

    test('masofa: vergul bilan', () {
      expect(formatKm(1.15, 'uz'), '1,1 km');
      expect(formatKm(12, 'ru'), '12,0 км');
    });

    test('sana Toshkent vaqtida', () {
      final d = DateTime.utc(2026, 11, 9, 9, 2); // 14:02 Toshkent
      expect(formatDate(d, 'uz', time: true), '9-noyabr, 14:02');
      expect(formatDate(d, 'ru', year: true), '9 ноября 2026');
      expect(formatTime(d), '14:02');
    });

    test('telefon', () {
      expect(formatPhone('+998901234567'), '+998 90 123-45-67');
      expect(formatPhone('90123'), '+998 90 123');
      expect(formatPhoneLocal('901234567'), '90 123-45-67');
      expect(telHref('+998 71 200-00-00'), 'tel:+998712000000');
    });

    test('filial nomlari', () {
      expect(shortBranchName('DarmonGo — Yunusobod (DG-01)'), 'Yunusobod (DG-01)');
      expect(branchDisplayName('DarmonGo — Yunusobod (DG-01)'), 'DarmonGo Yunusobod (DG-01)');
    });
  });

  group('tanlangan filial (dg_branch)', () {
    test('saqlangan qiymat o‘qiladi va chosen = true', () {
      const v = SelectedBranch(id: 3, name: 'DarmonGo — Minor', is247: true, chosen: true, mode: BranchMode.delivery, lat: 41.3, lng: 69.2);
      final back = SelectedBranch.decode('{"id":3,"name":"DarmonGo — Minor","is247":true,"mode":"delivery","lat":41.3,"lng":69.2}')!;
      expect(back.id, v.id);
      expect(back.chosen, isTrue);
      expect(back.mode, BranchMode.delivery);
      expect(back.lat, 41.3);
    });

    test('buzilgan qiymat — null (standart DG-01 ishlatiladi)', () {
      expect(SelectedBranch.decode(null), isNull);
      expect(SelectedBranch.decode('{'), isNull);
      expect(SelectedBranch.decode('{"id":0,"name":"x"}'), isNull);
      expect(SelectedBranch.decode('{"id":"1","name":"x"}'), isNull);
    });
  });

  test('qurilma tili: ru bo‘lsa ru, aks holda uz (APP_TZ §4)', () {
    expect(LocaleNotifier.deviceLang(const [Locale('ru', 'RU')]), 'ru');
    expect(LocaleNotifier.deviceLang(const [Locale('en')]), 'uz');
    expect(LocaleNotifier.deviceLang(const [Locale('uz')]), 'uz');
    expect(LocaleNotifier.deviceLang(const []), 'uz');
  });

  test('modellar API javobidan', () {
    final b = Branch.fromJson({'id': 1, 'code': 'DG-01', 'name': 'n', 'lat': 41, 'lng': 69, 'status': 'active', 'is_24_7': true, 'distance_km': 1.2});
    expect(b.isActive, isTrue);
    expect(b.lat, 41.0);
    expect(b.distanceKm, 1.2);
    final p = PagesList.fromJson({
      'groups': {
        'docs': [
          {'slug': 'offer', 'group': 'docs', 'title': 'Ommaviy oferta', 'title_ru': 'Публичная оферта'},
        ],
      },
    });
    expect(p.find('offer')!.titleFor('ru'), 'Публичная оферта');
    expect(p.find('offer')!.titleFor('uz'), 'Ommaviy oferta');
  });
}
