import 'package:kantong_kita/app/theme/app_colors.dart';
import 'package:kantong_kita/app/theme/app_shape.dart';
import 'package:kantong_kita/app/theme/app_typography.dart';
import 'package:kantong_kita/app/theme/presets.dart';
import 'package:material_ui/material_ui.dart';

/// Semua token desain satu tema: warna, bentuk, tipografi (D-08).
///
/// Dipasang di `ThemeData.extensions`; widget membacanya lewat `context.tokens`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.brightness,
    required this.colors,
    this.shape = const AppShape(),
    this.typography = const AppTypography(),
  });

  /// Membaca profil tema. JSON boleh sebagian (hanya nilai yang beda dari
  /// [fallback]); nilai rusak tidak membuat app gagal, tapi memakai [fallback].
  factory AppTokens.fromJson(Object? json, {required AppTokens fallback}) {
    if (json is! Map) return fallback;
    return AppTokens(
      brightness: switch (json['brightness']) {
        'dark' => Brightness.dark,
        'light' => Brightness.light,
        _ => fallback.brightness,
      },
      colors: AppColors.fromJson(json['colors'], fallback: fallback.colors),
      shape: AppShape.fromJson(json['shape'], fallback: fallback.shape),
      typography: AppTypography.fromJson(
        json['typography'],
        fallback: fallback.typography,
      ),
    );
  }

  /// Versi format JSON profil tema.
  static const int schemaVersion = 1;

  final Brightness brightness;
  final AppColors colors;
  final AppShape shape;
  final AppTypography typography;

  Map<String, Object> toJson() => {
    'schemaVersion': schemaVersion,
    'brightness': brightness.name,
    'colors': colors.toJson(),
    'shape': shape.toJson(),
    'typography': typography.toJson(),
  };

  @override
  AppTokens copyWith({
    Brightness? brightness,
    AppColors? colors,
    AppShape? shape,
    AppTypography? typography,
  }) => AppTokens(
    brightness: brightness ?? this.brightness,
    colors: colors ?? this.colors,
    shape: shape ?? this.shape,
    typography: typography ?? this.typography,
  );

  @override
  AppTokens lerp(covariant ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      brightness: t < 0.5 ? brightness : other.brightness,
      colors: AppColors.lerp(colors, other.colors, t),
      shape: AppShape.lerp(shape, other.shape, t),
      typography: AppTypography.lerp(typography, other.typography, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppTokens &&
      other.brightness == brightness &&
      other.colors == colors &&
      other.shape == shape &&
      other.typography == typography;

  @override
  int get hashCode => Object.hash(brightness, colors, shape, typography);
}

extension AppTokensContext on BuildContext {
  /// Token tema aktif. Bila tema tidak memasang [AppTokens] (mis. di test),
  /// dipakai preset bawaan sesuai terang/gelap.
  AppTokens get tokens {
    final theme = Theme.of(this);
    return theme.extension<AppTokens>() ??
        ThemePreset.forBrightness(theme.brightness).tokens;
  }
}
