import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/money/money_format.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_calendar.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_day_list.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:material_ui/material_ui.dart';

/// Tampilan periode di bawah judul bulan (Tahap 2d-2c, keputusan Fillian
/// 28 Des). Bulanan menyusul di 2d-2c-3.
enum PeriodView { daily, calendar }

abstract final class PeriodViewKeys {
  static Key tab(PeriodView view) => Key('periodView.${view.name}');
}

abstract final class TransactionCalendarKeys {
  static const grid = Key('txCalendar.grid');
  static const addOnDay = Key('txCalendar.addOnDay');
  static const dayEmpty = Key('txCalendar.dayEmpty');
  static const selectedTitle = Key('txCalendar.selectedTitle');
  static Key cell(CalendarDate date) => Key('txCalendar.cell.${date.toIso()}');
  static Key income(CalendarDate date) =>
      Key('txCalendar.income.${date.toIso()}');
  static Key expense(CalendarDate date) =>
      Key('txCalendar.expense.${date.toIso()}');
}

/// Harian | Kalender — garis bawah aksen pada tab aktif.
class PeriodViewTabs extends StatelessWidget {
  const PeriodViewTabs({
    required this.view,
    required this.onChanged,
    super.key,
  });

  final PeriodView view;
  final ValueChanged<PeriodView> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    Widget tab(PeriodView value, String label) {
      final selected = value == view;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: InkWell(
            key: PeriodViewKeys.tab(value),
            onTap: selected ? null : () => onChanged(value),
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: selected ? colors.accent : colors.line,
                    width: selected ? 2 : 1,
                  ),
                ),
              ),
              child: Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  color: selected ? colors.accent : colors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : null,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        tab(PeriodView.daily, l10n.periodViewDaily),
        tab(PeriodView.calendar, l10n.periodViewCalendar),
      ],
    );
  }
}

/// Tab Kalender: grid periode (minggu mulai Senin) dengan masuk/keluar per
/// tanggal; ketuk tanggal → transaksi hari itu di bawah + "Catat di tanggal
/// ini" (keputusan Fillian 28–29 Des). Dipakai tab Transaksi dan halaman
/// kantong ([walletId]).
class TransactionCalendarList extends StatefulWidget {
  const TransactionCalendarList({
    required this.period,
    required this.transactions,
    required this.wallets,
    required this.categories,
    required this.onRefresh,
    this.walletId,
    this.header = const [],
    this.listKey,
    super.key,
  });

  final TransactionMonth period;
  final List<Transaction> transactions;
  final List<Wallet> wallets;
  final List<Category> categories;
  final Future<void> Function() onRefresh;

  /// Diisi = dilihat dari satu kantong (total & arah transfer, kantong awal
  /// saat mencatat).
  final String? walletId;

  /// Bagian di atas kalender, ikut tergulir.
  final List<Widget> header;
  final Key? listKey;

  @override
  State<TransactionCalendarList> createState() =>
      _TransactionCalendarListState();
}

class _TransactionCalendarListState extends State<TransactionCalendarList> {
  late CalendarDate _selected = _defaultDay(widget.period);

  // Grid & daftar hari terpilih disimpan selama sumbernya sama.
  List<Transaction>? _source;
  List<List<CalendarCell>> _weeks = const [];
  CalendarDate? _dayOf;
  List<Transaction> _dayTransactions = const [];

  /// Hari ini bila masuk periode, selain itu hari terakhir periode.
  static CalendarDate _defaultDay(TransactionMonth period) {
    final today = CalendarDate.today();
    return period.contains(today) ? today : period.last;
  }

