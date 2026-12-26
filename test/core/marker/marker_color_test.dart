import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/app/theme/contrast.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_labels.dart';

void main() {
  test('12 warna: semua peran grafik, unik, lengkap', () {
    expect(markerColors, hasLength(12));
    expect(markerColors.toSet(), hasLength(12));
    expect(
      markerColors.toSet(),
      ColorRole.values.where((r) => r.group == ColorGroup.chart).toSet(),
    );
  });

  test('token tersimpan ↔ peran; kosong/tidak dikenal → tanpa warna', () {
    for (final role in markerColors) {
      expect(markerColorFromToken(markerColorToken(role)), role);
    }
    expect(markerColorToken(null), isNull);
    expect(markerColorFromToken(null), isNull);
    expect(markerColorFromToken(''), isNull);
    expect(markerColorFromToken('accent'), isNull);
    expect(markerColorFromToken('merah'), isNull);
  });

  test('ikon berwarna terbaca di latar penanda (≥3:1) di kedua preset', () {
    for (final preset in ThemePreset.values) {
      final colors = preset.tokens.colors;
      for (final role in <ColorRole?>[null, ...markerColors]) {
        final ratio = contrastRatio(
          markerForeground(colors, role),
          markerBackground(colors, role),
        );
        expect(
          ratio,
          greaterThanOrEqualTo(minNonTextContrast),
          reason: '${preset.name} ${role?.name ?? 'none'}',
        );
      }
    }
  });

  test('setiap warna punya nama unik di id dan en', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final names = [
        for (final role in <ColorRole?>[null, ...markerColors])
          markerColorLabel(role, l10n),
      ];
      expect(names.toSet(), hasLength(13), reason: '$locale');
    }
  });
}
