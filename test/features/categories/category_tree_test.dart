import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/domain/category_tree.dart';

Category _c(
  String id, {
  CategoryKind kind = CategoryKind.expense,
  String? parent,
  bool archived = false,
  int order = 0,
}) => Category(
  id: id,
  kind: kind,
  name: id,
  parentId: parent,
  archived: archived,
  sortOrder: order,
);

void main() {
  final all = [
    _c('car', order: 1),
    _c('food'),
    _c('fuel', parent: 'car', order: 2),
    _c('old', archived: true, order: 3),
    _c('old-sub', parent: 'old', order: 4),
    _c('salary', kind: CategoryKind.income),
  ];

  test('kategori utama urut, sub-kategori di bawah induknya, per jenis', () {
    final tree = CategoryTree.build(all, CategoryKind.expense);
    expect(tree.branches.map((b) => b.category.id), ['food', 'car', 'old-sub']);
    expect(tree.branches[1].children.map((c) => c.id), ['fuel']);
    expect(tree.archived.map((c) => c.id), ['old']);
    expect(
      CategoryTree.build(all, CategoryKind.income).branches.single.category.id,
      'salary',
    );
  });

  test('sub aktif yang induknya diarsipkan tetap tampil (tidak hilang)', () {
    final tree = CategoryTree.build(all, CategoryKind.expense);
    final orphan = tree.branches.singleWhere((b) => b.category.id == 'old-sub');
    expect(orphan.children, isEmpty);
  });

  test(
    'pilihan "Sub dari": kategori utama aktif sejenis, bukan diri sendiri',
    () {
      expect(parentOptions(all, CategoryKind.expense).map((c) => c.id), [
        'food',
        'car',
      ]);
      expect(
        parentOptions(
          all,
          CategoryKind.expense,
          category: all[0],
        ).map((c) => c.id),
        ['food'],
      );
      // Induk yang sekarang tetap ada walau diarsipkan.
      expect(
        parentOptions(
          all,
          CategoryKind.expense,
          category: all[4],
        ).map((c) => c.id),
        ['food', 'car', 'old'],
      );
      expect(childCount(all, 'car'), 1);
      expect(childCount(all, 'food'), 0);
    },
  );
}
