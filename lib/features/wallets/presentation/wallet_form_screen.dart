import 'dart:async';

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
import 'package:kantong_kita/core/money/money_format.dart';
import 'package:kantong_kita/core/money/money_parse.dart';
import 'package:kantong_kita/core/money/rupiah_input_formatter.dart';
import 'package:kantong_kita/core/widgets/app_button.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/features/more/more_feature.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';
import 'package:kantong_kita/features/wallets/presentation/adjust_balance_sheet.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_kind_view.dart';
import 'package:material_ui/material_ui.dart';

/// Form tambah / ubah kantong — halaman penuh (Tahap 2c-3b-2, keputusan
/// Fillian 27 Des). [walletId] `null` = kantong baru. Data diambil dari
/// [walletOverviewProvider] yang sudah dimuat layar Kantong (tanpa permintaan
/// tambahan saat dibuka dari daftar).
class WalletFormScreen extends ConsumerWidget {
  const WalletFormScreen({this.walletId, super.key});

  final String? walletId;

  static const nameKey = Key('pocketForm.name');
  static const balanceKey = Key('pocketForm.balance');
  static const markerKey = Key('pocketForm.marker');
  static const includeKey = Key('pocketForm.include');
  static const saveKey = Key('pocketForm.save');
  static const archiveKey = Key('pocketForm.archive');
  static const deleteKey = Key('pocketForm.delete');
  static const kindKey = Key('pocketForm.kind');
  static const groupKey = Key('pocketForm.group');
  static const adjustKey = Key('pocketForm.adjust');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overview = ref.watch(walletOverviewProvider);
    final id = walletId;
    final title = id == null ? l10n.pocketNewTitle : l10n.pocketEditTitle;

    // Form dibangun sekali dari data pertama; muat ulang di latar (mis.
    // sesudah simpan) tidak mengganti isian yang sedang diketik.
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
    Wallet? wallet;
    if (id != null) {
      final all = [
        for (final section in value.sections) ...section.wallets,
        ...value.archived,
      ];
      wallet = all.where((w) => w.id == id).firstOrNull;
      if (wallet == null) {
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Center(
            child: EmptyState(
              icon: AppIcon.empty,
              message: l10n.pocketNotFound,
            ),
          ),
        );
      }
    }

    return _WalletForm(
      key: ValueKey(id ?? 'new'),
      title: title,
      wallet: wallet,
      groups: groups,
    );
  }
}

class _WalletForm extends ConsumerStatefulWidget {
  const _WalletForm({
    required this.title,
    required this.wallet,
    required this.groups,
    super.key,
  });

  final String title;
  final Wallet? wallet;
  final List<WalletGroup> groups;

  @override
  ConsumerState<_WalletForm> createState() => _WalletFormState();
}

/// Nilai dropdown "Masuk grup mana?" untuk Tanpa grup. `null` = belum
/// dipilih (kantong baru wajib menjawab — keputusan Fillian 27 Des).
const _ungrouped = '';

