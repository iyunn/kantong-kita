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
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:kantong_kita/features/transactions/presentation/period_labels.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_delete.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:material_ui/material_ui.dart';

/// Tinggi tetap satu baris transaksi — garis timeline antar-baris menyambung
/// dan daftar ringan untuk ribuan baris.
const double _rowHeight = 68;

abstract final class TransactionListKeys {
  static Key day(CalendarDate date) => Key('txList.day.${date.toIso()}');
  static Key row(String id) => Key('txList.row.$id');
  static Key delete(String id) => Key('txList.delete.$id');
}

/// Daftar transaksi per tanggal (terbaru di atas), tiap baris berjam dengan
/// garis timeline; ketuk = ubah, geser kiri = 🗑 + Urungkan. Dipakai tab
/// Transaksi (Tahap 2d-2a) dan halaman per kantong (2d-2b, [walletId]).
class TransactionDayList extends ConsumerStatefulWidget {
  const TransactionDayList({
    required this.transactions,
    required this.wallets,
    required this.categories,
    required this.onRefresh,
    this.walletId,
    this.header = const [],
    this.empty,
    this.listKey,
    super.key,
  });

  final List<Transaction> transactions;

  /// Semua kantong, termasuk yang diarsipkan (nama transaksi lama tetap ada).
  final List<Wallet> wallets;
  final List<Category> categories;
  final Future<void> Function() onRefresh;

  /// Diisi = dilihat dari satu kantong (total harian & arah transfer).
  final String? walletId;

  /// Bagian di atas daftar, ikut tergulir (mis. kartu saldo kantong).
  final List<Widget> header;

  /// Tampil di bawah [header] bila tidak ada transaksi.
  final Widget? empty;
  final Key? listKey;

  @override
  ConsumerState<TransactionDayList> createState() => _TransactionDayListState();
}

class _TransactionDayListState extends ConsumerState<TransactionDayList> {
  // Hasil pengelompokan disimpan selama daftarnya sama (hemat saat rebuild).
  List<Transaction>? _groupedSource;
  List<TransactionDay> _days = const [];

  List<TransactionDay> _daysOf(List<Transaction> transactions) {
    if (!identical(transactions, _groupedSource)) {
      _groupedSource = transactions;
      _days = groupByDay(transactions, walletId: widget.walletId);
    }
    return _days;
  }

  @override
  void didUpdateWidget(TransactionDayList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.walletId != widget.walletId) _groupedSource = null;
  }

  @override
  Widget build(BuildContext context) {
    final transactions = widget.transactions;
    final categoryById = {for (final c in widget.categories) c.id: c};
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
    final walletById = {for (final w in widget.wallets) w.id: w};

    final days = _daysOf(transactions);
    // Baris datar: bagian atas + header tanggal + baris (ListView.builder).
    final entries = <_Entry>[
      for (final item in widget.header) _WidgetEntry(item),
      if (transactions.isEmpty) ?_emptyEntry(),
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
      onRefresh: widget.onRefresh,
      child: ListView.builder(
        key: widget.listKey,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: entries.length,
        itemBuilder: (context, index) => switch (entries[index]) {
          _WidgetEntry(:final child) => child,
          _DayEntry(:final day) => _DayCardPart(
            top: true,
            child: _DayHeader(day: day),
          ),
          _RowEntry(:final transaction, :final first, :final last) =>
            _DayCardPart(
              // Kunci di item terluar agar status geser ikut baris yang benar.
              key: ValueKey(transaction.id),
              bottom: last,
              child: _SwipeToDelete(
                id: transaction.id,
                // Penyesuaian saldo tidak diubah lewat form catat.
                onTap: transaction.type == TransactionType.adjustment
                    ? null
                    : () => context
                          .push(AppRoutes.transactionEdit(transaction.id))
                          .ignore(),
                onDelete: () => unawaited(
                  deleteTransactionWithUndo(context, transaction.id),
                ),
                child: _TransactionRow(
                  transaction: transaction,
                  categoryById: categoryById,
                  walletById: walletById,
                  lineAbove: !first,
                  lineBelow: !last,
                  walletId: widget.walletId,
                ),
              ),
            ),
        },
      ),
    );
  }

  _Entry? _emptyEntry() {
    final empty = widget.empty;
    return empty == null ? null : _WidgetEntry(empty);
  }
}

