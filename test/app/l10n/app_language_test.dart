import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/l10n/app_language.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('resolveAppLocale', () {
    test('bahasa utama HP Inggris → Inggris', () {
      expect(resolveAppLocale(const [Locale('en', 'US')]), const Locale('en'));
      expect(resolveAppLocale(const [Locale('en', 'GB')]), const Locale('en'));
    });

    test('Indonesia & bahasa lain → Indonesia', () {
      for (final locales in [
        const [Locale('id', 'ID')],
        const [Locale('ja', 'JP'), Locale('en', 'US')],
        const [Locale('jv')],
        const <Locale>[],
        null,
      ]) {
        expect(
          resolveAppLocale(locales),
          const Locale('id'),
          reason: '$locales',
        );
      }
    });
  });

  test('nilai tersimpan rusak = ikut HP', () {
    expect(AppLanguage.fromName('en'), AppLanguage.en);
    expect(AppLanguage.fromName('fr'), AppLanguage.system);
    expect(AppLanguage.fromName(null), AppLanguage.system);
  });

  test('ARB id & en punya kunci teks yang sama', () {
    Set<String> keysOf(String path) {
      final json = jsonDecode(File(path).readAsStringSync());
      if (json is! Map<String, Object?>) fail('$path bukan objek JSON');
      return json.keys.where((key) => !key.startsWith('@')).toSet();
    }

    final id = keysOf('lib/l10n/app_id.arb');
    final en = keysOf('lib/l10n/app_en.arb');
    expect(en.difference(id), isEmpty, reason: 'hanya ada di en');
    expect(id.difference(en), isEmpty, reason: 'belum diterjemahkan ke en');
  });
}
