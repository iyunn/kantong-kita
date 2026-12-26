import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/theme/app_theme.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/app_typography.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:kantong_kita/app/theme/token_text_scale.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final preset in ThemePreset.values) {
    test('ThemeData ${preset.name} memakai token', () {
      final tokens = preset.tokens;
      final theme = buildThemeData(tokens);

      expect(theme.extension<AppTokens>(), tokens);
      expect(theme.brightness, tokens.brightness);
      expect(theme.colorScheme.brightness, tokens.brightness);
      expect(theme.scaffoldBackgroundColor, tokens.colors.canvas);
      expect(theme.colorScheme.primary, tokens.colors.accent);
      expect(theme.colorScheme.onPrimary, tokens.colors.textOnAccent);
      expect(theme.colorScheme.error, tokens.colors.danger);
      // Flat (D-09).
      expect(theme.cardTheme.elevation, 0);
      expect(theme.colorScheme.surfaceTint.a, 0);
    });
  }

  testWidgets('context.tokens membaca tema aktif', (tester) async {
    late AppTokens read;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildThemeData(ThemePreset.midnight.tokens),
        home: Builder(
          builder: (context) {
            read = context.tokens;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(read, ThemePreset.midnight.tokens);
  });

  testWidgets('textScale dikalikan ke skala teks', (tester) async {
    final tokens = ThemePreset.daylight.tokens.copyWith(
      typography: const AppTypography(textScale: 1.2),
    );
    late TextScaler scaler;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildThemeData(tokens),
        builder: (context, child) =>
            TokenTextScale(child: child ?? const SizedBox.shrink()),
        home: Builder(
          builder: (context) {
            scaler = MediaQuery.textScalerOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(scaler.scale(10), closeTo(12, 0.001));
  });
}
