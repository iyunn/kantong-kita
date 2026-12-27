import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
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

/// Catat transaksi (Tahap 2d-1d, revisi Fillian 27 Des) — dibuka dari ＋.
///
/// Atas: baris tanggal mingguan (SEN … MIN, geser = pekan sebelumnya, tanggal
/// depan tidak bisa dipilih), tipe (Keluar | Masuk | Transfer), lalu kolom
/// isian. Bawah: **area input** yang mengikuti kolom aktif — keypad
/// kalkulator yang mengisi ruang (Nominal / Biaya admin; tombol besar ">" /
/// ✓), kartu kategori (induk bersub → kartu sub + tombol kembali; sub wajib
/// dipilih), kartu kantong, atau tombol **Simpan** lebar (Catatan; tombol
/// kirim di keyboard juga menyimpan). Memilih kategori/kantong langsung
/// pindah ke kolom berikutnya.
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

  /// Kategori terpilih: induk tanpa sub, atau sub (induk bersub tidak bisa
  /// dipakai langsung — keputusan Fillian 27 Des).
  String? _categoryId;

  /// Induk yang sedang dibuka di area input (menampilkan kartu sub-nya).
  String? _browseParentId;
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
        if (_categoryById(_categoryId) == null) {
          return l10n.transactionCategoryRequired;
        }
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

  /// Pindah kolom aktif. Catatan hanya membuka keyboard bila [focusNote]
  /// (pindah otomatis sesudah memilih kantong tidak memunculkan keyboard).
  void _go(TransactionField field, {bool focusNote = true}) {
    if (_busy) return;
    setState(() {
      _field = field;
      _error = null;
      if (field == TransactionField.category) {
        // Sub terpilih → buka langsung kumpulan sub-nya.
        _browseParentId = _categoryById(_categoryId)?.parentId;
      }
    });
    if (field == TransactionField.note && focusNote) {
      _noteFocus.requestFocus();
    } else if (_noteFocus.hasFocus) {
      _noteFocus.unfocus();
    }
  }

  /// Sesudah memilih (kategori/kantong): langsung ke kolom berikutnya.
  void _advanceFrom(TransactionField field) {
    final order = _order;
    final index = order.indexOf(field);
    if (index >= 0 && index + 1 < order.length) {
      _go(order[index + 1], focusNote: false);
    }
  }

  /// Tombol ">" / ✓ / Simpan: semua kolom beres → simpan. Belum → kolom
  /// bermasalah berikutnya; bila tidak ada lagi di depan, kembali ke yang
  /// pertama dan tampilkan pesannya.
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
        _categoryId = null;
        _browseParentId = null;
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
      // Tanggal depan belum terjadi → tidak bisa dicatat.
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (picked != null && mounted) {
      setState(() => _date = CalendarDate.fromDateTime(picked));
    }
  }

  void _manageCategories() => context.push(AppRoutes.categoriesManage).ignore();

  void _tapCategory(Category category, bool hasChildren) {
    if (hasChildren) {
      setState(() => _browseParentId = category.id);
      return;
    }
    setState(() {
      _categoryId = category.id;
      _error = null;
    });
    _advanceFrom(TransactionField.category);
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
    final wallets = _wallets;

    return Scaffold(
      // Keyboard hanya untuk Catatan dan menutup area input (tombol kirim di
      // keyboard = Simpan); kolom isian di atas tidak ikut bergeser.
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
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    child: _inputArea(l10n),
                  ),
                ),
              ],
            ),
    );
  }

  /// Bagian atas: tanggal, tipe, kolom isian, pesan.
  Widget _fields(AppLocalizations l10n) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    const gap = SizedBox(height: 8);
    const hGap = SizedBox(width: 8);
    final units = _amount.evaluate();
    final validAmount = units != null && units >= 0;
    final value = units != null && units >= 0 ? units : 0;
    final feeUnits = _fee.evaluate() ?? 0;
    final category = _categoryById(_categoryId);
    final parent = _categoryById(category?.parentId);

    Widget walletContent(String? id) {
      final wallet = _walletById(id);
      return wallet == null
          ? const SizedBox.shrink()
          : _MarkerLabel(
              marker: MarkerView(
                marker: wallet.marker,
                fallback: walletKindIcon(wallet.kind),
                size: 24,
                color: markerColorFromToken(wallet.colorToken),
              ),
              label: wallet.name,
            );
    }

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

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _WeekStrip(
            selected: _date,
            onSelected: _busy ? null : (date) => setState(() => _date = date),
            onPickCalendar: _busy ? null : _pickDate,
          ),
          gap,
          _TypeSelector(selected: _type, onSelected: _busy ? null : _setType),
          const SizedBox(height: 12),
          _FieldBox(
            key: TransactionFormKeys.amountField,
            label: l10n.transactionAmountLabel,
            active: _field == TransactionField.amount,
            empty: false,
            onTap: () => _go(TransactionField.amount),
            trailing: _amount.hasOperators
                ? Text(
                    _amount.display(),
                    key: TransactionFormKeys.expression,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.colors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  )
                : null,
            child: FittedBox(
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
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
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
                              size: 24,
                              color: markerColorFromToken(category.colorToken),
                            ),
                            label: parent == null
                                ? categoryDisplayName(category, l10n)
                                : '${categoryDisplayName(parent, l10n)} › '
                                      '${categoryDisplayName(category, l10n)}',
                          ),
                  ),
                ),
                hGap,
                Expanded(
                  child: _FieldBox(
                    key: TransactionFormKeys.tagField,
                    label: l10n.transactionTagLabel,
                    hint: l10n.comingSoon,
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
          _FieldBox(
            label: l10n.transactionNoteLabel,
            active: _field == TransactionField.note,
            empty: false,
            onTap: () => _go(TransactionField.note),
            child: TextField(
              key: TransactionFormKeys.note,
              controller: _note,
              focusNode: _noteFocus,
              enabled: !_busy,
              textCapitalization: TextCapitalization.sentences,
              // Tombol kirim di keyboard = Simpan (keputusan Fillian 27 Des).
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _next(),
              inputFormatters: [LengthLimitingTextInputFormatter(500)],
              style: textTheme.bodyLarge,
              decoration: InputDecoration.collapsed(
                hintText: l10n.transactionNoteHint,
                hintStyle: textTheme.bodyLarge?.copyWith(
                  color: tokens.colors.textSecondary,
                ),
              ),
            ),
          ),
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

    Widget pad(
      Key key,
      CalcExpression value,
      void Function(CalcExpression) assign,
    ) => Align(
      key: key,
      alignment: Alignment.bottomCenter,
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
      TransactionField.category => _CategoryPicker(
        key: ValueKey('area.category.${_type.categoryKind?.name}'),
        all: widget.categories,
        kind: _type.categoryKind ?? CategoryKind.expense,
        selectedId: _categoryId,
        browseParentId: _browseParentId,
        onTap: _busy ? null : _tapCategory,
        onBack: () => setState(() => _browseParentId = null),
        onManage: _manageCategories,
      ),
      TransactionField.wallet => _WalletPicker(
        key: const ValueKey('area.from'),
        title: _isTransfer
            ? l10n.transactionFromLabel
            : l10n.transactionPickWalletHint,
        keyPrefix: 'from',
        wallets: _wallets,
        selectedId: _walletId,
        onSelected: _busy ? null : _selectWallet,
      ),
      TransactionField.toWallet => _WalletPicker(
        key: const ValueKey('area.to'),
        title: l10n.transactionToLabel,
        keyPrefix: 'to',
        wallets: _wallets,
        selectedId: _toWalletId,
        disabledId: _walletId,
        onSelected: _busy ? null : _selectToWallet,
      ),
      TransactionField.note => Align(
        key: const ValueKey('area.note'),
        alignment: Alignment.bottomCenter,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                key: TransactionFormKeys.save,
                onPressed: _busy ? null : _next,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.save),
              ),
            ),
          ),
        ),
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
  static Key dayKey(CalendarDate date) => Key('txForm.day.${date.toIso()}');
  static const categoryBack = Key('txForm.categoryBack');
  static const manageCategories = Key('txForm.manageCategories');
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
  static const weekTitle = Key('txForm.weekTitle');
  static const calendar = Key('txForm.calendar');
  static const save = Key('txForm.save');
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

