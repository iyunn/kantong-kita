import 'package:flutter/services.dart' show HapticFeedback;
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Keypad nominal (Tahap 2d-1i, mockup Fillian 27 Des) — operator langsung
/// tersedia, tanpa tombol kalkulator:
///
/// ```
/// [1] [2] [3] [÷] [⌫]
/// [4] [5] [6] [×] [=]
/// [7] [8] [9] [+] [ ✓ ]   ✓ = selesai isi nominal (ke kolom berikutnya)
/// [ 000 ] [0] [−] [ ✓ ]
/// ```
///
/// Tahan ⌫ = kosongkan. Nilai dikelola pemanggil lewat [value] &
/// [onChanged]. Bila tingginya dibatasi, tombol membesar mengisi ruang
/// antara [minKeyHeight] dan [maxKeyHeight].
class AmountPad extends StatelessWidget {
  const AmountPad({
    required this.value,
    required this.onChanged,
    required this.onSubmit,
    this.saving = false,
    super.key,
  });

  final CalcExpression value;
  final ValueChanged<CalcExpression> onChanged;

  /// Tombol ✓: selesai mengisi nominal.
  final VoidCallback? onSubmit;
  final bool saving;

  static const double minKeyHeight = 44;
  static const double maxKeyHeight = 88;
  static const double _gap = 8;
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(12, 4, 12, 12);
  static const int _rows = 4;

  /// Tinggi keypad dengan tombol ukuran minimum (tanpa jarak aman bawah):
  /// pemanggil menyisakan ruang ini agar keypad tidak perlu digulir.
  static const double minHeight =
      minKeyHeight * _rows + _gap * (_rows - 1) + 16;

  static Key digitKey(String digits) => Key('amountPad.$digits');
  static Key operatorKey(CalcOp op) => Key('amountPad.op.${op.name}');
  static const backspaceKey = Key('amountPad.backspace');
  static const equalsKey = Key('amountPad.equals');
  static const submitKey = Key('amountPad.submit');

  void _set(CalcExpression next) {
    if (next == value) return;
    // Getar ringan saat nilai berubah (diabaikan di web/perangkat tanpa getar).
    HapticFeedback.selectionClick().ignore();
    onChanged(next);
  }

  /// Tinggi tombol: mengisi ruang yang ada, dalam batas min–maks.
  static double _keyHeight(BoxConstraints constraints) {
    if (!constraints.hasBoundedHeight) return 56;
    final free = constraints.maxHeight - _padding.vertical - _gap * (_rows - 1);
    return (free / _rows).clamp(minKeyHeight, maxKeyHeight).toDouble();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final keyHeight = _keyHeight(constraints);
      final pad = _pad(context, keyHeight);
      final needed = keyHeight * _rows + _gap * (_rows - 1) + _padding.vertical;
      // Layar sangat pendek: tombol sudah di ukuran minimum tapi masih tidak
      // muat → bisa digulir.
      return constraints.hasBoundedHeight && needed > constraints.maxHeight
          ? SingleChildScrollView(reverse: true, child: pad)
          : pad;
    },
  );

  Widget _pad(BuildContext context, double keyHeight) {
    final l10n = context.l10n;

    Widget digit(String d, {int flex = 1}) => _PadKey(
      key: digitKey(d),
      flex: flex,
      label: d,
      onTap: () => _set(value.appendDigits(d)),
    );

    Widget op(CalcOp operator) => _PadKey(
      key: operatorKey(operator),
      label: operator.symbol,
      onTap: () => _set(value.withOperator(operator)),
    );

    Widget row(List<Widget> keys) => SizedBox(
      height: keyHeight,
      child: Row(
        children: [
          for (var i = 0; i < keys.length; i++) ...[
            if (i > 0) const SizedBox(width: _gap),
            keys[i],
          ],
        ],
      ),
    );

    const gap = SizedBox(height: _gap);
    return Padding(
      padding: _padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Column(
              children: [
                row([digit('1'), digit('2'), digit('3'), op(CalcOp.divide)]),
                gap,
                row([digit('4'), digit('5'), digit('6'), op(CalcOp.multiply)]),
                gap,
                row([digit('7'), digit('8'), digit('9'), op(CalcOp.add)]),
                gap,
                row([digit('000', flex: 2), digit('0'), op(CalcOp.subtract)]),
              ],
            ),
          ),
          const SizedBox(width: _gap),
          Expanded(
            child: Column(
              children: [
                row([
                  _PadKey(
                    key: backspaceKey,
                    semanticLabel: l10n.keypadBackspace,
                    icon: AppIcon.back,
                    onTap: () => _set(value.backspace()),
                    onLongPress: () => _set(const CalcExpression.empty()),
                  ),
                ]),
                gap,
                row([
                  _PadKey(
                    key: equalsKey,
                    label: '=',
                    accent: true,
                    onTap: () => _set(value.equals()),
                  ),
                ]),
                gap,
                SizedBox(
                  height: keyHeight * 2 + _gap,
                  child: Row(
                    children: [
                      _PadKey(
                        key: submitKey,
                        semanticLabel: l10n.transactionNext,
                        icon: AppIcon.check,
                        accent: true,
                        busy: saving,
                        onTap: saving ? null : onSubmit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({
    required this.onTap,
    this.label,
    this.icon,
    this.semanticLabel,
    this.onLongPress,
    this.accent = false,
    this.busy = false,
    this.flex = 1,
    super.key,
  });

  final String? label;
  final AppIcon? icon;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// `=` dan ✓: latar aksen lembut + garis aksen (mockup).
  final bool accent;
  final bool busy;
  final int flex;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.shape.radiusMd);
    final foreground = accent ? colors.accent : colors.textPrimary;
    final icon = this.icon;
    final Widget content;
    if (busy) {
      content = const SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    } else if (icon != null) {
      content = TokenIcon(icon, size: 26, color: foreground);
    } else {
      content = Text(
        label ?? '',
        style: textTheme.headlineSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w500,
        ),
      );
    }
    return Expanded(
      flex: flex,
      child: Semantics(
        button: true,
        label: semanticLabel ?? label,
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          color: accent ? colors.accentSoft : colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: accent ? colors.accent : colors.lineStrong,
              width: accent ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            onLongPress: onLongPress,
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
