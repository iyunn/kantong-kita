import 'package:flutter/services.dart' show HapticFeedback;
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Keypad nominal (Tahap 2d-1f, referensi Fillian 27 Des):
///
/// ```
/// [1] [2]   [3] [+]
/// [4] [5]   [6] [−]
/// [7] [8]   [9] [⌫]
/// [0] [000] [⚡] [✓]
/// ```
///
/// `+` / `−` langsung menghitung (tanpa mode kalkulator). Tahan ⌫ =
/// kosongkan. ⚡ ([onQuickSave]) = simpan & catat lagi tanpa menutup
/// halaman; ✓ ([onSave]) = simpan & tutup. Nilai dikelola pemanggil lewat
/// [value] & [onChanged].
class AmountPad extends StatelessWidget {
  const AmountPad({
    required this.value,
    required this.onChanged,
    required this.onSave,
    required this.onQuickSave,
    this.saving = false,
    this.saveColor,
    this.keyHeight = 56,
    super.key,
  });

  final CalcExpression value;
  final ValueChanged<CalcExpression> onChanged;
  final VoidCallback onSave;
  final VoidCallback onQuickSave;
  final bool saving;

  /// Warna tombol ✓ (mengikuti tipe transaksi); bawaan = aksen.
  final Color? saveColor;
  final double keyHeight;

  static const double gap = 8;

  /// Tinggi keypad untuk [keyHeight] tertentu (4 baris).
  static double heightFor(double keyHeight) => keyHeight * 4 + gap * 3;

  static Key digitKey(String digits) => Key('amountPad.$digits');
  static Key operatorKey(CalcOp op) => Key('amountPad.op.${op.name}');
  static const backspaceKey = Key('amountPad.backspace');
  static const quickKey = Key('amountPad.quick');
  static const saveKey = Key('amountPad.save');

  void _set(CalcExpression next) {
    if (next == value) return;
    // Getar ringan saat nilai berubah (diabaikan di web/perangkat tanpa getar).
    HapticFeedback.selectionClick().ignore();
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;

    Widget digit(String d) => _PadKey(
      key: digitKey(d),
      label: d,
      plain: true,
      onTap: () => _set(value.appendDigits(d)),
    );

    Widget row(List<Widget> keys) => SizedBox(
      height: keyHeight,
      child: Row(
        children: [
          for (var i = 0; i < keys.length; i++) ...[
            if (i > 0) const SizedBox(width: gap),
            Expanded(child: keys[i]),
          ],
        ],
      ),
    );

    const spacer = SizedBox(height: gap);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        row([
          digit('1'),
          digit('2'),
          digit('3'),
          _PadKey(
            key: operatorKey(CalcOp.add),
            semanticLabel: CalcOp.add.symbol,
            icon: AppIcon.add,
            onTap: () => _set(value.withOperator(CalcOp.add)),
          ),
        ]),
        spacer,
        row([
          digit('4'),
          digit('5'),
          digit('6'),
          _PadKey(
            key: operatorKey(CalcOp.subtract),
            semanticLabel: CalcOp.subtract.symbol,
            icon: AppIcon.minus,
            onTap: () => _set(value.withOperator(CalcOp.subtract)),
          ),
        ]),
        spacer,
        row([
          digit('7'),
          digit('8'),
          digit('9'),
          _PadKey(
            key: backspaceKey,
            semanticLabel: l10n.keypadBackspace,
            icon: AppIcon.backspace,
            onTap: () => _set(value.backspace()),
            onLongPress: () => _set(const CalcExpression.empty()),
          ),
        ]),
        spacer,
        row([
          digit('0'),
          digit('000'),
          _PadKey(
            key: quickKey,
            semanticLabel: l10n.transactionQuickSave,
            icon: AppIcon.checks,
            iconColor: tokens.colors.accent,
            onTap: saving ? null : onQuickSave,
          ),
          _PadKey(
            key: saveKey,
            semanticLabel: l10n.save,
            icon: AppIcon.check,
            fill: saveColor ?? tokens.colors.accent,
            iconColor: tokens.colors.textOnAccent,
            busy: saving,
            onTap: saving ? null : onSave,
          ),
        ]),
      ],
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
    this.plain = false,
    this.fill,
    this.iconColor,
    this.busy = false,
    super.key,
  });

  final String? label;
  final AppIcon? icon;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Angka: tanpa latar (referensi); tombol lain berlatar & bergaris tepi.
  final bool plain;

  /// Latar penuh (tombol ✓).
  final Color? fill;
  final Color? iconColor;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.shape.radiusLg);
    final icon = this.icon;
    final fill = this.fill;
    final Widget content;
    if (busy) {
      content = SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2, color: iconColor),
      );
    } else if (icon != null) {
      content = TokenIcon(
        icon,
        size: 26,
        color: iconColor ?? tokens.colors.textPrimary,
      );
    } else {
      content = Text(
        label ?? '',
        style: textTheme.headlineMedium?.copyWith(
          color: tokens.colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      );
    }
    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: fill ?? (plain ? Colors.transparent : tokens.colors.surfaceAlt),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: plain || fill != null
              ? BorderSide.none
              : BorderSide(color: tokens.colors.line),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Center(child: content),
        ),
      ),
    );
  }
}
