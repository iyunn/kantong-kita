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

/// Catat transaksi (Tahap 2d-1, revisi mockup Fillian 27 Des) — dibuka dari ＋.
/// Halaman **tidak bergulir**; dari atas: tipe & nominal, baris Kantong
/// (5 terlihat, geser ke samping), panel Kategori | Sub Kategori (mengisi sisa
/// ruang, bergulir sendiri, ✏️ = kelola kategori), Catatan + tanggal, keypad.
/// Transfer: panel kategori diganti "Ke kantong" + biaya admin; Penyesuaian:
/// diganti saklar "Hitung ke saldo". Alur tercepat: nominal → kantong →
/// kategori → ＋.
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
  CalcExpression _amount = const CalcExpression.empty();
  String? _walletId;
  String? _toWalletId;

  /// Induk yang dipilih di panel Kategori.
  String? _parentId;

  /// Sub yang dipilih di panel Sub Kategori (`null` = induknya saja).
  String? _subId;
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

  String? get _categoryId => _subId ?? _parentId;

  /// Nominal hasil ketikan/hitungan, rupiah utuh; `null` = tidak bisa dihitung.
  int? get _units => _amount.evaluate();

  @override
  void dispose() {
    _note.dispose();
    _fee.dispose();
    super.dispose();
  }

  void _setType(TransactionType type) => setState(() {
    if (_type.categoryKind != type.categoryKind) {
      _parentId = null;
      _subId = null;
    }
    _type = type;
    _error = null;
  });

  /// Untuk penyesuaian: saldo sebenarnya dari ketikan (kartu kredit = tagihan,
  /// minus — sama dengan saldo awal kantong).
  Money _actualBalance(Wallet wallet, int units) =>
      openingBalanceFromInput(wallet.kind, units * idrMinorPerUnit);

  String? _validate(AppLocalizations l10n) {
    final units = _units;
    if (units == null || units < 0) return l10n.transactionAmountInvalid;
    if (_type != TransactionType.adjustment && units == 0) {
      return l10n.transactionAmountRequired;
    }
    final wallet = _walletById(_walletId);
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
          actual: _actualBalance(wallet, units),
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
    final units = _units!;
    final wallet = _walletById(_walletId)!;
    final amount = switch (_type) {
      TransactionType.adjustment => adjustmentDifference(
        actual: _actualBalance(wallet, units),
        current: widget.overview.balanceOf(wallet),
      ),
      _ => Money(units * idrMinorPerUnit),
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

  void _manageCategories() => context.push(AppRoutes.categoriesManage).ignore();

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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _AmountHeader(
                    type: _type,
                    expression: _amount,
                    units: _units,
                    wallet: _walletById(_walletId),
                    overview: widget.overview,
                  ),
                  _BoxedSection(
                    label: _type == TransactionType.transfer
                        ? l10n.transactionFromLabel
                        : l10n.transactionWalletLabel,
                    child: _WalletStrip(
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
                  ),
                  Expanded(child: _middle(l10n)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: TransactionFormKeys.note,
                            controller: _note,
                            enabled: !_busy,
                            textCapitalization: TextCapitalization.sentences,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(500),
                            ],
                            decoration: InputDecoration(
                              hintText: l10n.transactionNoteHint,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _DateButton(
                          date: _date,
                          onChanged: _busy
                              ? null
                              : (date) => setState(() => _date = date),
                          onPick: _busy ? null : _pickDate,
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
                  SafeArea(
                    top: false,
                    child: AmountPad(
                      value: _amount,
                      onChanged: (expression) {
                        if (_busy) return;
                        setState(() {
                          _amount = expression;
                          _error = null;
                        });
                      },
                      onSave: _save,
                      saving: _busy,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// Area tengah sesuai tipe.
  Widget _middle(AppLocalizations l10n) => switch (_type) {
    TransactionType.expense || TransactionType.income => _CategoryPanes(
      all: widget.categories,
      kind: _type.categoryKind!,
      parentId: _parentId,
      subId: _subId,
      onParent: _busy
          ? null
          : (id) => setState(() {
              _parentId = id;
              _subId = null;
              _error = null;
            }),
      onSub: _busy
          ? null
          : (id) => setState(() {
              _subId = _subId == id ? null : id;
              _error = null;
            }),
      onManage: _manageCategories,
    ),
    TransactionType.transfer => ListView(
      padding: EdgeInsets.zero,
      children: [
        _BoxedSection(
          label: l10n.transactionToLabel,
          child: _WalletStrip(
            keyPrefix: 'to',
            wallets: _wallets,
            selectedId: _toWalletId,
            disabledId: _walletId,
            onSelected: _busy
                ? null
                : (id) => setState(() {
                    _toWalletId = id;
                    _error = null;
                  }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: TextField(
            key: TransactionFormKeys.fee,
            controller: _fee,
            enabled: !_busy,
            keyboardType: TextInputType.number,
            inputFormatters: const [RupiahInputFormatter()],
            decoration: InputDecoration(
              labelText: l10n.transactionFeeLabel,
              prefixText: 'Rp ',
              isDense: true,
            ),
          ),
        ),
      ],
    ),
    TransactionType.adjustment => ListView(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      children: [
        SwitchListTile(
          key: TransactionFormKeys.affectsBalance,
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.transactionAffectsBalanceLabel),
          subtitle: Text(l10n.transactionAffectsBalanceHelper),
          value: _affectsBalance,
          onChanged: _busy
              ? null
              : (value) => setState(() => _affectsBalance = value),
        ),
      ],
    ),
  };
}

/// Key untuk test.
abstract final class TransactionFormKeys {
  static Key typeKey(TransactionType type) => Key('txForm.type.${type.name}');
  static Key walletKey(String prefix, String id) => Key('txForm.$prefix.$id');
  static Key categoryKey(String id) => Key('txForm.category.$id');
  static Key subKey(String id) => Key('txForm.sub.$id');
  static const manageCategories = Key('txForm.manageCategories');
  static const manageSubs = Key('txForm.manageSubs');
  static const amount = Key('txForm.amount');
  static const expression = Key('txForm.expression');
  static const adjustmentInfo = Key('txForm.adjustmentInfo');
  static const fee = Key('txForm.fee');
  static const note = Key('txForm.note');
  static const affectsBalance = Key('txForm.affectsBalance');
  static const date = Key('txForm.date');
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
    required this.expression,
    required this.units,
    required this.wallet,
    required this.overview,
  });

  final TransactionType type;
  final CalcExpression expression;

  /// Hasil hitungan; `null` = tidak bisa dihitung.
  final int? units;
  final Wallet? wallet;
  final WalletOverview overview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final isAdjustment = type == TransactionType.adjustment;
    final wallet = this.wallet;
    final value = units ?? 0;
    final valid = units != null && value >= 0;
    final kind = switch (type) {
      TransactionType.expense => AmountKind.expense,
      TransactionType.income => AmountKind.income,
      TransactionType.transfer => AmountKind.transfer,
      TransactionType.adjustment => AmountKind.neutral,
    };
    final minor = isAdjustment && wallet != null
        ? openingBalanceFromInput(wallet.kind, value * idrMinorPerUnit).minor
        : value * idrMinorPerUnit;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isAdjustment)
            Text(
              wallet?.kind == WalletKind.credit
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
              kind: value == 0 || !valid ? AmountKind.neutral : kind,
              colored: value != 0 && valid,
              style: textTheme.displaySmall,
            ),
          ),
          if (expression.hasOperators)
            Text(
              expression.display(),
              key: TransactionFormKeys.expression,
              style: textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          if (isAdjustment && wallet != null && valid)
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

/// Kotak bergaris dengan label di atas (mockup Fillian), opsional tombol ✏️.
class _BoxedSection extends StatelessWidget {
  const _BoxedSection({
    required this.label,
    required this.child,
    this.onEdit,
    this.editKey,
    this.expand = false,
    this.margin = const EdgeInsets.fromLTRB(12, 6, 12, 0),
  });

  final String label;
  final Widget child;
  final VoidCallback? onEdit;
  final Key? editKey;
  final EdgeInsets margin;

  /// Isi mengisi tinggi yang tersedia (panel kategori).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final header = Padding(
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
    );
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        border: Border.all(color: tokens.colors.line),
        borderRadius: BorderRadius.circular(tokens.shape.radiusMd),
      ),
      child: Column(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (expand) Expanded(child: child) else child,
        ],
      ),
    );
  }
}

