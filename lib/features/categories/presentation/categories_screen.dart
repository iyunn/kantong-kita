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
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Lainnya › Kategori (Tahap 2c-4, keputusan Fillian 27 Des): tab
/// Pengeluaran | Pemasukan; kategori utama dengan sub-kategori menjorok di
/// bawahnya; "Diarsipkan" terlipat di bawah. ＋ = kategori baru di tab yang
/// sedang dibuka, ketuk = ubah.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  static const addKey = Key('categories.add');
  static Key tabKey(CategoryKind kind) => Key('categories.tab.${kind.name}');
  static Key rowKey(String id) => Key('categories.row.$id');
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
              PullToRefresh(
                onRefresh: refresh,
                child: _KindList(
                  kind: kind,
                  all: value,
                  tree: CategoryTree.build(value, kind),
                ),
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
  const _KindList({required this.kind, required this.all, required this.tree});

  final CategoryKind kind;
  final List<Category> all;
  final CategoryTree tree;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    if (tree.isEmpty) {
      return Center(
        child: EmptyState(
          icon: AppIcon.category,
          message: l10n.categoriesEmpty,
          actionLabel: l10n.categoryAdd,
          onAction: () => context.push(AppRoutes.categoryNewOf(kind.name)),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final branch in tree.branches) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _CategoryTile(category: branch.category),
                  for (final child in branch.children) ...[
                    Divider(indent: 64, height: 1, color: tokens.colors.line),
                    _CategoryTile(category: child, indented: true),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (tree.archived.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(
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
          ],
        ],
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
  const _CategoryTile({
    required this.category,
    this.indented = false,
    this.parentName,
  });

  final Category category;

  /// Sub-kategori di bawah induknya: menjorok & penanda lebih kecil.
  final bool indented;

  /// Diisi untuk sub-kategori di daftar arsip: "Induk › Sub".
  final String? parentName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = categoryDisplayName(category, l10n);
    return ListTile(
      key: CategoriesScreen.rowKey(category.id),
      contentPadding: EdgeInsetsDirectional.only(
        start: indented ? 40 : 16,
        end: 24,
      ),
      leading: MarkerView(
        marker: category.marker,
        fallback: AppIcon.category,
        size: indented ? 28 : 36,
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
