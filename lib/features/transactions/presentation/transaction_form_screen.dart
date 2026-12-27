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
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/money/money_format.dart';
import 'package:kantong_kita/core/money/money_parse.dart';
import 'package:kantong_kita/core/money/rupiah_input_formatter.dart';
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

/// Catat transaksi (Tahap 2d-1, keputusan Fillian 27 Des) — dibuka dari ＋.
/// Atas: tipe (Pengeluaran bawaan) & nominal; tengah: kantong (chip, wajib
/// dipilih), kategori (grid; induk yang punya sub memunculkan baris sub),
/// tanggal (Hari ini / Kemarin / Pilih), catatan; bawah: [AmountPad] + Simpan.
/// Alur tercepat: ketik nominal → kantong → kategori → Simpan.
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
  int _units = 0;
  String? _walletId;
  String? _toWalletId;
  String? _categoryId;

  /// Induk yang baris sub-kategorinya sedang terbuka.
  String? _openParentId;
  CalendarDate _date = CalendarDate.today();
  bool _affectsBalance = true;
  final _note = TextEditingController();
  final _fee = TextEditingController();

  bool _busy = false;
  String? _error;

  /// Kantong aktif, urut tampil layar Kantong.
  List<Wallet> get _wallets => [
    for (final section in widget.overview.sections) ...section.wallets,
  ];

  Wallet? _walletById(String? id) =>
      _wallets.where((w) => w.id == id).firstOrNull;

  @override
  void dispose() {
    _note.dispose();
    _fee.dispose();
    super.dispose();
  }

  void _setType(TransactionType type) => setState(() {
    if (_type.categoryKind != type.categoryKind) {
      _categoryId = null;
      _openParentId = null;
    }
    _type = type;
    _error = null;
  });

  /// Untuk penyesuaian: saldo sebenarnya dari ketikan (kartu kredit = tagihan,
  /// minus — sama dengan saldo awal kantong).
  Money? _actualBalance(Wallet? wallet) => wallet == null
      ? null
      : openingBalanceFromInput(wallet.kind, _units * idrMinorPerUnit);

  String? _validate(AppLocalizations l10n) {
    final wallet = _walletById(_walletId);
    if (_type != TransactionType.adjustment && _units == 0) {
      return l10n.transactionAmountRequired;
    }
    if (wallet == null) return l10n.transactionWalletRequired;
    switch (_type) {
      case TransactionType.expense || TransactionType.income:
        if (_categoryId == null) return l10n.transactionCategoryRequired;
      case TransactionType.transfer:
        if (_toWalletId == null) return l10n.transactionToWalletRequired;
        if (_toWalletId == _walletId) return l10n.transactionSameWallet;
        if (_fee.text.trim().isNotEmpty &&
            parseRupiahInput(_fee.text) == null) {
          return l10n.amountInvalid;
        }
      case TransactionType.adjustment:
        final difference = adjustmentDifference(
          actual: _actualBalance(wallet)!,
          current: widget.overview.balanceOf(wallet),
        );
        if (difference.isZero) return l10n.transactionAdjustmentSame;
    }
    return null;
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final problem = _validate(l10n);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    final wallet = _walletById(_walletId)!;
    final amount = switch (_type) {
      TransactionType.adjustment => adjustmentDifference(
        actual: _actualBalance(wallet)!,
        current: widget.overview.balanceOf(wallet),
      ),
      _ => Money(_units * idrMinorPerUnit),
    };
    final input = TransactionInput(
      type: _type,
      amount: amount,
      walletId: wallet.id,
      toWalletId: _type == TransactionType.transfer ? _toWalletId : null,
      fee: _type == TransactionType.transfer
          ? Money(parseRupiahInput(_fee.text) ?? 0)
          : Money.zero,
      categoryId: _type.categoryKind == null ? null : _categoryId,
      occurredOn: _date,
      occurredAt: occurredAtFor(_date),
      note: _note.text,
      affectsBalance: _type != TransactionType.adjustment || _affectsBalance,
    );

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final wallets = _wallets;

    return DefaultTabController(
      length: TransactionType.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.addSheetTitle),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            onTap: (index) => _setType(TransactionType.values[index]),
            tabs: [
              for (final type in TransactionType.values)
                Tab(
                  key: TransactionFormKeys.typeKey(type),
                  text: transactionTypeLabel(type, l10n),
                ),
            ],
          ),
        ),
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
                children: [
                  _AmountHeader(
                    type: _type,
                    units: _units,
                    wallet: _walletById(_walletId),
                    overview: widget.overview,
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      children: [
                        _SectionLabel(
                          _type == TransactionType.transfer
                              ? l10n.transactionFromLabel
                              : l10n.transactionWalletLabel,
                        ),
                        _WalletChips(
                          keyPrefix: 'from',
                          wallets: wallets,
                          selectedId: _walletId,
                          onSelected: _busy
                              ? null
                              : (id) => setState(() {
                                  _walletId = id;
                                  _error = null;
                                }),
                        ),
                        if (_type == TransactionType.transfer) ...[
                          const SizedBox(height: 16),
                          _SectionLabel(l10n.transactionToLabel),
                          _WalletChips(
                            keyPrefix: 'to',
                            wallets: wallets,
                            selectedId: _toWalletId,
                            disabledId: _walletId,
                            onSelected: _busy
                                ? null
                                : (id) => setState(() {
                                    _toWalletId = id;
                                    _error = null;
                                  }),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            key: TransactionFormKeys.fee,
                            controller: _fee,
                            enabled: !_busy,
                            keyboardType: TextInputType.number,
                            inputFormatters: const [RupiahInputFormatter()],
                            decoration: InputDecoration(
                              labelText: l10n.transactionFeeLabel,
                              prefixText: 'Rp ',
                            ),
                          ),
                        ],
                        if (_type.categoryKind case final kind?) ...[
                          const SizedBox(height: 16),
                          _SectionLabel(l10n.transactionCategoryLabel),
                          _CategoryPicker(
                            all: widget.categories,
                            kind: kind,
                            selectedId: _categoryId,
                            openParentId: _openParentId,
                            onSelected: _busy
                                ? null
                                : (id, openParent) => setState(() {
                                    _categoryId = id;
                                    _openParentId = openParent;
                                    _error = null;
                                  }),
                          ),
                        ],
                        if (_type == TransactionType.adjustment) ...[
                          const SizedBox(height: 8),
                          SwitchListTile(
                            key: TransactionFormKeys.affectsBalance,
                            contentPadding: EdgeInsets.zero,
                            title: Text(l10n.transactionAffectsBalanceLabel),
                            subtitle: Text(
                              l10n.transactionAffectsBalanceHelper,
                            ),
                            value: _affectsBalance,
                            onChanged: _busy
                                ? null
                                : (value) =>
                                      setState(() => _affectsBalance = value),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _SectionLabel(l10n.transactionDateLabel),
                        _DateChips(
                          date: _date,
                          onChanged: _busy
                              ? null
                              : (date) => setState(() => _date = date),
                          onPick: _busy ? null : _pickDate,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          key: TransactionFormKeys.note,
                          controller: _note,
                          enabled: !_busy,
                          textCapitalization: TextCapitalization.sentences,
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(500),
                          ],
                          decoration: InputDecoration(
                            labelText: l10n.transactionNoteLabel,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_error case final error?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(
                        error,
                        key: TransactionFormKeys.error,
                        style: textTheme.bodyMedium?.copyWith(
                          color: tokens.colors.danger,
                        ),
                      ),
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.colors.surface,
                      border: Border(
                        top: BorderSide(color: tokens.colors.line),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: AmountPad(
                        value: _units,
                        onChanged: _busy
                            ? (_) {}
                            : (units) => setState(() {
                                _units = units;
                                _error = null;
                              }),
                        onSave: _save,
                        saveLabel: l10n.save,
                        saving: _busy,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Key untuk test.
abstract final class TransactionFormKeys {
  static Key typeKey(TransactionType type) => Key('txForm.type.${type.name}');
  static Key walletKey(String prefix, String id) => Key('txForm.$prefix.$id');
  static Key categoryKey(String id) => Key('txForm.category.$id');
  static const amount = Key('txForm.amount');
  static const adjustmentInfo = Key('txForm.adjustmentInfo');
  static const fee = Key('txForm.fee');
  static const note = Key('txForm.note');
  static const affectsBalance = Key('txForm.affectsBalance');
  static const today = Key('txForm.date.today');
  static const yesterday = Key('txForm.date.yesterday');
  static const pickDate = Key('txForm.date.pick');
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

class _AmountHeader extends StatelessWidget {
  const _AmountHeader({
    required this.type,
    required this.units,
    required this.wallet,
    required this.overview,
  });

  final TransactionType type;
  final int units;
  final Wallet? wallet;
  final WalletOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final isAdjustment = type == TransactionType.adjustment;
    final wallet = this.wallet;
    final isCredit = wallet?.kind == WalletKind.credit;
    final kind = switch (type) {
      TransactionType.expense => AmountKind.expense,
      TransactionType.income => AmountKind.income,
      TransactionType.transfer => AmountKind.transfer,
      TransactionType.adjustment => AmountKind.neutral,
    };
    final minor = isAdjustment && wallet != null
        ? openingBalanceFromInput(wallet.kind, units * idrMinorPerUnit).minor
        : units * idrMinorPerUnit;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isAdjustment)
            Text(
              isCredit
                  ? l10n.transactionActualBillLabel
                  : l10n.transactionActualBalanceLabel,
              style: textTheme.bodySmall,
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AmountText(
              minor,
              key: TransactionFormKeys.amount,
              kind: units == 0 ? AmountKind.neutral : kind,
              colored: units != 0,
              style: textTheme.displaySmall,
            ),
          ),
          if (isAdjustment && wallet != null)
            Text(
              l10n.transactionAdjustmentInfo(
                formatRupiah(overview.balanceOf(wallet).minor),
                formatRupiah(
                  adjustmentDifference(
                    actual: Money(minor),
                    current: overview.balanceOf(wallet),
                  ).minor,
                  withPlus: true,
                ),
              ),
              key: TransactionFormKeys.adjustmentInfo,
              style: textTheme.bodySmall,
            ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

class _WalletChips extends StatelessWidget {
  const _WalletChips({
    required this.keyPrefix,
    required this.wallets,
    required this.selectedId,
    required this.onSelected,
    this.disabledId,
  });

  final String keyPrefix;
  final List<Wallet> wallets;
  final String? selectedId;

  /// Kantong asal di baris "Ke kantong" (tidak bisa transfer ke diri sendiri).
  final String? disabledId;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final wallet in wallets)
        ChoiceChip(
          key: TransactionFormKeys.walletKey(keyPrefix, wallet.id),
          avatar: MarkerView(
            marker: wallet.marker,
            fallback: walletKindIcon(wallet.kind),
            size: 24,
            color: markerColorFromToken(wallet.colorToken),
          ),
          label: Text(wallet.name),
          selected: wallet.id == selectedId,
          onSelected: onSelected == null || wallet.id == disabledId
              ? null
              : (_) => onSelected!(wallet.id),
        ),
    ],
  );
}

/// Grid kategori (keputusan Fillian 27 Des). Ketuk induk yang punya sub →
/// induk terpilih & baris sub muncul di bawah grid; ketuk sub → sub terpilih.
class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.all,
    required this.kind,
    required this.selectedId,
    required this.openParentId,
    required this.onSelected,
  });

  final List<Category> all;
  final CategoryKind kind;
  final String? selectedId;
  final String? openParentId;

  /// (kategori terpilih, induk yang baris sub-nya terbuka).
  final void Function(String id, String? openParentId)? onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tree = CategoryTree.build(all, kind);
    if (tree.branches.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => context.push(AppRoutes.categoryNewOf(kind.name)),
          icon: const TokenIcon(AppIcon.add, size: 20),
          label: Text(l10n.categoryAdd),
        ),
      );
    }
    final open = tree.branches
        .where((b) => b.category.id == openParentId && b.children.isNotEmpty)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.85,
          children: [
            for (final branch in tree.branches)
              _CategoryCell(
                category: branch.category,
                hasChildren: branch.children.isNotEmpty,
                selected:
                    branch.category.id == selectedId ||
                    branch.children.any((c) => c.id == selectedId),
                onTap: onSelected == null
                    ? null
                    : () => onSelected!(
                        branch.category.id,
                        branch.children.isEmpty ? null : branch.category.id,
                      ),
              ),
          ],
        ),
        if (open != null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in [open.category, ...open.children])
                ChoiceChip(
                  key: TransactionFormKeys.categoryKey('sub.${category.id}'),
                  label: Text(categoryDisplayName(category, l10n)),
                  selected: category.id == selectedId,
                  onSelected: onSelected == null
                      ? null
                      : (_) => onSelected!(category.id, open.category.id),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _CategoryCell extends StatelessWidget {
  const _CategoryCell({
    required this.category,
    required this.hasChildren,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool hasChildren;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final name = categoryDisplayName(category, context.l10n);
    final radius = BorderRadius.circular(tokens.shape.radiusMd);
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? tokens.colors.surfaceAlt : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? tokens.colors.accent : tokens.colors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          key: TransactionFormKeys.categoryKey(category.id),
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                MarkerView(
                  marker: category.marker,
                  fallback: AppIcon.category,
                  color: markerColorFromToken(category.colorToken),
                ),
                const SizedBox(height: 6),
                Text(
                  hasChildren ? '$name ›' : name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateChips extends StatelessWidget {
  const _DateChips({
    required this.date,
    required this.onChanged,
    required this.onPick,
  });

  final CalendarDate date;
  final ValueChanged<CalendarDate>? onChanged;
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = CalendarDate.today();
    final yesterday = today.addDays(-1);
    final other = date != today && date != yesterday;
    final pickedLabel = other
        ? MaterialLocalizations.of(context)
              .formatShortDate(DateTime(date.year, date.month, date.day))
        : l10n.transactionDatePick;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          key: TransactionFormKeys.today,
          label: Text(l10n.transactionDateToday),
          selected: date == today,
          onSelected: onChanged == null ? null : (_) => onChanged!(today),
        ),
        ChoiceChip(
          key: TransactionFormKeys.yesterday,
          label: Text(l10n.transactionDateYesterday),
          selected: date == yesterday,
          onSelected: onChanged == null ? null : (_) => onChanged!(yesterday),
        ),
        ChoiceChip(
          key: TransactionFormKeys.pickDate,
          avatar: const TokenIcon(AppIcon.calendar, size: 18),
          label: Text(pickedLabel),
          selected: other,
          onSelected: onPick == null ? null : (_) => onPick!(),
        ),
      ],
    );
  }
}
