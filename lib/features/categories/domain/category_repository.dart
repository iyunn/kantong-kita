import 'package:kantong_kita/features/categories/domain/category.dart';

/// Akses data kategori (ARCHITECTURE D-34). Semua method melempar
/// `RepositoryException` bila gagal; aturan sub-kategori dijaga trigger
/// database (`validate_category`) → `RepositoryFailure.invalid`.
abstract interface class CategoryRepository {
  /// Kategori yang belum dihapus (termasuk yang diarsipkan), urut jenis lalu
  /// `sortOrder`.
  Future<List<Category>> categories();

  /// Kategori yang sudah dihapus — agar transaksi lama tetap menampilkan
  /// namanya (Tahap 2d-2a).
  Future<List<Category>> deletedCategories();

  Future<Category> createCategory(CategoryInput input);

  Future<Category> updateCategory(String id, CategoryInput input);

  /// Arsip induk ikut mengarsipkan sub-kategorinya (dan sebaliknya); sub yang
  /// dikeluarkan dari arsip ikut mengeluarkan induknya (D-45, satu RPC).
  Future<void> setArchived(String id, {required bool archived});

  /// Soft delete kapan pun (keputusan Fillian 27 Des) — transaksi lama tetap
  /// merujuk kategori ini. Sub-kategori dari induk yang dihapus naik jadi
  /// kategori utama, dalam satu transaksi database (D-45).
  Future<void> deleteCategory(String id);

  /// Simpan urutan hasil tahan & geser (kategori utama satu jenis, atau sub
  /// satu induk): `sortOrder` = posisi di [ids], satu RPC (D-47).
  Future<void> reorderCategories(List<String> ids);
}
