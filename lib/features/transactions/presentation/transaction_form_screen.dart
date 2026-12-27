import 'dart:async';

import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_colors.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/money/money_format.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/core/widgets/amount_pad.dart';
import 'package:kantong_kita/core/widgets/amount_text.dart';
import 'package:kantong_kita/core/widgets/empty_state.dart';
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/domain/category_tree.dart';
import 'package:kantong_kita/features/onboarding/domain/default_catalog.dart';
import 'package:kantong_kita/features/transactions/application/transaction_providers.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_overview.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_kind_view.dart';
import 'package:material_ui/material_ui.dart';

/// Tipe yang bisa dicatat di form ini. Penyesuaian saldo pindah ke halaman
/// per kantong (keputusan Fillian 27 Des — dibuat bersama statistik kantong).
const formTransactionTypes = [
  TransactionType.expense,
  TransactionType.income,
  TransactionType.transfer,
];

/// Yang sedang diisi keypad: nominal, atau biaya admin (transfer).
enum _PadTarget { amount, fee }

/// Catat transaksi (Tahap 2d-1f, tata letak referensi Fillian 27 Des) —
/// dibuka dari ＋.
///
/// Atas: ← dan KELUAR | MASUK | TRANSFER. Tengah: kartu kategori 3 kolom
/// (induk bersub → kartu sub + kembali; sub wajib) — transfer: kartu "Ke
/// kantong". Lalu Nominal + Catatan, dan keypad (`+ −`, ⌫, ⚡ simpan & catat
/// lagi, ✓ simpan) dengan kolom kanan: Tanggal (sheet baris mingguan +
/// kalender), Kantong (sheet kartu kantong; kantong terakhir diingat),
/// Biaya admin (transfer), Tag (segera hadir).
class TransactionFormScreen extends ConsumerWidget {
  const TransactionFormScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overview = ref.watch(walletOverviewProvider);
    final categories = ref.watch(categoriesProvider);