  @override
  void didUpdateWidget(TransactionCalendarList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.period != widget.period) {
      _selected = _defaultDay(widget.period);
    }
    if (oldWidget.period != widget.period ||
        oldWidget.walletId != widget.walletId) {
      _source = null;
    }
  }

  void _refreshCache() {
    if (!identical(_source, widget.transactions)) {
      _source = widget.transactions;
      _weeks = calendarWeeks(
        widget.period,
        widget.transactions,
        walletId: widget.walletId,
      );
      _dayOf = null;
    }
    if (_dayOf != _selected) {
      _dayOf = _selected;
      _dayTransactions = List.unmodifiable(
        widget.transactions.where((t) => t.occurredOn == _selected),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _refreshCache();
    final l10n = context.l10n;
    final colors = context.tokens.colors;
    final future = _selected.isAfter(CalendarDate.today());
    return TransactionDayList(
      listKey: widget.listKey,
      transactions: _dayTransactions,
      wallets: widget.wallets,
      categories: widget.categories,
      onRefresh: widget.onRefresh,
      walletId: widget.walletId,
      header: [
        ...widget.header,
        _CalendarGrid(
          weeks: _weeks,
          selected: _selected,
          onSelected: (date) => setState(() => _selected = date),
        ),
        _SelectedDayBar(
          date: _selected,
          onAdd: future
              ? null
              : () => context
                    .push(
                      AppRoutes.transactionNewOn(
                        _selected,
                        walletId: widget.walletId,
                      ),
                    )
                    .ignore(),
        ),
      ],
      empty: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Text(
          l10n.calendarDayEmpty,
          key: TransactionCalendarKeys.dayEmpty,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.textSecondary),
        ),
      ),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.weeks,
    required this.selected,
    required this.onSelected,
  });

  final List<List<CalendarCell>> weeks;
  final CalendarDate selected;
  final ValueChanged<CalendarDate> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dayName = DateFormat.E(locale);
    final today = CalendarDate.today();
    final firstWeek = weeks.isEmpty ? const <CalendarCell>[] : weeks.first;

    // Kalender dalam kartu sendiri, terpisah dari daftar hari terpilih
    // (revisi Fillian 29 Des).
    return Container(
      key: TransactionCalendarKeys.grid,
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(context.tokens.shape.radiusMd),
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final cell in firstWeek)
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      dayName
                          .format(
                            DateTime(
                              cell.date.year,
                              cell.date.month,
                              cell.date.day,
                            ),
                          )
                          .toUpperCase(),
                      textAlign: TextAlign.center,
                      style: textTheme.labelSmall?.copyWith(
                        color: cell.date.weekday >= DateTime.saturday
                            ? colors.expense
                            : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (final week in weeks)
            Row(
              children: [
                for (final cell in week)
                  Expanded(
                    child: _CalendarCellView(
                      cell: cell,
                      selected: cell.date == selected,
                      today: cell.date == today,
                      future: cell.date.isAfter(today),
                      onTap: cell.inPeriod ? () => onSelected(cell.date) : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CalendarCellView extends StatelessWidget {
  const _CalendarCellView({
    required this.cell,
    required this.selected,
    required this.today,
    required this.future,
    required this.onTap,
  });

  final CalendarCell cell;
  final bool selected;
  final bool today;
  final bool future;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = cell.date;
    final income = cell.totals.income.minor;
    final expense = cell.totals.expense.minor;
    // Tanggal 1 diberi nama bulan — periode bisa melewati pergantian bulan.
    final number = date.day == 1
        ? DateFormat.MMMd(locale).format(DateTime(date.year, date.month))
        : '${date.day}';
    final numberColor = !cell.inPeriod || future
        ? colors.textSecondary
        : today
        ? colors.textOnAccent
        : colors.textPrimary;
    final amountStyle = textTheme.labelSmall?.copyWith(
      fontSize: 10,
      height: 1.2,
    );

    Widget amount(Key key, int minor, Color color) => Text(
      formatRupiahCompact(minor, withSymbol: false),
      key: key,
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      style: amountStyle?.copyWith(color: color),
    );

    final content = Opacity(
      opacity: cell.inPeriod ? 1 : 0.4,
      child: Container(
        height: 56,
        margin: const EdgeInsets.all(1.5),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? colors.accentSoft : null,
          borderRadius: BorderRadius.circular(tokens.shape.radiusSm),
          border: selected ? Border.all(color: colors.accent) : null,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: today && cell.inPeriod
                  ? BoxDecoration(
                      color: colors.accent,
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
              child: Text(
                number,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: textTheme.labelMedium?.copyWith(
                  color: numberColor,
                  fontWeight: today || selected ? FontWeight.w600 : null,
                ),
              ),
            ),
            const Spacer(),
            if (income > 0)
              amount(
                TransactionCalendarKeys.income(date),
                income,
                colors.income,
              ),
            if (expense > 0)
              amount(
                TransactionCalendarKeys.expense(date),
                expense,
                colors.expense,
              ),
          ],
        ),
      ),
    );

    if (!cell.inPeriod) return ExcludeSemantics(child: content);
    return Semantics(
      selected: selected,
      button: true,
      label: l10n.calendarCellLabel(
        DateFormat.MMMMEEEEd(locale)
            .format(DateTime(date.year, date.month, date.day)),
        formatRupiah(income),
        formatRupiah(expense),
      ),
      excludeSemantics: true,
      child: InkWell(
        key: TransactionCalendarKeys.cell(date),
        borderRadius: BorderRadius.circular(tokens.shape.radiusSm),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// "Sabtu, 26 Des" + tombol "Catat di tanggal ini" (tidak ada untuk tanggal
/// depan).
class _SelectedDayBar extends StatelessWidget {
  const _SelectedDayBar({required this.date, required this.onAdd});

  final CalendarDate date;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final add = onAdd;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              DateFormat.MMMMEEEEd(locale)
                  .format(DateTime(date.year, date.month, date.day)),
              key: TransactionCalendarKeys.selectedTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (add != null)
            TextButton.icon(
              key: TransactionCalendarKeys.addOnDay,
              onPressed: add,
              icon: const TokenIcon(AppIcon.add),
              label: Text(l10n.calendarAddOnDay),
            ),
        ],
      ),
    );
  }
}
