import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/contrast.dart';
import 'package:material_ui/material_ui.dart';

const _transparent = Color(0x00000000);
const _black = Color(0xFF000000);
const _tabularFigures = [FontFeature.tabularFigures()];

/// Membuat `ThemeData` dari token. Dipanggil sekali per perubahan tema
/// (lewat provider), tidak per frame (STYLEGUIDE §11).
ThemeData buildThemeData(AppTokens tokens) {
  final c = tokens.colors;
  final shape = tokens.shape;
  final type = tokens.typography;

  // Teks di atas warna yang tidak punya token "on…" sendiri: pilih yang paling terbaca.
  Color onColor(Color background) =>
      mostReadableOn(background, [c.textPrimary, c.canvas]);

  final scheme = ColorScheme(
    brightness: tokens.brightness,
    primary: c.accent,
    onPrimary: c.textOnAccent,
    primaryContainer: c.accentSoft,
    onPrimaryContainer: c.textPrimary,
    secondary: c.accent,
    onSecondary: c.textOnAccent,
    secondaryContainer: c.accentSoft,
    onSecondaryContainer: c.textPrimary,
    tertiary: c.transfer,
    onTertiary: onColor(c.transfer),
    error: c.danger,
    onError: onColor(c.danger),
    surface: c.surface,
    onSurface: c.textPrimary,
    onSurfaceVariant: c.textSecondary,
    surfaceDim: c.canvas,
    surfaceBright: c.surfaceRaised,
    surfaceContainerLowest: c.canvas,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surfaceRaised,
    surfaceContainerHighest: c.surfaceAlt,
    outline: c.lineStrong,
    outlineVariant: c.line,
    shadow: _black,
    scrim: _black,
    inverseSurface: c.textPrimary,
    onInverseSurface: c.surface,
    inversePrimary: c.accentSoft,
    // Flat (D-09): tanpa rona warna aksen pada permukaan yang terangkat.
    surfaceTint: _transparent,
  );

  TextStyle display(double size, FontWeight weight) => TextStyle(
    fontFamily: type.fontDisplay,
    fontSize: size,
    fontWeight: weight,
    color: c.textPrimary,
    fontFeatures: _tabularFigures,
  );

  TextStyle body(double size, FontWeight weight, {Color? color}) => TextStyle(
    fontFamily: type.fontBody,
    fontSize: size,
    fontWeight: weight,
    color: color ?? c.textPrimary,
  );

  // Peran ukuran STYLEGUIDE §4 (sebelum textScale).
  final textTheme = TextTheme(
    displayLarge: display(40, FontWeight.w700), // angka sorotan
    displayMedium: display(32, FontWeight.w700),
    displaySmall: display(28, FontWeight.w600),
    headlineLarge: display(28, FontWeight.w600),
    headlineMedium: display(24, FontWeight.w600), // judul layar
    headlineSmall: display(20, FontWeight.w600),
    titleLarge: display(24, FontWeight.w600), // judul app bar
    titleMedium: display(17, FontWeight.w500), // judul bagian
    titleSmall: body(16, FontWeight.w500),
    bodyLarge: body(16, FontWeight.w400), // isi & input
    bodyMedium: body(16, FontWeight.w400),
    bodySmall: body(13, FontWeight.w500, color: c.textSecondary),
    labelLarge: body(16, FontWeight.w600), // tombol
    labelMedium: body(13, FontWeight.w500),
    labelSmall: body(13, FontWeight.w500), // minimum 13sp
  );

  BorderSide side(Color color, [double? width]) {
    final w = width ?? shape.borderWidth;
    return w <= 0 ? BorderSide.none : BorderSide(color: color, width: w);
  }

  BorderRadius radius(double value) => BorderRadius.circular(value);

  final OutlinedBorder buttonShape = shape.pill
      ? const StadiumBorder()
      : RoundedRectangleBorder(borderRadius: radius(shape.radiusMd));
  const buttonSize = Size(64, 52);

  OutlineInputBorder inputBorder(Color color, {double? width}) =>
      OutlineInputBorder(
        borderRadius: radius(shape.radiusMd),
        borderSide: side(color, width),
      );

  final elevation = shape.shadowLevel.toDouble();

  return ThemeData(
    useMaterial3: true,
    brightness: tokens.brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.canvas,
    canvasColor: c.canvas,
    fontFamily: type.fontBody,
    textTheme: textTheme,
    iconTheme: IconThemeData(color: c.textPrimary),
    dividerColor: c.line,
    extensions: [tokens],
    // Tombol kembali/tutup bawaan memakai ikon app (Phosphor), bukan Material.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const TokenIcon(AppIcon.back),
      closeButtonIconBuilder: (_) => const TokenIcon(AppIcon.close),
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: c.canvas,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: _transparent,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: elevation,
      shadowColor: _black,
      surfaceTintColor: _transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius(shape.radiusLg),
        side: side(c.line),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.textOnAccent,
        disabledBackgroundColor: c.surfaceAlt,
        disabledForegroundColor: c.textSecondary,
        elevation: 0,
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.textPrimary,
        side: BorderSide(
          color: c.lineStrong,
          width: shape.borderWidth < 1 ? 1 : shape.borderWidth,
        ),
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accent,
        minimumSize: const Size(48, 48),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: c.surfaceAlt,
      labelStyle: body(16, FontWeight.w400, color: c.textSecondary),
      hintStyle: body(16, FontWeight.w400, color: c.textSecondary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: inputBorder(c.lineStrong),
      enabledBorder: inputBorder(c.lineStrong),
      disabledBorder: inputBorder(c.line),
      focusedBorder: inputBorder(c.accent, width: 2),
      errorBorder: inputBorder(c.danger),
      focusedErrorBorder: inputBorder(c.danger, width: 2),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionColor: c.accent.withValues(alpha: 0.35),
      selectionHandleColor: c.accent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.navBar,
      elevation: 0,
      surfaceTintColor: _transparent,
      indicatorColor: c.accentSoft,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? c.navActive
              : c.navInactive,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => body(
          13,
          FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? c.navActive
              : c.navInactive,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surfaceAlt,
      selectedColor: c.accentSoft,
      side: BorderSide.none,
      shape: shape.pill
          ? const StadiumBorder()
          : RoundedRectangleBorder(borderRadius: radius(shape.radiusSm)),
      labelStyle: textTheme.labelMedium,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surfaceRaised,
      modalBackgroundColor: c.surfaceRaised,
      surfaceTintColor: _transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: c.lineStrong,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(shape.radiusLg),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surfaceRaised,
      surfaceTintColor: _transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: radius(shape.radiusLg),
        side: side(c.line),
      ),
      titleTextStyle: textTheme.titleMedium,
      contentTextStyle: textTheme.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: c.surfaceRaised,
      contentTextStyle: textTheme.bodyMedium,
      actionTextColor: c.accent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: radius(shape.radiusMd),
        side: side(c.line),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.surfaceAlt,
      circularTrackColor: _transparent,
    ),
  );
}
