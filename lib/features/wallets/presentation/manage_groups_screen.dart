import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_overview.dart';
import 'package:material_ui/material_ui.dart';

/// Kelola grup (Tahap 2c-3c, keputusan Fillian 27 Des): daftar grup dengan
/// jumlah kantong, **tahan & geser** untuk mengubah urutan (pegangan ≡ juga
/// bisa langsung digeser), ketuk untuk ubah, ＋ untuk tambah. Urutan disimpan
/// dalam satu permintaan (D-44) dan langsung tampil (optimistis); gagal →
/// kembali ke urutan semula.
class ManageGroupsScreen extends ConsumerStatefulWidget {
  const ManageGroupsScreen({super.key});

  static const addKey = Key('groups.add');
  static Key rowKey(String id) => Key('groups.row.$id');
  static Key handleKey(String id) => Key('groups.handle.$id');

  @override
  ConsumerState<ManageGroupsScreen> createState() => _ManageGroupsScreenState();
}

class _ManageGroupsScreenState extends ConsumerState<ManageGroupsScreen> {
  /// Urutan yang sedang disimpan; `null` = ikuti data dari server.
  List<WalletGroup>? _pending;

  /// [to] sudah disesuaikan untuk item yang dipindah (`onReorderItem`).
  Future<void> _reorder(List<WalletGroup> current, int from, int to) async {
    if (to == from) return;
    final next = List.of(current);
    next.insert(to, next.removeAt(from));
    setState(() => _pending = next);

    final repository = ref.read(walletRepositoryProvider);
    try {
      await repository.reorderGroups([for (final g in next) g.id]);
      if (!mounted) return;
      ref.invalidate(walletOverviewProvider);
      // Tetap pakai urutan baru sampai data server termuat ulang.
      await ref.read(walletOverviewProvider.future);
    } on RepositoryException catch (error) {
      if (!mounted) return;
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
    } finally {
      if (mounted) setState(() => _pending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final overview = ref.watch(walletOverviewProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.groupsManageTitle),
        actions: [
          IconButton(
            key: ManageGroupsScreen.addKey,
            tooltip: l10n.groupAdd,
            onPressed: () => context.push(AppRoutes.groupNew),
            icon: const TokenIcon(AppIcon.add),
          ),
        ],
      ),
      body: switch (overview.value) {
        final WalletOverview value => _buildList(context, value),
        null when overview.hasError => Center(
          child: EmptyState(
            icon: AppIcon.warning,
            message: l10n.errorLoadFailed,
            actionLabel: l10n.retry,
            onAction: () => ref.invalidate(walletOverviewProvider),
          ),
        ),
        null => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildList(BuildContext context, WalletOverview overview) {
    final l10n = context.l10n;
    final groups = _pending ?? overview.groups;
    if (groups.isEmpty) {
      return Center(
        child: EmptyState(
          icon: AppIcon.group,
          message: l10n.groupsEmpty,
          actionLabel: l10n.groupAdd,
          onAction: () => context.push(AppRoutes.groupNew),
        ),
      );
    }
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      header: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
        child: Text(
          l10n.groupsReorderHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      itemCount: groups.length,
      onReorderItem: (from, to) => _reorder(groups, from, to),
      itemBuilder: (context, index) {
        final group = groups[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(group.id),
          index: index,
          child: _GroupRow(
            group: group,
            index: index,
            walletCount: overview.walletCountIn(group.id),
          ),
        );
      },
    );
  }
}

class _GroupRow extends StatelessWidget {
  const _GroupRow({
    required this.group,
    required this.index,
    required this.walletCount,
  });

  final WalletGroup group;
  final int index;
  final int walletCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.tokens.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: ManageGroupsScreen.rowKey(group.id),
          leading: MarkerView(
            marker: group.marker,
            fallback: AppIcon.group,
            color: markerColorFromToken(group.colorToken),
          ),
          title: Text(group.name, overflow: TextOverflow.ellipsis),
          subtitle: Text(l10n.groupWalletCount(walletCount)),
          trailing: ReorderableDragStartListener(
            key: ManageGroupsScreen.handleKey(group.id),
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
          onTap: () => context.push(AppRoutes.groupEdit(group.id)),
        ),
      ),
    );
  }
}
