import 'package:kantong_kita/app/theme/app_colors.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:material_ui/material_ui.dart';

/// Preset bawaan (STYLEGUIDE §2.2). Wajib lolos AA — dicek di
/// `test/app/theme/presets_contrast_test.dart`.
///
/// Nama enum = kunci `base_preset` di profil tema. Jangan mengganti nama tanpa migrasi.
enum ThemePreset {
  midnight,
  daylight;

  AppTokens get tokens => switch (this) {
    ThemePreset.midnight => _midnight,
    ThemePreset.daylight => _daylight,
  };

  /// Default saat mengikuti tema HP: gelap → Midnight, terang → Daylight.
  static ThemePreset forBrightness(Brightness brightness) =>
      brightness == Brightness.dark
      ? ThemePreset.midnight
      : ThemePreset.daylight;
}

final _midnight = AppTokens(
  brightness: Brightness.dark,
  colors: AppColors(const {
    ColorRole.canvas: Color(0xFF0B0D12),
    ColorRole.surface: Color(0xFF14171F),
    ColorRole.surfaceAlt: Color(0xFF1B1F2A),
    ColorRole.surfaceRaised: Color(0xFF20242F),
    ColorRole.line: Color(0xFF262B38),
    ColorRole.lineStrong: Color(0xFF677086),
    ColorRole.textPrimary: Color(0xFFF2F4F8),
    ColorRole.textSecondary: Color(0xFF9AA3B2),
    ColorRole.textOnAccent: Color(0xFF0B0D12),
    ColorRole.accent: Color(0xFF9D8CFF),
    ColorRole.accentSoft: Color(0xFF2A2550),
    ColorRole.income: Color(0xFF3DDC97),
    ColorRole.expense: Color(0xFFFF7A8C),
    ColorRole.transfer: Color(0xFF5CC8FF),
    ColorRole.adjustment: Color(0xFFB8C0CE),
    ColorRole.warning: Color(0xFFFFC857),
    ColorRole.danger: Color(0xFFFF7A8C),
    ColorRole.success: Color(0xFF3DDC97),
    ColorRole.navBar: Color(0xFF14171F),
    ColorRole.navActive: Color(0xFF9D8CFF),
    ColorRole.navInactive: Color(0xFF9AA3B2),
    ColorRole.chart1: Color(0xFF9D8CFF),
    ColorRole.chart2: Color(0xFF5CC8FF),
    ColorRole.chart3: Color(0xFF3DDC97),
    ColorRole.chart4: Color(0xFFFFC857),
    ColorRole.chart5: Color(0xFFFF7A8C),
    ColorRole.chart6: Color(0xFFF0A6FF),
    ColorRole.chart7: Color(0xFF7AA2FF),
    ColorRole.chart8: Color(0xFF3DD6D0),
    ColorRole.chart9: Color(0xFFB5E05A),
    ColorRole.chart10: Color(0xFFFF9F5A),
    ColorRole.chart11: Color(0xFFFF8FC7),
    ColorRole.chart12: Color(0xFFD2A679),
  }),
);

final _daylight = AppTokens(
  brightness: Brightness.light,
  colors: AppColors(const {
    ColorRole.canvas: Color(0xFFF6F7FB),
    ColorRole.surface: Color(0xFFFFFFFF),
    ColorRole.surfaceAlt: Color(0xFFEEF0F6),
    ColorRole.surfaceRaised: Color(0xFFFFFFFF),
    ColorRole.line: Color(0xFFE2E5EE),
    ColorRole.lineStrong: Color(0xFF82889A),
    ColorRole.textPrimary: Color(0xFF0E1116),
    ColorRole.textSecondary: Color(0xFF5B6272),
    ColorRole.textOnAccent: Color(0xFFFFFFFF),
    ColorRole.accent: Color(0xFF5B3FF0),
    ColorRole.accentSoft: Color(0xFFECE8FE),
    ColorRole.income: Color(0xFF0F7A55),
    ColorRole.expense: Color(0xFFC62E47),
    ColorRole.transfer: Color(0xFF0A6FA8),
    ColorRole.adjustment: Color(0xFF4A5060),
    ColorRole.warning: Color(0xFF8A5A00),
    ColorRole.danger: Color(0xFFC62E47),
    ColorRole.success: Color(0xFF0F7A55),
    ColorRole.navBar: Color(0xFFFFFFFF),
    ColorRole.navActive: Color(0xFF5B3FF0),
    ColorRole.navInactive: Color(0xFF5B6272),
    ColorRole.chart1: Color(0xFF5B3FF0),
    ColorRole.chart2: Color(0xFF0A6FA8),
    ColorRole.chart3: Color(0xFF0F7A55),
    ColorRole.chart4: Color(0xFF8A5A00),
    ColorRole.chart5: Color(0xFFC62E47),
    ColorRole.chart6: Color(0xFFA23BB5),
    ColorRole.chart7: Color(0xFF2F5BD3),
    ColorRole.chart8: Color(0xFF0B7A78),
    ColorRole.chart9: Color(0xFF557A0B),
    ColorRole.chart10: Color(0xFFB34A00),
    ColorRole.chart11: Color(0xFFB8296E),
    ColorRole.chart12: Color(0xFF8A5A3A),
  }),
);
