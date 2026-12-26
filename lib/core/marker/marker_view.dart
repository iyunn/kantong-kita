import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:material_ui/material_ui.dart';

/// Menampilkan penanda data user (D-39) di kotak kecil berlatar `surfaceAlt`:
/// emoji apa adanya, ikon katalog lewat [AppIcon], atau [fallback] bila kosong /
/// nama ikon tidak dikenal. Katalog ikon pilihan user diperluas di Tahap 2c-4.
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

  /// Warna ikon (mis. warna kantong). Emoji tidak diwarnai.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final iconColor = color ?? tokens.colors.textSecondary;
    final content = switch (marker) {
      EmojiMarker(:final emoji) => Text(
        emoji,
        style: TextStyle(fontSize: size * 0.5, height: 1),
      ),
      IconMarker(:final name) => TokenIcon(
        iconFromName(name) ?? fallback,
        size: size * 0.55,
        color: iconColor,
      ),
      null => TokenIcon(fallback, size: size * 0.55, color: iconColor),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tokens.colors.surfaceAlt,
        borderRadius: BorderRadius.circular(tokens.shape.radiusSm),
      ),
      child: ExcludeSemantics(child: content),
    );
  }
}

/// Nama ikon tersimpan (`ph:<nama>`) → [AppIcon]; `null` bila tidak dikenal.
AppIcon? iconFromName(String name) {
  for (final icon in AppIcon.values) {
    if (icon.name == name) return icon;
  }
  return null;
}
