import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/theme/contrast.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('rumus kontras WCAG', () {
    const black = Color(0xFF000000);
    const white = Color(0xFFFFFFFF);
    expect(contrastRatio(black, white), closeTo(21, 0.01));
    expect(contrastRatio(white, black), closeTo(21, 0.01));
    expect(contrastRatio(white, white), closeTo(1, 0.001));
  });

  test('mostReadableOn memilih warna paling kontras', () {
    const dark = Color(0xFF0B0D12);
    const light = Color(0xFFF2F4F8);
    expect(mostReadableOn(const Color(0xFFFF7A8C), [light, dark]), dark);
    expect(mostReadableOn(const Color(0xFF5B3FF0), [dark, light]), light);
  });

  for (final preset in ThemePreset.values) {
    group('preset ${preset.name} lolos AA', () {
      for (final check in contrastChecks) {
        final label = '${check.foreground.name} di ${check.background.name}';
        test(label, () {
          expect(
            check.ratioIn(preset.tokens.colors),
            greaterThanOrEqualTo(check.minimum),
            reason: '${preset.name}: $label',
          );
        });
      }
    });
  }
}
