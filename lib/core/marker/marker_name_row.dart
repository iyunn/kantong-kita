import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:material_ui/material_ui.dart';

/// Penanda + kolom nama sejajar dengan lebar 1:5 (permintaan Fillian 27 Des).
/// Ketuk penanda → [onPickMarker] (biasanya `showMarkerPicker`). Dipakai form
/// kantong & form grup.
class MarkerNameRow extends StatelessWidget {
  const MarkerNameRow({
    required this.marker,
    required this.fallback,
    required this.color,
    required this.onPickMarker,
    required this.nameField,
    this.markerKey,
    super.key,
  });

  final Marker? marker;
  final AppIcon fallback;
  final ColorRole? color;

  /// `null` = tidak bisa diketuk (mis. sedang menyimpan).
  final VoidCallback? onPickMarker;
  final Widget nameField;
  final Key? markerKey;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // 1 bagian penanda : 5 bagian nama, penanda tetap persegi.
      final markerSize = ((constraints.maxWidth - _gap) / 6).clamp(40.0, 72.0);
      final radius = BorderRadius.circular(context.tokens.shape.radiusMd);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            label: context.l10n.pocketMarkerChange,
            onTap: onPickMarker,
            excludeSemantics: true,
            child: InkWell(
              key: markerKey,
              onTap: onPickMarker,
              borderRadius: radius,
              child: MarkerView(
                marker: marker,
                fallback: fallback,
                size: markerSize,
                color: color,
              ),
            ),
          ),
          const SizedBox(width: _gap),
          Expanded(child: nameField),
        ],
      );
    },
  );
}
