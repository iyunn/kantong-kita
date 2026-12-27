import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';
import 'package:material_ui/material_ui.dart';

/// Satu bagian di layar Kantong: grup (atau tanpa grup) + kantong aktifnya.
@immutable
class WalletSection {
  const WalletSection({
    required this.group,
    required this.wallets,
    required this.total,
  });

  /// `null` = bagian "Tanpa grup".
  final WalletGroup? group;
  final List<Wallet> wallets;

  /// Jumlah kantong yang ikut dijumlah (dari database untuk grup).
  final Money total;
}

/// Semua data layar Kantong, dihitung dari repository (saldo dari database).
@immutable
class WalletOverview {
  const WalletOverview({
    required this.sections,
    required this.archived,
    required this.balances,
    required this.total,
  });

  /// Grup urut `sortOrder` (termasuk yang kosong), lalu "Tanpa grup" bila ada.
  final List<WalletSection> sections;
  final List<Wallet> archived;
  final WalletBalances balances;
  final Money total;

  Money balanceOf(Wallet wallet) =>
      balances[wallet.id] ?? wallet.openingBalance;

  bool get isEmpty =>
      archived.isEmpty && sections.every((section) => section.wallets.isEmpty);

  /// Grup yang belum dihapus, urut tampil.
  List<WalletGroup> get groups => [
    for (final section in sections) ?section.group,
  ];

  /// Jumlah kantong di grup [groupId], termasuk yang diarsipkan — yang ikut
  /// pindah ke "Tanpa grup" bila grupnya dihapus.
  int walletCountIn(String groupId) =>
      sections
          .where((section) => section.group?.id == groupId)
          .fold(0, (count, section) => count + section.wallets.length) +
      archived.where((wallet) => wallet.groupId == groupId).length;

  /// Menyusun bagian dari data mentah. Kantong yang merujuk grup yang tidak
  /// ada (mis. grup terhapus) masuk "Tanpa grup".
  factory WalletOverview.build({
    required List<WalletGroup> groups,
    required List<Wallet> wallets,
    required WalletBalances balances,
    required Map<String, Money> groupBalances,
    required Money total,
  }) {
    final groupIds = {for (final group in groups) group.id};
    final active = wallets.where((wallet) => !wallet.archived).toList();
    final ungrouped = active
        .where((wallet) => !groupIds.contains(wallet.groupId))
        .toList();
    Money ungroupedTotal() {
      var sum = Money.zero;
      for (final wallet in ungrouped) {
        if (wallet.includeInTotal) {
          sum += balances[wallet.id] ?? wallet.openingBalance;
        }
      }
      return sum;
    }

    return WalletOverview(
      sections: [
        for (final group in groups)
          WalletSection(
            group: group,
            wallets: active.where((w) => w.groupId == group.id).toList(),
            total: groupBalances[group.id] ?? Money.zero,
          ),
        if (ungrouped.isNotEmpty)
          WalletSection(
            group: null,
            wallets: ungrouped,
            total: ungroupedTotal(),
          ),
      ],
      archived: wallets.where((wallet) => wallet.archived).toList(),
      balances: balances,
      total: total,
    );
  }
}
