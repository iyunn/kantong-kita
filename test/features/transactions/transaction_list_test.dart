import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';

Transaction _tx(
  String id,
  TransactionType type,
  CalendarDate day,
  int hour, {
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
  occurredAt: occurredAtWithTime(day, hour, 0),
);

void main() {
  final d1 = CalendarDate(2026, 12, 1);
  final d2 = CalendarDate(2026, 12, 2);

  test('total: biaya admin ikut pengeluaran; transfer & penyesuaian tidak', () {
    final totals = TransactionTotals.of([
      _tx('a', TransactionType.income, d1, 8, amount: 100000),
      _tx('b', TransactionType.expense, d1, 9, amount: 25000),
      _tx('c', TransactionType.transfer, d1, 10, amount: 50000, fee: 2500),
      _tx('d', TransactionType.adjustment, d1, 11, amount: -7000),
    ]);
    expect(totals.income, Money.units(100000));
    expect(totals.expense, Money.units(27500));
    expect(totals.net, Money.units(72500));
    expect(TransactionTotals.of(const []), TransactionTotals.zero);
  });

  test('per tanggal: terbaru di atas, jam terbaru di atas, total harian', () {
    final days = groupByDay([
      _tx('a', TransactionType.expense, d1, 8),
      _tx('b', TransactionType.expense, d2, 7, amount: 3000),
      _tx('c', TransactionType.income, d2, 21, amount: 5000),
      _tx('d', TransactionType.expense, d1, 20),
    ]);
    expect(days.map((d) => d.date), [d2, d1]);
    expect(days.first.transactions.map((t) => t.id), ['c', 'b']);
    expect(days.last.transactions.map((t) => t.id), ['d', 'a']);
    expect(days.first.totals.income, Money.units(5000));
    expect(days.first.totals.expense, Money.units(3000));
    expect(groupByDay(const []), isEmpty);
  });

  test('jam sama → urutan stabil menurut id', () {
    final days = groupByDay([
      _tx('b', TransactionType.expense, d1, 8),
      _tx('a', TransactionType.expense, d1, 8),
    ]);
    expect(days.single.transactions.map((t) => t.id), ['a', 'b']);
  });

  test('bulan: sebelum/sesudah melewati pergantian tahun', () {
    const jan = TransactionMonth(2027, 1);
    expect(jan.previous, const TransactionMonth(2026, 12));
    expect(const TransactionMonth(2026, 12).next, jan);
    expect(jan.first, CalendarDate(2027, 1, 1));
    expect(const TransactionMonth(2027, 2).last, CalendarDate(2027, 2, 28));
    expect(jan.compareTo(const TransactionMonth(2026, 12)), greaterThan(0));
  });

  test('periode dengan awal bulan: dinamai bulan akhirnya', () {
    const dec = TransactionMonth(2026, 12, startDay: 28);
    expect(dec.first, CalendarDate(2026, 11, 28));
    expect(dec.last, CalendarDate(2026, 12, 27));
    expect(dec.previous, const TransactionMonth(2026, 11, startDay: 28));
    expect(dec.next.first, CalendarDate(2026, 12, 28));
    expect(dec.next.last, CalendarDate(2027, 1, 27));

    // Tanggal sebelum awal → periode bulan itu; sesudahnya → bulan depan.
    expect(TransactionMonth.of(CalendarDate(2026, 12, 27), startDay: 28), dec);
    expect(
      TransactionMonth.of(CalendarDate(2026, 12, 28), startDay: 28),
      const TransactionMonth(2027, 1, startDay: 28),
    );
    expect(
      TransactionMonth.of(CalendarDate(2026, 12, 31), startDay: 28),
      const TransactionMonth(2027, 1, startDay: 28),
    );

    // Januari dengan awal 15 → 15 Des tahun lalu s.d. 14 Jan.
    const jan = TransactionMonth(2027, 1, startDay: 15);
    expect(jan.first, CalendarDate(2026, 12, 15));
    expect(jan.last, CalendarDate(2027, 1, 14));
    expect(jan.contains(CalendarDate(2026, 12, 15)), isTrue);
    expect(jan.contains(CalendarDate(2027, 1, 15)), isFalse);

    // Maret dengan awal 28: 28 Feb s.d. 27 Mar (Februari pendek aman).
    const mar = TransactionMonth(2027, 3, startDay: 28);
    expect(mar.first, CalendarDate(2027, 2, 28));

    // Awal tanggal 1 = bulan kalender (perilaku lama).
    expect(
      TransactionMonth.of(CalendarDate(2026, 12, 31)),
      const TransactionMonth(2026, 12),
    );
    expect(const TransactionMonth(2026, 12).last, CalendarDate(2026, 12, 31));

    // Geser beberapa periode.
    expect(dec.shifted(-12), const TransactionMonth(2025, 12, startDay: 28));
    expect(dec.shifted(1), dec.next);
    expect(dec.shifted(0), dec);
    expect(
      const TransactionMonth(2026, 12) == dec,
      isFalse,
      reason: 'awal berbeda = periode berbeda (kunci provider)',
    );
  });

  test('arus satu kantong: transfer keluar + biaya, masuk, penyesuaian', () {
    final flow = WalletFlow.of([
      _tx('a', TransactionType.income, d1, 8, amount: 100000),
      _tx('b', TransactionType.expense, d1, 9, amount: 25000),
      // _tx: transfer w1 → w2
      _tx('c', TransactionType.transfer, d1, 10, amount: 50000, fee: 2500),
      _tx('d', TransactionType.adjustment, d1, 11, amount: 1000),
    ], 'w1');
    expect(flow.income, Money.units(100000));
    expect(flow.expense, Money.units(25000));
    expect(flow.transferOut, Money.units(52500));
    expect(flow.transferIn, Money.zero);
    expect(flow.adjustment, Money.units(1000));
    expect(flow.movement, Money.units(23500));
    expect(flow.totals.expense, Money.units(77500));

    // Dari sisi kantong tujuan: hanya nominal transfer yang masuk.
    final target = WalletFlow.of([
      _tx('c', TransactionType.transfer, d1, 10, amount: 50000, fee: 2500),
    ], 'w2');
    expect(target.transferIn, Money.units(50000));
    expect(target.movement, Money.units(50000));
  });

  test('per tanggal dari sisi kantong: total harian = arus kantong', () {
    final days = groupByDay([
      _tx('c', TransactionType.transfer, d1, 10, amount: 50000, fee: 2500),
    ], walletId: 'w2');
    expect(days.single.totals.income, Money.units(50000));
    expect(days.single.totals.expense, Money.zero);
  });
}
