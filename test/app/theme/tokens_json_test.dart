import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/theme/app_colors.dart';
import 'package:kantong_kita/app/theme/app_shape.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/app_typography.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/app/theme/icon_weight.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final midnight = ThemePreset.midnight.tokens;
  final daylight = ThemePreset.daylight.tokens;

  group('hex', () {
    test('ke hex: tanpa alfa bila penuh, dengan alfa bila transparan', () {
      expect(colorToHex(const Color(0xFF5B3FF0)), '#5B3FF0');
      expect(colorToHex(const Color(0x805B3FF0)), '#805B3FF0');
    });

    test('dari hex: 6 & 8 digit, # boleh tidak ada', () {
      expect(colorFromHex('#5b3ff0'), const Color(0xFF5B3FF0));
      expect(colorFromHex('805B3FF0'), const Color(0x805B3FF0));
      expect(colorFromHex(' #FFFFFF '), const Color(0xFFFFFFFF));
    });

    test('hex rusak = null', () {
      for (final bad in ['', '#FFF', '#GGGGGG', 'merah', '#1234567']) {
        expect(colorFromHex(bad), isNull, reason: bad);
      }
    });
  });

  group('AppTokens JSON', () {
    test('bolak-balik setiap preset tanpa perubahan', () {
      for (final preset in ThemePreset.values) {
        final Object? json = jsonDecode(jsonEncode(preset.tokens.toJson()));
        // Fallback sengaja preset lain: semua nilai harus datang dari JSON.
        final other = preset == ThemePreset.midnight ? daylight : midnight;
        expect(
          AppTokens.fromJson(json, fallback: other),
          preset.tokens,
          reason: preset.name,
        );
      }
    });

    test('JSON sebagian: hanya nilai yang ada yang berubah', () {
      final tokens = AppTokens.fromJson(const {
        'colors': {'accent': '#FF0000'},
        'shape': {'pill': false, 'iconWeight': 'light'},
        'typography': {'fontDisplay': 'Plus Jakarta Sans'},
      }, fallback: midnight);

      expect(tokens.colors.accent, const Color(0xFFFF0000));
      expect(tokens.colors.surface, midnight.colors.surface);
      expect(tokens.shape.pill, isFalse);
      expect(tokens.shape.radiusMd, midnight.shape.radiusMd);
      expect(tokens.brightness, Brightness.dark);
      expect(tokens.shape.iconWeight, IconWeight.light);
      expect(tokens.typography.fontDisplay, 'Plus Jakarta Sans');
      expect(tokens.typography.fontBody, midnight.typography.fontBody);
    });

    test('nilai rusak memakai fallback, angka di luar rentang dipotong', () {
      final tokens = AppTokens.fromJson(const {
        'brightness': 'biru',
        'colors': {'accent': 'merah', 'surface': 12},
        'shape': {
          'radiusMd': 999,
          'radiusSm': -5,
          'borderWidth': 'tebal',
          'shadowLevel': 9,
          'iconWeight': 'tebal',
        },
        'typography': {
          'fontBody': '',
          'fontDisplay': 'Comic Sans',
          'textScale': 5,
        },
      }, fallback: daylight);

      expect(tokens.brightness, Brightness.light);
      expect(tokens.colors, daylight.colors);
      expect(tokens.shape.radiusMd, AppShape.radiusMdRange.max);
      expect(tokens.shape.radiusSm, 0);
      expect(tokens.shape.borderWidth, daylight.shape.borderWidth);
      expect(tokens.shape.shadowLevel, AppShape.maxShadowLevel);
      expect(tokens.shape.iconWeight, daylight.shape.iconWeight);
      expect(tokens.typography.fontBody, daylight.typography.fontBody);
      expect(tokens.typography.fontDisplay, daylight.typography.fontDisplay);
      expect(tokens.typography.textScale, AppTypography.textScaleMax);
    });

    test('bukan objek = fallback utuh', () {
      for (final json in <Object?>[null, 'x', 1, <Object>[]]) {
        expect(AppTokens.fromJson(json, fallback: midnight), midnight);
      }
    });
  });

  group('AppColors', () {
    test('wajib lengkap', () {
      expect(
        () => AppColors(const {ColorRole.canvas: Color(0xFF000000)}),
        throwsArgumentError,
      );
    });

    test('copyWith hanya mengganti peran yang diberikan', () {
      final changed = midnight.colors.copyWith({
        ColorRole.accent: const Color(0xFF00FF00),
      });
      expect(changed.accent, const Color(0xFF00FF00));
      expect(changed.canvas, midnight.colors.canvas);
      expect(changed, isNot(midnight.colors));
    });
  });

  test('lerp di ujung = token asal / tujuan', () {
    expect(midnight.lerp(daylight, 0), midnight);
    expect(midnight.lerp(daylight, 1), daylight);
    expect(midnight.lerp(null, 0.5), midnight);
  });
}
