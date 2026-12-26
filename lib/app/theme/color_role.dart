/// Kelompok peran warna (STYLEGUIDE §2.1). Dipakai editor tema (Tahap 6a).
enum ColorGroup { surface, line, text, accent, money, status, nav, chart }

/// Peran warna. Widget hanya memakai peran ini, tidak ada warna hardcoded (D-08).
///
/// Nama enum = kunci JSON profil tema. Jangan mengganti nama tanpa migrasi profil.
enum ColorRole {
  canvas(ColorGroup.surface),
  surface(ColorGroup.surface),
  surfaceAlt(ColorGroup.surface),
  surfaceRaised(ColorGroup.surface),
  line(ColorGroup.line),
  lineStrong(ColorGroup.line),
  textPrimary(ColorGroup.text),
  textSecondary(ColorGroup.text),
  textOnAccent(ColorGroup.text),
  accent(ColorGroup.accent),
  accentSoft(ColorGroup.accent),
  income(ColorGroup.money),
  expense(ColorGroup.money),
  transfer(ColorGroup.money),
  adjustment(ColorGroup.money),
  warning(ColorGroup.status),
  danger(ColorGroup.status),
  success(ColorGroup.status),
  navBar(ColorGroup.nav),
  navActive(ColorGroup.nav),
  navInactive(ColorGroup.nav),
  chart1(ColorGroup.chart),
  chart2(ColorGroup.chart),
  chart3(ColorGroup.chart),
  chart4(ColorGroup.chart),
  chart5(ColorGroup.chart),
  chart6(ColorGroup.chart),
  chart7(ColorGroup.chart),
  chart8(ColorGroup.chart),
  chart9(ColorGroup.chart),
  chart10(ColorGroup.chart),
  chart11(ColorGroup.chart),
  chart12(ColorGroup.chart);

  const ColorRole(this.group);

  final ColorGroup group;
}
