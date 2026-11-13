import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:darmongo/core/format.dart';
import 'package:darmongo/core/widgets/app_map.dart';

/// Barcha testlar uchun: haqiqiy shriftlar (golden’lar dizayn bilan solishtirilishi uchun), xarita plitkalarisiz.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  AppMap.tilesEnabled = false;
  // «Hozir» — fixture’lar sanasi (12-noyabr, Toshkent 15:00): «Bugun / Kecha» va golden’lar barqaror.
  appNow = () => DateTime.utc(2026, 11, 12, 10);
  for (final fam in ['Outfit', 'Onest']) {
    final loader = FontLoader(fam);
    for (final w in [400, 500, 600, 700, 800]) {
      final bytes = File('assets/fonts/$fam-$w.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }
  await testMain();
}
