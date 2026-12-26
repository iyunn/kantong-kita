import 'package:material_ui/material_ui.dart';

/// Penanda data milik user (kategori, grup dompet, dompet, target, utang):
/// emoji dari keyboard HP **atau** ikon dari katalog app (ARCHITECTURE D-39).
///
/// Disimpan di kolom teks `icon`: emoji apa adanya, ikon sebagai `ph:<nama>`.
@immutable
sealed class Marker {
  const Marker();

  /// `null` bila kosong. Nilai yang tidak dikenali tidak membuat error:
  /// tampilan memakai ikon cadangan (lihat presentation).
  static Marker? parse(String? stored) {
    if (stored == null) return null;
    final value = stored.trim();
    if (value.isEmpty) return null;
    if (value.startsWith(IconMarker.prefix)) {
      final name = value.substring(IconMarker.prefix.length);
      return name.isEmpty ? null : IconMarker(name);
    }
    return EmojiMarker.tryCreate(value);
  }

  /// Nilai untuk kolom `icon` (maks. 40 karakter di database).
  String get stored;
}

/// Satu emoji (satu grafem — termasuk emoji gabungan seperti 👨‍👩‍👧).
final class EmojiMarker extends Marker {
  const EmojiMarker._(this.emoji);

  /// `null` bila bukan tepat satu grafem atau terlalu panjang untuk database.
  static EmojiMarker? tryCreate(String input) {
    final value = input.trim();
    if (value.characters.length != 1) return null;
    if (value.runes.length > 40) return null;
    return EmojiMarker._(value);
  }

  final String emoji;

  @override
  String get stored => emoji;

  @override
  bool operator ==(Object other) =>
      other is EmojiMarker && other.emoji == emoji;

  @override
  int get hashCode => emoji.hashCode;
}

/// Ikon dari katalog app (nama, mis. `car`). Nama yang tidak ada di katalog
/// tetap disimpan apa adanya; tampilan memakai ikon cadangan.
final class IconMarker extends Marker {
  const IconMarker(this.name);

  static const prefix = 'ph:';

  final String name;

  @override
  String get stored => '$prefix$name';

  @override
  bool operator ==(Object other) => other is IconMarker && other.name == name;

  @override
  int get hashCode => name.hashCode;
}
