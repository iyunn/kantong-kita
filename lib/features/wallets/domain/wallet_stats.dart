import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:material_ui/material_ui.dart';

/// Saldo kantong pada akhir satu tanggal.
typedef DailyBalance = ({CalendarDate day, Money balance});

/// Saldo akhir tiap tanggal dalam periode [month] untuk grafik saldo (Tahap 2d-2b-2):
/// mulai dari [opening] (saldo akhir hari sebelum periode dimulai), ditambah arus
/// kantong ([WalletFlow.movement]) hari demi hari. Bulan berjalan berhenti di
/// [today] (hari depan belum terjadi).
List<DailyBalance> dailyBalances({
  required Money opening,
  required Iterable<Transaction> transactions,
  required String walletId,
  required TransactionMonth month,
  required CalendarDate today,
}) {
  final last = month.last.isAfter(today) ? today : month.last;
  if (last.isBefore(month.first)) return const [];

  final byDay = <CalendarDate, List<Transaction>>{};
  for (final t in transactions) {
    if (t.occurredOn.isBefore(month.first) || t.occurredOn.isAfter(last)) {
      continue;
    }
    (byDay[t.occurredOn] ??= []).add(t);
  }

  var balance = opening;
  return [
    for (var day = month.first; !day.isAfter(last); day = day.addDays(1))
      (
        day: day,
        balance: balance += switch (byDay[day]) {
          final items? => WalletFlow.of(items, walletId).movement,
          null => Money.zero,
        },
      ),
  ];
}

/// Pengeluaran satu kategori induk (sub-kategori digabung ke induknya,
/// keputusan Fillian 28 Des) beserta rincian per sub.
@immutable
class CategoryShare {
  const CategoryShare({
    required this.categoryId,
    required this.category,
    required this.amount,
    this.children = const [],
  });

  /// `null` = transaksi tanpa kategori (tidak semestinya terjadi).
  final String? categoryId;

  /// `null` = kategori sudah dihapus dan tidak ditemukan.
  final Category? category;
  final Money amount;

  /// Rincian per sub-kategori, terbesar dulu. Transaksi yang langsung memakai
  /// induknya ikut sebagai baris induk itu sendiri bila ada sub lain.
  final List<CategoryShare> children;

  double fractionOf(Money total) =>
      total.minor == 0 ? 0 : amount.minor / total.minor;
}

/// Pengeluaran kantong [walletId] per kategori induk, terbesar dulu. Hanya
/// transaksi pengeluaran (biaya admin transfer tidak berkategori).
List<CategoryShare> expenseByCategory(
  Iterable<Transaction> transactions, {
  required String walletId,
  required Map<String, Category> categoryById,
}) {
  final parentTotals = <String?, Money>{};
  final childTotals = <String?, Map<String?, Money>>{};
  for (final t in transactions) {
    if (t.type != TransactionType.expense || t.walletId != walletId) continue;
    final category = categoryById[t.categoryId];
    final parentId = category?.parentId ?? t.categoryId;
    parentTotals[parentId] = (parentTotals[parentId] ?? Money.zero) + t.amount;
    final children = childTotals[parentId] ??= {};
    children[t.categoryId] = (children[t.categoryId] ?? Money.zero) + t.amount;
  }

  int byAmount(CategoryShare a, CategoryShare b) =>
      b.amount.minor.compareTo(a.amount.minor);

  return [
    for (final MapEntry(key: parentId, value: amount) in parentTotals.entries)
      CategoryShare(
        categoryId: parentId,
        category: categoryById[parentId],
        amount: amount,
        children: switch (childTotals[parentId]!) {
          // Hanya induknya sendiri → tidak perlu rincian.
          final children
              when children.length == 1 && children.keys.single == parentId =>
            const [],
          final children => [
            for (final MapEntry(key: id, value: childAmount)
                in children.entries)
              CategoryShare(
                categoryId: id,
                category: categoryById[id],
                amount: childAmount,
              ),
          ]..sort(byAmount),
        },
      ),
  ]..sort(byAmount);
}
