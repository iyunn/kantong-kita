import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/transactions/data/transaction_rows.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';

void main() {
  test('input → baris: satuan terkecil, catatan kosong = null', () {
    final row = transactionInputToRow(
      TransactionInput(
        type: TransactionType.transfer,
        amount: Money.units(500000),
        fee: Money.units(2500),
        walletId: 'w1',
        toWalletId: 'w2',
        occurredOn: CalendarDate(2026, 12, 27),
        occurredAt: DateTime.utc(2026, 12, 27, 5),
        note: '   ',
      ),
    );
    expect(row, {
      'type': 'transfer',
      'amount': 50000000,
      'wallet_id': 'w1',
      'to_wallet_id': 'w2',
      'fee': 250000,
      'category_id': null,
      'occurred_on': '2026-12-27',
      'occurred_at': '2026-12-27T05:00:00.000Z',
      'note': null,
      'affects_balance': true,
    });
  });

  test('baris → transaksi (termasuk penyesuaian hanya catatan)', () {
    final transaction = transactionFromRow({
      'id': 't1',
      'type': 'adjustment',
      'amount': -5000000,
      'wallet_id': 'w1',
      'to_wallet_id': null,
      'fee': 0,
      'category_id': null,
      'occurred_on': '2026-12-26',
      'occurred_at': '2026-12-26T05:00:00+00:00',
      'note': 'Selisih kas',
      'affects_balance': false,
    });
    expect(transaction.type, TransactionType.adjustment);
    expect(transaction.amount, Money.units(-50000));
    expect(transaction.occurredOn, CalendarDate(2026, 12, 26));
    expect(transaction.affectsBalance, isFalse);
    expect(transaction.note, 'Selisih kas');
  });

  test('waktu transaksi: hari ini = jam sekarang, tanggal lain = 12.00', () {
    final now = DateTime(2026, 12, 27, 8, 30);
    expect(occurredAtFor(CalendarDate(2026, 12, 27), now), now.toUtc());
    expect(
      occurredAtFor(CalendarDate(2026, 12, 25), now).toLocal(),
      DateTime(2026, 12, 25, 12),
    );
  });

  test('waktu transaksi dari tanggal + jam pilihan', () {
    expect(
      occurredAtWithTime(CalendarDate(2026, 12, 25), 21, 42).toLocal(),
      DateTime(2026, 12, 25, 21, 42),
    );
    expect(occurredAtWithTime(CalendarDate(2026, 12, 25), 7, 5).isUtc, isTrue);
  });

  test('selisih penyesuaian & jenis kategori per tipe', () {
    expect(
      adjustmentDifference(
        actual: Money.units(250000),
        current: Money.units(200000),
      ),
      Money.units(50000),
    );
    expect(TransactionType.transfer.categoryKind, isNull);
    expect(TransactionType.adjustment.categoryKind, isNull);
  });
}
