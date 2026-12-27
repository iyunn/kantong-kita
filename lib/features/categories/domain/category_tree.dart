import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:material_ui/material_ui.dart';

/// Satu kategori utama + sub-kategorinya yang aktif.
@immutable
class CategoryBranch {
  const CategoryBranch({required this.category, required this.children});

  final Category category;
  final List<Category> children;
}

/// Susunan layar Kategori untuk satu jenis (Tahap 2c-4, keputusan Fillian
/// 27 Des): kategori utama aktif dengan sub-kategori **menjorok di bawahnya**,
/// lalu yang diarsipkan (datar). Sub-kategori aktif yang induknya tidak aktif
/// (mis. data lama) tampil sebagai kategori utama — tidak ada yang hilang.
@immutable
class CategoryTree {
  const CategoryTree({required this.branches, required this.archived});

  factory CategoryTree.build(List<Category> all, CategoryKind kind) {
    final ofKind = all.where((c) => c.kind == kind).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    final active = ofKind.where((c) => !c.archived).toList();
    final activeIds = {for (final c in active) c.id};
    final topLevel = active.where(
      (c) => c.parentId == null || !activeIds.contains(c.parentId),
    );
    return CategoryTree(
      branches: [
        for (final category in topLevel)
          CategoryBranch(
            category: category,
            children: [
              if (category.parentId == null)
                for (final child in active)
                  if (child.parentId == category.id) child,
            ],
          ),
      ],
      archived: ofKind.where((c) => c.archived).toList(),
    );
  }

  final List<CategoryBranch> branches;
  final List<Category> archived;

  bool get isEmpty => branches.isEmpty && archived.isEmpty;
}

/// Kategori yang bisa jadi induk [category] (atau kategori baru bila `null`):
/// kategori utama aktif berjenis sama, bukan dirinya sendiri. Induk yang
/// sekarang tetap ada walau diarsipkan, supaya tidak terlepas tanpa sengaja.
List<Category> parentOptions(
  List<Category> all,
  CategoryKind kind, {
  Category? category,
}) => [
  for (final c in all)
    if (c.kind == kind &&
        c.parentId == null &&
        c.id != category?.id &&
        (!c.archived || c.id == category?.parentId))
      c,
]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

/// Jumlah sub-kategori (aktif & diarsipkan) milik [id].
int childCount(List<Category> all, String id) =>
    all.where((c) => c.parentId == id).length;
