import 'package:flutter/foundation.dart' show LicenseRegistry;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/licenses.dart';
import 'package:kantong_kita/app/theme/app_typography.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('setiap font yang bisa dipilih punya file lisensi OFL', () async {
    for (final font in AppTypography.availableFonts) {
      final path = fontLicenses[font];
      expect(path, isNotNull, reason: font);
      final text = await rootBundle.loadString(path!);
      expect(text, contains('SIL Open Font License'), reason: font);
    }
  });

  test('lisensi ikon Phosphor (MIT) dibundel', () async {
    final text = await rootBundle.loadString(fontLicenses[phosphorIcons]!);
    expect(text, contains('MIT License'));
  });

  test('lisensi font masuk daftar lisensi app', () async {
    LicenseRegistry.reset();
    registerFontLicenses();
    final packages = await LicenseRegistry.licenses
        .expand((entry) => entry.packages)
        .toList();
    expect(packages, containsAll(AppTypography.availableFonts));
    expect(packages, contains(phosphorIcons));
  });
}
