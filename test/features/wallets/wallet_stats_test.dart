import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_stats.dart';

Transaction _tx(
  String id,
  TransactionType type,
  CalendarDate day, {
  required int amount,
  String walletId = 'w1',
  String? toWalletId,
  int fee = 0,
  String? categoryId,
}) => Transaction(
  id: id,
  type: type,
  amount: Money.units(amount),
  walletId: walletId,
  toWalletId: toWalletId,
  fee: Money.units(fee),
  categoryId: categoryId,
  occurredOn: day,
  occurredAt: occurredAtWithTime(day, 9, 0),
);

void main() {
  const december = TransactionMonth(2026, 12);
  CalendarDate dec(int day) => CalendarDate(2026, 12, day);

  group('saldo harian', () {
    test('mulai dari saldo awal, naik-turun sesuai arus hari itu', () {
      final points = dailyBalances(
        opening: Money.units(100000),
        transactions: [
          _tx('a', TransactionType.income, dec(2), amount: 50000),
          _tx('b', TransactionType.expense, dec(2), amount: 10000),
          _tx(
            'c',
            TransactionType.transfer,
            dec(4),
            amount: 20000,
            toWalletId: 'w2',
            fee: 2500,
          ),
          // Kantong lain masuk ke kantong ini.
          _tx(
            'd',
            TransactionType.transfer,
            dec(5),
            amount: 5000,
            walletId: 'w2',
            toWalletId: 'w1',
          ),
        ],
        walletId: 'w1',
        month: december,
        today: dec(31),
      );
      expect(points, hasLength(31));
      expect(points.first.day, dec(1));
      expect(points[0].balance, Money.units(100000)); // 1 Des: belum ada
      expect(points[1].balance, Money.units(140000)); // 2 Des
      expect(points[2].balance, Money.units(140000)); // 3 Des: tetap
      expect(points[3].balance, Money.units(117500)); // 4 Des: −20.000 −2.500
      expect(points[4].balance, Money.units(122500)); // 5 Des: +5.000
      expect(points.last.balance, Money.units(122500));
    });

    test('bulan berjalan berhenti di hari ini; bulan depan kosong', () {
      final points = dailyBalances(
        opening: Money.zero,
        transactions: const [],
        walletId: 'w1',
        month: december,
        today: dec(10),
      );
      expect(points, hasLength(10));
      expect(points.last.day, dec(10));
      expect(
        dailyBalances(
          opening: Money.zero,
          transactions: const [],
          walletId: 'w1',
          month: const TransactionMonth(2027, 1),
          today: dec(10),
        ),
        isEmpty,
      );
    });
  });

  group('pengeluaran per kategori', () {
    const food = Category(
      id: 'food',
      kind: CategoryKind.expense,
      name: 'Makan',
    );
    const car = Category(id: 'car', kind: CategoryKind.expense, name: 'Mobil');
    const fuel = Category(
      id: 'fuel',
      kind: CategoryKind.expense,
      name: 'Bensin',
      parentId: 'car',
    );
    const parking = Category(
      id: 'parking',
      kind: CategoryKind.expense,
      name: 'Parkir',
      parentId: 'car',
    );
    final byId = {
      for (final c in [food, car, fuel, parking]) c.id: c,
    };

    test('sub digabung ke induk, terbesar dulu, rincian sub', () {
      final shares = expenseByCategory(
        [
          _tx(
            'a',
            TransactionType.expense,
            dec(1),
            amount: 30000,
            categoryId: 'food',
          ),
          _tx(
            'b',
            TransactionType.expense,
            dec(1),
            amount: 50000,
            categoryId: 'fuel',
          ),
          _tx(
            'c',
            TransactionType.expense,
            dec(2),
            amount: 5000,
            categoryId: 'parking',
          ),
          _tx(
            'd',
            TransactionType.expense,
            dec(3),
            amount: 20000,
            categoryId: 'fuel',
          ),
          // Bukan pengeluaran kantong ini / bukan pengeluaran.
          _tx(
            'e',
            TransactionType.expense,
            dec(3),
            amount: 99000,
            categoryId: 'food',
            walletId: 'w2',
          ),
          _tx(
            'f',
            TransactionType.income,
            dec(3),
            amount: 99000,
            categoryId: 'food',
          ),
          _tx(
            'g',
            TransactionType.transfer,
            dec(3),
            amount: 99000,
            toWalletId: 'w2',
            fee: 2500,
          ),
        ],
        walletId: 'w1',
        categoryById: byId,
      );
      expect(shares.map((s) => s.categoryId), ['car', 'food']);
      final carShare = shares.first;
      expect(carShare.amount, Money.units(75000));
      expect(carShare.category, car);
      expect(carShare.children.map((c) => c.categoryId), ['fuel', 'parking']);
      expect(carShare.children.first.amount, Money.units(70000));
      // Kategori tanpa sub: tanpa rincian.
      expect(shares.last.children, isEmpty);
      expect(
        carShare.fractionOf(Money.units(105000)),
        closeTo(75000 / 105000, 1e-9),
      );
    });

    test('kategori dihapus tetap terhitung (tanpa nama)', () {
      final shares = expenseByCategory(
        [
          _tx(
            'a',
            TransactionType.expense,
            dec(1),
            amount: 1000,
            categoryId: 'old',
          ),
        ],
        walletId: 'w1',
        categoryById: byId,
      );
      expect(shares.single.categoryId, 'old');
      expect(shares.single.category, isNull);
    });
  });
}
