import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/core/widgets/amount_text.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/more/more_feature.dart';
import 'package:kantong_kita/features/settings/application/settings_providers.dart';
import 'package:kantong_kita/features/transactions/application/transaction_providers.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_calendar_view.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_day_list.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_stats.dart';
import 'package:kantong_kita/features/wallets/presentation/adjust_balance_sheet.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_kind_view.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_stats_view.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman per kantong (Tahap 2d-2b, keputusan Fillian 28 Des): saldo (ketuk
/// = sesuaikan saldo), ‹ bulan › + ringkasan arus kantong, lalu riwayat
/// transaksi kantong itu (transfer "Ke …" merah / "Dari …" hijau). Ubah
/// kantong lewat ✏️.
class WalletDetailScreen extends ConsumerStatefulWidget {
  const WalletDetailScreen({required this.walletId, super.key});

  final String walletId;

  static const editKey = Key('pocketDetail.edit');
  static const balanceKey = Key('pocketDetail.balance');
  static const adjustKey = Key('pocketDetail.adjust');
  static const previousMonthKey = Key('pocketDetail.previousMonth');
  static const nextMonthKey = Key('pocketDetail.nextMonth');
  static const monthTitleKey = Key('pocketDetail.monthTitle');
  static const incomeKey = Key('pocketDetail.income');
  static const expenseKey = Key('pocketDetail.expense');
  static const transferInKey = Key('pocketDetail.transferIn');
  static const transferOutKey = Key('pocketDetail.transferOut');
  static const adjustmentKey = Key('pocketDetail.adjustment');
  static const openingKey = Key('pocketDetail.opening');
  static const closingKey = Key('pocketDetail.closing');
  static const listKey = Key('pocketDetail.list');
  static const emptyKey = Key('pocketDetail.empty');

