import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/app/theme/contrast.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_labels.dart';
import 'package:material_ui/material_ui.dart';

/// Pilihan warna kantong/grup (D-42): "Tanpa warna" + 12 warna tema.
class MarkerColorPicker extends StatelessWidget {
  const MarkerColorPicker({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// `null` = tanpa warna.
  final ColorRole? value;
  final ValueChanged<ColorRole?> onChanged;

  static ValueKey<String> optionKey(ColorRole? role) =>
      ValueKey('color.${role?.name ?? 'none'}');

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      for (final role in <ColorRole?>[null, ...markerColors])
        _ColorDot(
          role: role,
          selected: role == value,
          onTap: () => onChanged(role),
        ),
    ],
  );
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final ColorRole? role;
  final bool selected;
  final VoidCallback onTap;

  static const double _size = 40;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final role = this.role;
    final fill = role == null ? colors.surfaceAlt : colors[role];
    final check = mostReadableOn(fill, [
      colors.textPrimary,
      colors.textOnAccent,
      colors.canvas,
    ]);
    return Semantics(
      key: MarkerColorPicker.optionKey(role),
      button: true,
      selected: selected,
      label: markerColorLabel(role, context.l10n),
      // Isi dibuang dari pohon aksesibilitas, jadi aksi ketuk diberikan di sini.
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: _size / 2 + 4,
        child: Container(
          width: _size,
          height: _size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: selected
                ? Border.all(
                    color: colors.textPrimary,
                    width: 2.5,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  )
                : role == null
                ? Border.all(color: colors.lineStrong)
                : null,
          ),
          child: selected
              ? TokenIcon(AppIcon.check, size: 20, color: check)
              : null,
        ),
      ),
    );
  }
}
