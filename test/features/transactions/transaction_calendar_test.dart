import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_calendar.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';

Transaction _tx(
  String id,
  TransactionType type,
  CalendarDate day, {
  int amount = 1000,
  int fee = 0,
}) => Transaction(
  id: id,
  type: type,
  amount: Money.units(amount),
  walletId: 'w1',
  toWalletId: type == TransactionType.transfer ? 'w2' : null,
  fee: Money.units(fee),
  categoryId: type == TransactionType.income || type == TransactionType.expense
      ? 'c1'
      : null,
  occurredOn: day,
  occurredAt: occurredAtWithTime(day, 9, 0),
);

void main() {
  test('minggu Senin–Minggu menutup periode; luar periode abu-abu', () {
    // Des 2026: 1 Des = Selasa, 31 Des = Kamis.
    final weeks = calendarWeeks(const TransactionMonth(2026, 12), const []);
    expect(weeks, hasLength(5));
    expect(weeks.every((w) => w.length == 7), isTrue);
    expect(weeks.first.first.date, CalendarDate(2026, 11, 30));
    expect(weeks.first.first.date.weekday, DateTime.monday);
    expect(weeks.first.first.inPeriod, isFalse);
    expect(weeks.first[1].date, CalendarDate(2026, 12, 1));
    expect(weeks.first[1].inPeriod, isTrue);
    expect(weeks.last.last.date, CalendarDate(2027, 1, 3));
    expect(weeks.last.last.inPeriod, isFalse);
    expect(weeks.last[3].date, CalendarDate(2026, 12, 31));
    expect(weeks.last[3].inPeriod, isTrue);
  });

  test('periode awal 28: 28 Nov (Sabtu) s.d. 27 Des (Minggu)', () {
    const period = TransactionMonth(2026, 12, startDay: 28);
    final weeks = calendarWeeks(period, const []);
    expect(weeks.first.first.date, CalendarDate(2026, 11, 23));
    expect(weeks.first[5].date, CalendarDate(2026, 11, 28));
    expect(weeks.first[5].inPeriod, isTrue);
    expect(weeks.first[4].inPeriod, isFalse);
    expect(weeks.last.last.date, CalendarDate(2026, 12, 27));
    expect(weeks.last.last.inPeriod, isTrue);
    expect(weeks, hasLength(5));
  });

  test('total masuk/keluar per tanggal; biaya transfer = keluar', () {
    final d5 = CalendarDate(2026, 12, 5);
    final d6 = CalendarDate(2026, 12, 6);
    final weeks = calendarWeeks(const TransactionMonth(2026, 12), [
      _tx('a', TransactionType.income, d5, amount: 150000),
      _tx('b', TransactionType.expense, d5, amount: 20000),
      _tx('c', TransactionType.expense, d5, amount: 5000),
      _tx('d', TransactionType.transfer, d6, amount: 50000, fee: 2500),
      _tx('e', TransactionType.adjustment, d6, amount: 7000),
    ]);
    final cells = {
      for (final w in weeks)
        for (final c in w) c.date: c,
    };
    expect(cells[d5]!.totals.income, Money.units(150000));
    expect(cells[d5]!.totals.expense, Money.units(25000));
    expect(cells[d6]!.totals.income, Money.zero);
    expect(cells[d6]!.totals.expense, Money.units(2500));
    expect(cells[CalendarDate(2026, 12, 7)]!.totals, TransactionTotals.zero);
  });

  test('dilihat dari kantong: transfer keluar = nominal + biaya', () {
    final d5 = CalendarDate(2026, 12, 5);
    final transfer = _tx(
      't',
      TransactionType.transfer,
      d5,
      amount: 50000,
      fee: 2500,
    );
    Map<CalendarDate, CalendarCell> cellsFor(String walletId) => {
      for (final w in calendarWeeks(const TransactionMonth(2026, 12), [
        transfer,
      ], walletId: walletId))
        for (final c in w) c.date: c,
    };
    final from = cellsFor('w1')[d5]!.totals;
    final to = cellsFor('w2')[d5]!.totals;
    expect(from, WalletFlow.of([transfer], 'w1').totals);
    expect(to, WalletFlow.of([transfer], 'w2').totals);
    expect(from.expense, Money.units(52500));
    expect(to.income, Money.units(50000));
  });

  test('transaksi di luar periode tidak dihitung di kotak pelengkap', () {
    final nov30 = CalendarDate(2026, 11, 30);
    final weeks = calendarWeeks(const TransactionMonth(2026, 12), [
      _tx('x', TransactionType.expense, nov30, amount: 9000),
    ]);
    expect(weeks.first.first.date, nov30);
    expect(weeks.first.first.totals, TransactionTotals.zero);
  });
}