    final wallets = overview.value;
    final all = categories.value;
    if (wallets == null || all == null) {
      final failed = overview.hasError || categories.hasError;
      return Scaffold(
        appBar: AppBar(title: Text(l10n.addSheetTitle)),
        body: Center(
          child: failed
              ? EmptyState(
                  icon: AppIcon.warning,
                  message: l10n.errorLoadFailed,
                  actionLabel: l10n.retry,
                  onAction: () {
                    ref
                      ..invalidate(walletOverviewProvider)
                      ..invalidate(categoriesProvider);
                  },
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    return _TransactionForm(overview: wallets, categories: all);
  }
}

class _TransactionForm extends ConsumerStatefulWidget {
  const _TransactionForm({required this.overview, required this.categories});

  final WalletOverview overview;
  final List<Category> categories;

  @override
  ConsumerState<_TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<_TransactionForm> {
  TransactionType _type = TransactionType.expense;
  _PadTarget _target = _PadTarget.amount;
  CalcExpression _amount = const CalcExpression.empty();
  CalcExpression _fee = const CalcExpression.empty();
  String? _walletId;
  String? _toWalletId;

  /// Kategori terpilih: induk tanpa sub, atau sub (induk bersub tidak bisa
  /// dipakai langsung — keputusan Fillian 27 Des).
  String? _categoryId;

  /// Induk yang sedang dibuka (menampilkan kartu sub-nya).
  String? _browseParentId;
  CalendarDate _date = CalendarDate.today();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();
  bool _noteFocused = false;

  bool _busy = false;
  String? _error;

  /// Pesan "Tersimpan" sesudah ⚡ input cepat — tampil di atas Nominal (bukan
  /// SnackBar, yang menutupi keypad), hilang begitu ada isian baru.
  String? _notice;

  @override
  void initState() {
    super.initState();
    // Fokus di Catatan: garis aksen pindah dari Nominal.
    _noteFocus.addListener(() {
      if (_noteFocus.hasFocus != _noteFocused) {
        setState(() => _noteFocused = _noteFocus.hasFocus);
      }
    });
    unawaited(_restoreLastWallet());
    // "Tersimpan" dari catatan sebelumnya jangan menutupi keypad.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    });
  }

  /// Kantong terakhir dipakai → terpilih otomatis (bila masih ada).
  Future<void> _restoreLastWallet() async {
    final id = await ref.read(lastWalletStoreProvider).read();
    if (!mounted || _walletId != null || _walletById(id) == null) return;
    setState(() => _walletId = id);
  }

  @override
  void dispose() {
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  /// Kantong aktif, urut tampil layar Kantong.
  List<Wallet> get _wallets => [
    for (final section in widget.overview.sections) ...section.wallets,
  ];

  Wallet? _walletById(String? id) =>
      _wallets.where((w) => w.id == id).firstOrNull;

  Category? _categoryById(String? id) =>
      widget.categories.where((c) => c.id == id).firstOrNull;

  bool get _isTransfer => _type == TransactionType.transfer;

  /// Masalah pertama yang menghalangi simpan; `null` = siap.
  String? _problem(AppLocalizations l10n) {
    final units = _amount.evaluate();
    if (units == null || units < 0) return l10n.transactionAmountInvalid;
    if (units == 0) return l10n.transactionAmountRequired;
    if (!_isTransfer && _categoryById(_categoryId) == null) {
      return l10n.transactionCategoryRequired;
    }
    if (_walletById(_walletId) == null) return l10n.transactionWalletRequired;
    if (_isTransfer) {
      if (_toWalletId == null) return l10n.transactionToWalletRequired;
      if (_toWalletId == _walletId) return l10n.transactionSameWallet;
      final fee = _fee.evaluate();
      if (fee == null || fee < 0) return l10n.amountInvalid;
    }
    return null;
  }

  void _setType(TransactionType type) {
    if (_busy || type == _type) return;
    setState(() {
      if (_type.categoryKind != type.categoryKind) {
        _categoryId = null;
        _browseParentId = null;
      }
      _type = type;
      _target = _PadTarget.amount;
      _error = null;
      _notice = null;
    });
  }

  /// [keepOpen] = ⚡ input cepat: sesudah tersimpan, nominal, kategori,
  /// biaya & catatan dikosongkan; tipe, tanggal & kantong tetap.
  Future<void> _save({bool keepOpen = false}) async {
    if (_busy) return;
    final l10n = context.l10n;
    final problem = _problem(l10n);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final input = TransactionInput(
      type: _type,
      amount: Money.units(_amount.evaluate()!),
      walletId: _walletId!,
      toWalletId: _isTransfer ? _toWalletId : null,
      fee: _isTransfer ? Money.units(_fee.evaluate()!) : Money.zero,
      categoryId: _isTransfer ? null : _categoryId,
      occurredOn: _date,
      occurredAt: occurredAtFor(_date),
      note: _note.text,
    );

    _noteFocus.unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await ref.read(transactionRepositoryProvider).createTransaction(input);
    } on RepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.failure == RepositoryFailure.network
              ? l10n.errorNetwork
              : l10n.errorSaveFailed;
        });
      }
      return;
    }
    if (!mounted) return;
    unawaited(ref.read(lastWalletStoreProvider).write(input.walletId));
    // Saldo kantong berubah → muat ulang (dihitung database, D-15).
    ref.invalidate(walletOverviewProvider);
    if (keepOpen) {
      setState(() {
        _busy = false;
        _notice = l10n.transactionSaved;
        _amount = const CalcExpression.empty();
        _fee = const CalcExpression.empty();
        _target = _PadTarget.amount;
        _categoryId = null;
        _browseParentId = null;
        _note.clear();
      });
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.transactionSaved)));
    _close();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _pickFromCalendar() async {
    final today = CalendarDate.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_date.year, _date.month, _date.day),
      firstDate: DateTime(today.year - 10),
      // Tanggal depan belum terjadi → tidak bisa dicatat.
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (picked != null && mounted) {
      setState(() => _date = CalendarDate.fromDateTime(picked));
    }
  }

  /// Sheet tanggal: baris mingguan SEN…MIN + ikon kalender.
  Future<void> _pickDate() async {
    if (_busy) return;
    var openCalendar = false;
    final picked = await showModalBottomSheet<CalendarDate>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: _WeekStrip(
            selected: _date,
            onSelected: (date) => Navigator.of(sheetContext).pop(date),
            onPickCalendar: () {
              openCalendar = true;
              Navigator.of(sheetContext).pop();
            },
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (picked != null) {
      setState(() => _date = picked);
    } else if (openCalendar) {
      await _pickFromCalendar();
    }
  }

  /// Sheet kartu kantong (asal / satu-satunya kantong).
  Future<void> _pickWallet() async {
    if (_busy) return;
    final l10n = context.l10n;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  _isTransfer
                      ? l10n.transactionFromLabel
                      : l10n.transactionPickWalletHint,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              Flexible(
                child: _TileGrid(
                  shrinkWrap: true,
                  children: [
                    for (final wallet in _wallets)
                      _walletTile(
                        wallet,
                        prefix: 'from',
                        selected: wallet.id == _walletId,
                        onTap: () => Navigator.of(sheetContext).pop(wallet.id),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _walletId = picked;
      if (_toWalletId == picked) _toWalletId = null;
      _error = null;
      _notice = null;
    });
  }

  void _manageCategories() => context.push(AppRoutes.categoriesManage).ignore();

  void _tapCategory(Category category, bool hasChildren) {
    setState(() {
      if (hasChildren) {
        _browseParentId = category.id;
      } else {
        _categoryId = category.id;
        _error = null;
        _notice = null;
      }
    });
  }

  void _showTagSoon() {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.comingSoon)));
  }

  Widget _walletTile(
    Wallet wallet, {
    required String prefix,
    required bool selected,
    required VoidCallback? onTap,
    bool enabled = true,
  }) => _Tile(
    key: TransactionFormKeys.walletKey(prefix, wallet.id),
    marker: wallet.marker,
    fallback: walletKindIcon(wallet.kind),
    color: markerColorFromToken(wallet.colorToken),
    label: wallet.name,
    selected: selected,
    enabled: enabled,
    onTap: onTap,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final wallets = _wallets;
    // Layar pendek → tombol keypad lebih rendah.
    final keyHeight = MediaQuery.sizeOf(context).height < 700 ? 48.0 : 56.0;
    // Keyboard HP terbuka (mengetik catatan) → keypad disembunyikan.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      body: SafeArea(
        child: wallets.isEmpty
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BackButton(onPressed: _close),
                  Expanded(
                    child: Center(
                      child: EmptyState(
                        icon: AppIcon.wallet,
                        message: l10n.transactionNoWallets,
                        actionLabel: l10n.pocketAdd,
                        onAction: () => context.push(AppRoutes.pocketNew),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
                    child: Row(
                      children: [
                        _BackButton(onPressed: _close),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _TypeSelector(
                            selected: _type,
                            onSelected: _busy ? null : _setType,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: _picker(l10n)),
                  if (_error case final error?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Text(
                        error,
                        key: TransactionFormKeys.error,
                        style: textTheme.bodyMedium?.copyWith(
                          color: tokens.colors.danger,
                        ),
                      ),
                    )
                  else if (_notice case final notice?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                      child: Row(
                        children: [
                          TokenIcon(
                            AppIcon.check,
                            size: 18,
                            color: tokens.colors.success,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            notice,
                            key: TransactionFormKeys.notice,
                            style: textTheme.bodyMedium?.copyWith(
                              color: tokens.colors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: _amountAndNote(l10n),
                  ),
                  if (!keyboardOpen)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      child: SizedBox(
                        height: AmountPad.heightFor(keyHeight),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 7,
                              child: AmountPad(
                                value: _target == _PadTarget.fee
                                    ? _fee
                                    : _amount,
                                keyHeight: keyHeight,
                                onChanged: (expression) {
                                  if (_busy) return;
                                  setState(() {
                                    if (_target == _PadTarget.fee) {
                                      _fee = expression;
                                    } else {
                                      _amount = expression;
                                    }
                                    _error = null;
                                    _notice = null;
                                  });
                                },
                                onSave: () => _save().ignore(),
                                onQuickSave: () =>
                                    _save(keepOpen: true).ignore(),
                                saving: _busy,
                                saveColor: _typeColor(tokens.colors, _type),
                              ),
                            ),
                            const SizedBox(width: AmountPad.gap),
                            Expanded(flex: 4, child: _sideChips(l10n)),
                          ],
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 12),
                ],
              ),
      ),
    );
  }

  /// Kartu kategori (atau kartu "Ke kantong" untuk transfer).
  Widget _picker(AppLocalizations l10n) {
    if (_isTransfer) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(title: l10n.transactionToLabel),
          Expanded(
            child: _TileGrid(
              children: [
                for (final wallet in _wallets)
                  _walletTile(
                    wallet,
                    prefix: 'to',
                    selected: wallet.id == _toWalletId,
                    enabled: wallet.id != _walletId,
                    onTap: _busy || wallet.id == _walletId
                        ? null
                        : () => setState(() {
                            _toWalletId = wallet.id;
                            _error = null;
                            _notice = null;
                          }),
                  ),
              ],
            ),
          ),
        ],
      );
    }

    final tree = CategoryTree.build(widget.categories, _type.categoryKind!);
    final branch = tree.branches
        .where((b) => b.category.id == _browseParentId)
        .firstOrNull;
    final manage = _Tile(
      key: TransactionFormKeys.manageCategories,
      icon: AppIcon.edit,
      label: l10n.transactionManageCategories,
      selected: false,
      onTap: _manageCategories,
    );

    Widget tile(Category category, {required Key key, bool parent = false}) =>
        _Tile(
          key: key,
          marker: category.marker,
          fallback: AppIcon.category,
          color: markerColorFromToken(category.colorToken),
          label: categoryDisplayName(category, l10n),
          selected:
              category.id == _categoryId ||
              (parent && _categoryById(_categoryId)?.parentId == category.id),
          onTap: _busy ? null : () => _tapCategory(category, parent),
        );

    if (branch != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            title: categoryDisplayName(branch.category, l10n),
            leading: IconButton(
              key: TransactionFormKeys.categoryBack,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => setState(() => _browseParentId = null),
              icon: const TokenIcon(AppIcon.back, size: 20),
            ),
          ),
          Expanded(
            child: _TileGrid(
              children: [
                for (final child in branch.children)
                  tile(child, key: TransactionFormKeys.subKey(child.id)),
                manage,
              ],
            ),
          ),
        ],
      );
    }

    if (tree.branches.isEmpty) {
      return Center(
        child: TextButton(
          onPressed: () =>
              context.push(AppRoutes.categoryNewOf(_type.categoryKind!.name)),
          child: Text(l10n.categoryAdd),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: _TileGrid(
        children: [
          for (final b in tree.branches)
            tile(
              b.category,
              key: TransactionFormKeys.categoryKey(b.category.id),
              parent: b.children.isNotEmpty,
            ),
          manage,
        ],
      ),
    );
  }

  /// Nominal (rata kanan, hitungan di atasnya) + Catatan.
  Widget _amountAndNote(AppLocalizations l10n) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final units = _amount.evaluate();
    final valid = units != null && units >= 0;
    final value = units != null && units >= 0 ? units : 0;
    final empty = _amount == const CalcExpression.empty();
    final active = _target == _PadTarget.amount && !_noteFocused;
    final radius = BorderRadius.circular(tokens.shape.radiusMd);

    final amountBox = GestureDetector(
      key: TransactionFormKeys.amountBox,
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _noteFocus.unfocus();
        setState(() => _target = _PadTarget.amount);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: tokens.colors.surfaceAlt,
          borderRadius: radius,
          border: Border.all(
            color: active ? tokens.colors.accent : tokens.colors.line,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (_amount.hasOperators)
              Text(
                _amount.display(),
                key: TransactionFormKeys.expression,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: tokens.colors.textSecondary,
                ),
              ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: empty
                  ? Text(
                      l10n.transactionAmountLabel,
                      style: textTheme.headlineSmall?.copyWith(
                        color: tokens.colors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : AmountText(
                      Money.units(value).minor,
                      key: TransactionFormKeys.amount,
                      kind: value == 0 || !valid
                          ? AmountKind.neutral
                          : switch (_type) {
                              TransactionType.income => AmountKind.income,
                              TransactionType.transfer => AmountKind.transfer,
                              _ => AmountKind.expense,
                            },
                      colored: value != 0 && valid,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );

    final noteField = SizedBox(
      height: 60,
      child: TextField(
        key: TransactionFormKeys.note,
        controller: _note,
        focusNode: _noteFocus,
        enabled: !_busy,
        textCapitalization: TextCapitalization.sentences,
        // Tombol kirim di keyboard = Simpan (keputusan Fillian 27 Des).
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save().ignore(),
        inputFormatters: [LengthLimitingTextInputFormatter(500)],
        style: textTheme.bodyLarge,
        textAlignVertical: TextAlignVertical.center,
        expands: true,
        maxLines: null,
        // Satu baris: tombol kirim = Simpan, bukan baris baru.
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
          hintText: l10n.transactionNoteHint,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          border: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: tokens.colors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: tokens.colors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: tokens.colors.accent, width: 1.5),
          ),
        ),
      ),
    );

    return Row(
      children: [
        Expanded(flex: 3, child: amountBox),
        const SizedBox(width: 8),
        Expanded(flex: 2, child: noteField),
      ],
    );
  }

  /// Kolom kanan keypad: Tanggal, Kantong, (Biaya admin), Tag.
  Widget _sideChips(AppLocalizations l10n) {
    final today = CalendarDate.today();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateLabel = _date == today
        ? l10n.transactionDateToday
        : _date == today.addDays(-1)
        ? l10n.transactionDateYesterday
        : DateFormat(
            'E, d MMM',
            locale,
          ).format(DateTime(_date.year, _date.month, _date.day));
    final wallet = _walletById(_walletId);
    final feeUnits = _fee.evaluate() ?? 0;

    final chips = <Widget>[
      _SideChip(
        key: TransactionFormKeys.dateChip,
        caption: l10n.transactionDateLabel,
        value: dateLabel,
        icon: AppIcon.calendar,
        onTap: _busy ? null : _pickDate,
      ),
      _SideChip(
        key: TransactionFormKeys.walletChip,
        caption: _isTransfer
            ? l10n.transactionFromLabel
            : l10n.transactionWalletLabel,
        value: wallet?.name ?? l10n.transactionPickWalletHint,
        muted: wallet == null,
        marker: wallet == null
            ? null
            : MarkerView(
                marker: wallet.marker,
                fallback: walletKindIcon(wallet.kind),
                size: 28,
                color: markerColorFromToken(wallet.colorToken),
              ),
        icon: AppIcon.wallet,
        onTap: _busy ? null : _pickWallet,
      ),
      if (_isTransfer)
        _SideChip(
          key: TransactionFormKeys.feeChip,
          caption: l10n.transactionFeeLabel,
          value: formatRupiah(Money.units(feeUnits < 0 ? 0 : feeUnits).minor),
          valueKey: TransactionFormKeys.fee,
          icon: AppIcon.receipt,
          active: _target == _PadTarget.fee,
          onTap: _busy
              ? null
              : () {
                  _noteFocus.unfocus();
                  setState(() => _target = _PadTarget.fee);
                },
        ),
      _SideChip(
        key: TransactionFormKeys.tagChip,
        caption: l10n.transactionTagLabel,
        value: l10n.comingSoon,
        icon: AppIcon.tag,
        muted: true,
        onTap: _showTagSoon,
      ),
    ];
    return Column(
      children: [
        for (var i = 0; i < chips.length; i++) ...[
          if (i > 0) const SizedBox(height: AmountPad.gap),
          Expanded(child: chips[i]),
        ],
      ],
    );
  }
}

