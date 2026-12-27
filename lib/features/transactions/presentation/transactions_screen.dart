import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/money/money_format.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/core/widgets/amount_text.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:kantong_kita/features/transactions/application/transaction_providers.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:material_ui/material_ui.dart';

/// Tinggi tetap satu baris transaksi — garis timeline antar-baris menyambung
/// dan daftar ringan untuk ribuan baris.
const double _rowHeight = 68;

/// Tab Transaksi (Tahap 2d-2a, keputusan Fillian 27 Des): ‹ bulan › +
/// ringkasan Pemasukan | Pengeluaran | Selisih, lalu daftar per tanggal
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
  static Key day(CalendarDate date) => Key('txList.day.${date.toIso()}');
  static Key row(String id) => Key('txList.row.$id');
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  TransactionMonth _month = TransactionMonth.of(CalendarDate.today());

  // Hasil pengelompokan disimpan selama daftarnya sama (hemat saat rebuild).
  List<Transaction>? _groupedSource;
  List<TransactionDay> _days = const [];

  List<TransactionDay> _daysOf(List<Transaction> transactions) {
    if (!identical(transactions, _groupedSource)) {
      _groupedSource = transactions;
      _days = groupByDay(transactions);
    }
    return _days;
  }

  bool get _isCurrentMonth =>
      _month.compareTo(TransactionMonth.of(CalendarDate.today())) >= 0;

  void _shiftMonth(int delta) =>
      setState(() => _month = delta < 0 ? _month.previous : _month.next);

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
    final month = ref.watch(monthTransactionsProvider(_month));
    final overview = ref.watch(walletOverviewProvider);
    final categories = ref.watch(categoriesProvider);

    final transactions = month.value;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: _MonthSwitcher(
          month: _month,
          onPrevious: () => _shiftMonth(-1),
          onNext: _isCurrentMonth ? null : () => _shiftMonth(1),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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

    final categoryById = {for (final c in categories) c.id: c};
    // Kategori yang sudah dihapus: nama tetap tampil (dimuat hanya bila
    // perlu).
    final missing = transactions.any(
      (t) => t.categoryId != null && !categoryById.containsKey(t.categoryId),
    );
    if (missing) {
      for (final c
          in ref.watch(deletedCategoriesProvider).value ?? const <Category>[]) {
        categoryById.putIfAbsent(c.id, () => c);
      }
    }
    final walletById = {for (final w in wallets) w.id: w};

    final days = _daysOf(transactions);
    // Baris datar: header tanggal + baris transaksi (ListView.builder).
    final entries = <_Entry>[
      for (final day in days) ...[
        _DayEntry(day),
        for (var i = 0; i < day.transactions.length; i++)
          _RowEntry(
            day.transactions[i],
            first: i == 0,
            last: i == day.transactions.length - 1,
          ),
      ],
    ];

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        key: TransactionsScreenKeys.list,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: entries.length,
        itemBuilder: (context, index) => switch (entries[index]) {
          _DayEntry(:final day) => _DayHeader(day: day),
          _RowEntry(:final transaction, :final first, :final last) =>
            _TransactionRow(
              transaction: transaction,
              categoryById: categoryById,
              walletById: walletById,
              lineAbove: !first,
              lineBelow: !last,
            ),
        },
      ),
    );
  }
}

sealed class _Entry {
  const _Entry();
}

class _DayEntry extends _Entry {
  const _DayEntry(this.day);

  final TransactionDay day;
}

class _RowEntry extends _Entry {
  const _RowEntry(this.transaction, {required this.first, required this.last});

  final Transaction transaction;
  final bool first;
  final bool last;
}

/// ‹ Desember 2026 › — bulan depan tidak bisa dibuka (belum terjadi).
class _MonthSwitcher extends StatelessWidget {
  const _MonthSwitcher({
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final TransactionMonth month;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final title = DateFormat.yMMMM(locale)
        .format(DateTime(month.year, month.month));
    return Row(
      children: [
        IconButton(
          key: TransactionsScreenKeys.previousMonth,
          tooltip: l10n.transactionsPreviousMonth,
          onPressed: onPrevious,
          icon: const RotatedBox(
            quarterTurns: 2,
            child: TokenIcon(AppIcon.chevronRight),
          ),
        ),
        Flexible(
          child: Text(
            title,
            key: TransactionsScreenKeys.monthTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          key: TransactionsScreenKeys.nextMonth,
          tooltip: l10n.transactionsNextMonth,
          onPressed: onNext,
          icon: const TokenIcon(AppIcon.chevronRight),
        ),
      ],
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
            AmountText(
              totals.income.minor,
              key: TransactionsScreenKeys.income,
              kind: AmountKind.income,
              colored: true,
              style: valueStyle,
            ),
          ),
          cell(
            l10n.transactionsMonthExpense,
            AmountText(
              totals.expense.minor,
              key: TransactionsScreenKeys.expense,
              kind: AmountKind.expense,
              colored: true,
              style: valueStyle,
            ),
          ),
          cell(
            l10n.transactionsMonthNet,
            AmountText(
              totals.net.minor,
              key: TransactionsScreenKeys.net,
              style: valueStyle,
            ),
          ),
        ],
      ),
    );
  }
}

