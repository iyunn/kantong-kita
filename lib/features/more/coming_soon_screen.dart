import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/features/more/more_feature.dart';
import 'package:material_ui/material_ui.dart';

/// Halaman fitur Lainnya yang belum dibuat. Tombol kembali di app bar.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({required this.feature, super.key});

  final MoreFeature feature;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(feature.label(l10n))),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TokenIcon(
              feature.icon,
              size: 40,
              color: context.tokens.colors.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(l10n.comingSoon, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
