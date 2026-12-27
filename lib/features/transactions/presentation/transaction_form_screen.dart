import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/l10n/l10n.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/theme/app_icons.dart';
import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker_color.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';
import 'package:kantong_kita/core/money/money.dart';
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

/// Kolom isian form. Urutan tampil = urutan tombol ">" (seperti Tab).
enum TransactionField { amount, category, wallet, toWallet, fee, note }

/// Catat transaksi (Tahap 2d-1c, mockup Fillian 27 Des) — dibuka dari ＋.
///
/// Atas: tipe (Keluar | Masuk | Transfer), tanggal, lalu kolom isian.
/// Bawah: **area input** yang isinya mengikuti kolom aktif — keypad
/// kalkulator (Nominal / Biaya admin), panel Kategori | Sub Kategori, grid
/// kantong, atau keyboard HP (Catatan). Tombol ">" pindah ke kolom yang
/// belum diisi; bila semua kolom wajib sudah terisi tombolnya jadi ✓ Simpan.
/// Memilih kategori (tanpa sub / sub-nya) dan kantong langsung pindah kolom.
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
  TransactionField _field = TransactionField.amount;
  CalcExpression _amount = const CalcExpression.empty();
  CalcExpression _fee = const CalcExpression.empty();
  String? _walletId;
  String? _toWalletId;

  /// Induk yang dipilih di panel Kategori.
  String? _parentId;

  /// Sub yang dipilih di panel Sub Kategori (`null` = induknya saja).
  String? _subId;
  CalendarDate _date = CalendarDate.today();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();

  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Ketuk langsung kolom Catatan → jadi kolom aktif.
    _noteFocus.addListener(() {
      if (_noteFocus.hasFocus && _field != TransactionField.note) {
        setState(() => _field = TransactionField.note);
      }
    });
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

  String? get _categoryId => _subId ?? _parentId;

  bool get _isTransfer => _type == TransactionType.transfer;

  /// Urutan kolom = urutan tombol ">".
  List<TransactionField> get _order => _isTransfer
      ? const [
          TransactionField.amount,
          TransactionField.wallet,
          TransactionField.toWallet,
          TransactionField.fee,
          TransactionField.note,
        ]
      : const [
          TransactionField.amount,
          TransactionField.category,
          TransactionField.wallet,
          TransactionField.note,
        ];

  /// Pesan bila kolom belum benar; `null` = beres (kolom opsional selalu
  /// beres kecuali isinya tidak valid).
  String? _problemFor(TransactionField field, AppLocalizations l10n) {
    switch (field) {
      case TransactionField.amount:
        final units = _amount.evaluate();
        if (units == null || units < 0) return l10n.transactionAmountInvalid;
        if (units == 0) return l10n.transactionAmountRequired;
      case TransactionField.category:
        if (_categoryId == null) return l10n.transactionCategoryRequired;
      case TransactionField.wallet:
        if (_walletById(_walletId) == null) {
          return l10n.transactionWalletRequired;
        }
      case TransactionField.toWallet:
        if (_toWalletId == null) return l10n.transactionToWalletRequired;
        if (_toWalletId == _walletId) return l10n.transactionSameWallet;
      case TransactionField.fee:
        final units = _fee.evaluate();
        if (units == null || units < 0) return l10n.amountInvalid;
      case TransactionField.note:
        break;
    }
    return null;
  }

  bool _complete(AppLocalizations l10n) =>
      _order.every((field) => _problemFor(field, l10n) == null);

  void _go(TransactionField field) {
    if (_busy) return;
    setState(() {
      _field = field;
      _error = null;
    });
    if (field == TransactionField.note) {
      _noteFocus.requestFocus();
    } else if (_noteFocus.hasFocus) {
      _noteFocus.unfocus();
    }
  }

  /// Sesudah memilih (kategori/kantong): langsung ke kolom berikutnya.
  void _advanceFrom(TransactionField field) {
    final order = _order;
    final index = order.indexOf(field);
    if (index >= 0 && index + 1 < order.length) _go(order[index + 1]);
  }

  /// Tombol ">" / ✓: semua kolom beres → simpan. Belum → kolom bermasalah
  /// berikutnya; bila tidak ada lagi di depan, kembali ke yang pertama dan
  /// tampilkan pesannya.
  void _next() {
    final l10n = context.l10n;
    if (_complete(l10n)) {
      _save().ignore();
      return;
    }
    final order = _order;
    final current = order.indexOf(_field);
    final ahead = order
        .skip(current + 1)
        .where((field) => _problemFor(field, l10n) != null)
        .firstOrNull;
    if (ahead != null) {
      _go(ahead);
      return;
    }
    final first = order.firstWhere((f) => _problemFor(f, l10n) != null);
    _go(first);
    setState(() => _error = _problemFor(first, l10n));
  }

  void _setType(TransactionType type) {
    if (_busy || type == _type) return;
    setState(() {
      if (_type.categoryKind != type.categoryKind) {
        _parentId = null;
        _subId = null;
      }
      _type = type;
      _error = null;
    });
    if (!_order.contains(_field)) _go(TransactionField.amount);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final problem = _order
        .map((field) => _problemFor(field, l10n))
        .nonNulls
        .firstOrNull;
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
    // Saldo kantong berubah → muat ulang (dihitung database, D-15).
    ref.invalidate(walletOverviewProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.transactionSaved)));
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _pickDate() async {
    if (_busy) return;
    final today = CalendarDate.today();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_date.year, _date.month, _date.day),
      firstDate: DateTime(today.year - 10),
      lastDate: DateTime(today.year + 1, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _date = CalendarDate.fromDateTime(picked));
    }
  }

  void _manageCategories() => context.push(AppRoutes.categoriesManage).ignore();

  void _selectParent(Category parent, bool hasChildren) {
    setState(() {
      _parentId = parent.id;
      _subId = null;
      _error = null;
    });
    if (!hasChildren) _advanceFrom(TransactionField.category);
  }

  void _selectSub(String id) {
    final deselect = _subId == id;
    setState(() {
      _subId = deselect ? null : id;
      _error = null;
    });
    if (!deselect) _advanceFrom(TransactionField.category);
  }

  void _selectWallet(String id) {
    setState(() {
      _walletId = id;
      if (_toWalletId == id) _toWalletId = null;
      _error = null;
    });
    _advanceFrom(TransactionField.wallet);
  }

  void _selectToWallet(String id) {
    setState(() {
      _toWalletId = id;
      _error = null;
    });
    _advanceFrom(TransactionField.toWallet);
  }

  void _showTagSoon() {
    final l10n = context.l10n;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.comingSoon)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final wallets = _wallets;

    return Scaffold(
      // Keyboard HP hanya untuk Catatan; area input tidak ikut menyusut,
      // tombol ">" yang naik di atas keyboard.
      resizeToAvoidBottomInset: false,
      appBar: AppBar(title: Text(l10n.addSheetTitle)),
      body: wallets.isEmpty
          ? Center(
              child: EmptyState(
                icon: AppIcon.wallet,
                message: l10n.transactionNoWallets,
                actionLabel: l10n.pocketAdd,
                onAction: () => context.push(AppRoutes.pocketNew),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _fields(l10n),
                Expanded(
                  child: ColoredBox(
                    color: tokens.colors.surfaceAlt,
                    child: _inputArea(l10n),
                  ),
                ),
              ],
            ),
    );
  }

  /// Bagian atas: tipe, tanggal, kolom isian, pesan.
  Widget _fields(AppLocalizations l10n) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    const gap = SizedBox(height: 10);
    const hGap = SizedBox(width: 8);
    final units = _amount.evaluate();
    final validAmount = units != null && units >= 0;
    final value = units != null && units >= 0 ? units : 0;
    final feeUnits = _fee.evaluate() ?? 0;
    final category = _categoryById(_categoryId);
    final parent = _categoryById(_parentId);

    Widget walletContent(String? id) {
      final wallet = _walletById(id);
      return wallet == null
          ? const SizedBox.shrink()
          : _MarkerLabel(
              marker: MarkerView(
                marker: wallet.marker,
                fallback: walletKindIcon(wallet.kind),
                size: 22,
                color: markerColorFromToken(wallet.colorToken),
              ),
              label: wallet.name,
            );
    }

    final amountField = _FieldBox(
      key: TransactionFormKeys.amountField,
      label: l10n.transactionAmountLabel,
      active: _field == TransactionField.amount,
      empty: false,
      onTap: () => _go(TransactionField.amount),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AmountText(
              Money.units(value).minor,
              key: TransactionFormKeys.amount,
              kind: value == 0 || !validAmount
                  ? AmountKind.neutral
                  : switch (_type) {
                      TransactionType.income => AmountKind.income,
                      TransactionType.transfer => AmountKind.transfer,
                      _ => AmountKind.expense,
                    },
              colored: value != 0 && validAmount,
              style: textTheme.headlineSmall,
            ),
          ),
          if (_amount.hasOperators)
            Text(
              _amount.display(),
              key: TransactionFormKeys.expression,
              style: textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );

    final walletField = _FieldBox(
      key: TransactionFormKeys.walletField,
      label: _isTransfer
          ? l10n.transactionFromLabel
          : l10n.transactionWalletLabel,
      hint: l10n.transactionPickWalletHint,
      active: _field == TransactionField.wallet,
      empty: _walletById(_walletId) == null,
      onTap: () => _go(TransactionField.wallet),
      child: walletContent(_walletId),
    );

    final categoryLabel = category == null
        ? ''
        : _subId != null && parent != null
        ? '${categoryDisplayName(parent, l10n)} › '
              '${categoryDisplayName(category, l10n)}'
        : categoryDisplayName(category, l10n);

    final noteField = TextField(
      key: TransactionFormKeys.note,
      controller: _note,
      focusNode: _noteFocus,
      enabled: !_busy,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _next(),
      inputFormatters: [LengthLimitingTextInputFormatter(500)],
      decoration: InputDecoration(
        labelText: l10n.transactionNoteLabel,
        hintText: l10n.transactionNoteHint,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _TypeSelector(selected: _type, onSelected: _busy ? null : _setType),
          _DateRow(date: _date, onPick: _busy ? null : _pickDate),
          amountField,
          gap,
          if (_isTransfer) ...[
            Row(
              children: [
                Expanded(child: walletField),
                hGap,
                Expanded(
                  child: _FieldBox(
                    key: TransactionFormKeys.toWalletField,
                    label: l10n.transactionToLabel,
                    hint: l10n.transactionPickWalletHint,
                    active: _field == TransactionField.toWallet,
                    empty: _walletById(_toWalletId) == null,
                    onTap: () => _go(TransactionField.toWallet),
                    child: walletContent(_toWalletId),
                  ),
                ),
              ],
            ),
            gap,
            _FieldBox(
              key: TransactionFormKeys.feeField,
              label: l10n.transactionFeeLabel,
              active: _field == TransactionField.fee,
              empty: false,
              onTap: () => _go(TransactionField.fee),
              child: AmountText(
                Money.units(feeUnits < 0 ? 0 : feeUnits).minor,
                key: TransactionFormKeys.fee,
                style: textTheme.bodyLarge,
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _FieldBox(
                    key: TransactionFormKeys.categoryField,
                    label: l10n.transactionCategoryLabel,
                    hint: l10n.transactionPickCategoryHint,
                    active: _field == TransactionField.category,
                    empty: category == null,
                    onTap: () => _go(TransactionField.category),
                    child: category == null
                        ? const SizedBox.shrink()
                        : _MarkerLabel(
                            marker: MarkerView(
                              marker: category.marker,
                              fallback: AppIcon.category,
                              size: 22,
                              color: markerColorFromToken(category.colorToken),
                            ),
                            label: categoryLabel,
                          ),
                  ),
                ),
                hGap,
                Expanded(
                  child: _FieldBox(
                    key: TransactionFormKeys.tagField,
                    label: l10n.transactionTagLabel,
                    active: false,
                    empty: true,
                    enabled: false,
                    onTap: _showTagSoon,
                    child: const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
            gap,
            walletField,
          ],
          gap,
          noteField,
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                key: TransactionFormKeys.error,
                style: textTheme.bodyMedium?.copyWith(
                  color: tokens.colors.danger,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Area input bawah, sesuai kolom aktif.
  Widget _inputArea(AppLocalizations l10n) {
    final complete = _complete(l10n);
    final nextButton = _NextButton(
      isFinal: complete,
      busy: _busy,
      onPressed: _next,
    );

    Widget withNext(Widget child, {double bottomInset = 0}) => Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: child),
        Positioned(right: 20, bottom: 20 + bottomInset, child: nextButton),
      ],
    );

    Widget pad(
      Key key,
      CalcExpression value,
      void Function(CalcExpression) assign,
    ) => Align(
      key: key,
      alignment: Alignment.bottomCenter,
      // Layar pendek: yang tergulir keluar baris operator di atas, tombol
      // angka & ">" tetap terlihat.
      child: SingleChildScrollView(
        reverse: true,
        child: SafeArea(
          top: false,
          child: AmountPad(
            value: value,
            onChanged: (expression) {
              if (_busy) return;
              setState(() {
                assign(expression);
                _error = null;
              });
            },
            onSubmit: _next,
            submitIsFinal: complete,
            saving: _busy,
          ),
        ),
      ),
    );

    return switch (_field) {
      TransactionField.amount => pad(
        const ValueKey('area.amount'),
        _amount,
        (value) => _amount = value,
      ),
      TransactionField.fee => pad(
        const ValueKey('area.fee'),
        _fee,
        (value) => _fee = value,
      ),
      TransactionField.category => withNext(
        _CategoryPanes(
          all: widget.categories,
          kind: _type.categoryKind ?? CategoryKind.expense,
          parentId: _parentId,
          subId: _subId,
          onParent: _busy ? null : _selectParent,
          onSub: _busy ? null : _selectSub,
          onManage: _manageCategories,
        ),
      ),
      TransactionField.wallet => withNext(
        _WalletGrid(
          key: const ValueKey('area.from'),
          label: _isTransfer
              ? l10n.transactionFromLabel
              : l10n.transactionWalletLabel,
          keyPrefix: 'from',
          wallets: _wallets,
          selectedId: _walletId,
          onSelected: _busy ? null : _selectWallet,
        ),
      ),
      TransactionField.toWallet => withNext(
        _WalletGrid(
          key: const ValueKey('area.to'),
          label: l10n.transactionToLabel,
          keyPrefix: 'to',
          wallets: _wallets,
          selectedId: _toWalletId,
          disabledId: _walletId,
          onSelected: _busy ? null : _selectToWallet,
        ),
      ),
      TransactionField.note => withNext(
        const SizedBox.expand(),
        bottomInset: MediaQuery.viewInsetsOf(context).bottom,
      ),
    };
  }
}

/// Key untuk test.
abstract final class TransactionFormKeys {
  static Key typeKey(TransactionType type) => Key('txForm.type.${type.name}');
  static Key walletKey(String prefix, String id) => Key('txForm.$prefix.$id');
  static Key categoryKey(String id) => Key('txForm.category.$id');
  static Key subKey(String id) => Key('txForm.sub.$id');
  static const manageCategories = Key('txForm.manageCategories');
  static const manageSubs = Key('txForm.manageSubs');
  static const amountField = Key('txForm.field.amount');
  static const categoryField = Key('txForm.field.category');
  static const tagField = Key('txForm.field.tag');
  static const walletField = Key('txForm.field.wallet');
  static const toWalletField = Key('txForm.field.toWallet');
  static const feeField = Key('txForm.field.fee');
  static const amount = Key('txForm.amount');
  static const expression = Key('txForm.expression');
  static const fee = Key('txForm.fee');
  static const note = Key('txForm.note');
  static const date = Key('txForm.date');
  static const next = Key('txForm.next');
  static const error = Key('txForm.error');
}

/// Label tipe transaksi dalam bahasa aktif.
String transactionTypeLabel(TransactionType type, AppLocalizations l10n) =>
    switch (type) {
      TransactionType.expense => l10n.transactionTypeExpense,
      TransactionType.income => l10n.transactionTypeIncome,
      TransactionType.transfer => l10n.transactionTypeTransfer,
      TransactionType.adjustment => l10n.transactionTypeAdjustment,
    };

/// KELUAR | MASUK | TRANSFER (mockup Fillian).
class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.selected, required this.onSelected});

  final TransactionType selected;
  final ValueChanged<TransactionType>? onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        border: Border.all(color: tokens.colors.line),
        borderRadius: BorderRadius.circular(tokens.shape.radiusMd),
      ),
      child: Row(
        children: [
          for (final type in formTransactionTypes) ...[
            if (type != formTransactionTypes.first) const SizedBox(width: 6),
            Expanded(
              child: _TypeButton(
                type: type,
                selected: type == selected,
                onTap: onSelected == null ? null : () => onSelected!(type),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final TransactionType type;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final color = switch (type) {
      TransactionType.income => tokens.colors.income,
      TransactionType.expense => tokens.colors.expense,
      _ => tokens.colors.textPrimary,
    };
    final label = switch (type) {
      TransactionType.expense => l10n.transactionTypeShortExpense,
      TransactionType.income => l10n.transactionTypeShortIncome,
      _ => transactionTypeLabel(type, l10n),
    };
    final radius = BorderRadius.circular(tokens.shape.radiusSm);
    return Semantics(
      button: true,
      selected: selected,
      label: transactionTypeLabel(type, l10n),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected
            ? color.withValues(alpha: markerTintOpacity)
            : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? color : tokens.colors.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          key: TransactionFormKeys.typeKey(type),
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            height: 40,
            child: Center(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: selected ? color : tokens.colors.textSecondary,
                  fontWeight: selected ? FontWeight.w700 : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Senin, 15 Des 2026" + tombol kalender.
class _DateRow extends StatelessWidget {
  const _DateRow({required this.date, required this.onPick});

  final CalendarDate date;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onPick,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.transactionDateFull(
                    DateTime(date.year, date.month, date.day),
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ),
          IconButton.outlined(
            key: TransactionFormKeys.date,
            visualDensity: VisualDensity.compact,
            tooltip: l10n.transactionDatePick,
            onPressed: onPick,
            icon: const TokenIcon(AppIcon.calendar, size: 20),
          ),
        ],
      ),
    );
  }
}

/// Kolom isian yang diketuk (bukan diketik): garis + label di garis, garis
/// aksen saat aktif. Isinya diatur area input di bawah.
class _FieldBox extends StatelessWidget {
  const _FieldBox({
    required this.label,
    required this.active,
    required this.empty,
    required this.onTap,
    required this.child,
    this.hint,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String? hint;
  final bool active;
  final bool empty;
  final bool enabled;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: active,
    enabled: enabled,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: InputDecorator(
        isFocused: active,
        isEmpty: empty,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          enabled: enabled,
          isDense: true,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: const OutlineInputBorder(),
        ),
        child: child,
      ),
    ),
  );
}

/// Penanda kecil + nama dalam satu baris.
class _MarkerLabel extends StatelessWidget {
  const _MarkerLabel({required this.marker, required this.label});

  final Widget marker;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      marker,
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    ],
  );
}

