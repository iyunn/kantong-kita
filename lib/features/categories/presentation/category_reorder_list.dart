import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/domain/category_tree.dart';
import 'package:kantong_kita/features/categories/presentation/category_form_screen.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Key baris daftar kategori (halaman Kategori & halaman sub-kategori).
abstract final class CategoryListKeys {
  static Key rowKey(String id) => Key('categories.row.$id');
  static Key editKey(String id) => Key('categories.edit.$id');
  static Key deleteKey(String id) => Key('categories.delete.$id');
  static Key handleKey(String id) => Key('categories.handle.$id');
}

/// Daftar kategori bergaya referensi Fillian (Tahap 2c-4b): tiap baris
/// 🗑 hapus · penanda + nama · ✏️ ubah · ≡ tahan & geser urutan. Ketuk
/// baris = [onTap] (kategori utama → halaman sub-kategori; sub → tidak ada
/// apa-apa). Urutan disimpan dalam satu RPC; bila gagal kembali semula.
class CategoryReorderList extends ConsumerStatefulWidget {
  const CategoryReorderList({
    required this.items,
    required this.all,
    this.onTap,
    this.showSubCount = false,
    this.footer,
    this.onRefresh,
    super.key,
  });

  /// Saudara yang diurutkan (kategori utama satu jenis, atau sub satu induk).
  final List<Category> items;

  /// Semua kategori (untuk jumlah sub & pesan hapus).
  final List<Category> all;
  final ValueChanged<Category>? onTap;

  /// Kategori utama: keterangan "2 sub-kategori".
  final bool showSubCount;
  final Widget? footer;

  /// Tarik ke bawah = muat ulang. Daftar ini sendiri yang bergulir —
  /// jangan dibungkus `PullToRefresh` (gulir di dalam gulir).
  final Future<void> Function()? onRefresh;

  @override
  ConsumerState<CategoryReorderList> createState() =>
      _CategoryReorderListState();
}

class _CategoryReorderListState extends ConsumerState<CategoryReorderList> {
  /// Urutan baru yang sedang disimpan (tampil sampai data server termuat).
  List<Category>? _pending;

  void _showError(RepositoryException error) {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error.failure == RepositoryFailure.network
              ? l10n.errorNetwork
              : l10n.errorSaveFailed,
        ),
      ),
    );
  }

  /// [to] sudah disesuaikan untuk item yang dipindah (`onReorderItem`).
  Future<void> _reorder(List<Category> current, int from, int to) async {
    if (to == from) return;
    final next = List.of(current);
    next.insert(to, next.removeAt(from));
    setState(() => _pending = next);
    try {
      await ref.read(categoryRepositoryProvider).reorderCategories([
        for (final c in next) c.id,
      ]);
      if (!mounted) return;
      ref.invalidate(categoriesProvider);
      await ref.read(categoriesProvider.future);
    } on RepositoryException catch (error) {
      if (mounted) _showError(error);
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  Future<void> _delete(Category category) async {
    final confirmed = await confirmDeleteCategory(
      context,
      childCount(widget.all, category.id),
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(categoryRepositoryProvider).deleteCategory(category.id);
      if (mounted) ref.invalidate(categoriesProvider);
    } on RepositoryException catch (error) {
      if (mounted) _showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = _pending ?? widget.items;
    final list = ReorderableListView.builder(
      buildDefaultDragHandles: false,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      header: Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
        child: Text(
          l10n.categoryRowHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      footer: widget.footer,
      itemCount: items.length,
      onReorderItem: (from, to) => _reorder(items, from, to),
      itemBuilder: (context, index) {
        final category = items[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(category.id),
          index: index,
          child: _CategoryRow(
            category: category,
            index: index,
            subtitle: widget.showSubCount
                ? l10n.categorySubCount(
                    widget.all
                        .where((c) => c.parentId == category.id && !c.archived)
                        .length,
                  )
                : null,
            onTap: widget.onTap == null ? null : () => widget.onTap!(category),
            onDelete: () => _delete(category),
          ),
        );
      },
    );
    final onRefresh = widget.onRefresh;
    if (onRefresh == null) return list;
    final colors = context.tokens.colors;
    return RefreshIndicator(
      color: colors.accent,
      backgroundColor: colors.surfaceRaised,
      onRefresh: onRefresh,
      child: list,
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.index,
    required this.subtitle,
    required this.onTap,
    required this.onDelete,
  });

  final Category category;
  final int index;
  final String? subtitle;
  final VoidCallback? onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.tokens.colors;
    final subtitle = this.subtitle;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: CategoryListKeys.rowKey(category.id),
          contentPadding: const EdgeInsetsDirectional.only(start: 4, end: 4),
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: CategoryListKeys.deleteKey(category.id),
                tooltip: l10n.deleteAction,
                onPressed: onDelete,
                icon: TokenIcon(AppIcon.delete, color: colors.danger),
              ),
              MarkerView(
                marker: category.marker,
                fallback: AppIcon.category,
                size: 32,
                color: markerColorFromToken(category.colorToken),
              ),
            ],
          ),
          title: Text(
            categoryDisplayName(category, l10n),
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: subtitle == null ? null : Text(subtitle),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                key: CategoryListKeys.editKey(category.id),
                tooltip: l10n.categoryEditAction,
                onPressed: () =>
                    context.push(AppRoutes.categoryEdit(category.id)),
                icon: TokenIcon(AppIcon.edit, color: colors.textSecondary),
              ),
              ReorderableDragStartListener(
                key: CategoryListKeys.handleKey(category.id),
                index: index,
                child: Semantics(
                  label: l10n.dragHandleLabel,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: TokenIcon(
                      AppIcon.dragHandle,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
