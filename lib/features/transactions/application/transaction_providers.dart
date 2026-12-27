import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/features/transactions/data/supabase_transaction_repository.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Repository transaksi.
final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => SupabaseTransactionRepository(Supabase.instance.client),
);
