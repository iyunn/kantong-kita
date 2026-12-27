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
  Future<List<Category>> deletedCategories() => guardRepository(() async {
    final rows = await _table
        .select(categoryColumns)
        .not('deleted_at', 'is', null);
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
      guardRepository(() async {
        await _client.rpc<void>(
          'set_category_archived',
          params: {'p_category_id': id, 'p_archived': archived},
        );
      });

  @override
  Future<void> deleteCategory(String id) => guardRepository(() async {
    await _client.rpc<void>('delete_category', params: {'p_category_id': id});
  });

  @override
  Future<void> reorderCategories(List<String> ids) => guardRepository(() async {
    await _client.rpc<void>('reorder_categories', params: {'p_ids': ids});
  });
}
