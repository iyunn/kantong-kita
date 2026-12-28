import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:material_ui/material_ui.dart';

/// Bulan kalender untuk daftar transaksi (Tahap 2d-2a).
@immutable
class TransactionMonth implements Comparable<TransactionMonth> {
  const TransactionMonth(this.year, this.month)
    : assert(month >= 1 && month <= 12, 'month 1–12');

  factory TransactionMonth.of(CalendarDate date) =>
      TransactionMonth(date.year, date.month);

  final int year;
  final int month;

  CalendarDate get first => CalendarDate(year, month, 1);
  CalendarDate get last => first.lastOfMonth;

  TransactionMonth get previous => month == 1
      ? TransactionMonth(year - 1, 12)
      : TransactionMonth(year, month - 1);

  TransactionMonth get next => month == 12
      ? TransactionMonth(year + 1, 1)
      : TransactionMonth(year, month + 1);

  @override
  int compareTo(TransactionMonth other) =>
      year != other.year ? year - other.year : month - other.month;

  @override
  bool operator ==(Object other) =>
      other is TransactionMonth && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}

/// Total pemasukan & pengeluaran sekumpulan transaksi.
///
/// Aturan (Tahap 2d-2a): pemasukan = transaksi pemasukan; pengeluaran =
/// transaksi pengeluaran + **biaya admin transfer** (uang yang benar-benar
/// keluar). Nominal transfer itu sendiri (pindah antar-kantong) dan
/// penyesuaian saldo tidak dihitung.
@immutable
class TransactionTotals {
  const TransactionTotals({required this.income, required this.expense});

  factory TransactionTotals.of(Iterable<Transaction> transactions) {
    var income = Money.zero;
    var expense = Money.zero;
    for (final t in transactions) {
      switch (t.type) {
        case TransactionType.income:
          income += t.amount;
        case TransactionType.expense:
          expense += t.amount;
        case TransactionType.transfer:
          expense += t.fee;
        case TransactionType.adjustment:
          break;
      }
    }
    return TransactionTotals(income: income, expense: expense);
  }

  static const zero = TransactionTotals(
    income: Money.zero,
    expense: Money.zero,
  );

  final Money income;
  final Money expense;

  /// Pemasukan − pengeluaran.
  Money get net => income - expense;

  @override
  bool operator ==(Object other) =>
      other is TransactionTotals &&
      other.income == income &&
      other.expense == expense;

  @override
  int get hashCode => Object.hash(income, expense);
}

/// Arus uang **satu kantong** (halaman per kantong, Tahap 2d-2b).
///
/// Transfer keluar = nominal + biaya admin (biaya dibayar kantong asal);
/// transfer masuk = nominal. Penyesuaian hanya yang dihitung ke saldo (D-46).
@immutable
class WalletFlow {
  const WalletFlow({
    required this.income,
    required this.expense,
    required this.transferIn,
    required this.transferOut,
    required this.adjustment,
  });

  factory WalletFlow.of(Iterable<Transaction> transactions, String walletId) {
    var income = Money.zero;
    var expense = Money.zero;
    var transferIn = Money.zero;
    var transferOut = Money.zero;
    var adjustment = Money.zero;
    for (final t in transactions) {
      switch (t.type) {
        case TransactionType.income when t.walletId == walletId:
          income += t.amount;
        case TransactionType.expense when t.walletId == walletId:
          expense += t.amount;
        case TransactionType.transfer when t.walletId == walletId:
          transferOut += t.amount + t.fee;
        case TransactionType.transfer when t.toWalletId == walletId:
          transferIn += t.amount;
        case TransactionType.adjustment
            when t.walletId == walletId && t.affectsBalance:
          adjustment += t.amount;
        default:
          break;
      }
    }
    return WalletFlow(
      income: income,
      expense: expense,
      transferIn: transferIn,
      transferOut: transferOut,
      adjustment: adjustment,
    );
  }

  final Money income;
  final Money expense;
  final Money transferIn;
  final Money transferOut;

  /// Penyesuaian yang dihitung ke saldo (bisa minus).
  final Money adjustment;

  /// Perubahan saldo kantong karena transaksi-transaksi ini.
  Money get movement =>
      income - expense + transferIn - transferOut + adjustment;

  /// Masuk (pemasukan + transfer masuk) & keluar (pengeluaran + transfer
  /// keluar + biaya) — untuk total harian di halaman kantong.
  TransactionTotals get totals => TransactionTotals(
    income: income + transferIn,
    expense: expense + transferOut,
  );
}

/// Transaksi satu tanggal, terbaru di atas.
@immutable
class TransactionDay {
  const TransactionDay({
    required this.date,
    required this.transactions,
    required this.totals,
  });

  final CalendarDate date;
  final List<Transaction> transactions;
  final TransactionTotals totals;
}

/// Urutan daftar: tanggal terbaru, lalu jam terbaru; `id` sebagai penentu
/// agar urutan stabil.
int compareNewestFirst(Transaction a, Transaction b) {
  final byDay = b.occurredOn.compareTo(a.occurredOn);
  if (byDay != 0) return byDay;
  final byTime = b.occurredAt.compareTo(a.occurredAt);
  if (byTime != 0) return byTime;
  return a.id.compareTo(b.id);
}

/// Kelompokkan per tanggal (terbaru di atas) + total tiap hari. [walletId]
/// diisi = total dilihat dari kantong itu ([WalletFlow.totals]).
List<TransactionDay> groupByDay(
  Iterable<Transaction> transactions, {
  String? walletId,
}) {
  final sorted = transactions.toList()..sort(compareNewestFirst);
  final days = <TransactionDay>[];
  var start = 0;
  for (var i = 1; i <= sorted.length; i++) {
    if (i == sorted.length ||
        sorted[i].occurredOn != sorted[start].occurredOn) {
      final items = List<Transaction>.unmodifiable(sorted.sublist(start, i));
      days.add(
        TransactionDay(
          date: sorted[start].occurredOn,
          transactions: items,
          totals: walletId == null
              ? TransactionTotals.of(items)
              : WalletFlow.of(items, walletId).totals,
        ),
      );
      start = i;
    }
  }
  return days;
}
