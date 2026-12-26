import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/money/money_format.dart';
import 'package:material_ui/material_ui.dart';

/// Jenis nominal: menentukan tanda (+/−) dan warna (STYLEGUIDE §2.3).
enum AmountKind {
  /// Saldo/angka biasa: hanya minus bila negatif.
  neutral,

  /// Pemasukan: `+Rp…`, warna `income`.
  income,

  /// Pengeluaran: `−Rp…`, warna `expense`.
  expense,

  /// Transfer: tanpa tanda, warna `transfer`.
  transfer,
}

/// Nominal rupiah dengan angka tabular (font display).
///
/// Uang tidak hanya dibedakan warna: tanda selalu ikut. Di daftar warna nominal
/// tetap `textPrimary` ([colored] = false); ringkasan & grafik boleh berwarna.
/// Pembaca layar selalu membaca nominal penuh, juga saat [compact].
class AmountText extends StatelessWidget {
  const AmountText(
    this.amount, {
    this.kind = AmountKind.neutral,
    this.compact = false,
    this.colored = false,
    this.style,
    super.key,
  }) : highlight = false;

  /// Angka sorotan (Beranda: saldo) — 40sp bold (`displayLarge`).
  const AmountText.highlight(
    this.amount, {
    this.kind = AmountKind.neutral,
    super.key,
  }) : highlight = true,
       compact = false,
       colored = false,
       style = null;

  /// Dalam **satuan terkecil** (D-05: Rp25.000 = 2500000). Untuk
  /// income/expense/transfer cukup nilai positif (tanda dari [kind]); untuk
  /// [AmountKind.neutral] boleh negatif.
  final int amount;
  final AmountKind kind;
  final bool compact;
  final bool colored;
  final bool highlight;

  /// Menimpa gaya bawaan (nominal daftar: 16sp display medium).
  final TextStyle? style;

  /// Nilai bertanda yang ditampilkan.
  int get signedAmount => switch (kind) {
    AmountKind.expense => -amount.abs(),
    AmountKind.income || AmountKind.transfer => amount.abs(),
    AmountKind.neutral => amount,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final value = signedAmount;
    final withPlus = kind == AmountKind.income;

    final text = compact
        ? formatRupiahCompact(value, withPlus: withPlus)
        : formatRupiah(value, withPlus: withPlus);

    final color = colored
        ? switch (kind) {
            AmountKind.income => colors.income,
            AmountKind.expense => colors.expense,
            AmountKind.transfer => colors.transfer,
            AmountKind.neutral => colors.textPrimary,
          }
        : null;

    final base =
        style ??
        (highlight
            ? textTheme.displayLarge
            : textTheme.titleMedium?.copyWith(fontSize: 16));

    final full = formatRupiah(value.abs());
    final semantics = switch (kind) {
      AmountKind.income => l10n.amountIncomeSemantics(full),
      AmountKind.expense => l10n.amountExpenseSemantics(full),
      _ when value < 0 => l10n.amountNegativeSemantics(full),
      _ => full,
    };

    return Text(
      text,
      maxLines: 1,
      style: color == null ? base : base?.copyWith(color: color),
      semanticsLabel: semantics,
    );
  }
}
