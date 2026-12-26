import 'package:kantong_kita/app/theme/app_colors.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:material_ui/material_ui.dart';

/// Warna pilihan user untuk kantong & grup (ARCHITECTURE D-42): salah satu
/// peran warna grafik, disimpan di kolom `color_token` sebagai nama peran
/// (`chart1` … `chart12`). `null` = tanpa warna (abu-abu bawaan). Warna asli
/// mengikuti tema aktif, jadi berganti sendiri di Midnight/Daylight.
///
/// Urutan tampil = urutan warna (ungu → cokelat), bukan urutan nomor peran.
const List<ColorRole> markerColors = [
  ColorRole.chart1,
  ColorRole.chart7,
  ColorRole.chart2,
  ColorRole.chart8,
  ColorRole.chart3,
  ColorRole.chart9,
  ColorRole.chart4,
  ColorRole.chart10,
  ColorRole.chart5,
  ColorRole.chart11,
  ColorRole.chart6,
  ColorRole.chart12,
];

/// Nilai `color_token` → peran; `null` bila kosong atau tidak dikenal
/// (tampil tanpa warna, tidak error).
ColorRole? markerColorFromToken(String? token) {
  for (final role in markerColors) {
    if (role.name == token) return role;
  }
  return null;
}

/// Peran → nilai `color_token` (`null` = tanpa warna).
String? markerColorToken(ColorRole? role) => role?.name;

/// Seberapa kuat warna menempel di latar kotak penanda.
const double markerTintOpacity = 0.16;

/// Latar kotak penanda: warna tipis di atas `surfaceAlt`, atau `surfaceAlt`
/// saja bila tanpa warna.
Color markerBackground(AppColors colors, ColorRole? role) {
  if (role == null) return colors.surfaceAlt;
  return Color.alphaBlend(
    colors[role].withValues(alpha: markerTintOpacity),
    colors.surfaceAlt,
  );
}

/// Warna ikon di kotak penanda.
Color markerForeground(AppColors colors, ColorRole? role) =>
    role == null ? colors.textSecondary : colors[role];