  @override
  ConsumerState<WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends ConsumerState<WalletDetailScreen> {
  /// 0 = periode berjalan, 1 = sebelumnya, … (Tahap 2d-2c-1).
  int _back = 0;

  /// Diisi di [build] dari awal bulan yang sudah dimuat.
  late TransactionMonth _month;
  bool _leaving = false;

  /// Harian | Kalender (Tahap 2d-2c-2) — tetap saat ganti periode.
  PeriodView _view = PeriodView.daily;

  WalletMonth get _key => (walletId: widget.walletId, month: _month);

  /// Saldo awal periode = saldo akhir tanggal sebelum tanggal mulainya.
  ({String walletId, CalendarDate day}) get _openingKey =>
      (walletId: widget.walletId, day: _month.first.addDays(-1));

  bool get _isCurrentMonth => _back == 0;

  void _shiftMonth(int delta) =>
      setState(() => _back = _back - delta < 0 ? 0 : _back - delta);

  Future<void> _refresh() async {
    ref
      ..invalidate(walletOverviewProvider)
      ..invalidate(categoriesProvider)
      ..invalidate(deletedCategoriesProvider)
      ..invalidate(walletBalanceOnProvider(_openingKey))
      ..invalidate(walletMonthTransactionsProvider(_key));
    try {
      await ref.read(walletMonthTransactionsProvider(_key).future);
    } on Object {
      // Gagal: layar menampilkan "Gagal memuat" + Coba lagi.
    }
  }

  /// Kategori untuk statistik; yang sudah dihapus ikut dimuat bila dipakai
  /// transaksi bulan ini (nama tetap tampil).
  Map<String, Category> _categoryById(
    List<Category> categories,
    List<Transaction> transactions,
  ) {
    final byId = {for (final c in categories) c.id: c};
    final missing = transactions.any(
      (t) => t.categoryId != null && !byId.containsKey(t.categoryId),
    );
    if (missing) {
      for (final c
          in ref.watch(deletedCategoriesProvider).value ?? const <Category>[]) {
        byId.putIfAbsent(c.id, () => c);
      }
    }
    return byId;
  }

  /// Kantong sudah dihapus (mis. dari form ubah) → tutup halaman ini.
  void _leave() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(MoreFeature.pockets.path);
      }
    });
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
    final overview = ref.watch(walletOverviewProvider);
    final categories = ref.watch(categoriesProvider);
    final month = ref.watch(walletMonthTransactionsProvider(_key));

    final value = overview.value;
    final all = value == null
        ? const <Wallet>[]
        : [
            for (final section in value.sections) ...section.wallets,
            ...value.archived,
          ];
    final wallet = all.where((w) => w.id == widget.walletId).firstOrNull;

    if (value != null && wallet == null) {
      _leave();
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: EmptyState(icon: AppIcon.empty, message: l10n.pocketNotFound),
        ),
      );
    }

    final transactions = month.value;
    final opening = ref.watch(walletBalanceOnProvider(_openingKey));
    final failed = overview.hasError || categories.hasError || month.hasError;

    return Scaffold(
      appBar: AppBar(
        title: Text(wallet?.name ?? ''),
        actions: [
          if (wallet != null)
            IconButton(
              key: WalletDetailScreen.editKey,
              tooltip: l10n.pocketEditTitle,
              onPressed: () =>
                  context.push(AppRoutes.pocketEdit(wallet.id)).ignore(),
              icon: const TokenIcon(AppIcon.edit),
            ),
        ],
      ),
      body: wallet != null && transactions != null && categories.hasValue
          ? _buildBody(
              context,
              wallet: wallet,
              balance: value!.balanceOf(wallet),
              wallets: all,
              transactions: transactions,
              categories: categories.requireValue,
              opening: opening,
            )
          : failed
          ? Center(
              child: EmptyState(
                icon: AppIcon.warning,
                message: l10n.errorLoadFailed,
                actionLabel: l10n.retry,
                onAction: () => unawaited(_refresh()),
              ),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required Wallet wallet,
    required Money balance,
    required List<Wallet> wallets,
    required List<Transaction> transactions,
    required List<Category> categories,
    required AsyncValue<Money> opening,
  }) {
    final l10n = context.l10n;
    final header = <Widget>[
      _BalanceCard(wallet: wallet, balance: balance),
      MonthSwitcher(
        previousKey: WalletDetailScreen.previousMonthKey,
        nextKey: WalletDetailScreen.nextMonthKey,
        titleKey: WalletDetailScreen.monthTitleKey,
        month: _month,
        onPrevious: () => _shiftMonth(-1),
        onNext: _isCurrentMonth ? null : () => _shiftMonth(1),
      ),
      PeriodViewTabs(
        view: _view,
        onChanged: (view) => setState(() => _view = view),
      ),
      _FlowSummary(
        flow: WalletFlow.of(transactions, wallet.id),
        opening: opening,
      ),
    ];

    if (_view == PeriodView.calendar) {
      return TransactionCalendarList(
        listKey: WalletDetailScreen.listKey,
        period: _month,
        transactions: transactions,
        wallets: wallets,
        categories: categories,
        walletId: wallet.id,
        onRefresh: _refresh,
        header: header,
      );
    }

    return TransactionDayList(
      listKey: WalletDetailScreen.listKey,
      transactions: transactions,
      wallets: wallets,
      categories: categories,
      walletId: wallet.id,
      onRefresh: _refresh,
      header: [
        ...header,
        // Statistik (Tahap 2d-2b-2): grafik saldo harian + donat
        // pengeluaran per kategori — hanya di tampilan Harian.
        if (opening.value case final openingBalance?)
          WalletBalanceChart(
            points: dailyBalances(
              opening: openingBalance,
              transactions: transactions,
              walletId: wallet.id,
              month: _month,
              today: CalendarDate.today(),
            ),
          ),
        WalletCategoryBreakdown(
          shares: expenseByCategory(
            transactions,
            walletId: wallet.id,
            categoryById: _categoryById(categories, transactions),
          ),
        ),
      ],
      empty: Padding(
        key: WalletDetailScreen.emptyKey,
        padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
        child: Text(
          l10n.transactionsEmptyMonth,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: context.tokens.colors.textSecondary),
        ),
      ),
    );
  }
}

