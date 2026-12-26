import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Jenis tombol (STYLEGUIDE §7).
enum AppButtonVariant {
  /// `accent` + `textOnAccent` — aksi utama layar (satu per layar).
  primary,

  /// `surfaceAlt` + `textPrimary` — aksi kedua.
  secondary,

  /// `danger` — hapus / tindakan permanen.
  danger,

  /// Tanpa latar, teks `accent` — aksi ringan.
  ghost,
}

/// Tombol app. Bentuk (pil/radius), tinggi 52dp, dan font dari token tema.
/// [loading] menampilkan putaran & menonaktifkan tombol.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppIcon? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final scheme = Theme.of(context).colorScheme;
    final enabled = onPressed != null && !loading;

    final foreground = switch (variant) {
      AppButtonVariant.primary => colors.textOnAccent,
      AppButtonVariant.secondary => colors.textPrimary,
      AppButtonVariant.danger => scheme.onError,
      AppButtonVariant.ghost => colors.accent,
    };

    final content = loading
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: variant == AppButtonVariant.primary
                  ? colors.textOnAccent
                  : colors.accent,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                TokenIcon(icon!, size: 20, color: enabled ? foreground : null),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final callback = enabled ? onPressed : null;
    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: callback,
        child: content,
      ),
      AppButtonVariant.secondary => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: colors.surfaceAlt,
          foregroundColor: colors.textPrimary,
        ),
        onPressed: callback,
        child: content,
      ),
      AppButtonVariant.danger => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: colors.danger,
          foregroundColor: scheme.onError,
        ),
        onPressed: callback,
        child: content,
      ),
      AppButtonVariant.ghost => TextButton(onPressed: callback, child: content),
    };
  }
}