/// Baris kantong: 5 terlihat, geser ke samping, tanpa scroll bar (keputusan
/// Fillian 27 Des).
class _WalletStrip extends StatelessWidget {
  const _WalletStrip({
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

  static const double _height = 76;
  static const int _visible = 5;
  static const double _gap = 6;
  static const double _padding = 8;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width =
          (constraints.maxWidth - _padding * 2 - _gap * (_visible - 1)) /
          _visible;
      return SizedBox(
        height: _height,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, 8),
            itemCount: wallets.length,
            separatorBuilder: (_, _) => const SizedBox(width: _gap),
            itemBuilder: (context, index) {
              final wallet = wallets[index];
              final disabled = wallet.id == disabledId;
              return SizedBox(
                width: width,
                child: _WalletTile(
                  key: TransactionFormKeys.walletKey(keyPrefix, wallet.id),
                  wallet: wallet,
                  selected: wallet.id == selectedId,
                  enabled: !disabled,
                  onTap: onSelected == null || disabled
                      ? null
                      : () => onSelected!(wallet.id),
                ),
              );
            },
          ),
        ),
      );
    },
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
          color: selected ? tokens.colors.surfaceAlt : Colors.transparent,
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
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  MarkerView(
                    marker: wallet.marker,
                    fallback: walletKindIcon(wallet.kind),
                    size: 30,
                    color: markerColorFromToken(wallet.colorToken),
                  ),
                  const SizedBox(height: 4),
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
  final ValueChanged<String>? onParent;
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
                      : () => onParent!(branch.category.id),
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
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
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
            expand: true,
            margin: const EdgeInsets.fromLTRB(12, 6, 3, 0),
            child: parents,
          ),
        ),
        Expanded(
          child: _BoxedSection(
            label: l10n.transactionSubCategoryLabel,
            onEdit: onManage,
            editKey: TransactionFormKeys.manageSubs,
            expand: true,
            margin: const EdgeInsets.fromLTRB(3, 6, 12, 0),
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
          color: selected ? tokens.colors.surfaceAlt : Colors.transparent,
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

/// Chip tanggal di samping Catatan: "Hari ini ▾" → Hari ini / Kemarin /
/// Pilih tanggal.
class _DateButton extends StatelessWidget {
  const _DateButton({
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
    final label = date == today
        ? l10n.transactionDateToday
        : date == yesterday
        ? l10n.transactionDateYesterday
        : MaterialLocalizations.of(context)
              .formatShortDate(DateTime(date.year, date.month, date.day));
    return PopupMenuButton<String>(
      key: TransactionFormKeys.date,
      enabled: onChanged != null,
      tooltip: l10n.transactionDateLabel,
      onSelected: (value) {
        switch (value) {
          case 'today':
            onChanged?.call(today);
          case 'yesterday':
            onChanged?.call(yesterday);
          default:
            onPick?.call();
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          key: TransactionFormKeys.today,
          value: 'today',
          child: Text(l10n.transactionDateToday),
        ),
        PopupMenuItem(
          key: TransactionFormKeys.yesterday,
          value: 'yesterday',
          child: Text(l10n.transactionDateYesterday),
        ),
        PopupMenuItem(
          key: TransactionFormKeys.pickDate,
          value: 'pick',
          child: Text(l10n.transactionDatePick),
        ),
      ],
      child: Chip(
        avatar: const TokenIcon(AppIcon.calendar, size: 18),
        label: Text('$label ▾'),
      ),
    );
  }
}
