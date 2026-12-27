import 'package:kantong_kita/core/marker/marker.dart';
import 'package:material_ui/material_ui.dart';

/// Jenis kategori. Nama enum = nilai kolom `categories.kind`.
enum CategoryKind { income, expense }

/// Kategori pemasukan/pengeluaran, satu tingkat sub-kategori (D-06).
@immutable
class Category {
  const Category({
    required this.id,
    required this.kind,
    required this.name,
    this.systemKey,
    this.parentId,
    this.marker,
    this.colorToken,
    this.archived = false,
    this.sortOrder = 0,
  });

  final String id;
  final CategoryKind kind;

  /// Nama dari user. Untuk kategori bawaan ([systemKey] terisi) app
  /// menampilkan terjemahan id/en; [name] jadi cadangan.
  final String name;
  final String? systemKey;
  final String? parentId;
  final Marker? marker;
  final String? colorToken;
  final bool archived;
  final int sortOrder;

  bool get isSubcategory => parentId != null;

  @override
  bool operator ==(Object other) =>
      other is Category &&
      other.id == id &&
      other.kind == kind &&
      other.name == name &&
      other.systemKey == systemKey &&
      other.parentId == parentId &&
      other.marker == marker &&
      other.colorToken == colorToken &&
      other.archived == archived &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    systemKey,
    parentId,
    marker,
    colorToken,
    archived,
    sortOrder,
  );
}

/// Isian untuk membuat / mengubah kategori.
@immutable
class CategoryInput {
  const CategoryInput({
    required this.kind,
    required this.name,
    this.parentId,
    this.marker,
    this.colorToken,
    this.systemKey,
    this.sortOrder,
  });

  final CategoryKind kind;
  final String name;
  final String? parentId;
  final Marker? marker;
  final String? colorToken;

  /// Hanya untuk kategori bawaan (Tahap 2c).
  final String? systemKey;

  /// `null` = tidak diubah (kategori baru: bawaan database 0). Form mengisi
  /// urutan terakhir agar kategori baru tampil paling bawah.
  final int? sortOrder;
}
