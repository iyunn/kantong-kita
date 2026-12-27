import 'package:kantong_kita/core/data/repository_exception.dart';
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
}
