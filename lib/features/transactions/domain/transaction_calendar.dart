import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:material_ui/material_ui.dart' show immutable;

/// Satu kotak tanggal di tab Kalender (Tahap 2d-2c-2).
@immutable
class CalendarCell {
  const CalendarCell({
    required this.date,
    required this.inPeriod,
    required this.totals,
  });

  final CalendarDate date;

  /// `false` = pelengkap baris minggu di luar periode (abu-abu, tidak
  /// bisa diketuk).
  final bool inPeriod;
  final TransactionTotals totals;

  @override
  bool operator ==(Object other) =>
      other is CalendarCell &&
      other.date == date &&
      other.inPeriod == inPeriod &&
      other.totals == totals;

  @override
  int get hashCode => Object.hash(date, inPeriod, totals);
}

/// Baris-baris minggu **Senin–Minggu** (keputusan Fillian 28 Des) yang
/// menutup [period], dengan total masuk/keluar per tanggal. [walletId] diisi
/// = dilihat dari satu kantong (sama dengan total harian di daftar).
///
/// Fungsi Dart murni (D-50): nanti dipakai juga di versi offline.
List<List<CalendarCell>> calendarWeeks(
  TransactionMonth period,
  Iterable<Transaction> transactions, {
  String? walletId,
}) {
  final totals = {
    for (final day in groupByDay(transactions, walletId: walletId))
      day.date: day.totals,
  };
  final start = period.first.addDays(1 - period.first.weekday);
  final end = period.last.addDays(7 - period.last.weekday);
  final weeks = <List<CalendarCell>>[];
  for (var monday = start; !monday.isAfter(end); monday = monday.addDays(7)) {
    weeks.add([
      for (var i = 0; i < 7; i++) _cell(period, monday.addDays(i), totals),
    ]);
  }
  return weeks;
}

CalendarCell _cell(
  TransactionMonth period,
  CalendarDate date,
  Map<CalendarDate, TransactionTotals> totals,
) {
  final inPeriod = period.contains(date);
  return CalendarCell(
    date: date,
    inPeriod: inPeriod,
    totals: inPeriod
        ? totals[date] ?? TransactionTotals.zero
        : TransactionTotals.zero,
  );
}
