import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/wallets/data/wallet_rows.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [WalletRepository] dengan Supabase. Keamanan dijaga RLS (D-33): query
/// tidak memfilter user_id sendiri, database yang membatasi ke milik user.
class SupabaseWalletRepository implements WalletRepository {
  SupabaseWalletRepository(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _groups => _client.from('wallet_groups');
  SupabaseQueryBuilder get _wallets => _client.from('wallets');

  static String _now() => DateTime.now().toUtc().toIso8601String();

  @override
  Future<List<WalletGroup>> groups() => guardRepository(() async {
    final rows = await _groups
        .select(walletGroupColumns)
        .isFilter('deleted_at', null)
        .order('sort_order', ascending: true)
        .order('created_at', ascending: true);
    return rows.map(walletGroupFromRow).toList();
  });

  @override
  Future<WalletGroup> createGroup({
    required String name,
    Marker? marker,
    String? colorToken,
    int? sortOrder,
  }) => guardRepository(() async {
    final row = await _groups
        .insert({
          ...walletGroupToRow(
            name: name,
            marker: marker,
            colorToken: colorToken,
          ),
          'sort_order': ?sortOrder,
        })
        .select(walletGroupColumns)
        .single();
    return walletGroupFromRow(row);
  });

  @override
  Future<WalletGroup> updateGroup(WalletGroup group) =>
      guardRepository(() async {
        final row = await _groups
            .update({
              ...walletGroupToRow(
                name: group.name,
                marker: group.marker,
                colorToken: group.colorToken,
              ),
              'sort_order': group.sortOrder,
            })
            .eq('id', group.id)
            .select(walletGroupColumns)
            .single();
        return walletGroupFromRow(row);
      });

  @override
  Future<void> deleteGroup(String id) => guardRepository(() async {
    await _client.rpc<void>('delete_wallet_group', params: {'p_group_id': id});
  });

  @override
  Future<void> reorderGroups(List<String> ids) => guardRepository(() async {
    await _client.rpc<void>('reorder_wallet_groups', params: {'p_ids': ids});
  });

  @override
  Future<List<Wallet>> wallets() => guardRepository(() async {
    final rows = await _wallets
        .select(walletColumns)
        .isFilter('deleted_at', null)
        .order('sort_order', ascending: true)
        .order('created_at', ascending: true);
    return rows.map(walletFromRow).toList();
  });

  @override
  Future<Wallet> createWallet(WalletInput input) => guardRepository(() async {
    final row = await _wallets
        .insert(walletInputToRow(input))
        .select(walletColumns)
        .single();
    return walletFromRow(row);
  });

  @override
  Future<Wallet> updateWallet(String id, WalletInput input) =>
      guardRepository(() async {
        final row = await _wallets
            .update(walletInputToRow(input))
            .eq('id', id)
            .select(walletColumns)
            .single();
        return walletFromRow(row);
      });

  @override
  Future<void> setArchived(String id, {required bool archived}) =>
      _updateWallet(id, {'archived': archived});

  @override
  Future<void> setIncludeInTotal(String id, {required bool include}) =>
      _updateWallet(id, {'include_in_total': include});

  @override
  Future<void> deleteWallet(String id) =>
      _updateWallet(id, {'deleted_at': _now()});

  @override
  Future<bool> hasTransactions(String id) => guardRepository(() async {
    final rows = await _client
        .from('transactions')
        .select('id')
        .isFilter('deleted_at', null)
        .or('wallet_id.eq.$id,to_wallet_id.eq.$id')
        .limit(1);
    return rows.isNotEmpty;
  });

  Future<void> _updateWallet(String id, Map<String, Object?> values) =>
      guardRepository(() async {
        await _wallets.update(values).eq('id', id).select('id').single();
      });

  @override
  Future<WalletBalances> walletBalances() => guardRepository(() async {
    final rows = await _client
        .from('wallet_balances')
        .select('wallet_id, currency, balance');
    return walletBalancesFromRows(rows);
  });

  @override
  Future<Map<String, Money>> groupBalances() => guardRepository(() async {
    final rows = await _client
        .from('wallet_group_balances')
        .select('group_id, currency, balance');
    return groupBalancesFromRows(rows);
  });

  @override
  Future<Money> total() => guardRepository(() async {
    final rows = await _client
        .from('balance_totals')
        .select('currency, balance');
    return totalFromRows(rows);
  });

  @override
  Future<Money> balanceOn(String walletId, CalendarDate day) =>
      guardRepository(() async {
        final result = await _client.rpc<Object?>(
          'wallet_balance_on',
          params: {'p_wallet_id': walletId, 'p_day': day.toIso()},
        );
        final minor = switch (result) {
          final int value => value,
          final num value => value.toInt(),
          final String value => int.parse(value),
          _ => throw const RepositoryException(RepositoryFailure.notFound),
        };
        return Money(minor);
      });
}
