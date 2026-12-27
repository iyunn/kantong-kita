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
/// (2c-3b); kelola grup (2c-3c) menyusul.
class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  static const archivedKey = Key('pockets.archived');
  static const addKey = Key('pockets.add');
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
    final tokens = context.tokens;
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
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.colors.surface,
              borderRadius: BorderRadius.circular(tokens.shape.radiusXl),
            ),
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
          for (final section in overview.sections) ...[
            _SectionHeader(section: section),
            _WalletCard(
              wallets: section.wallets,
              overview: overview,
              emptyText: l10n.groupEmpty,
            ),
          ],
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
    final textTheme = Theme.of(context).textTheme;
    final group = section.group;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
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
          Expanded(
            child: Text(
              group?.name ?? l10n.ungroupedLabel,
              style: textTheme.titleSmall,
              overflow: TextOverflow.ellipsis,
            ),
          ),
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
      onTap: () => context.push(AppRoutes.pocketEdit(wallet.id)),
    );
  }
}
