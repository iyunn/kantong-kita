import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Sheet dari tombol ＋. Sementara "Segera hadir" sampai form transaksi
/// (AmountPad) dibuat di Tahap 2d.
Future<void> showAddSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  builder: (_) => const AddSheet(),
);

class AddSheet extends StatelessWidget {
  const AddSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TokenIcon(
              AppIcon.add,
              size: 32,
              color: context.tokens.colors.accent,
            ),
            const SizedBox(height: 12),
            Text(l10n.addSheetTitle, style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(l10n.comingSoon, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
