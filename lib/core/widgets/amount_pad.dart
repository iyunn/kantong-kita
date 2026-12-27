import 'package:flutter/services.dart' show HapticFeedback;
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Keypad nominal (STYLEGUIDE §8, Tahap 2d-1): angka, `000`, tombol cepat
/// `rb`/`jt` (id) atau `K`/`M` (en), hapus (tahan = kosongkan), dan Simpan.
/// Nilai dikelola pemanggil lewat [value] (rupiah utuh) & [onChanged].
class AmountPad extends StatelessWidget {
  const AmountPad({
    required this.value,
    required this.onChanged,
    required this.onSave,
    required this.saveLabel,
    this.saving = false,
    super.key,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final VoidCallback? onSave;
  final String saveLabel;
  final bool saving;

  static Key digitKey(String digits) => Key('amountPad.$digits');
  static const backspaceKey = Key('amountPad.backspace');
  static const thousandKey = Key('amountPad.thousand');
  static const millionKey = Key('amountPad.million');
  static const saveKey = Key('amountPad.save');

  static const double _keyHeight = 52;
  static const double _gap = 8;

  void _set(int next) {
    if (next == value) return;
    // Getar ringan saat nilai berubah (diabaikan di web/perangkat tanpa getar).
    HapticFeedback.selectionClick().ignore();
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget digit(String d) => _PadKey(
      key: digitKey(d),
      label: d,
      onTap: () => _set(amountAppend(value, d)),
    );

    Widget row(List<Widget> keys) => Padding(
      padding: const EdgeInsets.only(top: _gap),
      child: SizedBox(
        height: _keyHeight,
        child: Row(
          children: [
            for (var i = 0; i < keys.length; i++) ...[
              if (i > 0) const SizedBox(width: _gap),
              keys[i],
            ],
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row([
            digit('7'),
            digit('8'),
            digit('9'),
            _PadKey(
              key: backspaceKey,
              semanticLabel: l10n.keypadBackspace,
              icon: AppIcon.back,
              onTap: () => _set(amountBackspace(value)),
              onLongPress: () => _set(0),
            ),
          ]),
          row([
            digit('4'),
            digit('5'),
            digit('6'),
            _PadKey(
              key: thousandKey,
              label: l10n.keypadThousand,
              muted: true,
              onTap: () => _set(amountMultiply(value, 1000)),
            ),
          ]),
          row([
            digit('1'),
            digit('2'),
            digit('3'),
            _PadKey(
              key: millionKey,
              label: l10n.keypadMillion,
              muted: true,
              onTap: () => _set(amountMultiply(value, 1000000)),
            ),
          ]),
          row([
            digit('000'),
            digit('0'),
            Expanded(
              flex: 2,
              child: FilledButton(
                key: saveKey,
                onPressed: saving ? null : onSave,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(_keyHeight),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      context.tokens.shape.radiusMd,
                    ),
                  ),
                ),
                child: saving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(saveLabel),
              ),
            ),
          ]),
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
    super.key,
  });

  final String? label;
  final AppIcon? icon;
  final String? semanticLabel;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Tombol cepat (rb/jt) memakai warna teks sekunder.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.shape.radiusMd);
    final color = muted
        ? tokens.colors.textSecondary
        : tokens.colors.textPrimary;
    return Expanded(
      child: Semantics(
        button: true,
        label: semanticLabel ?? label,
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          color: tokens.colors.surfaceAlt,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            onLongPress: onLongPress,
            child: Center(
              child: icon != null
                  ? TokenIcon(icon!, color: color)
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
