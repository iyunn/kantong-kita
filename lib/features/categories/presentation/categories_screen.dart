import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/core/widgets/pull_to_refresh.dart';
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/domain/category_tree.dart';
import 'package:kantong_kita/features/categories/presentation/category_reorder_list.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Lainnya › Kategori (Tahap 2c-4b, referensi Fillian 27 Des): tab
/// Pengeluaran | Pemasukan; daftar kategori utama (🗑 · nama + jumlah sub ·
/// ✏️ · ≡ geser urutan); ketuk = halaman sub-kategorinya, ✏️ = form ubah;
/// "Diarsipkan" terlipat di bawah. ＋ = kategori baru di tab yang dibuka.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  static const addKey = Key('categories.add');
  static Key tabKey(CategoryKind kind) => Key('categories.tab.${kind.name}');
  static Key rowKey(String id) => CategoryListKeys.rowKey(id);
  static Key archivedKey(CategoryKind kind) =>
      Key('categories.archived.${kind.name}');

  /// Urutan tab.
  static const kinds = [CategoryKind.expense, CategoryKind.income];

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: CategoriesScreen.kinds.length,
    vsync: this,
  );

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final categories = ref.watch(categoriesProvider);

    Future<void> refresh() => ref.refresh(categoriesProvider.future);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categoriesTitle),
        actions: [
          IconButton(
            key: CategoriesScreen.addKey,
            tooltip: l10n.categoryAdd,
            onPressed: () => context.push(
              AppRoutes.categoryNewOf(CategoriesScreen.kinds[_tabs.index].name),
            ),
            icon: const TokenIcon(AppIcon.add),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: [
            for (final kind in CategoriesScreen.kinds)
              Tab(
                key: CategoriesScreen.tabKey(kind),
                text: categoryKindLabel(kind, l10n),
              ),
          ],
        ),
      ),
      body: switch (categories) {
        AsyncData(:final value) => TabBarView(
          controller: _tabs,
          children: [
            for (final kind in CategoriesScreen.kinds)
              _KindList(
                kind: kind,
                all: value,
                tree: CategoryTree.build(value, kind),
                onRefresh: refresh,
              ),
          ],
        ),
        AsyncError() => Center(
          child: EmptyState(
            icon: AppIcon.warning,
            message: l10n.errorLoadFailed,
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(categoriesProvider),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Label jenis kategori dalam bahasa aktif.
String categoryKindLabel(CategoryKind kind, AppLocalizations l10n) =>
    switch (kind) {
      CategoryKind.expense => l10n.categoryKindExpense,
      CategoryKind.income => l10n.categoryKindIncome,
    };

class _KindList extends StatelessWidget {
  const _KindList({
    required this.kind,
    required this.all,
    required this.tree,
    required this.onRefresh,
  });

  final CategoryKind kind;
  final List<Category> all;
  final CategoryTree tree;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (tree.isEmpty) {
      return PullToRefresh(
        onRefresh: onRefresh,
        child: Center(
          child: EmptyState(
            icon: AppIcon.category,
            message: l10n.categoriesEmpty,
            actionLabel: l10n.categoryAdd,
            onAction: () => context.push(AppRoutes.categoryNewOf(kind.name)),
          ),
        ),
      );
    }
    return CategoryReorderList(
      key: PageStorageKey('categories.${kind.name}'),
      items: [for (final branch in tree.branches) branch.category],
      all: all,
      showSubCount: true,
      onRefresh: onRefresh,
      // Sub-kategori yang induknya tidak aktif (data lama) tidak punya
      // halaman sub-kategori.
      onTap: (category) {
        if (category.parentId == null) {
          context.push(AppRoutes.categorySubs(category.id)).ignore();
        }
      },
      footer: tree.archived.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  key: CategoriesScreen.archivedKey(kind),
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text(
                    l10n.archivedSection(tree.archived.length),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  children: [
                    for (final category in tree.archived)
                      _CategoryTile(
                        category: category,
                        parentName: _parentName(category, l10n),
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  /// Nama induk untuk sub-kategori yang diarsipkan (daftar arsip datar).
  String? _parentName(Category category, AppLocalizations l10n) {
    final parent = all.where((c) => c.id == category.parentId).firstOrNull;
    return parent == null ? null : categoryDisplayName(parent, l10n);
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, this.parentName});

  final Category category;

  /// Diisi untuk sub-kategori di daftar arsip: "Induk › Sub".
  final String? parentName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = categoryDisplayName(category, l10n);
    return ListTile(
      key: CategoriesScreen.rowKey(category.id),
      contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 24),
      leading: MarkerView(
        marker: category.marker,
        fallback: AppIcon.category,
        size: 36,
        color: markerColorFromToken(category.colorToken),
      ),
      title: Text(
        parentName == null ? name : '$parentName › $name',
        overflow: TextOverflow.ellipsis,
      ),
      trailing: TokenIcon(
        AppIcon.chevronRight,
        size: 18,
        color: context.tokens.colors.textSecondary,
      ),
      onTap: () => context.push(AppRoutes.categoryEdit(category.id)),
    );
  }
}
