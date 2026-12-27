import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';

const categoryColumns =
    'id, kind, name, system_key, parent_id, icon, color_token, archived, '
    'sort_order';

Category categoryFromRow(Map<String, dynamic> row) => Category(
  id: row['id'] as String,
  kind: CategoryKind.values.byName(row['kind'] as String),
  name: row['name'] as String,
  systemKey: row['system_key'] as String?,
  parentId: row['parent_id'] as String?,
  marker: Marker.parse(row['icon'] as String?),
  colorToken: row['color_token'] as String?,
  archived: row['archived'] as bool,
  sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
);

Map<String, Object?> categoryInputToRow(CategoryInput input) => {
  'kind': input.kind.name,
  'name': input.name.trim(),
  'parent_id': input.parentId,
  'icon': input.marker?.stored,
  'color_token': input.colorToken,
  'system_key': input.systemKey,
  'sort_order': ?input.sortOrder,
};