/// Penanda + jenis kantong, saldo besar (ketuk = sesuaikan saldo).
class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.wallet, required this.balance});

  final Wallet wallet;
  final Money balance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    void adjust() => unawaited(
      showAdjustBalanceSheet(context, wallet: wallet, current: balance),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  MarkerView(
                    marker: wallet.marker,
                    fallback: walletKindIcon(wallet.kind),
                    color: markerColorFromToken(wallet.colorToken),
                    size: 32,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      [
                        walletKindLabel(wallet.kind, l10n),
                        if (wallet.archived) l10n.walletArchivedBadge,
                      ].join(' · '),
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                l10n.walletBalanceLabel,
                style: textTheme.labelSmall?.copyWith(
                  color: tokens.colors.textSecondary,
                ),
              ),
              InkWell(
                key: WalletDetailScreen.balanceKey,
                onTap: adjust,
                borderRadius: BorderRadius.circular(tokens.shape.radiusSm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: AmountText(
                      balance.minor,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: WalletDetailScreen.adjustKey,
                  onPressed: adjust,
                  icon: const TokenIcon(AppIcon.adjustment, size: 18),
                  label: Text(l10n.walletAdjustAction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Arus kantong bulan ini + saldo awal → akhir bulan.
class _FlowSummary extends StatelessWidget {
  const _FlowSummary({required this.flow, required this.opening});

  final WalletFlow flow;
  final AsyncValue<Money> opening;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final labelStyle = textTheme.labelSmall?.copyWith(
      color: tokens.colors.textSecondary,
    );
    final valueStyle = textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );

    Widget cell(String label, Key key, int minor, AmountKind kind) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, maxLines: 1, style: labelStyle),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ColoredAmount(
                minor,
                key: key,
                kind: kind,
                style: valueStyle,
              ),
            ),
          ],
        ),
      ),
    );

    final openingValue = opening.value;
    Widget balance(String label, Key key, Money? money) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, maxLines: 1, style: labelStyle),
          const SizedBox(height: 2),
          if (money == null)
            Text(opening.hasError ? '—' : '…', key: key, style: valueStyle)
          else
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AmountText(money.minor, key: key, style: valueStyle),
            ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              Row(
                children: [
                  cell(
                    l10n.walletFlowIncome,
                    WalletDetailScreen.incomeKey,
                    flow.income.minor,
                    AmountKind.income,
                  ),
                  cell(
                    l10n.walletFlowExpense,
                    WalletDetailScreen.expenseKey,
                    flow.expense.minor,
                    AmountKind.expense,
                  ),
                ],
              ),
              Row(
                children: [
                  cell(
                    l10n.walletFlowTransferIn,
                    WalletDetailScreen.transferInKey,
                    flow.transferIn.minor,
                    AmountKind.income,
                  ),
                  cell(
                    l10n.walletFlowTransferOut,
                    WalletDetailScreen.transferOutKey,
                    flow.transferOut.minor,
                    AmountKind.expense,
                  ),
                ],
              ),
              if (!flow.adjustment.isZero)
                Row(
                  children: [
                    cell(
                      l10n.transactionTypeAdjustment,
                      WalletDetailScreen.adjustmentKey,
                      flow.adjustment.minor,
                      AmountKind.neutral,
                    ),
                  ],
                ),
              const Divider(height: 16),
              Row(
                children: [
                  balance(
                    l10n.walletMonthOpening,
                    WalletDetailScreen.openingKey,
                    openingValue,
                  ),
                  balance(
                    l10n.walletMonthClosing,
                    WalletDetailScreen.closingKey,
                    openingValue == null ? null : openingValue + flow.movement,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
