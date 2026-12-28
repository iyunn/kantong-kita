import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Pilih tanggal mulai periode bulan (1–28, Tahap 2d-2c-1). Hasil `null` =
/// ditutup tanpa memilih.
Future<int?> showMonthStartSheet(
  BuildContext context, {
  required int current,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _MonthStartSheet(current: current),
);

abstract final class MonthStartSheetKeys {
  static const sheet = Key('monthStart.sheet');
  static Key day(int day) => Key('monthStart.day.$day');
}

class _MonthStartSheet extends StatelessWidget {
  const _MonthStartSheet({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      key: MonthStartSheetKeys.sheet,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.settingsMonthStartSheetTitle, style: textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            l10n.settingsMonthStartInfo,
            style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 16),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (var day = 1; day <= 28; day++)
                    _DayButton(
                      day: day,
                      selected: day == current,
                      onTap: () => Navigator.of(context).pop(day),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        key: MonthStartSheetKeys.day(day),
        color: selected ? colors.accent : colors.surfaceAlt,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              '$day',
              style: TextStyle(
                color: selected ? colors.textOnAccent : colors.textPrimary,
                fontWeight: selected ? FontWeight.w600 : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
