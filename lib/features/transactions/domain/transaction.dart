import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:material_ui/material_ui.dart';

/// Tipe transaksi. Nama enum = nilai kolom `transactions.type`.
enum TransactionType {
  expense,
  income,
  transfer,
  adjustment;

  /// Jenis kategori untuk tipe ini; `null` = tanpa kategori (transfer,
  /// penyesuaian).
  CategoryKind? get categoryKind => switch (this) {
    TransactionType.expense => CategoryKind.expense,
    TransactionType.income => CategoryKind.income,
    TransactionType.transfer || TransactionType.adjustment => null,
  };
}

/// Satu transaksi tersimpan (ARCHITECTURE D-05: nominal satuan terkecil).
@immutable
class Transaction {
  const Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.walletId,
    required this.occurredOn,
    required this.occurredAt,
    this.toWalletId,
    this.fee = Money.zero,
    this.categoryId,
    this.note,
    this.affectsBalance = true,
  });

  final String id;
  final TransactionType type;

  /// Selalu positif, kecuali penyesuaian (selisih, boleh minus).
  final Money amount;
  final String walletId;
  final String? toWalletId;

  /// Biaya transfer, dipotong dari kantong asal.
  final Money fee;
  final String? categoryId;
  final CalendarDate occurredOn;
  final DateTime occurredAt;
  final String? note;

  /// `false` = penyesuaian "hanya catatan" — tidak mengubah saldo (D-46).
  final bool affectsBalance;

  @override
  bool operator ==(Object other) =>
      other is Transaction &&
      other.id == id &&
      other.type == type &&
      other.amount == amount &&
      other.walletId == walletId &&
      other.toWalletId == toWalletId &&
      other.fee == fee &&
      other.categoryId == categoryId &&
      other.occurredOn == occurredOn &&
      other.occurredAt == occurredAt &&
      other.note == note &&
      other.affectsBalance == affectsBalance;

  @override
  int get hashCode => Object.hash(
    id,
    type,
    amount,
    walletId,
    toWalletId,
    fee,
    categoryId,
    occurredOn,
    occurredAt,
    note,
    affectsBalance,
  );
}

/// Isian untuk mencatat transaksi.
@immutable
class TransactionInput {
  const TransactionInput({
    required this.type,
    required this.amount,
    required this.walletId,
    required this.occurredOn,
    required this.occurredAt,
    this.toWalletId,
    this.fee = Money.zero,
    this.categoryId,
    this.note,
    this.affectsBalance = true,
  });

  final TransactionType type;
  final Money amount;
  final String walletId;
  final String? toWalletId;
  final Money fee;
  final String? categoryId;
  final CalendarDate occurredOn;
  final DateTime occurredAt;
  final String? note;
  final bool affectsBalance;
}

/// Waktu transaksi untuk tanggal pilihan: hari ini = jam sekarang; tanggal
/// lain = pukul 12.00 waktu HP (urutan dalam sehari tetap masuk akal).
DateTime occurredAtFor(CalendarDate day, [DateTime? now]) {
  final local = now ?? DateTime.now();
  if (CalendarDate.fromDateTime(local) == day) return local.toUtc();
  return DateTime(day.year, day.month, day.day, 12).toUtc();
}

/// Waktu transaksi dari tanggal + jam pilihan user (waktu HP), untuk urutan
/// transaksi dalam sehari (Tahap 2d-1g — jam bisa diubah di form).
DateTime occurredAtWithTime(CalendarDate day, int hour, int minute) =>
    DateTime(day.year, day.month, day.day, hour, minute).toUtc();

/// Selisih penyesuaian: saldo sebenarnya − saldo di app.
Money adjustmentDifference({required Money actual, required Money current}) =>
    actual - current;
