import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';

/// Akses data transaksi (ARCHITECTURE D-34). Semua method melempar
/// `RepositoryException` bila gagal; aturan tipe/kategori/kantong dijaga
/// constraint & trigger database → `RepositoryFailure.invalid`. Hapus = soft
/// delete (`deleted_at`, D-33) sehingga Urungkan cukup mengosongkannya.
abstract interface class TransactionRepository {
  Future<Transaction> createTransaction(TransactionInput input);

  /// Transaksi yang belum dihapus dengan `occurred_on` di antara [from] dan
  /// [to] (termasuk keduanya), terbaru di atas (Tahap 2d-2a). [walletId] diisi
  /// = hanya transaksi kantong itu, sebagai asal **atau** tujuan transfer
  /// (halaman per kantong, Tahap 2d-2b).
  Future<List<Transaction>> transactionsBetween(
    CalendarDate from,
    CalendarDate to, {
    String? walletId,
  });

  /// Satu transaksi yang belum dihapus (form ubah, Tahap 2d-2a-2).
  Future<Transaction> transaction(String id);

  Future<Transaction> updateTransaction(String id, TransactionInput input);

  /// Soft delete; dibatalkan dengan [restoreTransaction].
  Future<void> deleteTransaction(String id);

  /// Urungkan [deleteTransaction].
  Future<void> restoreTransaction(String id);
}
