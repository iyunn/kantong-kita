import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/features/categories/data/supabase_category_repository.dart';
import 'package:kantong_kita/features/categories/domain/category_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Repository kategori. Provider data & aksi untuk layar kategori di Tahap 2c.
final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => SupabaseCategoryRepository(Supabase.instance.client),
);
