import 'dart:math' as math;

import 'package:intl/intl.dart' show DateFormat;
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/money/money_format.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_stats.dart';
import 'package:material_ui/material_ui.dart';

abstract final class WalletStatsKeys {
  static const chart = Key('pocketStats.chart');
  static const chartLabel = Key('pocketStats.chartLabel');
  static const donut = Key('pocketStats.donut');
  static const categoryEmpty = Key('pocketStats.categoryEmpty');
  static Key category(String? id) => Key('pocketStats.category.$id');
  static Key sub(String? id) => Key('pocketStats.sub.$id');
}

/// Kartu judul + isi untuk statistik halaman kantong.
class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: textTheme.labelSmall?.copyWith(
                        color: tokens.colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 8),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

// --- Grafik saldo harian ------------------------------------------------------

/// Grafik garis + area saldo akhir tiap tanggal (Tahap 2d-2b-2, keputusan
/// Fillian 28 Des); sentuh/geser jari = tanggal & saldo hari itu.
class WalletBalanceChart extends StatefulWidget {
  const WalletBalanceChart({required this.points, super.key});

  final List<DailyBalance> points;

  @override
  State<WalletBalanceChart> createState() => _WalletBalanceChartState();
}

class _WalletBalanceChartState extends State<WalletBalanceChart> {
  static const double _height = 140;

  /// Titik yang sedang disentuh.
  int? _selected;

  void _select(double dx, double width) {
    final count = widget.points.length;
    if (count == 0 || width <= 0) return;
    final index = count == 1
        ? 0
        : (dx / width * (count - 1)).round().clamp(0, count - 1);
    if (index != _selected) setState(() => _selected = index);
  }

