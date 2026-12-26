import 'package:kantong_kita/app/theme/app_colors.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:material_ui/material_ui.dart';

/// Rasio kontras WCAG 2.x (1–21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// Warna dari [candidates] yang paling terbaca di atas [background].
Color mostReadableOn(Color background, List<Color> candidates) {
  var best = candidates.first;
  var bestRatio = contrastRatio(best, background);
  for (final candidate in candidates.skip(1)) {
    final ratio = contrastRatio(candidate, background);
    if (ratio > bestRatio) {
      best = candidate;
      bestRatio = ratio;
    }
  }
  return best;
}

/// AA: teks normal 4,5:1; teks besar & kontrol/grafik 3:1.
const double minTextContrast = 4.5;
const double minNonTextContrast = 3;

/// Satu pasangan warna yang harus terbaca.
@immutable
class ContrastCheck {
  const ContrastCheck(this.foreground, this.background, this.minimum);

  final ColorRole foreground;
  final ColorRole background;
  final double minimum;

  double ratioIn(AppColors colors) =>
      contrastRatio(colors[foreground], colors[background]);

  bool passes(AppColors colors) => ratioIn(colors) >= minimum;
}

/// Pasangan penting (STYLEGUIDE §2.3). Preset bawaan wajib lolos semuanya;
/// editor tema (Tahap 6a) menampilkannya sebagai indikator tanpa memblokir (D-28).
const List<ContrastCheck> contrastChecks = [
  ContrastCheck(ColorRole.textPrimary, ColorRole.canvas, minTextContrast),
  ContrastCheck(ColorRole.textPrimary, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.textPrimary, ColorRole.surfaceAlt, minTextContrast),
  ContrastCheck(
    ColorRole.textPrimary,
    ColorRole.surfaceRaised,
    minTextContrast,
  ),
  ContrastCheck(ColorRole.textPrimary, ColorRole.accentSoft, minTextContrast),
  ContrastCheck(ColorRole.textSecondary, ColorRole.canvas, minTextContrast),
  ContrastCheck(ColorRole.textSecondary, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.textSecondary, ColorRole.surfaceAlt, minTextContrast),
  ContrastCheck(
    ColorRole.textSecondary,
    ColorRole.surfaceRaised,
    minTextContrast,
  ),
  ContrastCheck(ColorRole.textOnAccent, ColorRole.accent, minTextContrast),
  ContrastCheck(ColorRole.accent, ColorRole.canvas, minTextContrast),
  ContrastCheck(ColorRole.accent, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.accent, ColorRole.surfaceRaised, minTextContrast),
  ContrastCheck(ColorRole.income, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.expense, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.transfer, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.adjustment, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.warning, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.danger, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.success, ColorRole.surface, minTextContrast),
  ContrastCheck(ColorRole.navActive, ColorRole.navBar, minTextContrast),
  ContrastCheck(ColorRole.navInactive, ColorRole.navBar, minTextContrast),
  ContrastCheck(ColorRole.lineStrong, ColorRole.canvas, minNonTextContrast),
  ContrastCheck(ColorRole.lineStrong, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.lineStrong, ColorRole.surfaceAlt, minNonTextContrast),
  ContrastCheck(
    ColorRole.lineStrong,
    ColorRole.surfaceRaised,
    minNonTextContrast,
  ),
  ContrastCheck(ColorRole.accent, ColorRole.accentSoft, minNonTextContrast),
  ContrastCheck(ColorRole.chart1, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart2, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart3, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart4, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart5, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart6, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart7, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart8, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart9, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart10, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart11, ColorRole.surface, minNonTextContrast),
  ContrastCheck(ColorRole.chart12, ColorRole.surface, minNonTextContrast),
];
