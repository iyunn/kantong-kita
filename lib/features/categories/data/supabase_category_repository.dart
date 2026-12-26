import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/features/categories/data/category_rows.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/domain/category_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [CategoryRepository] dengan Supabase (RLS menjaga kepemilikan — D-33).
class SupabaseCategoryRepository implements CategoryRepository {
  SupabaseCategoryRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _table => _client.from('categories');

  @override
  Future<List<Category>> categories() => guardRepository(() async {
    final rows = await _table
        .select(categoryColumns)
        .isFilter('deleted_at', null)
        .order('kind', ascending: true)
        .order('sort_order', ascending: true)
        .order('created_at', ascending: true);
    return rows.map(categoryFromRow).toList();
  });

  @override
  Future<Category> createCategory(CategoryInput input) =>
      guardRepository(() async {
        final row = await _table
            .insert(categoryInputToRow(input))
            .select(categoryColumns)
            .single();
        return categoryFromRow(row);
      });

  @override
  Future<Category> updateCategory(String id, CategoryInput input) =>
      guardRepository(() async {
        final row = await _table
            .update(categoryInputToRow(input))
            .eq('id', id)
            .select(categoryColumns)
            .single();
        return categoryFromRow(row);
      });

  @override
  Future<void> setArchived(String id, {required bool archived}) =>
      _update(id, {'archived': archived});

  @override
  Future<void> deleteCategory(String id) =>
      _update(id, {'deleted_at': DateTime.now().toUtc().toIso8601String()});

  Future<void> _update(String id, Map<String, Object?> values) =>
      guardRepository(() async {
        await _table.update(values).eq('id', id).select('id').single();
      });
}
