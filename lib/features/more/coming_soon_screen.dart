import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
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
        child: EmptyState(icon: feature.icon, message: l10n.comingSoon),
      ),
    );
  }
}
