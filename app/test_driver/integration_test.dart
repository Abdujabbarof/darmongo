// `flutter drive` drayveri: integratsiya testlari natijasi va ekran rasmlari (reportData → build/integration_shots/*.png).
import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
      responseDataCallback: (data) async {
        if (data == null) return;
        final dir = Directory('build/integration_shots')..createSync(recursive: true);
        for (final e in data.entries) {
          if (e.key.startsWith('shot_') && e.value is String) {
            File('${dir.path}/${e.key.substring(5)}.png').writeAsBytesSync(base64Decode(e.value as String));
          }
        }
      },
    );
