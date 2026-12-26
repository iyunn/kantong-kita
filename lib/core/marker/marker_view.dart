import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/catalog_icons.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:material_ui/material_ui.dart';

/// Menampilkan penanda data user (D-39) di kotak kecil: emoji apa adanya, ikon
/// dari [CatalogIcon], atau [fallback] bila kosong / nama ikon tidak dikenal.
/// [color] (warna kantong/grup, D-42) mewarnai ikon dan latar tipis kotak;
/// emoji tidak diwarnai, hanya latarnya.
class MarkerView extends StatelessWidget {
  const MarkerView({
    required this.marker,
    required this.fallback,
    this.size = 36,
    this.color,
    super.key,
  });

  final Marker? marker;
  final AppIcon fallback;
  final double size;
  final ColorRole? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final iconColor = markerForeground(tokens.colors, color);
    final iconSize = size * 0.55;
    final content = switch (marker) {
      EmojiMarker(:final emoji) => Text(
        emoji,
        style: TextStyle(fontSize: size * 0.5, height: 1),
      ),
      IconMarker(:final name) => switch (CatalogIcon.byName(name)) {
        final CatalogIcon icon => CatalogIconView(
          icon,
          size: iconSize,
          color: iconColor,
        ),
        null => TokenIcon(fallback, size: iconSize, color: iconColor),
      },
      null => TokenIcon(fallback, size: iconSize, color: iconColor),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: markerBackground(tokens.colors, color),
        borderRadius: BorderRadius.circular(tokens.shape.radiusSm),
      ),
      child: ExcludeSemantics(child: content),
    );
  }
}
