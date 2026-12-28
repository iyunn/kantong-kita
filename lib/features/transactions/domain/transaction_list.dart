import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:material_ui/material_ui.dart';

/// Periode "bulan" untuk daftar & statistik (Tahap 2d-2a, awal bulan bisa
/// diatur sejak 2d-2c-1).
///
/// [startDay] = tanggal mulai periode (1–28, pengaturan Lainnya › Pengaturan).
/// Periode **dinamai menurut bulan akhirnya** (keputusan Fillian 28 Des, gaya
/// Money Manager): awal tanggal 28 → "Des 2026" = 28 Nov–27 Des. Awal tanggal 1
/// = bulan kalender biasa.
@immutable
class TransactionMonth implements Comparable<TransactionMonth> {
  const TransactionMonth(this.year, this.month, {this.startDay = 1})
    : assert(month >= 1 && month <= 12, 'month 1–12'),
      assert(startDay >= 1 && startDay <= 28, 'startDay 1–28');

  /// Periode yang memuat [date].
  factory TransactionMonth.of(CalendarDate date, {int startDay = 1}) {
    if (startDay == 1 || date.day < startDay) {
      return TransactionMonth(date.year, date.month, startDay: startDay);
    }
    // Sudah lewat tanggal mulai → periode bulan berikutnya.
    return TransactionMonth(date.year, date.month, startDay: startDay).next;
  }

  final int year;
  final int month;
  final int startDay;

  CalendarDate get first => startDay == 1
      ? CalendarDate(year, month, 1)
      : CalendarDate(_previousYear, _previousMonth, startDay);

  CalendarDate get last => startDay == 1
      ? CalendarDate(year, month, 1).lastOfMonth
      : CalendarDate(year, month, startDay - 1);

  int get _previousYear => month == 1 ? year - 1 : year;
  int get _previousMonth => month == 1 ? 12 : month - 1;

  bool contains(CalendarDate date) =>
      !date.isBefore(first) && !date.isAfter(last);

  TransactionMonth get previous =>
      TransactionMonth(_previousYear, _previousMonth, startDay: startDay);

  TransactionMonth get next => month == 12
      ? TransactionMonth(year + 1, 1, startDay: startDay)
      : TransactionMonth(year, month + 1, startDay: startDay);

  /// Bergeser [periods] periode (negatif = mundur).
  TransactionMonth shifted(int periods) {
    final index = year * 12 + (month - 1) + periods;
    return TransactionMonth(index ~/ 12, index % 12 + 1, startDay: startDay);
  }

  @override
  int compareTo(TransactionMonth other) =>
      year != other.year ? year - other.year : month - other.month;

  @override
  bool operator ==(Object other) =>
      other is TransactionMonth &&
      other.year == year &&
      other.month == month &&
      other.startDay == startDay;

  @override
  int get hashCode => Object.hash(year, month, startDay);

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}'
      '${startDay == 1 ? '' : '@$startDay'}';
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
