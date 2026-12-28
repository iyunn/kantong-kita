import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/widgets/amount_text.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/core/widgets/pull_to_refresh.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_overview.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_kind_view.dart';
import 'package:material_ui/material_ui.dart';

/// Lainnya › Kantong (Tahap 2c-3a, keputusan Fillian 27 Des): total, lalu
/// kantong per grup dengan total grup, "Tanpa grup", dan bagian "Diarsipkan"
/// yang terlipat. ＋ di pojok kanan atas = tambah, ketuk kantong = ubah
/// (2c-3b). Grup (2c-3c): ikon tumpukan = Kelola grup, ketuk judul grup =
/// ubah grup itu, "Tambah grup" di bawah daftar.
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  static const archivedKey = Key('pockets.archived');
  static const addKey = Key('pockets.add');
  static const manageGroupsKey = Key('pockets.manageGroups');
  static const addGroupKey = Key('pockets.addGroup');
  static Key groupHeaderKey(String id) => Key('pockets.group.$id');
  static Key walletKey(String id) => Key('pockets.wallet.$id');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overview = ref.watch(walletOverviewProvider);

    Future<void> refresh() => ref.refresh(walletOverviewProvider.future);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.pocketsTitle),
        actions: [
          IconButton(
            key: WalletsScreen.manageGroupsKey,
            tooltip: l10n.groupsManageTitle,
            onPressed: () => context.push(AppRoutes.groups),
            icon: const TokenIcon(AppIcon.group),
          ),
          IconButton(
            key: WalletsScreen.addKey,
            tooltip: l10n.pocketAdd,
            onPressed: () => context.push(AppRoutes.pocketNew),
            icon: const TokenIcon(AppIcon.add),
          ),
        ],
      ),
      body: PullToRefresh(
        onRefresh: refresh,
        child: switch (overview) {
          AsyncData(:final value) => _Content(overview: value),
          AsyncError() => Center(
            child: EmptyState(
              icon: AppIcon.warning,
              message: l10n.errorLoadFailed,
              actionLabel: l10n.retry,
              onAction: () => ref.invalidate(walletOverviewProvider),
            ),
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.overview});

  final WalletOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    if (overview.isEmpty) {
      return Center(
        child: EmptyState(
          icon: AppIcon.wallet,
          message: l10n.pocketsEmpty,
          actionLabel: l10n.pocketAdd,
          onAction: () => context.push(AppRoutes.pocketNew),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kartu yang sama dengan kartu kantong di bawahnya (permintaan
          // Fillian 27 Des: total diberi garis tepi).
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.totalLabel, style: textTheme.bodySmall),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: AmountText(
                      overview.total.minor,
                      style: textTheme.displaySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final section in overview.sections) ...[
            _SectionHeader(section: section),
            _WalletCard(
              wallets: section.wallets,
              overview: overview,
              emptyText: l10n.groupEmpty,
            ),
          ],
          const SizedBox(height: 12),
          Align(
            child: TextButton.icon(
              key: WalletsScreen.addGroupKey,
              onPressed: () => context.push(AppRoutes.groupNew),
              icon: const TokenIcon(AppIcon.add, size: 20),
              label: Text(l10n.groupAdd),
            ),
          ),
          if (overview.archived.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                key: WalletsScreen.archivedKey,
                shape: const Border(),
                collapsedShape: const Border(),
                title: Text(
                  l10n.archivedSection(overview.archived.length),
                  style: textTheme.bodyMedium,
                ),
                children: [
                  for (final wallet in overview.archived)
                    _WalletTile(wallet: wallet, overview: overview),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.section});

  final WalletSection section;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final group = section.group;
    final row = Padding(
      // Kanan 24 = padding kanan ListTile M3 di kartu kantong, jadi total grup
      // sejajar dengan saldo kantong di bawahnya.
      padding: const EdgeInsets.fromLTRB(4, 12, 24, 8),
      child: Row(
        children: [
          if (group?.marker != null) ...[
            MarkerView(
              marker: group!.marker,
              fallback: AppIcon.group,
              size: 24,
              color: markerColorFromToken(group.colorToken),
            ),
            const SizedBox(width: 8),
          ],
          // Nama (+ ›) mengambil seluruh sisa ruang, jadi nominal selalu rata
          // kanan di semua grup (Flexible + Spacer membagi ruang sama rata).
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    group?.name ?? l10n.ungroupedLabel,
                    style: textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (group != null) ...[
                  const SizedBox(width: 4),
                  TokenIcon(
                    AppIcon.chevronRight,
                    size: 16,
                    color: tokens.colors.textSecondary,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          AmountText(
            section.total.minor,
            style: textTheme.bodySmall?.copyWith(
              fontFamily: textTheme.titleMedium?.fontFamily,
              fontFeatures: textTheme.titleMedium?.fontFeatures,
            ),
          ),
        ],
      ),
    );
    final padded = Padding(padding: const EdgeInsets.only(top: 8), child: row);
    if (group == null) return padded;
    // Ketuk judul grup → ubah grup itu (keputusan Fillian 27 Des).
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        button: true,
        label: l10n.groupEditSemantics(group.name),
        child: InkWell(
          key: WalletsScreen.groupHeaderKey(group.id),
          borderRadius: BorderRadius.circular(tokens.shape.radiusSm),
          onTap: () => context.push(AppRoutes.groupEdit(group.id)),
          child: row,
        ),
      ),
    );
  }
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({
    required this.wallets,
    required this.overview,
    required this.emptyText,
  });

  final List<Wallet> wallets;
  final WalletOverview overview;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: wallets.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                emptyText,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < wallets.length; i++) ...[
                  if (i > 0) Divider(indent: 64, color: tokens.colors.line),
                  _WalletTile(wallet: wallets[i], overview: overview),
                ],
              ],
            ),
    );
  }
}

class _WalletTile extends StatelessWidget {
  const _WalletTile({required this.wallet, required this.overview});

  final Wallet wallet;
  final WalletOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subtitle = [
      walletKindLabel(wallet.kind, l10n),
      if (!wallet.includeInTotal) l10n.notCountedLabel,
    ].join(' · ');
    return ListTile(
      key: WalletsScreen.walletKey(wallet.id),
      leading: MarkerView(
        marker: wallet.marker,
        fallback: walletKindIcon(wallet.kind),
        color: markerColorFromToken(wallet.colorToken),
      ),
      title: Text(wallet.name, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle),
      trailing: AmountText(overview.balanceOf(wallet).minor),
      // Halaman kantong; ubah kantong lewat ✏️ di sana (Tahap 2d-2b).
      onTap: () => context.push(AppRoutes.pocketDetail(wallet.id)),
    );
  }
}