/// Senin pada pekan [date] (pekan Senin–Minggu).
CalendarDate _weekStart(CalendarDate date) => date.addDays(1 - date.weekday);

/// Baris tanggal mingguan (referensi Fillian): judul bulan + ikon kalender,
/// lalu SEN … MIN. Geser ke kanan = pekan sebelumnya (tak terbatas, tanpa
/// scroll bar); tanggal depan tidak bisa dipilih; Sabtu & Minggu merah.
class _WeekStrip extends StatefulWidget {
  const _WeekStrip({
    required this.selected,
    required this.onSelected,
    required this.onPickCalendar,
  });

  final CalendarDate selected;
  final ValueChanged<CalendarDate>? onSelected;
  final VoidCallback? onPickCalendar;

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
  void didUpdateWidget(_WeekStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Tanggal dipilih dari kalender → tampilkan pekannya.
    final page = _pageOf(widget.selected);
    if (widget.selected != oldWidget.selected && page != _page) {
      // Lompat sesudah frame: di tengah build, onPageChanged (setState) gagal.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) _controller.jumpToPage(page);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _title(String locale) {
    final start = _thisWeek.addDays(-7 * _page);
    final end = start.addDays(6);
    DateTime dt(CalendarDate d) => DateTime(d.year, d.month, d.day);
    if (start.month == end.month) {
      return DateFormat.yMMMM(locale).format(dt(start));
    }
    final from = start.year == end.year
        ? DateFormat.MMM(locale).format(dt(start))
        : DateFormat.yMMM(locale).format(dt(start));
    return '$from – ${DateFormat.yMMM(locale).format(dt(end))}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _title(locale),
                key: TransactionFormKeys.weekTitle,
                style: textTheme.titleSmall,
              ),
            ),
            IconButton(
              key: TransactionFormKeys.calendar,
              visualDensity: VisualDensity.compact,
              tooltip: l10n.transactionDatePick,
              onPressed: widget.onPickCalendar,
              icon: const TokenIcon(AppIcon.calendar, size: 22),
            ),
          ],
        ),
        SizedBox(
          height: 54,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: PageView.builder(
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
  final ValueChanged<CalendarDate>? onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final today = CalendarDate.today();
    final dayName = DateFormat.E(locale);
    return Row(
      children: [
        for (var i = 0; i < 7; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Builder(
              builder: (context) {
                final date = start.addDays(i);
                final isSelected = date == selected;
                final isToday = date == today;
                final future = date.compareTo(today) > 0;
                final weekend = date.weekday >= DateTime.saturday;
                final color = isSelected
                    ? tokens.colors.textOnAccent
                    : weekend
                    ? tokens.colors.expense
                    : tokens.colors.textPrimary;
                final radius = BorderRadius.circular(tokens.shape.radiusMd);
                final onTap = future || onSelected == null
                    ? null
                    : () => onSelected!(date);
                return Opacity(
                  opacity: future ? 0.35 : 1,
                  child: Semantics(
                    button: true,
                    selected: isSelected,
                    enabled: !future,
                    child: Material(
                      color: isSelected
                          ? tokens.colors.accent
                          : tokens.colors.surfaceAlt,
                      shape: RoundedRectangleBorder(
                        borderRadius: radius,
                        side: isToday && !isSelected
                            ? BorderSide(color: tokens.colors.accent)
                            : BorderSide.none,
                      ),
                      child: InkWell(
                        key: TransactionFormKeys.dayKey(date),
                        borderRadius: radius,
                        onTap: onTap,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              dayName
                                  .format(
                                    DateTime(date.year, date.month, date.day),
                                  )
                                  .toUpperCase(),
                              style: textTheme.labelSmall?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${date.day}',
                              style: textTheme.titleMedium?.copyWith(
                                color: color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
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
    Color colorOf(TransactionType type) => switch (type) {
      TransactionType.income => tokens.colors.income,
      TransactionType.expense => tokens.colors.expense,
      _ => tokens.colors.transfer,
    };
    String labelOf(TransactionType type) => switch (type) {
      TransactionType.expense => l10n.transactionTypeShortExpense,
      TransactionType.income => l10n.transactionTypeShortIncome,
      _ => transactionTypeLabel(type, l10n),
    };
    final index = formTransactionTypes.indexOf(selected);
    final selectedColor = colorOf(selected);
    const duration = Duration(milliseconds: 200);

    return Container(
      height: 44,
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
                                ? colorOf(type)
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

/// Kolom isian: kotak isi lembut, label kecil di dalam, garis aksen saat
/// aktif. Isinya diatur area input di bawah (atau [child] sendiri).
class _FieldBox extends StatelessWidget {
  const _FieldBox({
    required this.label,
    required this.active,
    required this.empty,
    required this.onTap,
    required this.child,
    this.hint,
    this.trailing,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String? hint;
  final bool active;
  final bool empty;
  final bool enabled;
  final VoidCallback onTap;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final hint = this.hint;
    final trailing = this.trailing;
    return Semantics(
      button: true,
      selected: active,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.fromLTRB(14, 7, 14, 7),
            decoration: BoxDecoration(
              color: active
                  ? tokens.colors.accentSoft
                  : tokens.colors.surfaceAlt,
              borderRadius: BorderRadius.circular(tokens.shape.radiusMd),
              border: Border.all(
                color: active ? tokens.colors.accent : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelSmall?.copyWith(
                          color: active
                              ? tokens.colors.accent
                              : tokens.colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    ?trailing,
                  ],
                ),
                const SizedBox(height: 2),
                if (empty && hint != null)
                  Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(
                      color: tokens.colors.textSecondary,
                    ),
                  )
                else
                  child,
              ],
            ),
          ),
        ),
      ),
    );
  }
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

/// Judul area input: tombol kembali (opsional), judul, aksi (opsional).
class _PickerHeader extends StatelessWidget {
  const _PickerHeader({required this.title, this.leading, this.action});

  final String title;
  final Widget? leading;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    return Padding(
      padding: EdgeInsets.fromLTRB(leading == null ? 16 : 4, 4, 4, 4),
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
            ?action,
          ],
        ),
      ),
    );
  }
}

/// Grid kartu 4 kolom tanpa scroll bar (kantong & kategori).
class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
    child: GridView.count(
      crossAxisCount: 4,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.86,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: children,
    ),
  );
}

/// Kartu pilihan: penanda dalam kotak berwarna + nama; terpilih = aksen.
class _PickCard extends StatelessWidget {
  const _PickCard({
    required this.marker,
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    this.hasChildren = false,
    super.key,
  });

  final Widget marker;
  final String label;
  final bool selected;
  final bool enabled;

  /// Kategori induk yang punya sub: penanda › di pojok.
  final bool hasChildren;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.shape.radiusLg);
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
          color: selected ? tokens.colors.accentSoft : tokens.colors.surfaceAlt,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? tokens.colors.accent : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      marker,
                      const SizedBox(height: 6),
                      Text(
                        label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          height: 1.15,
                          fontWeight: selected ? FontWeight.w700 : null,
                        ),
                      ),
                    ],
                  ),
                ),
                if (hasChildren)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: TokenIcon(
                      AppIcon.chevronRight,
                      size: 14,
                      color: tokens.colors.textSecondary,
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

/// Kartu kantong (mockup Fillian): pilih = langsung ke kolom berikutnya.
class _WalletPicker extends StatelessWidget {
  const _WalletPicker({
    required this.title,
    required this.keyPrefix,
    required this.wallets,
    required this.selectedId,
    required this.onSelected,
    this.disabledId,
    super.key,
  });

  final String title;
  final String keyPrefix;
  final List<Wallet> wallets;
  final String? selectedId;

  /// Kantong asal di "Ke kantong" (tidak bisa transfer ke diri sendiri).
  final String? disabledId;
  final ValueChanged<String>? onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _PickerHeader(title: title),
      Expanded(
        child: _CardGrid(
          children: [
            for (final wallet in wallets)
              _PickCard(
                key: TransactionFormKeys.walletKey(keyPrefix, wallet.id),
                marker: MarkerView(
                  marker: wallet.marker,
                  fallback: walletKindIcon(wallet.kind),
                  size: 40,
                  color: markerColorFromToken(wallet.colorToken),
                ),
                label: wallet.name,
                selected: wallet.id == selectedId,
                enabled: wallet.id != disabledId,
                onTap: onSelected == null || wallet.id == disabledId
                    ? null
                    : () => onSelected!(wallet.id),
              ),
          ],
        ),
      ),
    ],
  );
}

