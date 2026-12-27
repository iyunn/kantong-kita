import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/presentation/category_reorder_list.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// Sub-kategori satu kategori utama (Tahap 2c-4b, referensi Fillian 27 Des):
/// judul = penanda + nama induk; ✏️ di bilah atas = ubah induk, ＋ = sub
/// baru ("Sub dari" sudah terisi). Tiap baris 🗑 · ✏️ · ≡ geser urutan.
class CategorySubsScreen extends ConsumerWidget {
  const CategorySubsScreen({required this.parentId, super.key});

  final String parentId;

  static const editParentKey = Key('categorySubs.editParent');
  static const addKey = Key('categorySubs.add');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final categories = ref.watch(categoriesProvider);
    final all = categories.value;

    if (all == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.categoriesTitle)),
        body: Center(
          child: categories.hasError
              ? EmptyState(
                  icon: AppIcon.warning,
                  message: l10n.errorLoadFailed,
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(categoriesProvider),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }

    final parent = all.where((c) => c.id == parentId).firstOrNull;
    if (parent == null) {
      // Mis. induknya baru saja dihapus dari form.
      return Scaffold(
        appBar: AppBar(title: Text(l10n.categoriesTitle)),
        body: Center(
          child: EmptyState(
            icon: AppIcon.empty,
            message: l10n.categoryNotFound,
          ),
        ),
      );
    }

    final subs = [
      for (final c in all)
        if (c.parentId == parent.id && !c.archived) c,
    ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    void addSub() => context
        .push(AppRoutes.categoryNewOf(parent.kind.name, parentId: parent.id))
        .ignore();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            MarkerView(
              marker: parent.marker,
              fallback: AppIcon.category,
              size: 32,
              color: markerColorFromToken(parent.colorToken),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                categoryDisplayName(parent, l10n),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: editParentKey,
            tooltip: l10n.categoryEditAction,
            onPressed: () => context.push(AppRoutes.categoryEdit(parent.id)),
            icon: const TokenIcon(AppIcon.edit),
          ),
          IconButton(
            key: addKey,
            tooltip: l10n.categorySubAdd,
            onPressed: addSub,
            icon: const TokenIcon(AppIcon.add),
          ),
        ],
      ),
      body: subs.isEmpty
          ? Center(
              child: EmptyState(
                icon: AppIcon.category,
                message: l10n.categorySubsEmpty,
                actionLabel: l10n.categorySubAdd,
                onAction: addSub,
              ),
            )
          : CategoryReorderList(
              items: subs,
              all: all,
              onRefresh: () => ref.refresh(categoriesProvider.future),
            ),
    );
  }
}
