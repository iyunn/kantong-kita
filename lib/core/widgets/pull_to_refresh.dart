import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/platform/reload_app.dart';
import 'package:material_ui/material_ui.dart';

/// Tarik ke bawah untuk memuat ulang (permintaan Fillian 27 Des).
///
/// Default [onRefresh] = muat ulang app (versi web terbaru ikut terambil).
/// Halaman yang sudah punya data nanti memberi [onRefresh] sendiri (ambil
/// ulang data). [child] boleh bukan scrollable: dibungkus agar selalu bisa
/// ditarik walau isinya pendek.
class PullToRefresh extends StatelessWidget {
  const PullToRefresh({required this.child, this.onRefresh, super.key});

  final Widget child;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    return RefreshIndicator(
      color: colors.accent,
      backgroundColor: colors.surfaceRaised,
      onRefresh: onRefresh ?? reloadApp,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: child,
          ),
        ),
      ),
    );
  }
}