class _WalletFormState extends ConsumerState<_WalletForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _balance;
  late WalletKind _kind;
  String? _group;
  late bool _include;
  Marker? _marker;
  ColorRole? _color;

  bool _busy = false;
  String? _error;

  Wallet? get _wallet => widget.wallet;

  @override
  void initState() {
    super.initState();
    final wallet = _wallet;
    _name = TextEditingController(text: wallet?.name ?? '');
    _balance = TextEditingController(
      text: _amountText(wallet?.openingBalance.minor ?? 0),
    );
    _kind = wallet?.kind ?? WalletKind.cash;
    _group = wallet == null ? null : _knownGroup(wallet.groupId) ?? _ungrouped;
    _include = wallet?.includeInTotal ?? true;
    _marker = wallet?.marker;
    _color = markerColorFromToken(wallet?.colorToken);
  }

  /// Grup yang sudah tidak ada (dihapus di HP lain) dianggap Tanpa grup.
  String? _knownGroup(String? id) =>
      widget.groups.any((g) => g.id == id) ? id : null;

  /// Angka tersimpan → teks kolom (selalu positif, dengan titik ribuan).
  static String _amountText(int minor) {
    final units = minor.abs() ~/ idrMinorPerUnit;
    if (units == 0) return '';
    return const RupiahInputFormatter()
        .formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(text: '$units'),
        )
        .text;
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  /// Menjalankan satu permintaan ke server dengan status "sedang memproses".
  /// Dialog tidak pernah dibuka di dalamnya (spinner tombol Simpan tidak ikut
  /// berputar di belakang dialog). `false` bila gagal (pesan sudah tampil).
  Future<bool> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      return true;
    } on RepositoryException catch (error) {
      if (mounted) setState(() => _error = _messageFor(error, context.l10n));
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _adjust(Wallet wallet) => unawaited(
    showAdjustBalanceSheet(
      context,
      wallet: wallet,
      current:
          ref.read(walletOverviewProvider).value?.balanceOf(wallet) ??
          wallet.openingBalance,
    ),
  );

  void _done() {
    ref.invalidate(walletOverviewProvider);
    if (!mounted) return;
    // Dibuka langsung dari alamat (mis. refresh di web) → tidak ada halaman
    // sebelumnya; kembali ke daftar Kantong.
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(MoreFeature.pockets.path);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final group = _group;

    final input = WalletInput(
      name: _name.text,
      kind: _kind,
      groupId: group == null || group == _ungrouped ? null : group,
      openingBalance: openingBalanceFromInput(
        _kind,
        parseRupiahInput(_balance.text) ?? 0,
      ),
      marker: _marker,
      colorToken: markerColorToken(_color),
      includeInTotal: _include,
    );
    final repository = ref.read(walletRepositoryProvider);
    final wallet = _wallet;
    final saved = await _run(() async {
      if (wallet == null) {
        await repository.createWallet(input);
      } else {
        await repository.updateWallet(wallet.id, input);
      }
    });
    if (saved) _done();
  }

  Future<void> _toggleArchive() async {
    final wallet = _wallet!;
    final repository = ref.read(walletRepositoryProvider);
    final changed = await _run(
      () => repository.setArchived(wallet.id, archived: !wallet.archived),
    );
    if (changed) _done();
  }

  Future<void> _delete() async {
    final wallet = _wallet!;
    final repository = ref.read(walletRepositoryProvider);

    var used = false;
    final checked = await _run(() async {
      used = await repository.hasTransactions(wallet.id);
    });
    if (!checked || !mounted) return;
    if (used) {
      await _offerArchive(wallet);
      return;
    }
    if (!await _confirmDelete(wallet) || !mounted) return;

    var blocked = false;
    final deleted = await _run(() async {
      try {
        await repository.deleteWallet(wallet.id);
      } on RepositoryException catch (error) {
        // Guard database (D-43): transaksi dicatat dari HP lain sesudah dicek.
        if (error.failure != RepositoryFailure.invalid) rethrow;
        blocked = true;
      }
    });
    if (!deleted) return;
    if (blocked) {
      await _offerArchive(wallet);
      return;
    }
    _done();
  }

  Future<bool> _confirmDelete(Wallet wallet) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.pocketDeleteTitle),
        content: Text(l10n.pocketDeleteBody(wallet.name)),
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
    return confirmed ?? false;
  }

  /// Kantong bertransaksi tidak dihapus (keputusan Fillian 27 Des): tawarkan
  /// arsip. Kantong yang sudah diarsipkan cukup diberi tahu.
  Future<void> _offerArchive(Wallet wallet) async {
    if (!mounted) return;
    final l10n = context.l10n;
    final archive = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.pocketHasTransactionsTitle),
        content: Text(l10n.pocketHasTransactionsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          if (!wallet.archived)
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.archiveAction),
            ),
        ],
      ),
    );
    if (archive != true || !mounted) return;
    final repository = ref.read(walletRepositoryProvider);
    final archived = await _run(
      () => repository.setArchived(wallet.id, archived: true),
    );
    if (archived) _done();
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
    final wallet = _wallet;
    final isCredit = _kind == WalletKind.credit;

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              MarkerNameRow(
                markerKey: WalletFormScreen.markerKey,
                marker: _marker,
                fallback: walletKindIcon(_kind),
                color: _color,
                onPickMarker: _busy ? null : _pickMarker,
                nameField: TextFormField(
                  key: WalletFormScreen.nameKey,
                  controller: _name,
                  enabled: !_busy,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  inputFormatters: [LengthLimitingTextInputFormatter(40)],
                  decoration: InputDecoration(labelText: l10n.walletNameLabel),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.walletNameRequired
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<WalletKind>(
                key: WalletFormScreen.kindKey,
                initialValue: _kind,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.pocketKindLabel),
                items: [
                  for (final kind in WalletKind.values)
                    DropdownMenuItem(
                      value: kind,
                      child: Row(
                        children: [
                          TokenIcon(walletKindIcon(kind), size: 20),
                          const SizedBox(width: 12),
                          Text(walletKindLabel(kind, l10n)),
                        ],
                      ),
                    ),
                ],
                onChanged: _busy
                    ? null
                    : (kind) {
                        if (kind != null) setState(() => _kind = kind);
                      },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                key: WalletFormScreen.groupKey,
                initialValue: _group,
                // Pesan "Pilih grup dulu" hilang begitu grup dipilih.
                autovalidateMode: AutovalidateMode.onUserInteraction,
                isExpanded: true,
                hint: Text(l10n.pocketGroupHint),
                decoration: InputDecoration(
                  labelText: l10n.pocketGroupQuestion,
                ),
                items: [
                  for (final group in widget.groups)
                    DropdownMenuItem(
                      value: group.id,
                      child: Text(group.name, overflow: TextOverflow.ellipsis),
                    ),
                  DropdownMenuItem(
                    value: _ungrouped,
                    child: Text(l10n.ungroupedLabel),
                  ),
                ],
                validator: (value) =>
                    value == null ? l10n.pocketGroupRequired : null,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _group = value),
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: WalletFormScreen.balanceKey,
                controller: _balance,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                inputFormatters: const [RupiahInputFormatter()],
                decoration: InputDecoration(
                  labelText: isCredit
                      ? l10n.creditOpeningLabel
                      : l10n.openingBalanceLabel,
                  helperText: isCredit ? l10n.creditOpeningHelper : null,
                  prefixText: isCredit ? '\u2212Rp ' : 'Rp ',
                  hintText: '0',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty || text == '0') return null;
                  return parseRupiahInput(text) == null
                      ? l10n.amountInvalid
                      : null;
                },
              ),
              // Saldo di rekening asli berbeda → catat selisihnya sebagai
              // penyesuaian (D-46), bukan mengubah saldo awal.
              if (widget.wallet case final wallet?)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: WalletFormScreen.adjustKey,
                    onPressed: _busy ? null : () => _adjust(wallet),
                    icon: const TokenIcon(AppIcon.adjustment, size: 18),
                    label: Text(l10n.walletAdjustAction),
                  ),
                ),
              const SizedBox(height: 20),
              _Label(l10n.markerColorLabel),
              MarkerColorPicker(
                value: _color,
                onChanged: (role) {
                  if (!_busy) setState(() => _color = role);
                },
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                key: WalletFormScreen.includeKey,
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.includeInTotalLabel),
                subtitle: Text(l10n.includeInTotalHelper),
                value: _include,
                onChanged: _busy
                    ? null
                    : (value) => setState(() => _include = value),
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
                key: WalletFormScreen.saveKey,
                label: l10n.save,
                loading: _busy,
                onPressed: _save,
              ),
              if (wallet != null) ...[
                const SizedBox(height: 32),
                Divider(color: tokens.colors.line),
                const SizedBox(height: 16),
                AppButton(
                  key: WalletFormScreen.archiveKey,
                  label: wallet.archived
                      ? l10n.unarchiveAction
                      : l10n.archiveAction,
                  variant: AppButtonVariant.secondary,
                  onPressed: _busy ? null : _toggleArchive,
                ),
                const SizedBox(height: 8),
                AppButton(
                  key: WalletFormScreen.deleteKey,
                  label: l10n.pocketDelete,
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

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

String _messageFor(RepositoryException error, AppLocalizations l10n) =>
    error.failure == RepositoryFailure.network
    ? l10n.errorNetwork
    : l10n.errorSaveFailed;
