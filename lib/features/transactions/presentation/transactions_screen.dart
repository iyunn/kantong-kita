import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/core/widgets/amount_text.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/settings/application/settings_providers.dart';
import 'package:kantong_kita/features/transactions/application/transaction_providers.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_calendar_view.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_day_list.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:material_ui/material_ui.dart';

/// Tab Transaksi (Tahap 2d-2a, keputusan Fillian 27 Des): ‹ bulan ›, tab
/// Harian | Kalender (2d-2c-2), ringkasan Pemasukan | Pengeluaran | Selisih,
/// lalu daftar per tanggal
/// (terbaru di atas) — tiap baris berjam dengan garis timeline (gabungan
/// referensi Money Manager & daily planner).
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

abstract final class TransactionsScreenKeys {
  static const previousMonth = Key('txList.previousMonth');
  static const nextMonth = Key('txList.nextMonth');
  static const monthTitle = Key('txList.monthTitle');
  static const income = Key('txList.income');
  static const expense = Key('txList.expense');
  static const net = Key('txList.net');
  static const list = Key('txList.list');
  static const empty = Key('txList.empty');
  static Key day(CalendarDate date) => TransactionListKeys.day(date);
  static Key row(String id) => TransactionListKeys.row(id);
  static Key delete(String id) => TransactionListKeys.delete(id);
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  /// 0 = periode berjalan, 1 = sebelumnya, … — tetap di periode berjalan
  /// walau awal bulan diubah di Pengaturan (Tahap 2d-2c-1).
  int _back = 0;

  /// Diisi di [build] dari awal bulan yang sudah dimuat.
  late TransactionMonth _month;

  bool get _isCurrentMonth => _back == 0;

  /// Harian | Kalender (Tahap 2d-2c-2) — tetap saat ganti periode.
  PeriodView _view = PeriodView.daily;

  void _shiftMonth(int delta) =>
      setState(() => _back = _back - delta < 0 ? 0 : _back - delta);

  Future<void> _refresh() async {
    ref
      ..invalidate(walletOverviewProvider)
      ..invalidate(categoriesProvider)
      ..invalidate(deletedCategoriesProvider);
    try {
      ref.invalidate(monthTransactionsProvider(_month));
      await ref.read(monthTransactionsProvider(_month).future);
    } on Object {
      // Gagal: layar menampilkan "Gagal memuat" + Coba lagi dari provider.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final startDay = watchMonthStartDay(ref);
    if (startDay == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    _month = TransactionMonth.of(
      CalendarDate.today(),
      startDay: startDay,
    ).shifted(-_back);
    final month = ref.watch(monthTransactionsProvider(_month));
    final overview = ref.watch(walletOverviewProvider);
    final categories = ref.watch(categoriesProvider);

    final transactions = month.value;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: MonthSwitcher(
          previousKey: TransactionsScreenKeys.previousMonth,
          nextKey: TransactionsScreenKeys.nextMonth,
          titleKey: TransactionsScreenKeys.monthTitle,
          month: _month,
          onPrevious: () => _shiftMonth(-1),
          onNext: _isCurrentMonth ? null : () => _shiftMonth(1),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PeriodViewTabs(
            view: _view,
            onChanged: (view) => setState(() => _view = view),
          ),
          _SummaryBar(
            totals: transactions == null
                ? TransactionTotals.zero
                : TransactionTotals.of(transactions),
          ),
          const Divider(height: 1),
          Expanded(
            child:
                transactions != null && overview.hasValue && categories.hasValue
                ? _buildList(context, transactions, [
                    // Kantong arsip tetap punya nama di transaksi lamanya.
                    for (final section in overview.requireValue.sections)
                      ...section.wallets,
                    ...overview.requireValue.archived,
                  ], categories.requireValue)
                : month.hasError || overview.hasError || categories.hasError
                ? Center(
                    child: EmptyState(
                      icon: AppIcon.warning,
                      message: l10n.errorLoadFailed,
                      actionLabel: l10n.retry,
                      onAction: () => unawaited(_refresh()),
                    ),
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<Transaction> transactions,
    List<Wallet> wallets,
    List<Category> categories,
  ) {
    final l10n = context.l10n;
    if (_view == PeriodView.calendar) {
      return TransactionCalendarList(
        listKey: TransactionsScreenKeys.list,
        period: _month,
        transactions: transactions,
        wallets: wallets,
        categories: categories,
        onRefresh: _refresh,
      );
    }
    if (transactions.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: Center(
                child: EmptyState(
                  key: TransactionsScreenKeys.empty,
                  icon: AppIcon.transactions,
                  message: l10n.transactionsEmptyMonth,
                  actionLabel: l10n.addSheetTitle,
                  onAction: () =>
                      context.push(AppRoutes.transactionNew).ignore(),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return TransactionDayList(
      listKey: TransactionsScreenKeys.list,
      transactions: transactions,
      wallets: wallets,
      categories: categories,
      onRefresh: _refresh,
    );
  }
}

/// Pemasukan | Pengeluaran | Selisih bulan ini.
class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.totals});

  final TransactionTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    Widget cell(String label, Widget value) => Expanded(
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(fit: BoxFit.scaleDown, child: value),
        ],
      ),
    );

    final valueStyle = textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w700,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
      child: Row(
        children: [
          cell(
            l10n.transactionsMonthIncome,
            ColoredAmount(
              totals.income.minor,
              key: TransactionsScreenKeys.income,
              kind: AmountKind.income,
              style: valueStyle,
            ),
          ),
          cell(
            l10n.transactionsMonthExpense,
            ColoredAmount(
              totals.expense.minor,
              key: TransactionsScreenKeys.expense,
              kind: AmountKind.expense,
              style: valueStyle,
            ),
          ),
          cell(
            l10n.transactionsMonthNet,
            ColoredAmount(
              totals.net.minor,
              key: TransactionsScreenKeys.net,
              kind: AmountKind.neutral,
              style: valueStyle,
            ),
          ),
        ],
      ),
    );
  }
}
