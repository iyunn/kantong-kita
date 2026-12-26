import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// Tampilan kosong: ikon + 3–5 kata + satu tombol opsional (STYLEGUIDE §6).
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    super.key,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'actionLabel & onAction diisi bersama',
       );

  final AppIcon icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppIcon? actionIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TokenIcon(icon, size: 40, color: colors.textSecondary),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            AppButton(
              label: actionLabel!,
              icon: actionIcon,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}
