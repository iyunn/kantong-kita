import 'dart:async';

import 'package:flutter/services.dart'
    show HapticFeedback, LengthLimitingTextInputFormatter;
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
import 'package:kantong_kita/features/transactions/presentation/transaction_delete.dart';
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

/// Tinggi satu baris kolom isian. Di layar sempit mengecil sampai
/// [_minFieldRowHeight] agar keypad selalu utuh (revisi Fillian 27 Des).
const double _fieldRowHeight = 64;
const double _minFieldRowHeight = 52;

/// Tinggi tetap pegangan laci (garis + "Perbesar"/"Perkecil").
const double _handleHeight = 32;

/// Jarak antar-kolom saat laci diturunkan.
const double _rowGap = 8;

/// Catat transaksi (Tahap 2d-1e, revisi Fillian 27 Des) — dibuka dari ＋.
///
/// Tetap di atas: baris tanggal mingguan (SEN … MIN) dan tipe (Keluar |
/// Masuk | Transfer). Di bawahnya **satu baris kolom isian** — hanya kolom
/// aktif yang terlihat; geser naik/turun atau ketuk titik di kanan untuk
/// pindah kolom. Sisa layar = **area input** yang mengikuti kolom aktif:
/// keypad kalkulator (Nominal / Biaya admin; tombol besar ">" / ✓), kartu
/// kategori (induk bersub → kartu sub + kembali; sub wajib), kartu kantong,
/// atau tombol Simpan (Catatan; tombol kirim keyboard juga menyimpan).
class TransactionFormScreen extends ConsumerWidget {
  const TransactionFormScreen({
    this.transactionId,
    this.initialDate,
    this.initialWalletId,
    super.key,
  });

  /// Diisi = **ubah transaksi** (ketuk baris di tab Transaksi, Tahap 2d-2a-2).
  final String? transactionId;

  /// Catat baru dari tab Kalender (Tahap 2d-2c-2): tanggal & kantong awal.
  final CalendarDate? initialDate;
  final String? initialWalletId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = transactionId;
    final overview = ref.watch(walletOverviewProvider);
    final categories = ref.watch(categoriesProvider);
    final existing = id == null ? null : ref.watch(transactionProvider(id));
    final title = id == null ? l10n.addSheetTitle : l10n.transactionEditTitle;

    final wallets = overview.value;
    final all = categories.value;
    final initial = existing?.value;
    if (wallets == null || all == null || (id != null && initial == null)) {
      final failed =
          overview.hasError ||
          categories.hasError ||
          (existing?.hasError ?? false);
      return Scaffold(
        appBar: AppBar(title: Text(title)),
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
                    if (id != null) ref.invalidate(transactionProvider(id));
                  },
                )
              : const CircularProgressIndicator(),
        ),
      );
    }
    // Penyesuaian saldo diubah dari halaman kantong (Tahap 2d-2b).
    if (initial?.type == TransactionType.adjustment) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: EmptyState(
            icon: AppIcon.adjustment,
            message: l10n.transactionsAdjustmentNotEditable,
          ),
        ),
      );
    }
    return _TransactionForm(
      overview: wallets,
      categories: all,
      initial: initial,
      initialDate: initialDate,
      initialWalletId: initialWalletId,
    );
  }
}

class _TransactionForm extends ConsumerStatefulWidget {
  const _TransactionForm({
    required this.overview,
    required this.categories,
    this.initial,
    this.initialDate,
    this.initialWalletId,
  });

  final WalletOverview overview;
  final List<Category> categories;

  /// Transaksi yang diubah; `null` = catat baru.
  final Transaction? initial;

  /// Catat baru: tanggal & kantong awal (dari tab Kalender).
  final CalendarDate? initialDate;
  final String? initialWalletId;