/// 18 [Jum] 12.2026 ············ +100.000  −78.500
class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final TransactionDay day;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = day.date;
    final weekend = date.weekday >= DateTime.saturday;
    final dayName = DateFormat.E(locale)
        .format(DateTime(date.year, date.month, date.day));
    final totals = day.totals;
    final amountStyle = textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w600,
    );

    return Container(
      key: TransactionsScreenKeys.day(date),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: tokens.colors.line)),
      ),
      child: Row(
        children: [
          Text(
            '${date.day}',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: weekend
                  ? tokens.colors.danger
                  : tokens.colors.textSecondary,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              dayName,
              style: textTheme.labelSmall?.copyWith(
                color: tokens.colors.textOnAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${date.month.toString().padLeft(2, '0')}.${date.year}',
            style: textTheme.labelSmall?.copyWith(
              color: tokens.colors.textSecondary,
            ),
          ),
          const Spacer(),
          if (totals.income.minor != 0)
            AmountText(
              totals.income.minor,
              kind: AmountKind.income,
              colored: true,
              style: amountStyle,
            ),
          if (totals.income.minor != 0 && totals.expense.minor != 0)
            const SizedBox(width: 12),
          if (totals.expense.minor != 0)
            AmountText(
              totals.expense.minor,
              kind: AmountKind.expense,
              colored: true,
              style: amountStyle,
            ),
        ],
      ),
    );
  }
}

/// Satu transaksi: jam · titik timeline (penanda kategori) · kategori &
/// catatan/kantong · nominal.
class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.transaction,
    required this.categoryById,
    required this.walletById,
    required this.lineAbove,
    required this.lineBelow,
  });

  final Transaction transaction;
  final Map<String, Category> categoryById;
  final Map<String, Wallet> walletById;
  final bool lineAbove;
  final bool lineBelow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final t = transaction;
    final wallet = walletById[t.walletId];
    final walletName = wallet?.name ?? l10n.transactionsUnknownWallet;
    final note = t.note?.trim();

    final String title;
    final Widget marker;
    final List<String> details;
    final AmountKind kind;
    switch (t.type) {
      case TransactionType.expense || TransactionType.income:
        final category = categoryById[t.categoryId];
        final parent = categoryById[category?.parentId];
        title = category == null
            ? l10n.transactionsDeletedCategory
            : parent == null
            ? categoryDisplayName(category, l10n)
            : '${categoryDisplayName(parent, l10n)} › '
                  '${categoryDisplayName(category, l10n)}';
        marker = MarkerView(
          marker: category?.marker ?? parent?.marker,
          fallback: AppIcon.category,
          size: 30,
          color: markerColorFromToken(
            category?.colorToken ?? parent?.colorToken,
          ),
        );
        details = [?_nonEmpty(note), walletName];
        kind = t.type == TransactionType.income
            ? AmountKind.income
            : AmountKind.expense;
      case TransactionType.transfer:
        final to = walletById[t.toWalletId];
        title = l10n.transactionsTransferRoute(
          walletName,
          to?.name ?? l10n.transactionsUnknownWallet,
        );
        marker = _IconMarker(
          icon: AppIcon.transfer,
          color: tokens.colors.transfer,
        );
        details = [
          ?_nonEmpty(note),
          if (t.fee.minor > 0)
            l10n.transactionsTransferFee(formatRupiah(t.fee.minor)),
        ];
        kind = AmountKind.transfer;
      case TransactionType.adjustment:
        title = l10n.transactionTypeAdjustment;
        marker = _IconMarker(
          icon: AppIcon.adjustment,
          color: tokens.colors.adjustment,
        );
        details = [?_nonEmpty(note), walletName];
        kind = AmountKind.neutral;
    }

    final time = TimeOfDay.fromDateTime(t.occurredAt.toLocal());
    final timeText =
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';

    return SizedBox(
      key: TransactionsScreenKeys.row(t.id),
      height: _rowHeight,
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              timeText,
              textAlign: TextAlign.right,
              style: textTheme.labelSmall?.copyWith(
                color: tokens.colors.textSecondary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 36,
            child: CustomPaint(
              painter: _TimelinePainter(
                color: tokens.colors.lineStrong,
                above: lineAbove,
                below: lineBelow,
              ),
              child: Center(child: marker),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    details.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: AmountText(t.amount.minor, kind: kind),
          ),
        ],
      ),
    );
  }

  static String? _nonEmpty(String? value) =>
      value == null || value.isEmpty ? null : value;
}

/// Lingkaran ikon untuk transfer & penyesuaian (tanpa kategori).
class _IconMarker extends StatelessWidget {
  const _IconMarker({required this.icon, required this.color});

  final AppIcon icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: TokenIcon(icon, size: 16, color: color),
  );
}

/// Garis putus-putus vertikal yang menyambung titik-titik dalam satu hari.
class _TimelinePainter extends CustomPainter {
  const _TimelinePainter({
    required this.color,
    required this.above,
    required this.below,
  });

  final Color color;
  final bool above;
  final bool below;

  static const double _dash = 3;
  static const double _gap = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    final x = size.width / 2;
    final mid = size.height / 2;

    void dashed(double from, double to) {
      for (var y = from; y < to; y += _dash + _gap) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x, (y + _dash).clamp(from, to)),
          paint,
        );
      }
    }

    if (above) dashed(0, mid);
    if (below) dashed(mid, size.height);
  }

  @override
  bool shouldRepaint(_TimelinePainter old) =>
      old.color != color || old.above != above || old.below != below;
}
