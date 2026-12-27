import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';

/// Akses data transaksi (ARCHITECTURE D-34). Semua method melempar
/// `RepositoryException` bila gagal; aturan tipe/kategori/kantong dijaga
/// constraint & trigger database → `RepositoryFailure.invalid`. Ubah, hapus
/// & urungkan menyusul di Tahap 2d-2a-2.
abstract interface class TransactionRepository {
  Future<Transaction> createTransaction(TransactionInput input);

  /// Transaksi yang belum dihapus dengan `occurred_on` di antara [from] dan
  /// [to] (termasuk keduanya), terbaru di atas (Tahap 2d-2a).
  Future<List<Transaction>> transactionsBetween(
    CalendarDate from,
    CalendarDate to,
  );
}
