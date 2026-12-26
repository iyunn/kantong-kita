import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/features/categories/data/category_rows.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';

void main() {
  test('baris kategori → Category', () {
    final category = categoryFromRow(const {
      'id': 'c2',
      'kind': 'expense',
      'name': 'Maintenance Mobil',
      'system_key': null,
      'parent_id': 'c1',
      'icon': '🚗',
      'color_token': null,
      'archived': false,
      'sort_order': 1,
    });
    expect(category.kind, CategoryKind.expense);
    expect(category.isSubcategory, isTrue);
    expect(category.marker, EmojiMarker.tryCreate('🚗'));
  });

  test('CategoryInput → baris', () {
    expect(
      categoryInputToRow(
        const CategoryInput(
          kind: CategoryKind.income,
          name: ' Penjualan ',
          marker: IconMarker('receipt'),
        ),
      ),
      {
        'kind': 'income',
        'name': 'Penjualan',
        'parent_id': null,
        'icon': 'ph:receipt',
        'color_token': null,
        'system_key': null,
      },
    );
  });
}