  @override
  ConsumerState<_TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<_TransactionForm>
    with SingleTickerProviderStateMixin {
  TransactionType _type = TransactionType.expense;
  TransactionField _field = TransactionField.amount;
  CalcExpression _amount = const CalcExpression.empty();
  CalcExpression _fee = const CalcExpression.empty();
  String? _walletId;
  String? _toWalletId;

  /// Kategori terpilih: induk tanpa sub, atau sub (induk bersub tidak bisa
  /// dipakai langsung — keputusan Fillian 27 Des).
  String? _categoryId;

  /// Pilihan user: area input kecil → **semua kolom isian terlihat**
  /// (bawaan, Fillian 27 Des) atau area input besar → satu kolom aktif.
  bool _drawerOpen = true;

  /// Mengetik Catatan saat semua kolom terlihat: sementara diperbesar agar
  /// kolom Catatan tidak tertutup keyboard; kembali saat selesai.
  bool _compactForNote = false;

  /// 0 = area input besar (satu kolom), 1 = area input kecil (semua kolom).
  /// Mengikuti jari saat pegangan ditarik, lalu menempel ke 0/1.
  late final AnimationController _drawer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  CalendarDate _date = CalendarDate.today();

  /// Jam transaksi (bawaan = saat form dibuka; bisa diubah) — menentukan
  /// urutan transaksi dalam sehari (Tahap 2d-1g).
  TimeOfDay _time = TimeOfDay.now();
  final _note = TextEditingController();
  final _noteFocus = FocusNode();

  bool _busy = false;

  /// Pesan masalah, tampil **di dalam kolom bermasalah** (garis merah) agar
  /// tidak mendorong keypad (revisi Fillian 27 Des). Gagal menyimpan →
  /// kolom Catatan (tempat tombol Simpan).
  ({TransactionField field, String message})? _error;

  /// Tinggi baris kolom isian saat ini (lihat [_fieldRowHeight]); diatur
  /// ulang tiap tata letak.
  double _rowHeight = _fieldRowHeight;

  @override
  void initState() {
    super.initState();
    if (widget.initial case final t?) {
      _type = t.type;
      _amount = CalcExpression.ofUnits(minorToRupiah(t.amount.minor));
      _walletId = t.walletId;
      _toWalletId = t.toWalletId;
      _categoryId = t.categoryId;
      if (t.type == TransactionType.transfer && t.fee.minor > 0) {
        _fee = CalcExpression.ofUnits(minorToRupiah(t.fee.minor));
      }
      _date = t.occurredOn;
      _time = TimeOfDay.fromDateTime(t.occurredAt.toLocal());
      _note.text = t.note ?? '';
    } else {
      if (widget.initialDate case final date?) _date = date;
      // Kantong awal hanya bila masih bisa dipilih (tidak diarsipkan).
      final wallet = _walletById(widget.initialWalletId);
      if (wallet != null && !wallet.archived) _walletId = wallet.id;
    }
    _noteFocus.addListener(() {
      if (_noteFocus.hasFocus) {
        // Ketuk langsung kolom Catatan → jadi kolom aktif.
        if (_field != TransactionField.note) {
          setState(() => _field = TransactionField.note);
        }
        // Keyboard akan muncul: tampilkan Catatan di paling atas.
        if (_drawer.value > 0) {
          _compactForNote = true;
          unawaited(_drawer.animateTo(0, curve: Curves.easeOutCubic));
        }
      } else if (_compactForNote) {
        _compactForNote = false;
        if (_drawerOpen && mounted) {
          unawaited(_drawer.animateTo(1, curve: Curves.easeOutCubic));
        }
      }
    });
  }

  @override
  void dispose() {
    _note.dispose();
    _noteFocus.dispose();
    _drawer.dispose();
    super.dispose();
  }

  /// Kantong aktif, urut tampil layar Kantong. Ubah transaksi lama di kantong
  /// yang sudah diarsipkan: kantong itu tetap ada agar tidak wajib diganti.
  List<Wallet> get _wallets => [
    for (final section in widget.overview.sections) ...section.wallets,
    for (final wallet in widget.overview.archived)
      if (wallet.id == widget.initial?.walletId ||
          wallet.id == widget.initial?.toWalletId)
        wallet,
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

  /// Baris tampilan: transfer menaruh Dari | Ke dalam satu baris.
  List<List<TransactionField>> get _rows => _isTransfer
      ? const [
          [TransactionField.amount],
          [TransactionField.wallet, TransactionField.toWallet],
          [TransactionField.fee],
          [TransactionField.note],
        ]
      : const [
          [TransactionField.amount],
          [TransactionField.category],
          [TransactionField.wallet],
          [TransactionField.note],
        ];

  int _rowOf(TransactionField field) =>
      _rows.indexWhere((row) => row.contains(field));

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
    });
    if (field == TransactionField.note && focusNote) {
      _noteFocus.requestFocus();
    } else if (_noteFocus.hasFocus) {
      _noteFocus.unfocus();
    }
  }

  /// Tinggi semua kolom bertumpuk (laci turun penuh).
  double get _allRowsHeight =>
      _rows.length * _rowHeight + (_rows.length - 1) * _rowGap;

  /// Tarik pegangan: laci mengikuti jari.
  void _dragDrawer(double delta) {
    if (_busy) return;
    if (_noteFocus.hasFocus) _noteFocus.unfocus();
    _compactForNote = false;
    final travel = _allRowsHeight - _rowHeight;
    _drawer.value = (_drawer.value + delta / travel).clamp(0.0, 1.0);
  }

  /// Lepas pegangan: menempel ke buka/tutup sesuai arah & kecepatan.
  void _releaseDrawer(double velocity) {
    if (velocity.abs() > 300) {
      _settleDrawer(open: velocity > 0);
    } else {
      _settleDrawer(open: _drawer.value > 0.5);
    }
  }

  void _settleDrawer({required bool open}) {
    if (_busy) return;
    if (open && _noteFocus.hasFocus) _noteFocus.unfocus();
    _compactForNote = false;
    setState(() => _drawerOpen = open);
    unawaited(_drawer.animateTo(open ? 1 : 0, curve: Curves.easeOutCubic));
  }

  /// Area input besar: geser baris kolom isian naik/turun = kolom
  /// berikutnya/sebelumnya.
  void _swipeRows(double velocity) {
    if (_drawer.value > 0 || velocity.abs() < 200) return;
    final rows = _rows;
    final index = _rowOf(_field) + (velocity < 0 ? 1 : -1);
    if (index < 0 || index >= rows.length) return;
    _go(rows[index].first, focusNote: false);
  }

  /// Sesudah memilih (kategori/kantong): langsung ke kolom berikutnya.
  void _advanceFrom(TransactionField field) {
    final order = _order;
    final index = order.indexOf(field);
    if (index >= 0 && index + 1 < order.length) {
      _go(order[index + 1], focusNote: false);
    }
  }

  /// Tombol ">" / Simpan, seperti Tab: ke kolom wajib berikutnya yang belum
  /// diisi; bila semua di depan sudah beres → ke Catatan (kolom terakhir,
  /// tidak dilewati — Fillian 27 Des). Di Catatan: simpan bila semua beres,
  /// bila belum kembali ke kolom bermasalah pertama + pesannya.
  void _next() {
    final l10n = context.l10n;
    final order = _order;
    final current = order.indexOf(_field);
    final last = order.last;
    if (_field != last) {
      final ahead = order
          .skip(current + 1)
          .where((field) => _problemFor(field, l10n) != null)
          .firstOrNull;
      _go(ahead ?? last);
      return;
    }
    if (_complete(l10n)) {
      _save().ignore();
      return;
    }
    final first = order.firstWhere((f) => _problemFor(f, l10n) != null);
    _go(first);
    setState(() => _error = (field: first, message: _problemFor(first, l10n)!));
  }

  void _setType(TransactionType type) {
    if (_busy || type == _type) return;
    setState(() {
      if (_type.categoryKind != type.categoryKind) _categoryId = null;
      _type = type;
      _error = null;
    });
    if (!_order.contains(_field)) _go(TransactionField.amount);
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    // Diambil sebelum menunggu: daftar & saldo tetap dimuat ulang walau form
    // sudah tertutup.
    final container = ProviderScope.containerOf(context, listen: false);
    for (final field in _order) {
      final message = _problemFor(field, l10n);
      if (message != null) {
        setState(() => _error = (field: field, message: message));
        return;
      }
    }
    final input = TransactionInput(
      type: _type,
      amount: Money.units(_amount.evaluate()!),
      walletId: _walletId!,
      toWalletId: _isTransfer ? _toWalletId : null,
      fee: _isTransfer ? Money.units(_fee.evaluate()!) : Money.zero,
      categoryId: _isTransfer ? null : _categoryId,
      occurredOn: _date,
      occurredAt: occurredAtWithTime(_date, _time.hour, _time.minute),
      note: _note.text,
    );

    _noteFocus.unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final editing = widget.initial;
    try {
      final repository = ref.read(transactionRepositoryProvider);
      if (editing == null) {
        await repository.createTransaction(input);
      } else {
        await repository.updateTransaction(editing.id, input);
      }
    } on RepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = (
            field: TransactionField.note,
            message: error.failure == RepositoryFailure.network
                ? l10n.errorNetwork
                : l10n.errorSaveFailed,
          );
        });
      }
      return;
    }
    // Saldo kantong & daftar transaksi berubah → muat ulang.
    refreshAfterTransactionChange(container);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.transactionSaved)));
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  /// 🗑 di form ubah: sama dengan geser-hapus di daftar (Urungkan 5 detik).
  Future<void> _delete() async {
    final editing = widget.initial;
    if (_busy || editing == null) return;
    _noteFocus.unfocus();
    setState(() => _busy = true);
    final deleted = await deleteTransactionWithUndo(context, editing.id);
    if (!mounted) return;
    if (!deleted) {
      setState(() => _busy = false);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.transactions);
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

  Future<void> _pickTime() async {
    if (_busy) return;
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      // Format 24 jam seperti jam di HP Indonesia pada umumnya.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  void _manageCategories() => context.push(AppRoutes.categoriesManage).ignore();

  /// Induk yang punya sub tidak bisa dipilih (sub wajib) — hanya judul.
  void _tapCategory(Category category) {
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
      // Keyboard (Catatan) menutup area input saja; baris kolom isian ada di
      // atas sehingga tetap terlihat. Tombol kirim keyboard = Simpan.
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(
          widget.initial == null
              ? l10n.addSheetTitle
              : l10n.transactionEditTitle,
        ),
        actions: [
          if (widget.initial != null)
            IconButton(
              key: TransactionFormKeys.delete,
              tooltip: l10n.deleteAction,
              onPressed: _busy ? null : () => unawaited(_delete()),
              icon: const TokenIcon(AppIcon.delete),
            ),
        ],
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _WeekStrip(
                        selected: _date,
                        onSelected: _busy
                            ? null
                            : (date) => setState(() => _date = date),
                        onPickCalendar: _busy ? null : _pickDate,
                        time: _time,
                        onPickTime: _busy ? null : _pickTime,
                      ),
                      const SizedBox(height: 12),
                      _TypeSelector(
                        selected: _type,
                        onSelected: _busy ? null : _setType,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  // Geser kanan/kiri di kolom isian & area input = ganti tipe
                  // (jari tidak perlu naik ke atas — Fillian 27 Des).
                  child: GestureDetector(
                    key: TransactionFormKeys.typeSwipe,
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragEnd: (details) =>
                        _swipeType(details.primaryVelocity ?? 0),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        _rowHeight = _fitRowHeight(constraints.maxHeight);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              child: AnimatedBuilder(
                                animation: _drawer,
                                builder: (context, _) => _fieldRows(l10n),
                              ),
                            ),
                            AnimatedBuilder(
                              animation: _drawer,
                              builder: (context, _) => _DrawerHandle(
                                progress: _drawer.value,
                                onTap: () => _settleDrawer(open: !_drawerOpen),
                                onDragUpdate: _dragDrawer,
                                onDragEnd: _releaseDrawer,
                              ),
                            ),
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 160),
                                child: _inputArea(l10n),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  /// Geser ke kiri = tipe berikutnya (Keluar → Masuk → Transfer), ke kanan =
  /// sebelumnya; berhenti di ujung (tidak berputar).
  void _swipeType(double velocity) {
    if (_busy || velocity.abs() < 300) return;
    final index = formTransactionTypes.indexOf(_type);
    if (index < 0) return;
    final next = index + (velocity < 0 ? 1 : -1);
    if (next < 0 || next >= formTransactionTypes.length) return;
    HapticFeedback.selectionClick().ignore();
    _setType(formTransactionTypes[next]);
  }

  /// Tinggi baris kolom isian agar semua kolom + pegangan + keypad (ukuran
  /// tombol minimum) muat di [space] tanpa digulir; 52–64dp.
  double _fitRowHeight(double space) {
    final rows = _rows.length;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final forRows = space - _handleHeight - AmountPad.minHeight - bottomInset;
    final fit = (forRows - (rows - 1) * _rowGap) / rows;
    return fit.clamp(_minFieldRowHeight, _fieldRowHeight).toDouble();
  }

  /// Kolom isian + titik penanda. Area input kecil (bawaan) → semua kolom
  /// bertumpuk; area input besar → hanya kolom aktif (geser naik/turun /
  /// ketuk titik untuk pindah).
  Widget _fieldRows(AppLocalizations l10n) {
    final tokens = context.tokens;
    final rows = _rows;
    final active = _rowOf(_field);
    final t = _drawer.value;
    final full = _allRowsHeight;
    final rowHeight = _rowHeight;
    final height = rowHeight + (full - rowHeight) * t;
    // Semua kolom selalu dibangun bertumpuk (kolom Catatan tidak dibangun
    // ulang → fokus & keyboard tetap), dipotong setinggi posisi laci; saat
    // area input besar, kolom aktif digeser ke atas.
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: GestureDetector(
              key: TransactionFormKeys.rows,
              behavior: HitTestBehavior.translucent,
              onVerticalDragEnd: t > 0
                  ? null
                  : (details) => _swipeRows(details.primaryVelocity ?? 0),
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: full,
                  maxHeight: full,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: active * (rowHeight + _rowGap)),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    builder: (context, offset, child) => Transform.translate(
                      offset: Offset(0, -(1 - t) * offset),
                      child: child,
                    ),
                    child: Column(
                      key: TransactionFormKeys.allFields,
                      children: [
                        for (var i = 0; i < rows.length; i++) ...[
                          if (i > 0) const SizedBox(height: _rowGap),
                          SizedBox(
                            height: rowHeight,
                            child: _fieldRow(rows[i], l10n),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          // Titik penanda: ketuk = lompat ke kolom itu.
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < rows.length; i++)
                GestureDetector(
                  key: TransactionFormKeys.stepKey(rows[i].first),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _go(rows[i].first),
                  child: SizedBox(
                    width: 16,
                    height: 15,
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 6,
                        height: i == active ? 13 : 6,
                        decoration: BoxDecoration(
                          color: i == active
                              ? tokens.colors.accent
                              : tokens.colors.lineStrong,
                          borderRadius: BorderRadius.circular(3),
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

  /// Isi satu baris kolom isian.
  Widget _fieldRow(List<TransactionField> row, AppLocalizations l10n) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    const hGap = SizedBox(width: 8);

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

    String? errorOf(TransactionField field) =>
        _error?.field == field ? _error?.message : null;

    Widget walletBox() => _FieldBox(
      key: TransactionFormKeys.walletField,
      error: errorOf(TransactionField.wallet),
      label: _isTransfer
          ? l10n.transactionFromLabel
          : l10n.transactionWalletLabel,
      hint: l10n.transactionPickWalletHint,
      active: _field == TransactionField.wallet,
      empty: _walletById(_walletId) == null,
      onTap: () => _go(TransactionField.wallet),
      child: walletContent(_walletId),
    );

    switch (row.first) {
      case TransactionField.amount:
        final units = _amount.evaluate();
        final validAmount = units != null && units >= 0;
        final value = units != null && units >= 0 ? units : 0;
        return _FieldBox(
          key: TransactionFormKeys.amountField,
          error: errorOf(TransactionField.amount),
          label: l10n.transactionAmountLabel,
          active: _field == TransactionField.amount,
          empty: false,
          onTap: () => _go(TransactionField.amount),
          trailing: _amount.hasOperators
              ? Flexible(
                  child: Text(
                    _amount.display(),
                    key: TransactionFormKeys.expression,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.colors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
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
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      case TransactionField.category:
        final category = _categoryById(_categoryId);
        final parent = _categoryById(category?.parentId);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: _FieldBox(
                key: TransactionFormKeys.categoryField,
                error: errorOf(TransactionField.category),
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
        );
      case TransactionField.wallet || TransactionField.toWallet:
        if (!_isTransfer) return walletBox();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: walletBox()),
            hGap,
            Expanded(
              child: _FieldBox(
                key: TransactionFormKeys.toWalletField,
                error: errorOf(TransactionField.toWallet),
                label: l10n.transactionToLabel,
                hint: l10n.transactionPickWalletHint,
                active: _field == TransactionField.toWallet,
                empty: _walletById(_toWalletId) == null,
                onTap: () => _go(TransactionField.toWallet),
                child: walletContent(_toWalletId),
              ),
            ),
          ],
        );
      case TransactionField.fee:
        final feeUnits = _fee.evaluate() ?? 0;
        return _FieldBox(
          key: TransactionFormKeys.feeField,
          error: errorOf(TransactionField.fee),
          label: l10n.transactionFeeLabel,
          active: _field == TransactionField.fee,
          empty: false,
          onTap: () => _go(TransactionField.fee),
          child: AmountText(
            Money.units(feeUnits < 0 ? 0 : feeUnits).minor,
            key: TransactionFormKeys.fee,
            style: textTheme.bodyLarge,
          ),
        );
      case TransactionField.note:
        return _FieldBox(
          label: l10n.transactionNoteOptionalLabel,
          error: errorOf(TransactionField.note),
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
            // Tanpa garis & latar dari tema (bug 2d-1d: kotak lonjong).
            decoration: InputDecoration(
              isCollapsed: true,
              isDense: true,
              // Tanpa jarak dalam dari tema (16dp) agar muat di baris 64dp.
              contentPadding: EdgeInsets.zero,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              hintText: l10n.transactionNoteHint,
              hintStyle: textTheme.bodyLarge?.copyWith(
                color: tokens.colors.textSecondary,
              ),
            ),
          ),
        );
    }
  }

  /// Area input bawah, sesuai kolom aktif.
  Widget _inputArea(AppLocalizations l10n) {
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
          // Keypad tidak pernah di kolom terakhir: selalu ">".
          onSubmit: _next,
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
        onTap: _busy ? null : _tapCategory,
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

  /// Titik penanda baris kolom isian (ketuk = lompat ke kolom itu).
  static Key stepKey(TransactionField field) =>
      Key('txForm.step.${field.name}');
  static const rows = Key('txForm.rows');
  static const typeSwipe = Key('txForm.typeSwipe');
  static const weekPager = Key('txForm.weekPager');
  static const allFields = Key('txForm.allFields');
  static const drawerHandle = Key('txForm.drawerHandle');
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
  static const timeChip = Key('txForm.timeChip');
  static const time = Key('txForm.time');
  static const calendar = Key('txForm.calendar');
  static const save = Key('txForm.save');
  static const delete = Key('txForm.delete');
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

/// Jam 24 jam, mis. "07:05".
String formatTime24(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// Senin pada pekan [date] (pekan Senin–Minggu).
CalendarDate _weekStart(CalendarDate date) => date.addDays(1 - date.weekday);

/// Baris tanggal mingguan, gaya referensi Fillian: judul bulan di kiri
/// ("Desember 2026"), jam transaksi + ikon kalender di kanan, kartu hari
/// dengan pita nama hari di atas dan angka di bawah. Geser ke kanan = pekan
/// sebelumnya (tak terbatas, tanpa scroll bar); tanggal depan abu-abu &
/// tidak bisa dipilih; Sabtu & Minggu merah.
class _WeekStrip extends StatefulWidget {
  const _WeekStrip({
    required this.selected,
    required this.onSelected,
    required this.onPickCalendar,
    required this.time,
    required this.onPickTime,
  });

  final CalendarDate selected;
  final ValueChanged<CalendarDate>? onSelected;
  final VoidCallback? onPickCalendar;
  final TimeOfDay time;
  final VoidCallback? onPickTime;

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

  /// Bulan pekan yang tampil: "Desember 2026", atau "Nov – Des 2026" bila
  /// pekannya melewati pergantian bulan.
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
    final tokens = context.tokens;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 40,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _title(locale),
                  key: TransactionFormKeys.weekTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              Semantics(
                button: true,
                label: l10n.transactionTimeLabel,
                child: InkWell(
                  key: TransactionFormKeys.timeChip,
                  borderRadius: BorderRadius.circular(tokens.shape.radiusSm),
                  onTap: widget.onPickTime,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TokenIcon(
                          AppIcon.clock,
                          size: 20,
                          color: tokens.colors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          formatTime24(widget.time),
                          key: TransactionFormKeys.time,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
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
  final ValueChanged<CalendarDate>? onSelected;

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
  final ValueChanged<CalendarDate>? onSelected;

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
    final onTap = future || onSelected == null ? null : () => onSelected!(date);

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

/// Kolom isian: kotak isi lembut setinggi barisnya, label kecil di dalam,
/// garis aksen saat aktif.
class _FieldBox extends StatelessWidget {
  const _FieldBox({
    required this.label,
    required this.active,
    required this.empty,
    required this.onTap,
    required this.child,
    this.hint,
    this.error,
    this.trailing,
    this.enabled = true,
    super.key,
  });

  final String label;
  final String? hint;

  /// Pesan masalah: garis merah + pesan di samping label.
  final String? error;
  final bool active;
  final bool empty;
  final bool enabled;
  final VoidCallback onTap;

  /// Di kanan label (mis. hitungan kalkulator).
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final hint = this.hint;
    final error = this.error;
    final trailing = this.trailing;
    final labelColor = error != null
        ? tokens.colors.danger
        : active
        ? tokens.colors.accent
        : tokens.colors.textSecondary;
    final labelStyle = textTheme.labelSmall?.copyWith(
      color: labelColor,
      fontWeight: FontWeight.w600,
    );
    final labelText = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: labelStyle,
    );
    return Semantics(
      button: true,
      selected: active,
      enabled: enabled,
      label: error == null ? label : '$label, $error',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: enabled ? 1 : 0.5,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: active
                  ? tokens.colors.accentSoft
                  : tokens.colors.surfaceAlt,
              borderRadius: BorderRadius.circular(tokens.shape.radiusMd),
              border: Border.all(
                color: error != null
                    ? tokens.colors.danger
                    : active
                    ? tokens.colors.accent
                    : tokens.colors.line,
                width: active || error != null ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    if (error == null)
                      Expanded(child: labelText)
                    else ...[
                      Flexible(child: labelText),
                      Text(' · ', style: labelStyle),
                      Expanded(
                        flex: 3,
                        child: Text(
                          error,
                          key: TransactionFormKeys.error,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: labelStyle,
                        ),
                      ),
                    ],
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

/// Pegangan laci area input: tarik = laci mengikuti jari (lepas → menempel);
/// ketuk = Perbesar / Perkecil area input (Fillian 27 Des).
class _DrawerHandle extends StatelessWidget {
  const _DrawerHandle({
    required this.progress,
    required this.onTap,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  /// 0 = tertutup, 1 = terbuka.
  final double progress;
  final VoidCallback onTap;
  final ValueChanged<double> onDragUpdate;
  final ValueChanged<double> onDragEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final open = progress > 0.5;
    // Semua kolom terlihat → area input kecil → "Perbesar" (tarik ke atas).
    final label = open
        ? l10n.transactionInputEnlarge
        : l10n.transactionInputShrink;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        key: TransactionFormKeys.drawerHandle,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onVerticalDragUpdate: (details) =>
            onDragUpdate(details.primaryDelta ?? 0),
        onVerticalDragEnd: (details) => onDragEnd(details.primaryVelocity ?? 0),
        child: SizedBox(
          height: _handleHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: tokens.colors.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 2),
              // Tinggi pegangan tetap: tulisan mengecil bila huruf HP besar.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: tokens.colors.textSecondary),
                    ),
                    const SizedBox(width: 2),
                    Transform.rotate(
                      angle: progress * 3.14159265,
                      child: TokenIcon(
                        AppIcon.chevronDown,
                        size: 14,
                        color: tokens.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Judul area input + aksi (opsional).
class _PickerHeader extends StatelessWidget {
  const _PickerHeader({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 4, 4),
    child: SizedBox(
      height: 40,
      child: Row(
        children: [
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

/// Grid kartu 4 kolom tanpa scroll bar (kantong).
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
      childAspectRatio: 0.9,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: children,
    ),
  );
}

/// Kartu pilihan bergaris tepi: penanda di tengah + nama (kecil, tanpa
/// memotong kata); terpilih = latar & garis aksen.
class _PickCard extends StatelessWidget {
  const _PickCard({
    required this.marker,
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    super.key,
  });

  final Widget marker;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.shape.radiusLg);
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      height: 1.15,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    );
    // Satu kata panjang ("Transportasi") dikecilkan, bukan dipotong.
    final text = label.contains(' ')
        ? Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: style,
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1, style: style),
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
          color: selected ? tokens.colors.accentSoft : tokens.colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: selected ? tokens.colors.accent : tokens.colors.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  marker,
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: Center(child: text),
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
                  size: 36,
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

/// Daftar kategori seperti halaman Kategori (Fillian 27 Des): satu kartu per
/// induk (sudut 6), bergulir di area input. Induk yang punya sub = dropdown
/// (tertutup, ⌄ di kanan); dibuka → sub menjorok di bawahnya. Sub wajib
/// dipilih. ✏️ = kelola kategori.
class _CategoryPicker extends StatefulWidget {
  const _CategoryPicker({
    required this.all,
    required this.kind,
    required this.selectedId,
    required this.onTap,
    required this.onManage,
    super.key,
  });

  final List<Category> all;
  final CategoryKind kind;
  final String? selectedId;
  final ValueChanged<Category>? onTap;
  final VoidCallback onManage;

  @override
  State<_CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<_CategoryPicker> {
  /// Induk yang dropdown-nya terbuka; induk dari sub terpilih terbuka sejak
  /// awal.
  late final Set<String> _expanded = {
    ?widget.all.where((c) => c.id == widget.selectedId).firstOrNull?.parentId,
  };

  void _toggle(String id) => setState(() {
    if (!_expanded.remove(id)) _expanded.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final tree = CategoryTree.build(widget.all, widget.kind);
    final onTap = widget.onTap;

    Widget row(Category category, {required Key key, bool sub = false}) =>
        _CategoryRow(
          key: key,
          category: category,
          indented: sub,
          selected: category.id == widget.selectedId,
          onTap: onTap == null ? null : () => onTap(category),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PickerHeader(
          title: l10n.transactionPickCategoryHint,
          action: IconButton(
            key: TransactionFormKeys.manageCategories,
            tooltip: l10n.transactionManageCategories,
            onPressed: widget.onManage,
            icon: const TokenIcon(AppIcon.edit, size: 20),
          ),
        ),
        Expanded(
          child: tree.branches.isEmpty
              ? Center(
                  child: TextButton(
                    onPressed: () =>
                        context.push(AppRoutes.categoryNewOf(widget.kind.name)),
                    child: Text(l10n.categoryAdd),
                  ),
                )
              : ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      for (final branch in tree.branches)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            margin: EdgeInsets.zero,
                            clipBehavior: Clip.antiAlias,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                              side: BorderSide(color: tokens.colors.line),
                            ),
                            child: branch.children.isEmpty
                                ? row(
                                    branch.category,
                                    key: TransactionFormKeys.categoryKey(
                                      branch.category.id,
                                    ),
                                  )
                                : _dropdown(branch, row),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _dropdown(
    CategoryBranch branch,
    Widget Function(Category, {required Key key, bool sub}) row,
  ) {
    final tokens = context.tokens;
    final id = branch.category.id;
    final open = _expanded.contains(id);
    return Column(
      children: [
        _CategoryRow(
          key: TransactionFormKeys.categoryKey(id),
          category: branch.category,
          selected: false,
          trailing: AnimatedRotation(
            turns: open ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: TokenIcon(
              AppIcon.chevronDown,
              size: 18,
              color: tokens.colors.textSecondary,
            ),
          ),
          onTap: () => _toggle(id),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Column(
                  children: [
                    Divider(height: 1, color: tokens.colors.line),
                    for (final child in branch.children)
                      row(
                        child,
                        key: TransactionFormKeys.subKey(child.id),
                        sub: true,
                      ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// Satu baris kategori (ringkas): penanda + nama; sub menjorok & penanda
/// lebih kecil; terpilih = latar aksen lembut + ✓.
class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.selected,
    required this.onTap,
    this.indented = false,
    this.trailing,
    super.key,
  });

  final Category category;
  final bool selected;
  final bool indented;
  final VoidCallback? onTap;

  /// Menggantikan ✓ (mis. ⌄ dropdown induk).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      selected: selected,
      selectedTileColor: tokens.colors.accentSoft,
      contentPadding: EdgeInsetsDirectional.only(
        start: indented ? 40 : 12,
        end: 12,
      ),
      leading: MarkerView(
        marker: category.marker,
        fallback: AppIcon.category,
        size: indented ? 26 : 32,
        color: markerColorFromToken(category.colorToken),
      ),
      title: Text(
        categoryDisplayName(category, context.l10n),
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: selected ? FontWeight.w700 : null,
          color: selected ? tokens.colors.accent : null,
        ),
      ),
      trailing:
          trailing ??
          (selected
              ? TokenIcon(AppIcon.check, size: 18, color: tokens.colors.accent)
              : null),
      onTap: onTap,
    );
  }
}
