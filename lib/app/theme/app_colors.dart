import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:material_ui/material_ui.dart';

/// Nilai warna untuk setiap [ColorRole]. Selalu lengkap: setiap peran punya warna.
@immutable
class AppColors {
  AppColors(Map<ColorRole, Color> values)
    : _values = Map<ColorRole, Color>.unmodifiable(values) {
    final missing = ColorRole.values.where((role) => !values.containsKey(role));
    if (missing.isNotEmpty) {
      throw ArgumentError.value(
        values.keys.map((role) => role.name).toList(),
        'values',
        'Peran tanpa warna: ${missing.map((role) => role.name).join(', ')}',
      );
    }
  }

  /// Membaca JSON profil tema. Tidak pernah melempar error: kunci yang hilang
  /// atau nilai yang rusak memakai warna dari [fallback] (D-28).
  factory AppColors.fromJson(Object? json, {required AppColors fallback}) {
    if (json is! Map) return fallback;
    return AppColors({
      for (final role in ColorRole.values)
        role: _parse(json[role.name]) ?? fallback[role],
    });
  }

  final Map<ColorRole, Color> _values;

  Color operator [](ColorRole role) => _values[role]!;

  Color get canvas => this[ColorRole.canvas];
  Color get surface => this[ColorRole.surface];
  Color get surfaceAlt => this[ColorRole.surfaceAlt];
  Color get surfaceRaised => this[ColorRole.surfaceRaised];
  Color get line => this[ColorRole.line];
  Color get lineStrong => this[ColorRole.lineStrong];
  Color get textPrimary => this[ColorRole.textPrimary];
  Color get textSecondary => this[ColorRole.textSecondary];
  Color get textOnAccent => this[ColorRole.textOnAccent];
  Color get accent => this[ColorRole.accent];
  Color get accentSoft => this[ColorRole.accentSoft];
  Color get income => this[ColorRole.income];
  Color get expense => this[ColorRole.expense];
  Color get transfer => this[ColorRole.transfer];
  Color get adjustment => this[ColorRole.adjustment];
  Color get warning => this[ColorRole.warning];
  Color get danger => this[ColorRole.danger];
  Color get success => this[ColorRole.success];
  Color get navBar => this[ColorRole.navBar];
  Color get navActive => this[ColorRole.navActive];
  Color get navInactive => this[ColorRole.navInactive];

  /// Warna seri grafik, urut `chart1` … `chart12` (1–6 = seri utama grafik,
  /// 7–12 tambahan untuk warna kantong — D-42).
  List<Color> get chart => [
    for (final role in ColorRole.values)
      if (role.group == ColorGroup.chart) this[role],
  ];

  AppColors copyWith(Map<ColorRole, Color> changes) =>
      AppColors({..._values, ...changes});

  Map<String, String> toJson() => {
    for (final role in ColorRole.values) role.name: colorToHex(this[role]),
  };

  static AppColors lerp(AppColors a, AppColors b, double t) => AppColors({
    for (final role in ColorRole.values) role: Color.lerp(a[role], b[role], t)!,
  });

  static Color? _parse(Object? value) =>
      value is String ? colorFromHex(value) : null;

  @override
  bool operator ==(Object other) =>
      other is AppColors &&
      ColorRole.values.every((role) => other[role] == this[role]);

  @override
  int get hashCode =>
      Object.hashAll(ColorRole.values.map((role) => this[role]));
}

final _hexPattern = RegExp(r'^#?([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$');

/// `#RRGGBB` untuk warna penuh, `#AARRGGBB` bila transparan.
String colorToHex(Color color) {
  final argb = color.toARGB32();
  final hex = argb.toRadixString(16).padLeft(8, '0').toUpperCase();
  return argb >>> 24 == 0xFF ? '#${hex.substring(2)}' : '#$hex';
}

/// Menerima `#RRGGBB`, `#AARRGGBB` (tanda `#` boleh tidak ada). Selain itu `null`.
Color? colorFromHex(String value) {
  final match = _hexPattern.firstMatch(value.trim());
  if (match == null) return null;
  final digits = match.group(1)!;
  final argb = int.parse(digits.length == 6 ? 'FF$digits' : digits, radix: 16);
  return Color(argb);
}