/// Tombol ">" melayang di area input; ✓ = Simpan.
class _NextButton extends StatelessWidget {
  const _NextButton({
    required this.isFinal,
    required this.busy,
    required this.onPressed,
  });

  final bool isFinal;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Semantics(
      button: true,
      label: isFinal ? l10n.save : l10n.transactionNext,
      onTap: busy ? null : onPressed,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 64,
        child: FilledButton(
          key: TransactionFormKeys.next,
          onPressed: busy ? null : onPressed,
          style: FilledButton.styleFrom(
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.shape.radiusMd),
            ),
          ),
          child: busy
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : TokenIcon(
                  isFinal ? AppIcon.check : AppIcon.chevronRight,
                  size: 28,
                  color: tokens.colors.textOnAccent,
                ),
        ),
      ),
    );
  }
}

/// Kotak bergaris dengan label di atas (mockup Fillian), opsional tombol ✏️.
class _BoxedSection extends StatelessWidget {
  const _BoxedSection({
    required this.label,
    required this.child,
    this.onEdit,
    this.editKey,
    this.margin = const EdgeInsets.all(12),
  });

  final String label;
  final Widget child;
  final VoidCallback? onEdit;
  final Key? editKey;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: tokens.colors.surface,
        border: Border.all(color: tokens.colors.line),
        borderRadius: BorderRadius.circular(tokens.shape.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
            child: SizedBox(
              height: 40,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onEdit != null)
                    IconButton(
                      key: editKey,
                      visualDensity: VisualDensity.compact,
                      tooltip: context.l10n.transactionManageCategories,
                      onPressed: onEdit,
                      icon: const TokenIcon(AppIcon.edit, size: 18),
                    ),
                ],
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Grid kantong 4 kolom, bergulir ke bawah tanpa scroll bar (mockup Fillian).
class _WalletGrid extends StatelessWidget {
  const _WalletGrid({
    required this.label,
    required this.keyPrefix,
    required this.wallets,
    required this.selectedId,
    required this.onSelected,
    this.disabledId,
    super.key,
  });

