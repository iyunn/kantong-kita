import 'package:kantong_kita/app/theme/icon_weight.dart';
import 'package:material_ui/material_ui.dart';

/// Rentang nilai yang boleh dipakai (sama dengan rentang editor, STYLEGUIDE §3).
typedef TokenRange = ({double min, double max});

/// Token bentuk (STYLEGUIDE §3).
@immutable
class AppShape {
  const AppShape({
    this.radiusSm = 8,
    this.radiusMd = 14,
    this.radiusLg = 22,
    this.radiusXl = 28,
    this.pill = true,
    this.borderWidth = 1,
    this.shadowLevel = 0,
    this.iconWeight = IconWeight.regular,
  });

  /// Nilai di luar rentang dipotong ke batasnya; nilai rusak memakai [fallback].
  factory AppShape.fromJson(Object? json, {required AppShape fallback}) {
    if (json is! Map) return fallback;
    double read(String key, double base, TokenRange range) {
      final value = json[key];
      return value is num
          ? value.toDouble().clamp(range.min, range.max).toDouble()
          : base;
    }

    final pill = json['pill'];
    final shadow = json['shadowLevel'];
    final iconWeight = json['iconWeight'];
    return AppShape(
      radiusSm: read('radiusSm', fallback.radiusSm, radiusSmRange),
      radiusMd: read('radiusMd', fallback.radiusMd, radiusMdRange),
      radiusLg: read('radiusLg', fallback.radiusLg, radiusLgRange),
      radiusXl: read('radiusXl', fallback.radiusXl, radiusXlRange),
      pill: pill is bool ? pill : fallback.pill,
      borderWidth: read('borderWidth', fallback.borderWidth, borderWidthRange),
      shadowLevel: shadow is num
          ? shadow.round().clamp(0, maxShadowLevel).toInt()
          : fallback.shadowLevel,
      iconWeight: IconWeight.values.firstWhere(
        (weight) => weight.name == iconWeight,
        orElse: () => fallback.iconWeight,
      ),
    );
  }

  static const TokenRange radiusSmRange = (min: 0, max: 16);
  static const TokenRange radiusMdRange = (min: 0, max: 24);
  static const TokenRange radiusLgRange = (min: 0, max: 32);
  static const TokenRange radiusXlRange = (min: 0, max: 40);
  static const TokenRange borderWidthRange = (min: 0, max: 2);
  static const int maxShadowLevel = 2;

  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;

  /// Tombol & segmented berbentuk pil. `false` = pakai [radiusMd].
  final bool pill;

  /// 0 = kartu tanpa garis (dibedakan warna permukaan).
  final double borderWidth;

  /// 0 = flat (D-09); 1–2 = bayangan tipis satu lapis.
  final int shadowLevel;

  /// Ketebalan garis ikon app (set Phosphor).
  final IconWeight iconWeight;

  AppShape copyWith({
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusXl,
    bool? pill,
    double? borderWidth,
    int? shadowLevel,
    IconWeight? iconWeight,
  }) => AppShape(
    radiusSm: radiusSm ?? this.radiusSm,
    radiusMd: radiusMd ?? this.radiusMd,
    radiusLg: radiusLg ?? this.radiusLg,
    radiusXl: radiusXl ?? this.radiusXl,
    pill: pill ?? this.pill,
    borderWidth: borderWidth ?? this.borderWidth,
    shadowLevel: shadowLevel ?? this.shadowLevel,
    iconWeight: iconWeight ?? this.iconWeight,
  );

  Map<String, Object> toJson() => {
    'radiusSm': radiusSm,
    'radiusMd': radiusMd,
    'radiusLg': radiusLg,
    'radiusXl': radiusXl,
    'pill': pill,
    'borderWidth': borderWidth,
    'shadowLevel': shadowLevel,
    'iconWeight': iconWeight.name,
  };

  static AppShape lerp(AppShape a, AppShape b, double t) {
    double mix(double x, double y) => x + (y - x) * t;
    return AppShape(
      radiusSm: mix(a.radiusSm, b.radiusSm),
      radiusMd: mix(a.radiusMd, b.radiusMd),
      radiusLg: mix(a.radiusLg, b.radiusLg),
      radiusXl: mix(a.radiusXl, b.radiusXl),
      pill: t < 0.5 ? a.pill : b.pill,
      borderWidth: mix(a.borderWidth, b.borderWidth),
      shadowLevel: mix(
        a.shadowLevel.toDouble(),
        b.shadowLevel.toDouble(),
      ).round(),
      iconWeight: t < 0.5 ? a.iconWeight : b.iconWeight,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppShape &&
      other.radiusSm == radiusSm &&
      other.radiusMd == radiusMd &&
      other.radiusLg == radiusLg &&
      other.radiusXl == radiusXl &&
      other.pill == pill &&
      other.borderWidth == borderWidth &&
      other.shadowLevel == shadowLevel &&
      other.iconWeight == iconWeight;

  @override
  int get hashCode => Object.hash(
    radiusSm,
    radiusMd,
    radiusLg,
    radiusXl,
    pill,
    borderWidth,
    shadowLevel,
    iconWeight,
  );
}