/// Warna tipe transaksi (tombol ✓ & segmen).
Color _typeColor(AppColors colors, TransactionType type) => switch (type) {
  TransactionType.income => colors.income,
  TransactionType.expense => colors.expense,
  _ => colors.accent,
};

/// Key untuk test.
abstract final class TransactionFormKeys {
  static Key typeKey(TransactionType type) => Key('txForm.type.${type.name}');
  static Key walletKey(String prefix, String id) => Key('txForm.$prefix.$id');
  static Key categoryKey(String id) => Key('txForm.category.$id');
  static Key subKey(String id) => Key('txForm.sub.$id');
  static Key dayKey(CalendarDate date) => Key('txForm.day.${date.toIso()}');
  static const back = Key('txForm.back');
  static const categoryBack = Key('txForm.categoryBack');
  static const manageCategories = Key('txForm.manageCategories');
  static const amountBox = Key('txForm.amountBox');
  static const amount = Key('txForm.amount');
  static const expression = Key('txForm.expression');
  static const note = Key('txForm.note');
  static const dateChip = Key('txForm.dateChip');
  static const walletChip = Key('txForm.walletChip');
  static const feeChip = Key('txForm.feeChip');
  static const fee = Key('txForm.fee');
  static const tagChip = Key('txForm.tagChip');
  static const weekPager = Key('txForm.weekPager');
  static const weekTitle = Key('txForm.weekTitle');
  static const calendar = Key('txForm.calendar');
  static const error = Key('txForm.error');
  static const notice = Key('txForm.notice');
}

