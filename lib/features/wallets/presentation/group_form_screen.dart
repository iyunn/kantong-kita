import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_color_picker.dart';
import 'package:kantong_kita/core/marker/marker_name_row.dart';
import 'package:kantong_kita/core/marker/marker_picker.dart';
import 'package:kantong_kita/core/widgets/app_button.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/features/more/more_feature.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';
import 'package:material_ui/material_ui.dart';

/// Form tambah / ubah grup — halaman penuh (Tahap 2c-3c, keputusan Fillian
/// 27 Des): penanda + nama (1:5), warna; hapus grup → kantongnya pindah ke
/// "Tanpa grup". [groupId] `null` = grup baru. Data dari
/// [walletOverviewProvider] (tanpa permintaan tambahan saat dibuka).
class GroupFormScreen extends ConsumerWidget {
  const GroupFormScreen({this.groupId, super.key});

  final String? groupId;

  static const nameKey = Key('groupForm.name');
  static const markerKey = Key('groupForm.marker');
  static const saveKey = Key('groupForm.save');
  static const deleteKey = Key('groupForm.delete');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overview = ref.watch(walletOverviewProvider);
    final id = groupId;
    final title = id == null ? l10n.groupNewTitle : l10n.groupEditTitle;

    // Form dibangun sekali dari data pertama; muat ulang di latar tidak
    // mengganti isian yang sedang diketik.
    final value = overview.value;
    if (value == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: overview.hasError
              ? EmptyState(
                  icon: AppIcon.warning,
                  message: l10n.errorLoadFailed,
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(walletOverviewProvider),
                )
              : const CircularProgressIndicator(),
        ),
      );
    }

    final groups = value.groups;
    WalletGroup? group;
    if (id != null) {
      group = groups.where((g) => g.id == id).firstOrNull;
      if (group == null) {
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Center(
            child: EmptyState(icon: AppIcon.empty, message: l10n.groupNotFound),
          ),
        );
      }
    }

    final nextSortOrder = groups.isEmpty
        ? 0
        : groups.map((g) => g.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    return _GroupForm(
      key: ValueKey(id ?? 'new'),
      title: title,
      group: group,
      walletCount: group == null ? 0 : value.walletCountIn(group.id),
      nextSortOrder: nextSortOrder,
    );
  }
}

class _GroupForm extends ConsumerStatefulWidget {
  const _GroupForm({
    required this.title,
    required this.group,
    required this.walletCount,
    required this.nextSortOrder,
    super.key,
  });

  final String title;
  final WalletGroup? group;
  final int walletCount;

  /// Urutan untuk grup baru (paling bawah).
  final int nextSortOrder;

  @override
  ConsumerState<_GroupForm> createState() => _GroupFormState();
}

class _GroupFormState extends ConsumerState<_GroupForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  Marker? _marker;
  ColorRole? _color;

  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final group = widget.group;
    _name = TextEditingController(text: group?.name ?? '');
    _marker = group?.marker;
    _color = markerColorFromToken(group?.colorToken);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Satu permintaan ke server dengan status "sedang memproses"; dialog tidak
  /// dibuka di dalamnya. `false` bila gagal (pesan sudah tampil).
  Future<bool> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      return true;
    } on RepositoryException catch (error) {
      if (mounted) {
        final l10n = context.l10n;
        setState(
          () => _error = error.failure == RepositoryFailure.network
              ? l10n.errorNetwork
              : l10n.errorSaveFailed,
        );
      }
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _done() {
    ref.invalidate(walletOverviewProvider);
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(MoreFeature.pockets.path);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final repository = ref.read(walletRepositoryProvider);
    final group = widget.group;
    final colorToken = markerColorToken(_color);
    final saved = await _run(() async {
      if (group == null) {
        await repository.createGroup(
          name: _name.text,
          marker: _marker,
          colorToken: colorToken,
          sortOrder: widget.nextSortOrder,
        );
      } else {
        await repository.updateGroup(
          group.copyWith(
            name: _name.text.trim(),
            marker: _marker,
            clearMarker: _marker == null,
            colorToken: colorToken,
            clearColor: colorToken == null,
          ),
        );
      }
    });
    if (saved) _done();
  }

  Future<void> _delete() async {
    final group = widget.group!;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.groupDeleteTitle),
        content: Text(l10n.groupDeleteBody(widget.walletCount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: context.tokens.colors.danger,
            ),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final repository = ref.read(walletRepositoryProvider);
    final deleted = await _run(() => repository.deleteGroup(group.id));
    if (deleted) _done();
  }

  Future<void> _pickMarker() async {
    final choice = await showMarkerPicker(
      context,
      current: _marker,
      color: _color,
    );
    if (choice != null && mounted) setState(() => _marker = choice.marker);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              MarkerNameRow(
                markerKey: GroupFormScreen.markerKey,
                marker: _marker,
                fallback: AppIcon.group,
                color: _color,
                onPickMarker: _busy ? null : _pickMarker,
                nameField: TextFormField(
                  key: GroupFormScreen.nameKey,
                  controller: _name,
                  enabled: !_busy,
                  textCapitalization: TextCapitalization.words,
                  inputFormatters: [LengthLimitingTextInputFormatter(40)],
                  decoration: InputDecoration(labelText: l10n.groupNameLabel),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.groupNameRequired
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(bottom: 8, left: 4),
                child: Text(l10n.markerColorLabel, style: textTheme.titleSmall),
              ),
              MarkerColorPicker(
                value: _color,
                onChanged: (role) {
                  if (!_busy) setState(() => _color = role);
                },
              ),
              if (_error case final error?) ...[
                const SizedBox(height: 12),
                Text(
                  error,
                  style: textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              AppButton(
                key: GroupFormScreen.saveKey,
                label: l10n.save,
                loading: _busy,
                onPressed: _save,
              ),
              if (widget.group != null) ...[
                const SizedBox(height: 32),
                Divider(color: tokens.colors.line),
                const SizedBox(height: 16),
                AppButton(
                  key: GroupFormScreen.deleteKey,
                  label: l10n.groupDelete,
                  variant: AppButtonVariant.danger,
                  onPressed: _busy ? null : _delete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
