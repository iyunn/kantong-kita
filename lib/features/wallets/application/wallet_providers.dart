import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/wallets/data/supabase_wallet_repository.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_overview.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Satu-satunya tempat yang membuat repository dompet. Di test di-override.
final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => SupabaseWalletRepository(Supabase.instance.client),
);

/// Data layar Kantong. Lima permintaan berjalan bersamaan; refresh lewat
/// `ref.refresh(walletOverviewProvider.future)` (tarik untuk muat ulang).
final walletOverviewProvider = FutureProvider<WalletOverview>((ref) async {
  final repository = ref.watch(walletRepositoryProvider);
  final results = await Future.wait<Object>([
    repository.groups(),
    repository.wallets(),
    repository.walletBalances(),
    repository.groupBalances(),
    repository.total(),
  ]);
  return WalletOverview.build(
    groups: results[0] as List<WalletGroup>,
    wallets: results[1] as List<Wallet>,
    balances: results[2] as WalletBalances,
    groupBalances: results[3] as Map<String, Money>,
    total: results[4] as Money,
  );
});

/// Saldo kantong pada akhir suatu tanggal (halaman per kantong, Tahap 2d-2b).
final walletBalanceOnProvider =
    FutureProvider.family<Money, ({String walletId, CalendarDate day})>(
      (ref, key) =>
          ref.watch(walletRepositoryProvider).balanceOn(key.walletId, key.day),
    );
