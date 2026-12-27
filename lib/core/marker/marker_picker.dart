import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/catalog_icons.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_labels.dart';
import 'package:kantong_kita/core/widgets/app_button.dart';
import 'package:material_ui/material_ui.dart';

/// Hasil pemilih penanda. `marker == null` = penanda dikosongkan.
typedef MarkerChoice = ({Marker? marker});

/// Lembar bawah pemilih penanda (keputusan Fillian 27 Des): kotak emoji dari
/// keyboard HP di atas, katalog ikon per bagian di bawah. Mengembalikan
/// `null` bila ditutup tanpa memilih.
Future<MarkerChoice?> showMarkerPicker(
  BuildContext context, {
  Marker? current,
  ColorRole? color,
}) => showModalBottomSheet<MarkerChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => MarkerPickerSheet(current: current, color: color),
);

class MarkerPickerSheet extends StatefulWidget {
  const MarkerPickerSheet({this.current, this.color, super.key});

  final Marker? current;

  /// Warna kantong/grup — ikon katalog ditampilkan dengan warna ini.
  final ColorRole? color;

  static const emojiFieldKey = ValueKey('marker.emoji');
  static const useEmojiKey = ValueKey('marker.useEmoji');
  static const removeKey = ValueKey('marker.remove');
  static ValueKey<String> iconKey(CatalogIcon icon) =>
      ValueKey('marker.icon.${icon.name}');

  @override
  State<MarkerPickerSheet> createState() => _MarkerPickerSheetState();
}

class _MarkerPickerSheetState extends State<MarkerPickerSheet> {
  late final TextEditingController _emoji;
  bool _emojiInvalid = false;

  @override
  void initState() {
    super.initState();
    final current = widget.current;
    _emoji = TextEditingController(
      text: current is EmojiMarker ? current.emoji : '',
    );
  }

  @override
  void dispose() {
    _emoji.dispose();
    super.dispose();
  }

  void _useEmoji() {
    final marker = EmojiMarker.tryCreate(_emoji.text);
    if (marker == null) {
      setState(() => _emojiInvalid = true);
      return;
    }
    Navigator.of(context).pop<MarkerChoice>((marker: marker));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final current = widget.current;
    final selectedName = current is IconMarker ? current.name : null;
    final iconColor = markerForeground(tokens.colors, widget.color);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: CustomScrollView(
          shrinkWrap: true,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              sliver: SliverList.list(
                children: [
                  Text(l10n.markerTitle, style: textTheme.titleLarge),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          key: MarkerPickerSheet.emojiFieldKey,
                          controller: _emoji,
                          textInputAction: TextInputAction.done,
                          onChanged: (_) {
                            if (_emojiInvalid) {
                              setState(() => _emojiInvalid = false);
                            }
                          },
                          onSubmitted: (_) => _useEmoji(),
                          decoration: InputDecoration(
                            labelText: l10n.markerEmojiLabel,
                            hintText: l10n.markerEmojiHint,
                            errorText: _emojiInvalid
                                ? l10n.markerEmojiInvalid
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: TextButton(
                          key: MarkerPickerSheet.useEmojiKey,
                          onPressed: _useEmoji,
                          child: Text(l10n.markerUseEmoji),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.markerIconsLabel, style: textTheme.titleMedium),
                ],
              ),
            ),
            for (final section in CatalogSection.values) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    catalogSectionLabel(section, l10n),
                    style: textTheme.labelLarge?.copyWith(
                      color: tokens.colors.textSecondary,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid.count(
                  crossAxisCount: 6,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  children: [
                    for (final icon in CatalogIcon.inSection(section))
                      _IconCell(
                        icon: icon,
                        color: iconColor,
                        selected: icon.name == selectedName,
                        onTap: () => Navigator.of(context)
                            .pop<MarkerChoice>((marker: IconMarker(icon.name))),
                      ),
                  ],
                ),
              ),
            ],
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              sliver: SliverToBoxAdapter(
                child: current == null
                    ? const SizedBox.shrink()
                    : AppButton(
                        key: MarkerPickerSheet.removeKey,
                        label: l10n.markerRemove,
                        variant: AppButtonVariant.ghost,
                        onPressed: () =>
                            Navigator.of(context)
                                .pop<MarkerChoice>(const (marker: null)),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconCell extends StatelessWidget {
  const _IconCell({
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final CatalogIcon icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.shape.radiusSm);
    return Semantics(
      key: MarkerPickerSheet.iconKey(icon),
      button: true,
      selected: selected,
      label: catalogIconLabel(icon, context.l10n),
      // Isi dibuang dari pohon aksesibilitas, jadi aksi ketuk diberikan di sini.
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: tokens.colors.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? BorderSide(color: tokens.colors.accent, width: 2)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Center(child: CatalogIconView(icon, size: 24, color: color)),
        ),
      ),
    );
  }
}