/// Label tipe transaksi dalam bahasa aktif.
String transactionTypeLabel(TransactionType type, AppLocalizations l10n) =>
    switch (type) {
      TransactionType.expense => l10n.transactionTypeExpense,
      TransactionType.income => l10n.transactionTypeIncome,
      TransactionType.transfer => l10n.transactionTypeTransfer,
      TransactionType.adjustment => l10n.transactionTypeAdjustment,
    };

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.shape.radiusMd);
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: tokens.colors.surfaceAlt,
        shape: RoundedRectangleBorder(borderRadius: radius),
        child: InkWell(
          key: TransactionFormKeys.back,
          borderRadius: radius,
          onTap: onPressed,
          child: const SizedBox.square(
            dimension: 48,
            child: Center(child: TokenIcon(AppIcon.back, size: 22)),
          ),
        ),
      ),
    );
  }
}

/// KELUAR | MASUK | TRANSFER — segmen pil dengan penanda yang bergeser.
class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.selected, required this.onSelected});

  final TransactionType selected;
  final ValueChanged<TransactionType>? onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    String labelOf(TransactionType type) => switch (type) {
      TransactionType.expense => l10n.transactionTypeShortExpense,
      TransactionType.income => l10n.transactionTypeShortIncome,
      _ => transactionTypeLabel(type, l10n),
    };
    final index = formTransactionTypes.indexOf(selected);
    final selectedColor = _typeColor(tokens.colors, selected);
    const duration = Duration(milliseconds: 200);

    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tokens.colors.surfaceAlt,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: duration,
            curve: Curves.easeOutCubic,
            alignment: Alignment(index - 1.0, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / formTransactionTypes.length,
              heightFactor: 1,
              child: AnimatedContainer(
                duration: duration,
                decoration: BoxDecoration(
                  color: selectedColor.withValues(alpha: markerTintOpacity),
                  border: Border.all(color: selectedColor, width: 1.5),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final type in formTransactionTypes)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: type == selected,
                    label: transactionTypeLabel(type, l10n),
                    excludeSemantics: true,
                    child: InkWell(
                      key: TransactionFormKeys.typeKey(type),
                      borderRadius: BorderRadius.circular(999),
                      onTap: onSelected == null
                          ? null
                          : () => onSelected!(type),
                      child: Center(
                        child: Text(
                          labelOf(type).toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelLarge?.copyWith(
                            letterSpacing: 0.6,
                            fontWeight: FontWeight.w700,
                            color: type == selected
                                ? _typeColor(tokens.colors, type)
                                : tokens.colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Judul kecil di atas kartu (opsional tombol kembali).
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.leading});

  final String title;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    return Padding(
      padding: EdgeInsets.fromLTRB(leading == null ? 16 : 4, 0, 16, 4),
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            ?leading,
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grid kartu 3 kolom, tinggi kartu tetap, tanpa scroll bar.
class _TileGrid extends StatelessWidget {
  const _TileGrid({required this.children, this.shrinkWrap = false});

  final List<Widget> children;
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
    child: GridView(
      shrinkWrap: shrinkWrap,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 64,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      children: children,
    ),
  );
}

/// Kartu pilihan (referensi Fillian): kotak ikon di kiri, nama di kanan
/// (ukuran huruf sama, turun ke baris kedua bila panjang). Latar mengikuti
/// warna kategori/kantong; terpilih = warna penuh.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.marker,
    this.fallback = AppIcon.category,
    this.icon,
    this.color,
    this.enabled = true,
    super.key,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final Marker? marker;
  final AppIcon fallback;

  /// Ikon polos (kartu "Kelola kategori") — dipakai bila [marker] tidak
  /// diberikan dan [icon] terisi.
  final AppIcon? icon;
  final ColorRole? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final role = color;
    final strong = role == null ? colors.accent : colors[role];
    final background = selected
        ? strong
        : role == null
        ? colors.surfaceAlt
        : markerBackground(colors, role);
    final textColor = selected ? colors.textOnAccent : colors.textPrimary;
    final radius = BorderRadius.circular(tokens.shape.radiusLg);
    final icon = this.icon;

    final leading = icon != null
        ? SizedBox.square(
            dimension: 44,
            child: Center(child: TokenIcon(icon, size: 22, color: textColor)),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(tokens.shape.radiusMd),
            ),
            child: MarkerView(
              marker: marker,
              fallback: fallback,
              size: 44,
              color: role,
            ),
          );

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.35,
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: selected ? BorderSide.none : BorderSide(color: colors.line),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol di kolom kanan keypad: keterangan kecil + nilai.
class _SideChip extends StatelessWidget {
  const _SideChip({
    required this.caption,
    required this.value,
    required this.icon,
    required this.onTap,
    this.marker,
    this.valueKey,
    this.active = false,
    this.muted = false,
    super.key,
  });

  final String caption;
  final String value;
  final AppIcon icon;

  /// Penanda kantong terpilih (menggantikan [icon]).
  final Widget? marker;
  final Key? valueKey;
  final bool active;
  final bool muted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.shape.radiusLg);
    return Semantics(
      button: true,
      selected: active,
      label: '$caption: $value',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: active ? colors.accentSoft : colors.surfaceAlt,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: active ? colors.accent : colors.line,
            width: active ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                marker ??
                    TokenIcon(
                      icon,
                      size: 22,
                      color: muted ? colors.textSecondary : colors.accent,
                    ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      Text(
                        value,
                        key: valueKey,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: muted
                              ? colors.textSecondary
                              : colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Senin pada pekan [date] (pekan Senin–Minggu).
CalendarDate _weekStart(CalendarDate date) => date.addDays(1 - date.weekday);

/// Baris tanggal mingguan, gaya referensi Fillian: judul "Pekan 21 Des" di
/// tengah + ikon kalender, kartu hari dengan pita nama hari di atas dan
/// angka di bawah. Geser ke kanan = pekan sebelumnya (tak terbatas, tanpa
/// scroll bar); tanggal depan abu-abu & tidak bisa dipilih; Sabtu & Minggu
/// merah. Dipakai di sheet tombol Tanggal.
class _WeekStrip extends StatefulWidget {
  const _WeekStrip({
    required this.selected,
    required this.onSelected,
    required this.onPickCalendar,
  });

  final CalendarDate selected;
  final ValueChanged<CalendarDate> onSelected;
  final VoidCallback onPickCalendar;

  @override
  State<_WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<_WeekStrip> {
  late final CalendarDate _thisWeek = _weekStart(CalendarDate.today());
  late final PageController _controller = PageController(
    initialPage: _pageOf(widget.selected),
  );
  late int _page = _pageOf(widget.selected);

  /// Halaman 0 = pekan ini, 1 = pekan lalu, dst.
  int _pageOf(CalendarDate date) {
    final start = _weekStart(date);
    final days = DateTime.utc(
      _thisWeek.year,
      _thisWeek.month,
      _thisWeek.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
    return (days ~/ 7).clamp(0, 1 << 20);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final start = _thisWeek.addDays(-7 * _page);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                l10n.transactionWeekOf(
                  DateTime(start.year, start.month, start.day),
                ),
                key: TransactionFormKeys.weekTitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  key: TransactionFormKeys.calendar,
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.transactionDatePick,
                  onPressed: widget.onPickCalendar,
                  icon: const TokenIcon(AppIcon.calendar, size: 22),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 60,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: PageView.builder(
              key: TransactionFormKeys.weekPager,
              controller: _controller,
              // Pekan lalu ada di kiri: geser ke kanan = mundur.
              reverse: true,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, page) => _WeekRow(
                start: _thisWeek.addDays(-7 * page),
                selected: widget.selected,
                locale: locale,
                onSelected: widget.onSelected,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.start,
    required this.selected,
    required this.locale,
    required this.onSelected,
  });

  final CalendarDate start;
  final CalendarDate selected;
  final String locale;
  final ValueChanged<CalendarDate> onSelected;

  @override
  Widget build(BuildContext context) {
    final today = CalendarDate.today();
    final dayName = DateFormat.E(locale);
    Widget day(int i) {
      final date = start.addDays(i);
      return _DayCard(
        date: date,
        name: dayName
            .format(DateTime(date.year, date.month, date.day))
            .toUpperCase(),
        selected: date == selected,
        today: date == today,
        future: date.compareTo(today) > 0,
        onSelected: onSelected,
      );
    }

    return Padding(
      // Ruang untuk bayangan kartu.
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++) ...[
            if (i > 0) const SizedBox(width: 7),
            Expanded(child: day(i)),
          ],
        ],
      ),
    );
  }
}

/// Kartu satu hari: pita nama hari di atas, angka di bawah (referensi).
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.date,
    required this.name,
    required this.selected,
    required this.today,
    required this.future,
    required this.onSelected,
  });

  final CalendarDate date;
  final String name;
  final bool selected;
  final bool today;
  final bool future;
  final ValueChanged<CalendarDate> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final textTheme = Theme.of(context).textTheme;
    final weekend = date.weekday >= DateTime.saturday;

    // Pita atas & angka: abu-abu (depan), aksen (terpilih), merah (akhir
    // pekan), atau aksen lembut (hari biasa).
    final (Color band, Color bandText, Color body, Color number) = future
        ? (
            colors.surfaceAlt,
            colors.textSecondary,
            colors.surface,
            colors.textSecondary,
          )
        : selected
        ? (colors.accent, colors.textOnAccent, colors.accentSoft, colors.accent)
        : weekend
        ? (colors.expense, colors.textOnAccent, colors.surface, colors.expense)
        : (
            colors.accentSoft,
            colors.accent,
            colors.surface,
            colors.textPrimary,
          );
    final radius = BorderRadius.circular(tokens.shape.radiusSm + 2);
    final onTap = future ? null : () => onSelected(date);

    return Semantics(
      button: true,
      selected: selected,
      enabled: !future,
      label: '$name ${date.day}',
      excludeSemantics: true,
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: body,
          borderRadius: radius,
          border: Border.all(
            color: today && !selected ? colors.accent : colors.line,
            width: today && !selected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.textPrimary.withValues(alpha: 0.06),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: TransactionFormKeys.dayKey(date),
            borderRadius: radius,
            onTap: onTap,
            child: ClipRRect(
              borderRadius: radius,
              child: Column(
                children: [
                  Container(
                    height: 20,
                    width: double.infinity,
                    color: band,
                    alignment: Alignment.center,
                    child: Text(
                      name,
                      style: textTheme.labelSmall?.copyWith(
                        color: bandText,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                        height: 1,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        '${date.day}',
                        style: textTheme.titleMedium?.copyWith(
                          color: number,
                          fontWeight: FontWeight.w600,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