  final String label;
  final String keyPrefix;
  final List<Wallet> wallets;
  final String? selectedId;

  /// Kantong asal di grid "Ke kantong" (tidak bisa transfer ke diri sendiri).
  final String? disabledId;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) => _BoxedSection(
    label: label,
    child: ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: GridView.builder(
        // Ruang bawah agar baris terakhir bisa digulir di atas tombol ">".
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 88),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.9,
        ),
        itemCount: wallets.length,
        itemBuilder: (context, index) {
          final wallet = wallets[index];
          final disabled = wallet.id == disabledId;
          return _WalletTile(
            key: TransactionFormKeys.walletKey(keyPrefix, wallet.id),
            wallet: wallet,
            selected: wallet.id == selectedId,
            enabled: !disabled,
            onTap: onSelected == null || disabled
                ? null
                : () => onSelected!(wallet.id),
          );
        },
      ),
    ),
  );
}

class _WalletTile extends StatelessWidget {
  const _WalletTile({
    required this.wallet,
    required this.selected,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  final Wallet wallet;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.shape.radiusSm);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: wallet.name,
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.38,
        child: Material(
          color: selected ? tokens.colors.accentSoft : tokens.colors.surfaceAlt,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? tokens.colors.accent : tokens.colors.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MarkerView(
                    marker: wallet.marker,
                    fallback: walletKindIcon(wallet.kind),
                    size: 32,
                    color: markerColorFromToken(wallet.colorToken),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    wallet.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall,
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

/// Panel Kategori | Sub Kategori berdampingan (mockup Fillian 27 Des).
/// Masing-masing bergulir sendiri; ✏️ membuka layar kelola kategori.
class _CategoryPanes extends StatelessWidget {
  const _CategoryPanes({
    required this.all,
    required this.kind,
    required this.parentId,
    required this.subId,
    required this.onParent,
    required this.onSub,
    required this.onManage,
  });

  final List<Category> all;
  final CategoryKind kind;
  final String? parentId;
  final String? subId;

  /// Induk diketuk; argumen kedua = punya sub-kategori.
  final void Function(Category parent, bool hasChildren)? onParent;
  final ValueChanged<String>? onSub;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tree = CategoryTree.build(all, kind);
    final selected = tree.branches
        .where((b) => b.category.id == parentId)
        .firstOrNull;
    final children = selected?.children ?? const <Category>[];

    final parents = tree.branches.isEmpty
        ? Center(
            child: TextButton(
              onPressed: () => context.push(AppRoutes.categoryNewOf(kind.name)),
              child: Text(l10n.categoryAdd),
            ),
          )
        : ListView(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            children: [
              for (final branch in tree.branches)
                _CategoryRow(
                  key: TransactionFormKeys.categoryKey(branch.category.id),
                  category: branch.category,
                  hasChildren: branch.children.isNotEmpty,
                  selected: branch.category.id == parentId,
                  onTap: onParent == null
                      ? null
                      : () => onParent!(
                          branch.category,
                          branch.children.isNotEmpty,
                        ),
                ),
            ],
          );

    final subs = children.isEmpty
        ? Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              selected == null
                  ? l10n.transactionPickCategoryFirst
                  : l10n.transactionNoSubCategories,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          )
        : ListView(
            // Ruang bawah agar sub terakhir tidak tertutup tombol ">".
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 88),
            children: [
              for (final child in children)
                _CategoryRow(
                  key: TransactionFormKeys.subKey(child.id),
                  category: child,
                  hasChildren: false,
                  selected: child.id == subId,
                  onTap: onSub == null ? null : () => onSub!(child.id),
                ),
            ],
          );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _BoxedSection(
            label: l10n.transactionCategoryLabel,
            onEdit: onManage,
            editKey: TransactionFormKeys.manageCategories,
            margin: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: parents,
          ),
        ),
        Expanded(
          child: _BoxedSection(
            label: l10n.transactionSubCategoryLabel,
            onEdit: onManage,
            editKey: TransactionFormKeys.manageSubs,
            margin: const EdgeInsets.fromLTRB(4, 12, 12, 12),
            child: subs,
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.hasChildren,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final Category category;
  final bool hasChildren;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final name = categoryDisplayName(category, context.l10n);
    final radius = BorderRadius.circular(tokens.shape.radiusSm);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Semantics(
        button: true,
        selected: selected,
        label: name,
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          color: selected ? tokens.colors.accentSoft : tokens.colors.surfaceAlt,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? tokens.colors.accent : tokens.colors.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                children: [
                  MarkerView(
                    marker: category.marker,
                    fallback: AppIcon.category,
                    size: 28,
                    color: markerColorFromToken(category.colorToken),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  if (hasChildren)
                    TokenIcon(
                      AppIcon.chevronRight,
                      size: 16,
                      color: tokens.colors.textSecondary,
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
