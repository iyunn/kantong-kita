import 'package:kantong_kita/features/transactions/domain/transaction.dart';

/// Akses data transaksi (ARCHITECTURE D-34). Semua method melempar
/// `RepositoryException` bila gagal; aturan tipe/kategori/kantong dijaga
/// constraint & trigger database → `RepositoryFailure.invalid`. Daftar,
/// ubah, hapus & urungkan menyusul di Tahap 2d-2.
abstract interface class TransactionRepository {
  Future<Transaction> createTransaction(TransactionInput input);
}
