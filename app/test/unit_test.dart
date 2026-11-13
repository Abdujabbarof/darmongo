import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

import 'package:darmongo/core/api/models.dart';
import 'package:darmongo/core/format.dart';
import 'package:darmongo/core/locale.dart';
import 'package:darmongo/core/routing.dart';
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

  group('S20 kuryer yo‘li (web/lib/route.ts bilan bir xil)', () {
    test('routeFromOsrm: [lng, lat] → LatLng, filial va uy chetlarga', () {
      const from = LatLng(41.31221, 69.27112);
      const to = LatLng(41.31108, 69.27969);
      final osrm = {
        'code': 'Ok',
        'routes': [
          {
            'geometry': {
              'coordinates': [
                [69.2712, 41.3123],
                [69.2797, 41.3123],
                [69.2797, 41.3111],
              ],
            },
          },
        ],
      };
      expect(routeFromOsrm(osrm, from, to), const [from, LatLng(41.3123, 69.2712), LatLng(41.3123, 69.2797), LatLng(41.3111, 69.2797), to]);
      expect(routeFromOsrm({'code': 'NoRoute', 'routes': []}, from, to), isNull);
      expect(
          routeFromOsrm({
            'code': 'Ok',
            'routes': [
              {
                'geometry': {
                  'coordinates': [
                    [69.27, 41.31],
                  ],
                },
              },
            ],
          }, from, to),
          isNull);
      expect(routeFromOsrm(null, from, to), isNull);
      expect(routeFromOsrm('xato', from, to), isNull);
    });

    test('pointAlong: masofa bo‘yicha ulush', () {
      const l = [LatLng(0, 0), LatLng(0, 1), LatLng(1, 1)];
      expect(pointAlong(l, 0), const LatLng(0, 0));
      expect(pointAlong(l, 0.25), const LatLng(0, 0.5));
      expect(pointAlong(l, 0.75), const LatLng(0.5, 1));
      expect(pointAlong(l, 1), const LatLng(1, 1));
      expect(pointAlong(l, 7), const LatLng(1, 1));
      expect(pointAlong(l, double.nan), const LatLng(0, 0));
      expect(pointAlong(const [LatLng(0, 0), LatLng(0, 0), LatLng(0, 2)], 0.5), const LatLng(0, 1));
    });
  });
}