/// Kartu kategori (revisi Fillian 27 Des): induk bersub → kumpulan kartu
/// sub dengan tombol kembali; sub wajib dipilih. ✏️ = kelola kategori.
class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.all,
    required this.kind,
    required this.selectedId,
    required this.browseParentId,
    required this.onTap,
    required this.onBack,
    required this.onManage,
    super.key,
  });

  final List<Category> all;
  final CategoryKind kind;
  final String? selectedId;
  final String? browseParentId;

  /// Kartu diketuk; argumen kedua = induk yang punya sub.
  final void Function(Category category, bool hasChildren)? onTap;
  final VoidCallback onBack;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tree = CategoryTree.build(all, kind);
    final branch = tree.branches
        .where((b) => b.category.id == browseParentId)
        .firstOrNull;

    Widget card(Category category, {required Key key, bool children = false}) =>
        _PickCard(
          key: key,
          marker: MarkerView(
            marker: category.marker,
            fallback: AppIcon.category,
            size: 40,
            color: markerColorFromToken(category.colorToken),
          ),
          label: categoryDisplayName(category, l10n),
          selected:
              category.id == selectedId ||
              (children &&
                  all.any(
                    (c) => c.id == selectedId && c.parentId == category.id,
                  )),
          hasChildren: children,
          onTap: onTap == null ? null : () => onTap!(category, children),
        );

    final manage = IconButton(
      key: TransactionFormKeys.manageCategories,
      tooltip: l10n.transactionManageCategories,
      onPressed: onManage,
      icon: const TokenIcon(AppIcon.edit, size: 20),
    );

    if (branch != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PickerHeader(
            leading: IconButton(
              key: TransactionFormKeys.categoryBack,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack,
              icon: const TokenIcon(AppIcon.back, size: 20),
            ),
            title: categoryDisplayName(branch.category, l10n),
            action: manage,
          ),
          Expanded(
            child: _CardGrid(
              children: [
                for (final child in branch.children)
                  card(child, key: TransactionFormKeys.subKey(child.id)),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PickerHeader(title: l10n.transactionPickCategoryHint, action: manage),
        Expanded(
          child: tree.branches.isEmpty
              ? Center(
                  child: TextButton(
                    onPressed: () =>
                        context.push(AppRoutes.categoryNewOf(kind.name)),
                    child: Text(l10n.categoryAdd),
                  ),
                )
              : _CardGrid(
                  children: [
                    for (final b in tree.branches)
                      card(
                        b.category,
                        key: TransactionFormKeys.categoryKey(b.category.id),
                        children: b.children.isNotEmpty,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
