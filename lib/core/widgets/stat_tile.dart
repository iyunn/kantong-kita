import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/widgets/amount_text.dart';
import 'package:material_ui/material_ui.dart';

/// Angka ringkasan + label 1 kata (pemasukan, pengeluaran, selisih).
/// Nominal berwarna sesuai [kind] karena ini ringkasan (STYLEGUIDE §2.3).
class StatTile extends StatelessWidget {
  const StatTile({
    required this.label,
    required this.amount,
    this.kind = AmountKind.neutral,
    this.icon,
    this.compact = false,
    super.key,
  });

  final String label;

  /// Satuan terkecil (D-05).
  final int amount;
  final AmountKind kind;
  final AppIcon? icon;

  /// Nominal ringkas (`Rp1,5jt`) untuk kotak yang sempit.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceAlt,
        borderRadius: BorderRadius.circular(tokens.shape.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                TokenIcon(icon!, size: 16, color: tokens.colors.textSecondary),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  style: textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AmountText(
              amount,
              kind: kind,
              compact: compact,
              colored: true,
            ),
          ),
        ],
      ),
    );
  }
}
