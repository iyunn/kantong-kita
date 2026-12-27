import 'package:flutter/services.dart' show HapticFeedback;
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Keypad nominal (revisi Fillian 27 Des, mockup):
///
/// ```
/// [1] [2] [3] [⌫]
/// [4] [5] [6] [🧮]
/// [7] [8] [9] [ > ]   > = kolom berikutnya; ✓ = Simpan (tinggi 2 baris)
/// [ 000 ] [0] [ > ]
/// ```
///
/// 🧮 membuka baris operator `+ − × ÷ =` di atas keypad. Tahan ⌫ =
/// kosongkan. Nilai dikelola pemanggil lewat [value] & [onChanged]. Tombol
/// besar memanggil [onSubmit]; ikonnya ✓ bila [submitIsFinal].
class AmountPad extends StatefulWidget {
  const AmountPad({
    required this.value,
    required this.onChanged,
    required this.onSubmit,
    this.submitIsFinal = false,
    this.saving = false,
    super.key,
  });

  final CalcExpression value;
  final ValueChanged<CalcExpression> onChanged;

  /// Tombol besar: pindah ke kolom berikutnya, atau simpan bila
  /// [submitIsFinal].
  final VoidCallback? onSubmit;
  final bool submitIsFinal;
  final bool saving;

  static Key digitKey(String digits) => Key('amountPad.$digits');
  static Key operatorKey(CalcOp op) => Key('amountPad.op.${op.name}');
  static const backspaceKey = Key('amountPad.backspace');
  static const calculatorKey = Key('amountPad.calculator');
  static const equalsKey = Key('amountPad.equals');
  static const submitKey = Key('amountPad.submit');

  @override
  State<AmountPad> createState() => _AmountPadState();
}

class _AmountPadState extends State<AmountPad> {
  static const double _keyHeight = 48;
  static const double _gap = 8;

  bool _calculator = false;

  void _set(CalcExpression next) {
    if (next == widget.value) return;
    // Getar ringan saat nilai berubah (diabaikan di web/perangkat tanpa getar).
    HapticFeedback.selectionClick().ignore();
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final value = widget.value;

    Widget digit(String d, {int flex = 1}) => _PadKey(
      key: AmountPad.digitKey(d),
      flex: flex,
      label: d,
      onTap: () => _set(value.appendDigits(d)),
    );

    Widget row(List<Widget> keys) => SizedBox(
      height: _keyHeight,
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
      padding: const EdgeInsets.fromLTRB(12, _gap, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_calculator) ...[
            row([
              for (final op in CalcOp.values)
                _PadKey(
                  key: AmountPad.operatorKey(op),
                  label: op.symbol,
                  muted: true,
                  onTap: () => _set(value.withOperator(op)),
                ),
              _PadKey(
                key: AmountPad.equalsKey,
                label: '=',
                muted: true,
                onTap: () => _set(value.equals()),
              ),
            ]),
            gap,
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    row([digit('1'), digit('2'), digit('3')]),
                    gap,
                    row([digit('4'), digit('5'), digit('6')]),
                    gap,
                    row([digit('7'), digit('8'), digit('9')]),
                    gap,
                    row([digit('000', flex: 2), digit('0')]),
                  ],
                ),
              ),
              const SizedBox(width: _gap),
              Expanded(
                child: Column(
                  children: [
                    row([
                      _PadKey(
                        key: AmountPad.backspaceKey,
                        semanticLabel: l10n.keypadBackspace,
                        icon: AppIcon.back,
                        onTap: () => _set(value.backspace()),
                        onLongPress: () => _set(const CalcExpression.empty()),
                      ),
                    ]),
                    gap,
                    row([
                      _PadKey(
                        key: AmountPad.calculatorKey,
                        semanticLabel: l10n.keypadCalculator,
                        icon: AppIcon.calculator,
                        selected: _calculator,
                        onTap: () => setState(() => _calculator = !_calculator),
                      ),
                    ]),
                    gap,
                    SizedBox(
                      height: _keyHeight * 2 + _gap,
                      width: double.infinity,
                      child: Semantics(
                        button: true,
                        label: widget.submitIsFinal
                            ? l10n.save
                            : l10n.transactionNext,
                        onTap: widget.saving ? null : widget.onSubmit,
                        excludeSemantics: true,
                        child: FilledButton(
                          key: AmountPad.submitKey,
                          onPressed: widget.saving ? null : widget.onSubmit,
                          style: FilledButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                tokens.shape.radiusMd,
                              ),
                            ),
                          ),
                          child: widget.saving
                              ? const SizedBox.square(
                                  dimension: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : TokenIcon(
                                  widget.submitIsFinal
                                      ? AppIcon.check
                                      : AppIcon.chevronRight,
                                  size: 28,
                                  color: tokens.colors.textOnAccent,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
    this.muted = false,
    this.selected = false,
    this.flex = 1,
    super.key,
  });

  final String? label;
  final AppIcon? icon;
  final String? semanticLabel;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Tombol operator memakai warna teks sekunder.
  final bool muted;

  /// Tombol 🧮 saat mode kalkulator terbuka.
  final bool selected;
  final int flex;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.shape.radiusMd);
    final color = selected
        ? tokens.colors.accent
        : muted
        ? tokens.colors.textSecondary
        : tokens.colors.textPrimary;
    final icon = this.icon;
    return Expanded(
      flex: flex,
      child: Semantics(
        button: true,
        selected: selected,
        label: semanticLabel ?? label,
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          // Keypad duduk di area input abu-abu (surfaceAlt).
          color: tokens.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: selected
                ? BorderSide(color: tokens.colors.accent, width: 2)
                : BorderSide(color: tokens.colors.line),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            onLongPress: onLongPress,
            child: Center(
              child: icon != null
                  ? TokenIcon(icon, color: color)
                  : Text(
                      label ?? '',
                      style: textTheme.titleLarge?.copyWith(color: color),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
