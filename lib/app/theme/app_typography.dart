import 'package:material_ui/material_ui.dart';

/// Token tipografi (STYLEGUIDE §4).
///
/// FONT(2a-2): font belum dibundel; sampai Tahap 2a-2 nama keluarga font di sini
/// jatuh ke font bawaan platform. Daftar font yang boleh dipilih juga menyusul di 2a-2.
@immutable
class AppTypography {
  const AppTypography({
    this.fontDisplay = 'Space Grotesk',
    this.fontBody = 'Plus Jakarta Sans',
    this.textScale = 1,
  });

  factory AppTypography.fromJson(
    Object? json, {
    required AppTypography fallback,
  }) {
    if (json is! Map) return fallback;
    String readFont(String key, String base) {
      final value = json[key];
      return value is String && value.trim().isNotEmpty && value.length <= 64
          ? value.trim()
          : base;
    }

    final scale = json['textScale'];
    return AppTypography(
      fontDisplay: readFont('fontDisplay', fallback.fontDisplay),
      fontBody: readFont('fontBody', fallback.fontBody),
      textScale: scale is num
          ? scale.toDouble().clamp(textScaleMin, textScaleMax).toDouble()
          : fallback.textScale,
    );
  }

  static const double textScaleMin = 0.85;
  static const double textScaleMax = 1.3;

  /// Judul & angka.
  final String fontDisplay;

  /// Teks isi.
  final String fontBody;

  /// Dikalikan dengan skala teks sistem.
  final double textScale;

  AppTypography copyWith({
    String? fontDisplay,
    String? fontBody,
    double? textScale,
  }) => AppTypography(
    fontDisplay: fontDisplay ?? this.fontDisplay,
    fontBody: fontBody ?? this.fontBody,
    textScale: textScale ?? this.textScale,
  );

  Map<String, Object> toJson() => {
    'fontDisplay': fontDisplay,
    'fontBody': fontBody,
    'textScale': textScale,
  };

  static AppTypography lerp(AppTypography a, AppTypography b, double t) =>
      AppTypography(
        fontDisplay: t < 0.5 ? a.fontDisplay : b.fontDisplay,
        fontBody: t < 0.5 ? a.fontBody : b.fontBody,
        textScale: a.textScale + (b.textScale - a.textScale) * t,
      );

  @override
  bool operator ==(Object other) =>
      other is AppTypography &&
      other.fontDisplay == fontDisplay &&
      other.fontBody == fontBody &&
      other.textScale == textScale;

  @override
  int get hashCode => Object.hash(fontDisplay, fontBody, textScale);
}
