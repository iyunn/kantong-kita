import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Menerapkan token `textScale` di atas skala teks sistem (STYLEGUIDE §4).
///
/// Bila token = 1, skala sistem dipakai apa adanya. Selain itu skala sistem
/// dijadikan linear lalu dikalikan token.
class TokenTextScale extends StatelessWidget {
  const TokenTextScale({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final factor = context.tokens.typography.textScale;
    if (factor == 1) return child;
    final media = MediaQuery.of(context);
    final system = media.textScaler.scale(14) / 14;
    return MediaQuery(
      data: media.copyWith(textScaler: TextScaler.linear(system * factor)),
      child: child,
    );
  }
}
