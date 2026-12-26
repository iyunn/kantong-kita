import 'package:kantong_kita/core/marker/marker.dart';
import 'package:material_ui/material_ui.dart';

/// Grup dompet bebas buatan user, mis. "Pribadi", "Toko" (ARCHITECTURE D-06).
@immutable
class WalletGroup {
  const WalletGroup({
    required this.id,
    required this.name,
    this.marker,
    this.colorToken,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final Marker? marker;

  /// Nama token warna (mis. `chart2`) — dipilih dari token tema, bukan HEX bebas.
  final String? colorToken;
  final int sortOrder;

  WalletGroup copyWith({
    String? name,
    Marker? marker,
    bool clearMarker = false,
    String? colorToken,
    bool clearColor = false,
    int? sortOrder,
  }) => WalletGroup(
    id: id,
    name: name ?? this.name,
    marker: clearMarker ? null : marker ?? this.marker,
    colorToken: clearColor ? null : colorToken ?? this.colorToken,
    sortOrder: sortOrder ?? this.sortOrder,
  );

  @override
  bool operator ==(Object other) =>
      other is WalletGroup &&
      other.id == id &&
      other.name == name &&
      other.marker == marker &&
      other.colorToken == colorToken &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(id, name, marker, colorToken, sortOrder);
}