/// Satu hari = satu kartu (revisi Fillian 29 Des, gaya app bank kekinian):
/// kepala tanggal berlatar beda di atas, baris transaksi di bawahnya, jarak
/// antar-hari. Dibangun per baris agar daftar tetap ringan
/// (`ListView.builder`).
class _DayCardPart extends StatelessWidget {
  const _DayCardPart({
    required this.child,
    super.key,
    this.top = false,
    this.bottom = false,
  });

  final Widget child;

  /// Bagian paling atas kartu (kepala tanggal): sudut atas membulat + jarak
  /// dari kartu sebelumnya.
  final bool top;

  /// Baris terakhir hari itu: sudut bawah membulat.
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(context.tokens.shape.radiusMd);
    return Padding(
      padding: EdgeInsets.fromLTRB(12, top ? 12 : 0, 12, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          top: top ? radius : Radius.zero,
          bottom: bottom ? radius : Radius.zero,
        ),
        child: child,
      ),
    );
  }
}

sealed class _Entry {
  const _Entry();
}

class _WidgetEntry extends _Entry {
  const _WidgetEntry(this.child);

  final Widget child;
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

/// ‹ Desember 2026 › — bulan depan tidak bisa dibuka (belum terjadi). Bila
/// awal bulan bukan tanggal 1, rentang periode tampil di bawah namanya
/// ("28 Nov – 27 Des", Tahap 2d-2c-1).
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    this.previousKey,
    this.nextKey,
    this.titleKey,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  static const rangeKey = Key('monthSwitcher.range');

  final TransactionMonth month;
  final VoidCallback onPrevious;

  /// `null` = bulan ini (bulan depan belum terjadi).
  final VoidCallback? onNext;
  final Key? previousKey;
  final Key? nextKey;
  final Key? titleKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.tokens.colors;
    return Row(
      children: [
        IconButton(
          key: previousKey,
          tooltip: l10n.transactionsPreviousMonth,
          onPressed: onPrevious,
          icon: const RotatedBox(
            quarterTurns: 2,
            child: TokenIcon(AppIcon.chevronRight),
          ),
        ),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                periodName(context, month),
                key: titleKey,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (month.startDay != 1)
                Text(
                  periodRange(context, month),
                  key: rangeKey,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.textSecondary),
                ),
            ],
          ),
        ),
        IconButton(
          key: nextKey,
          tooltip: l10n.transactionsNextMonth,
          onPressed: onNext,
          icon: const TokenIcon(AppIcon.chevronRight),
        ),
      ],
    );
  }
}

