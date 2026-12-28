import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/data/transaction_rows.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [TransactionRepository] dengan Supabase (RLS menjaga kepemilikan — D-33).
class SupabaseTransactionRepository implements TransactionRepository {
  SupabaseTransactionRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Transaction> createTransaction(TransactionInput input) =>
      guardRepository(() async {
        final row = await _client
            .from('transactions')
            .insert(transactionInputToRow(input))
            .select(transactionColumns)
            .single();
        return transactionFromRow(row);
      });

  /// Batas baris per permintaan (PostgREST Supabase membatasi 1000 baris);
  /// bulan yang lebih ramai diambil bertahap.
  static const _pageSize = 1000;

  @override
  Future<List<Transaction>> transactionsBetween(
    CalendarDate from,
    CalendarDate to, {
    String? walletId,
  }) => guardRepository(() async {
    final result = <Transaction>[];
    for (var offset = 0; ; offset += _pageSize) {
      var query = _client
          .from('transactions')
          .select(transactionColumns)
          .isFilter('deleted_at', null);
      if (walletId != null) {
        query = query.or('wallet_id.eq.$walletId,to_wallet_id.eq.$walletId');
      }
      final rows = await query
          .gte('occurred_on', from.toIso())
          .lte('occurred_on', to.toIso())
          .order('occurred_on', ascending: false)
          .order('occurred_at', ascending: false)
          .order('id', ascending: true)
          .range(offset, offset + _pageSize - 1);
      result.addAll(rows.map(transactionFromRow));
      if (rows.length < _pageSize) return result;
    }
  });

  @override
  Future<Transaction> transaction(String id) => guardRepository(() async {
    final row = await _client
        .from('transactions')
        .select(transactionColumns)
        .eq('id', id)
        .isFilter('deleted_at', null)
        .single();
    return transactionFromRow(row);
  });

  @override
  Future<Transaction> updateTransaction(String id, TransactionInput input) =>
      guardRepository(() async {
        final row = await _client
            .from('transactions')
            .update(transactionInputToRow(input))
            .eq('id', id)
            .isFilter('deleted_at', null)
            .select(transactionColumns)
            .single();
        return transactionFromRow(row);
      });

  @override
  Future<void> deleteTransaction(String id) => guardRepository(() async {
    await _client
        .from('transactions')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id)
        .isFilter('deleted_at', null)
        .select('id')
        .single();
  });

  @override
  Future<void> restoreTransaction(String id) => guardRepository(() async {
    await _client
        .from('transactions')
        .update({'deleted_at': null})
        .eq('id', id)
        .select('id')
        .single();
  });
}
