import 'package:kantong_kita/features/categories/domain/category.dart';

/// Akses data kategori (ARCHITECTURE D-34). Semua method melempar
/// `RepositoryException` bila gagal; aturan sub-kategori dijaga trigger
/// database (`validate_category`) → `RepositoryFailure.invalid`.
abstract interface class CategoryRepository {
  /// Kategori yang belum dihapus (termasuk yang diarsipkan), urut jenis lalu
  /// `sortOrder`.
  Future<List<Category>> categories();

  Future<Category> createCategory(CategoryInput input);

  Future<Category> updateCategory(String id, CategoryInput input);

  Future<void> setArchived(String id, {required bool archived});

  /// Soft delete. Transaksi lama tetap merujuk kategori ini.
  Future<void> deleteCategory(String id);
}