/// [MIN/27] Des/2026 ·········· 100.000 (hijau) di atas 78.500 (merah).
class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day});

  final TransactionDay day;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final date = day.date;
    final totals = day.totals;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final monthName = DateFormat.MMM(locale)
        .format(DateTime(date.year, date.month, date.day));
    final amountStyle = textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );
    final labelStyle = textTheme.labelSmall?.copyWith(
      color: tokens.colors.textSecondary,
      height: 1.2,
    );

    return Container(
      key: TransactionListKeys.day(date),
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
      // Latar kepala tanggal beda dari baris (revisi Fillian 29 Des).
      color: tokens.colors.surfaceAlt,
      child: Row(
        children: [
          _DayBadge(date: date),
          const SizedBox(width: 10),
          // Bulan di atas tahun (Fillian 27 Des) agar tidak terpotong.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(monthName, maxLines: 1, style: labelStyle),
                Text('${date.year}', maxLines: 1, style: labelStyle),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Total harian bertumpuk: masuk di atas, keluar di bawah.
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (totals.income.minor != 0)
                ColoredAmount(
                  totals.income.minor,
                  kind: AmountKind.income,
                  style: amountStyle,
                ),
              if (totals.expense.minor != 0)
                ColoredAmount(
                  totals.expense.minor,
                  kind: AmountKind.expense,
                  style: amountStyle,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kartu tanggal kecil bergaya baris tanggal form Catat transaksi: pita hari
/// di atas (MIN), tanggal di bawah (27). Sab/Min merah, hari ini aksen.
class _DayBadge extends StatelessWidget {
  const _DayBadge({required this.date});

  final CalendarDate date;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final name = DateFormat.E(locale)
        .format(DateTime(date.year, date.month, date.day))
        .toUpperCase();
    final today = date == CalendarDate.today();
    final weekend = date.weekday >= DateTime.saturday;
    final (Color band, Color bandText, Color number) = today
        ? (colors.accent, colors.textOnAccent, colors.accent)
        : weekend
        ? (colors.expense, colors.textOnAccent, colors.expense)
        : (colors.accentSoft, colors.accent, colors.textPrimary);
    final radius = BorderRadius.circular(tokens.shape.radiusSm + 2);

    return Container(
      width: 42,
      height: 46,
      decoration: BoxDecoration(
        color: today ? colors.accentSoft : colors.surface,
        borderRadius: radius,
        border: Border.all(color: today ? colors.accent : colors.line),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          children: [
            Container(
              height: 16,
              width: double.infinity,
              color: band,
              alignment: Alignment.center,
              child: Text(
                name,
                style: textTheme.labelSmall?.copyWith(
                  color: bandText,
                  fontWeight: FontWeight.w600,
                  fontSize: 10,
                  height: 1,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  '${date.day}',
                  style: textTheme.titleMedium?.copyWith(
                    color: number,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Nominal tanpa tanda +/−, dibedakan warna: pemasukan hijau, pengeluaran
/// merah, transfer biru (permintaan Fillian 27 Des). Pembaca layar tetap
/// mendengar "Pemasukan …" / "Pengeluaran …"; [AmountKind.neutral] tetap
/// bertanda minus bila negatif.
class ColoredAmount extends StatelessWidget {
  const ColoredAmount(this.minor, {required this.kind, this.style, super.key});

  final int minor;
  final AmountKind kind;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final l10n = context.l10n;
    final full = formatRupiah(minor.abs());
    final color = switch (kind) {
      AmountKind.income => colors.income,
      AmountKind.expense => colors.expense,
      AmountKind.transfer => colors.transfer,
      AmountKind.neutral => colors.textPrimary,
    };
    final semantics = switch (kind) {
      AmountKind.income => l10n.amountIncomeSemantics(full),
      AmountKind.expense => l10n.amountExpenseSemantics(full),
      _ when minor < 0 => l10n.amountNegativeSemantics(full),
      _ => full,
    };
    final base =
        style ??
        Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16);
    return Text(
      kind == AmountKind.neutral ? formatRupiah(minor) : full,
      maxLines: 1,
      style: base?.copyWith(color: color),
      semanticsLabel: semantics,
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
    this.walletId,
  });

  final Transaction transaction;
  final Map<String, Category> categoryById;
  final Map<String, Wallet> walletById;
  final bool lineAbove;
  final bool lineBelow;

  /// Diisi = dilihat dari kantong ini (halaman per kantong): nama kantong
  /// tidak diulang; transfer = "Ke …" merah / "Dari …" hijau.
  final String? walletId;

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
        details = [?_nonEmpty(note), if (walletId == null) walletName];
        kind = t.type == TransactionType.income
            ? AmountKind.income
            : AmountKind.expense;
      case TransactionType.transfer:
        final toName =
            walletById[t.toWalletId]?.name ?? l10n.transactionsUnknownWallet;
        final incoming = walletId != null && t.toWalletId == walletId;
        title = walletId == null
            ? l10n.transactionsTransferRoute(walletName, toName)
            : incoming
            ? l10n.walletTransferFrom(walletName)
            : l10n.walletTransferTo(toName);
        marker = _IconMarker(
          icon: AppIcon.transfer,
          color: tokens.colors.transfer,
        );
        details = [
          ?_nonEmpty(note),
          // Biaya admin hanya dibayar kantong asal.
          if (t.fee.minor > 0 && !incoming)
            l10n.transactionsTransferFee(formatRupiah(t.fee.minor)),
        ];
        kind = walletId == null
            ? AmountKind.transfer
            : incoming
            ? AmountKind.income
            : AmountKind.expense;
      case TransactionType.adjustment:
        title = l10n.transactionTypeAdjustment;
        marker = _IconMarker(
          icon: AppIcon.adjustment,
          color: tokens.colors.adjustment,
        );
        details = [
          ?_nonEmpty(note),
          if (!t.affectsBalance) l10n.walletAdjustmentNoteOnly,
          if (walletId == null) walletName,
        ];
        kind = AmountKind.neutral;
    }

    final time = TimeOfDay.fromDateTime(t.occurredAt.toLocal());
    final timeText =
        '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';

    return SizedBox(
      key: TransactionListKeys.row(t.id),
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
            child: ColoredAmount(t.amount.minor, kind: kind),
          ),
        ],
      ),
    );
  }

  static String? _nonEmpty(String? value) =>
      value == null || value.isEmpty ? null : value;
}

/// Geser baris ke kiri → tombol 🗑 (Tahap 2d-2a-2, keputusan Fillian 27 Des);
/// ketuk 🗑 = hapus + "Urungkan". Ketuk baris = ubah (atau tutup 🗑 bila
/// sedang terbuka).
class _SwipeToDelete extends StatefulWidget {
  const _SwipeToDelete({
    required this.id,
    required this.onTap,
    required this.onDelete,
    required this.child,
  });

  final String id;
  final VoidCallback? onTap;
  final VoidCallback onDelete;
  final Widget child;

  @override
  State<_SwipeToDelete> createState() => _SwipeToDeleteState();
}

class _SwipeToDeleteState extends State<_SwipeToDelete>
    with SingleTickerProviderStateMixin {
  static const double _actionWidth = 76;

  /// 0 = tertutup, 1 = 🗑 terlihat penuh. Mengikuti jari.
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails details) {
    _open.value -= (details.primaryDelta ?? 0) / _actionWidth;
  }

  void _release(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final open = velocity.abs() > 300 ? velocity < 0 : _open.value > 0.5;
    _settle(open: open);
  }

  void _settle({required bool open}) =>
      unawaited(_open.animateTo(open ? 1 : 0, curve: Curves.easeOutCubic));

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final l10n = context.l10n;
    return Stack(
      children: [
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: _actionWidth,
              child: Material(
                color: colors.danger,
                child: InkWell(
                  key: TransactionListKeys.delete(widget.id),
                  onTap: () {
                    _settle(open: false);
                    widget.onDelete();
                  },
                  child: Center(
                    child: TokenIcon(
                      AppIcon.delete,
                      color: colors.textOnAccent,
                      semanticLabel: l10n.deleteAction,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _open,
          builder: (context, child) => Transform.translate(
            offset: Offset(-_open.value * _actionWidth, 0),
            child: child,
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: _drag,
            onHorizontalDragEnd: _release,
            onTap: () {
              if (_open.value > 0) {
                _settle(open: false);
              } else {
                widget.onTap?.call();
              }
            },
            // Latar pekat menutup tombol 🗑 saat tertutup.
            child: ColoredBox(color: colors.surface, child: widget.child),
          ),
        ),
      ],
    );
  }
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
      // Pekat (dicampur warna latar) agar garis timeline tidak tembus.
      color: Color.alphaBlend(
        color.withValues(alpha: 0.14),
        context.tokens.colors.surface,
      ),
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

  /// Garis berhenti sebelum penanda (30dp) + jarak 3dp.
  static const double _markerGap = 18;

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

    if (above) dashed(0, mid - _markerGap);
    if (below) dashed(mid + _markerGap, size.height);
  }

  @override
  bool shouldRepaint(_TimelinePainter old) =>
      old.color != color || old.above != above || old.below != below;
}
