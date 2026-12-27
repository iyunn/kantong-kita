import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/features/categories/data/supabase_category_repository.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/domain/category_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Repository kategori.
final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => SupabaseCategoryRepository(Supabase.instance.client),
);

/// Semua kategori (termasuk yang diarsipkan) — satu permintaan untuk layar
/// Kategori & form kategori (Tahap 2c-4).
final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).categories(),
);

/// Kategori yang sudah dihapus — hanya dimuat bila daftar transaksi
/// merujuk kategori yang tidak ada di [categoriesProvider] (Tahap 2d-2a).
final deletedCategoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).deletedCategories(),
);