  void _clear() {
    if (_selected != null) setState(() => _selected = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final points = widget.points;
    final labelStyle = textTheme.labelSmall?.copyWith(
      color: tokens.colors.textSecondary,
    );

    final values = [for (final p in points) p.balance.minor];
    final maxValue = values.isEmpty ? 0 : values.reduce(math.max);
    final minValue = values.isEmpty ? 0 : values.reduce(math.min);

    final selected = _selected;
    final focus = selected == null || selected >= points.length
        ? (points.isEmpty ? null : points.last)
        : points[selected];
    String dayLabel(DailyBalance p) =>
        DateFormat.MMMd(locale)
            .format(DateTime(p.day.year, p.day.month, p.day.day));

    return _StatsCard(
      title: l10n.walletChartTitle,
      trailing: focus == null
          ? null
          : Text(
              l10n.walletChartPoint(
                dayLabel(focus),
                formatRupiah(focus.balance.minor),
              ),
              key: WalletStatsKeys.chartLabel,
              style: textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: selected == null ? null : tokens.colors.accent,
              ),
            ),
      child: Semantics(
        label: focus == null
            ? l10n.walletChartTitle
            : '${l10n.walletChartTitle}, '
                  '${dayLabel(focus)} ${formatRupiah(focus.balance.minor)}',
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sumbu saldo: tertinggi di atas, terendah di bawah.
            SizedBox(
              height: _height,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatRupiahCompact(maxValue), style: labelStyle),
                  if (maxValue != minValue)
                    Text(formatRupiahCompact(minValue), style: labelStyle),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      return GestureDetector(
                        key: WalletStatsKeys.chart,
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => _select(d.localPosition.dx, width),
                        onTapUp: (_) => _clear(),
                        onTapCancel: _clear,
                        onHorizontalDragStart: (d) =>
                            _select(d.localPosition.dx, width),
                        onHorizontalDragUpdate: (d) =>
                            _select(d.localPosition.dx, width),
                        onHorizontalDragEnd: (_) => _clear(),
                        onHorizontalDragCancel: _clear,
                        child: CustomPaint(
                          size: Size(width, _height),
                          painter: _BalanceChartPainter(
                            values: values,
                            min: minValue,
                            max: maxValue,
                            selected: selected,
                            line: tokens.colors.accent,
                            grid: tokens.colors.line,
                            dot: tokens.colors.surface,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  // Tanggal 1, 8, 15, 22, 29 (sejajar titiknya).
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final count = points.length;
                      final width = constraints.maxWidth;
                      return SizedBox(
                        height: 16,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            for (var i = 0; i < count; i += 7)
                              Positioned(
                                left:
                                    (count == 1 ? 0 : i / (count - 1) * width) -
                                    8,
                                width: 24,
                                child: Text(
                                  '${points[i].day.day}',
                                  style: labelStyle,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceChartPainter extends CustomPainter {
  const _BalanceChartPainter({
    required this.values,
    required this.min,
    required this.max,
    required this.selected,
    required this.line,
    required this.grid,
    required this.dot,
  });

  final List<int> values;
  final int min;
  final int max;
  final int? selected;
  final Color line;
  final Color grid;

  /// Isi titik penanda (warna latar kartu).
  final Color dot;

  Offset _point(int index, Size size) {
    final count = values.length;
    final x = count == 1 ? size.width / 2 : index / (count - 1) * size.width;
    // Datar → di tengah tinggi; sisakan 6dp atas-bawah untuk tebal garis.
    final span = max - min;
    final t = span == 0 ? 0.5 : (values[index] - min) / span;
    final y = 6 + (1 - t) * (size.height - 12);
    return Offset(x, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    canvas
      ..drawLine(Offset.zero, Offset(size.width, 0), gridPaint)
      ..drawLine(
        Offset(0, size.height),
        Offset(size.width, size.height),
        gridPaint,
      );
    if (values.isEmpty) return;

    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final p = _point(i, size);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    final first = _point(0, size);
    final last = _point(values.length - 1, size);
    final area = Path.from(path)
      ..lineTo(last.dx, size.height)
      ..lineTo(first.dx, size.height)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [line.withValues(alpha: 0.22), line.withValues(alpha: 0)],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        path,
        Paint()
          ..color = line
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );

    final index = selected ?? values.length - 1;
    if (index >= values.length) return;
    final point = _point(index, size);
    if (selected != null) {
      canvas.drawLine(
        Offset(point.dx, 0),
        Offset(point.dx, size.height),
        Paint()
          ..color = line.withValues(alpha: 0.4)
          ..strokeWidth = 1,
      );
    }
    canvas
      ..drawCircle(point, 5, Paint()..color = line)
      ..drawCircle(point, 2.5, Paint()..color = dot);
  }

  @override
  bool shouldRepaint(_BalanceChartPainter old) =>
      old.values != values ||
      old.selected != selected ||
      old.line != line ||
      old.grid != grid ||
      old.dot != dot;
}

// --- Pengeluaran per kategori -------------------------------------------------

/// Donat + daftar pengeluaran per kategori induk (Tahap 2d-2b-2, keputusan
/// Fillian 28 Des): sub digabung ke induk, ketuk induk = rincian sub.
class WalletCategoryBreakdown extends StatefulWidget {
  const WalletCategoryBreakdown({required this.shares, super.key});

  /// Terbesar dulu ([expenseByCategory]).
  final List<CategoryShare> shares;

  /// Irisan donat terbanyak; sisanya digabung "Lainnya".
  static const maxSlices = 6;

  @override
  State<WalletCategoryBreakdown> createState() =>
      _WalletCategoryBreakdownState();
}

class _WalletCategoryBreakdownState extends State<WalletCategoryBreakdown> {
  final Set<String?> _open = {};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final shares = widget.shares;

    if (shares.isEmpty) {
      return _StatsCard(
        title: l10n.walletCategoryTitle,
        child: Text(
          l10n.walletCategoryEmpty,
          key: WalletStatsKeys.categoryEmpty,
          style: textTheme.bodySmall?.copyWith(
            color: tokens.colors.textSecondary,
          ),
        ),
      );
    }

    final total = shares.fold(Money.zero, (sum, s) => sum + s.amount);
    final palette = tokens.colors.chart;
    // Warna menurut urutan (terbesar = warna pertama); sisa = abu-abu.
    Color colorAt(int index) => index < WalletCategoryBreakdown.maxSlices
        ? palette[index % palette.length]
        : tokens.colors.lineStrong;

    final slices = <(double, Color)>[
      for (var i = 0; i < shares.length; i++)
        (shares[i].fractionOf(total), colorAt(i)),
    ];

    String nameOf(CategoryShare share) => switch (share.category) {
      final category? => categoryDisplayName(category, l10n),
      null => l10n.transactionsDeletedCategory,
    };
    String percent(CategoryShare share) =>
        '${(share.fractionOf(total) * 100).round()}%';

    Widget row(CategoryShare share, Color color, {required bool sub}) {
      final hasChildren = !sub && share.children.isNotEmpty;
      final open = _open.contains(share.categoryId);
      return InkWell(
        key: sub
            ? WalletStatsKeys.sub(share.categoryId)
            : WalletStatsKeys.category(share.categoryId),
        onTap: hasChildren
            ? () => setState(
                () => open
                    ? _open.remove(share.categoryId)
                    : _open.add(share.categoryId),
              )
            : null,
        child: Padding(
          padding: EdgeInsets.fromLTRB(sub ? 34 : 0, 6, 0, 6),
          child: Row(
            children: [
              if (!sub) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              MarkerView(
                marker: share.category?.marker,
                fallback: AppIcon.category,
                size: sub ? 22 : 26,
                color: markerColorFromToken(share.category?.colorToken),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  nameOf(share),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (sub ? textTheme.bodySmall : textTheme.bodyMedium)
                      ?.copyWith(fontWeight: sub ? null : FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatRupiah(share.amount.minor),
                style: textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(
                width: 44,
                child: Text(
                  percent(share),
                  textAlign: TextAlign.right,
                  style: textTheme.labelSmall?.copyWith(
                    color: tokens.colors.textSecondary,
                  ),
                ),
              ),
              SizedBox(
                width: 24,
                child: hasChildren
                    ? AnimatedRotation(
                        turns: open ? 0.25 : 0,
                        duration: const Duration(milliseconds: 160),
                        child: const TokenIcon(AppIcon.chevronRight, size: 16),
                      )
                    : null,
              ),
            ],
          ),
        ),
      );
    }

    return _StatsCard(
      title: l10n.walletCategoryTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: SizedBox.square(
              dimension: 150,
              child: CustomPaint(
                key: WalletStatsKeys.donut,
                painter: _DonutPainter(
                  slices: slices,
                  track: tokens.colors.surfaceAlt,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatRupiahCompact(total.minor),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: tokens.colors.expense,
                        ),
                      ),
                      Text(
                        l10n.walletFlowExpense,
                        style: textTheme.labelSmall?.copyWith(
                          color: tokens.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < shares.length; i++) ...[
            row(shares[i], colorAt(i), sub: false),
            if (_open.contains(shares[i].categoryId))
              for (final child in shares[i].children)
                row(child, colorAt(i), sub: true),
          ],
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.slices, required this.track});

  /// (bagian 0–1, warna), urut besar → kecil.
  final List<(double, Color)> slices;
  final Color track;

  static const double _stroke = 18;

  /// Celah antar-irisan (radian).
  static const double _gap = 0.025;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width, size.height) / 2 - _stroke / 2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke,
    );
    final visible = slices.where((s) => s.$1 > 0).toList();
    final gap = visible.length > 1 ? _gap : 0.0;
    var start = -math.pi / 2;
    for (final (fraction, color) in visible) {
      final sweep = fraction * math.pi * 2;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(0, sweep - gap),
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = _stroke,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.track != track || !_sameSlices(old.slices, slices);

  static bool _sameSlices(List<(double, Color)> a, List<(double, Color)> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
