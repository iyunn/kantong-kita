import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/features/transactions/data/supabase_transaction_repository.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Repository transaksi.
final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => SupabaseTransactionRepository(Supabase.instance.client),
);

/// Transaksi satu bulan (Tahap 2d-2a). Bulan yang sudah dibuka tetap
/// tersimpan sehingga pindah bulan bolak-balik tidak memuat ulang; sesudah
/// mencatat/mengubah, `ref.invalidate(monthTransactionsProvider)`.
final monthTransactionsProvider =
    FutureProvider.family<List<Transaction>, TransactionMonth>(
      (ref, month) => ref
          .watch(transactionRepositoryProvider)
          .transactionsBetween(month.first, month.last),
    );

/// Satu transaksi untuk form ubah (dibuang saat form ditutup).
final transactionProvider = FutureProvider.autoDispose
    .family<Transaction, String>(
      (ref, id) => ref.watch(transactionRepositoryProvider).transaction(id),
    );
