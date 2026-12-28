import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/domain/category_repository.dart';
import 'package:kantong_kita/features/onboarding/domain/onboarding_repository.dart';
import 'package:kantong_kita/features/settings/domain/settings_repository.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_repository.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_repository.dart';

/// Onboarding palsu (tanpa Supabase). [failWith] membuat seed gagal.
class FakeOnboardingRepository implements OnboardingRepository {
  FakeOnboardingRepository({this.onboarded = true});

  bool onboarded;
  RepositoryFailure? failWith;
  int seedCalls = 0;
  List<String> seededGroups = const [];
  List<SeedCategory> seededCategories = const [];

  /// Dipanggil saat seed berhasil — dipakai untuk membuat grup di
  /// [FakeWalletRepository] seperti yang dilakukan database.
  void Function(List<String> groupNames)? onSeed;

  @override
  Future<bool> isOnboarded() async => onboarded;

  @override
  Future<void> seedDefaults({
    required List<String> groupNames,
    required List<SeedCategory> categories,
  }) async {
    seedCalls++;
    final failure = failWith;
    if (failure != null) throw RepositoryException(failure);
    if (onboarded) return; // sekali jalan, seperti RPC asli
    seededGroups = groupNames;
    seededCategories = categories;
    onSeed?.call(groupNames);
    onboarded = true;
  }
}

/// Pengaturan akun palsu. [saveFailure] membuat simpan gagal.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({this.startDay = 1});

  int startDay;
  RepositoryFailure? saveFailure;
  final saved = <int>[];

  @override
  Future<int> monthStartDay() async => startDay;

  @override
  Future<void> setMonthStartDay(int day) async {
    final failure = saveFailure;
    if (failure != null) throw RepositoryException(failure);
    saved.add(day);
    startDay = day;
  }
}

/// Repository dompet di memori untuk widget test.
class FakeWalletRepository implements WalletRepository {
  final List<WalletGroup> storedGroups = [];
  final List<Wallet> storedWallets = [];
  final Set<String> _deleted = {};

  /// Dompet yang dianggap punya transaksi (meniru guard database D-43).
  final Set<String> walletsWithTransactions = {};
  var _nextId = 0;

  String _id(String prefix) => '$prefix${_nextId++}';

  @override
  Future<List<WalletGroup>> groups() async =>
      List.of(storedGroups)..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  /// Urutan terakhir yang dikirim lewat [reorderGroups].
  final List<List<String>> reorderCalls = [];

  /// Bila diisi, [reorderGroups] gagal dengan error ini.
  RepositoryFailure? reorderFailure;

  @override
  Future<WalletGroup> createGroup({
    required String name,
    Marker? marker,
    String? colorToken,
    int? sortOrder,
  }) async {
    final group = WalletGroup(
      id: _id('g'),
      name: name.trim(),
      marker: marker,
      colorToken: colorToken,
      sortOrder: sortOrder ?? 0,
    );
    storedGroups.add(group);
    return group;
  }

  @override
  Future<WalletGroup> updateGroup(WalletGroup group) async {
    final index = storedGroups.indexWhere((g) => g.id == group.id);
    if (index < 0) throw const RepositoryException(RepositoryFailure.notFound);
    storedGroups[index] = group;
    return group;
  }

  @override
  Future<void> deleteGroup(String id) async {
    for (var i = 0; i < storedWallets.length; i++) {
      final wallet = storedWallets[i];
      if (wallet.groupId == id) storedWallets[i] = _copy(wallet, groupId: null);
    }
    final before = storedGroups.length;
    storedGroups.removeWhere((g) => g.id == id);
    if (storedGroups.length == before) {
      throw const RepositoryException(RepositoryFailure.notFound);
    }
  }

  @override
  Future<void> reorderGroups(List<String> ids) async {
    reorderCalls.add(List.of(ids));
    if (reorderFailure case final failure?) {
      throw RepositoryException(failure);
    }
    for (var i = 0; i < storedGroups.length; i++) {
      final index = ids.indexOf(storedGroups[i].id);
      if (index >= 0) {
        storedGroups[i] = storedGroups[i].copyWith(sortOrder: index);
      }
    }
  }

  @override
  Future<List<Wallet>> wallets() async =>
      storedWallets.where((w) => !_deleted.contains(w.id)).toList();

  @override
  Future<Wallet> createWallet(WalletInput input) async {
    final wallet = Wallet(
      id: _id('w'),
      groupId: input.groupId,
      name: input.name.trim(),
      kind: input.kind,
      openingBalance: input.openingBalance,
      marker: input.marker,
      colorToken: input.colorToken,
      includeInTotal: input.includeInTotal ?? true,
      sortOrder: storedWallets.length,
    );
    storedWallets.add(wallet);
    return wallet;
  }

  @override
  Future<Wallet> updateWallet(String id, WalletInput input) async {
    final index = storedWallets.indexWhere((w) => w.id == id);
    if (index < 0) throw const RepositoryException(RepositoryFailure.notFound);
    final old = storedWallets[index];
    final wallet = Wallet(
      id: id,
      groupId: input.groupId,
      name: input.name.trim(),
      kind: input.kind,
      openingBalance: input.openingBalance,
      marker: input.marker,
      colorToken: input.colorToken,
      archived: old.archived,
      includeInTotal: input.includeInTotal ?? old.includeInTotal,
      sortOrder: old.sortOrder,
    );
    storedWallets[index] = wallet;
    return wallet;
  }

  @override
  Future<void> setArchived(String id, {required bool archived}) async {
    final index = storedWallets.indexWhere((w) => w.id == id);
    // Sama dengan trigger database (D-40): arsip mereset "ikut dijumlah".
    storedWallets[index] = _copy(
      storedWallets[index],
      archived: archived,
      includeInTotal: !archived,
    );
  }

  @override
  Future<void> setIncludeInTotal(String id, {required bool include}) async {
    final index = storedWallets.indexWhere((w) => w.id == id);
    storedWallets[index] = _copy(storedWallets[index], includeInTotal: include);
  }

  @override
  Future<void> deleteWallet(String id) async {
    if (walletsWithTransactions.contains(id)) {
      throw const RepositoryException(RepositoryFailure.invalid);
    }
    _deleted.add(id);
  }

  @override
  Future<bool> hasTransactions(String id) async =>
      walletsWithTransactions.contains(id);

  /// Perubahan saldo dari transaksi tercatat (lihat
  /// [FakeTransactionRepository]).
  final Map<String, Money> movements = {};

  /// Meniru view `wallet_balances` (D-15, D-46).
  void applyTransaction(TransactionInput input) {
    void add(String id, Money delta) =>
        movements[id] = (movements[id] ?? Money.zero) + delta;
    switch (input.type) {
      case TransactionType.income:
        add(input.walletId, input.amount);
      case TransactionType.expense:
        add(input.walletId, -input.amount);
      case TransactionType.transfer:
        add(input.walletId, -(input.amount + input.fee));
        add(input.toWalletId!, input.amount);
      case TransactionType.adjustment:
        if (input.affectsBalance) add(input.walletId, input.amount);
    }
  }

  Money _balance(Wallet wallet) =>
      wallet.openingBalance + (movements[wallet.id] ?? Money.zero);

  @override
  Future<WalletBalances> walletBalances() async => {
    for (final wallet in await wallets()) wallet.id: _balance(wallet),
  };

  @override
  Future<Map<String, Money>> groupBalances() async {
    final result = {for (final group in storedGroups) group.id: Money.zero};
    for (final wallet in await wallets()) {
      final groupId = wallet.groupId;
      if (groupId == null || !wallet.includeInTotal) continue;
      result[groupId] = result[groupId]! + _balance(wallet);
    }
    return result;
  }

  @override
  Future<Money> total() async {
    var sum = Money.zero;
    for (final wallet in await wallets()) {
      if (wallet.includeInTotal) sum += _balance(wallet);
    }
    return sum;
  }

  /// Saldo per tanggal yang diisi test: kunci `'<id>@<yyyy-mm-dd>'`. Tanpa isi
  /// = saldo sekarang.
  final Map<String, Money> balancesOn = {};

  @override
  Future<Money> balanceOn(String walletId, CalendarDate day) async {
    final wallet = storedWallets.where((w) => w.id == walletId).firstOrNull;
    if (wallet == null || _deleted.contains(walletId)) {
      throw const RepositoryException(RepositoryFailure.notFound);
    }
    return balancesOn['$walletId@${day.toIso()}'] ?? _balance(wallet);
  }

  Wallet _copy(
    Wallet wallet, {
    Object? groupId = _keep,
    bool? archived,
    bool? includeInTotal,
  }) => Wallet(
    id: wallet.id,
    groupId: identical(groupId, _keep) ? wallet.groupId : groupId as String?,
    name: wallet.name,
    kind: wallet.kind,
    openingBalance: wallet.openingBalance,
    marker: wallet.marker,
    colorToken: wallet.colorToken,
    archived: archived ?? wallet.archived,
    includeInTotal: includeInTotal ?? wallet.includeInTotal,
    sortOrder: wallet.sortOrder,
  );

  static const _keep = Object();
}

/// [CategoryRepository] di memori, meniru RPC kategori (D-45): arsip induk
/// ikut mengarsipkan sub-kategorinya, sub yang dikeluarkan dari arsip ikut
/// mengeluarkan induknya, hapus induk → sub-kategorinya jadi kategori utama.
class FakeCategoryRepository implements CategoryRepository {
  final List<Category> stored = [];
  int _seq = 0;

  Category byId(String id) => stored.singleWhere((c) => c.id == id);

  @override
  Future<List<Category>> categories() async => List.of(stored);

  /// Kategori yang dihapus lewat [deleteCategory] (atau diisi test).
  final List<Category> deleted = [];

  /// Jumlah panggilan [deletedCategories].
  int deletedCalls = 0;

  @override
  Future<List<Category>> deletedCategories() async {
    deletedCalls++;
    return List.of(deleted);
  }

  @override
  Future<Category> createCategory(CategoryInput input) async {
    final category = Category(
      id: 'c-new-${_seq++}',
      kind: input.kind,
      name: input.name.trim(),
      systemKey: input.systemKey,
      parentId: input.parentId,
      marker: input.marker,
      colorToken: input.colorToken,
      sortOrder: input.sortOrder ?? 0,
    );
    stored.add(category);
    return category;
  }

  @override
  Future<Category> updateCategory(String id, CategoryInput input) async {
    final old = byId(id);
    final updated = Category(
      id: id,
      kind: input.kind,
      name: input.name.trim(),
      systemKey: input.systemKey,
      parentId: input.parentId,
      marker: input.marker,
      colorToken: input.colorToken,
      archived: old.archived,
      sortOrder: input.sortOrder ?? old.sortOrder,
    );
    stored[stored.indexOf(old)] = updated;
    return updated;
  }

  @override
  Future<void> setArchived(String id, {required bool archived}) async {
    final target = byId(id);
    _set(id, archived: archived);
    if (target.parentId == null) {
      for (final child in stored.where((c) => c.parentId == id).toList()) {
        _set(child.id, archived: archived);
      }
    } else if (!archived) {
      _set(target.parentId!, archived: false);
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    deleted.add(byId(id));
    stored.removeWhere((c) => c.id == id);
    for (final child in stored.where((c) => c.parentId == id).toList()) {
      stored[stored.indexOf(child)] = _copy(child, parentId: null);
    }
  }

  /// Urutan terakhir yang dikirim lewat [reorderCategories].
  final List<List<String>> reorderCalls = [];

  /// Bila diisi, [reorderCategories] gagal dengan error ini.
  RepositoryFailure? reorderFailure;

  @override
  Future<void> reorderCategories(List<String> ids) async {
    reorderCalls.add(List.of(ids));
    if (reorderFailure case final failure?) {
      throw RepositoryException(failure);
    }
    for (var i = 0; i < stored.length; i++) {
      final index = ids.indexOf(stored[i].id);
      if (index >= 0) stored[i] = _copy(stored[i], sortOrder: index);
    }
  }

  void _set(String id, {required bool archived}) {
    final old = byId(id);
    stored[stored.indexOf(old)] = _copy(old, archived: archived);
  }

  Category _copy(
    Category c, {
    Object? parentId = _keep,
    bool? archived,
    int? sortOrder,
  }) => Category(
    id: c.id,
    kind: c.kind,
    name: c.name,
    systemKey: c.systemKey,
    parentId: identical(parentId, _keep) ? c.parentId : parentId as String?,
    marker: c.marker,
    colorToken: c.colorToken,
    archived: archived ?? c.archived,
    sortOrder: sortOrder ?? c.sortOrder,
  );

  static const _keep = Object();
}

/// [TransactionRepository] di memori. Transaksi yang dicatat ikut mengubah
/// saldo [wallets] (meniru view `wallet_balances`, D-15/D-46) agar layar yang
/// memuat ulang menampilkan saldo baru.
class FakeTransactionRepository implements TransactionRepository {
  FakeTransactionRepository({this.wallets});

  final FakeWalletRepository? wallets;
  final List<TransactionInput> created = [];

  /// Transaksi tersimpan (yang dicatat + yang diisi test), untuk daftar.
  final List<Transaction> stored = [];

  /// Bila diisi, [createTransaction] gagal dengan error ini.
  RepositoryFailure? failWith;

  /// Bila diisi, [transactionsBetween] gagal dengan error ini.
  RepositoryFailure? listFailure;

  /// Rentang yang diminta lewat [transactionsBetween].
  final List<(CalendarDate, CalendarDate)> listCalls = [];

  @override
  Future<List<Transaction>> transactionsBetween(
    CalendarDate from,
    CalendarDate to, {
    String? walletId,
  }) async {
    listCalls.add((from, to));
    if (listFailure case final failure?) throw RepositoryException(failure);
    return stored
        .where(
          (t) =>
              !deletedIds.contains(t.id) &&
              (walletId == null ||
                  t.walletId == walletId ||
                  t.toWalletId == walletId) &&
              !t.occurredOn.isBefore(from) &&
              !t.occurredOn.isAfter(to),
        )
        .toList();
  }

  @override
  Future<Transaction> createTransaction(TransactionInput input) async {
    if (failWith case final failure?) throw RepositoryException(failure);
    created.add(input);
    wallets?.applyTransaction(input);
    final transaction = Transaction(
      id: 't-${created.length}',
      type: input.type,
      amount: input.amount,
      walletId: input.walletId,
      toWalletId: input.toWalletId,
      fee: input.fee,
      categoryId: input.categoryId,
      occurredOn: input.occurredOn,
      occurredAt: input.occurredAt,
      note: input.note,
      affectsBalance: input.affectsBalance,
    );
    stored.add(transaction);
    return transaction;
  }

  /// Id yang dihapus (soft delete) — tidak ikut [transactionsBetween].
  final Set<String> deletedIds = {};
  final List<(String, TransactionInput)> updated = [];
  final List<String> restored = [];

  /// Bila diisi, ubah/hapus/urungkan gagal dengan error ini.
  RepositoryFailure? changeFailure;

  Transaction _find(String id) {
    final found = stored.where((t) => t.id == id && !deletedIds.contains(id));
    if (found.isEmpty) {
      throw const RepositoryException(RepositoryFailure.notFound);
    }
    return found.single;
  }

  @override
  Future<Transaction> transaction(String id) async => _find(id);

  @override
  Future<Transaction> updateTransaction(
    String id,
    TransactionInput input,
  ) async {
    if (changeFailure case final failure?) throw RepositoryException(failure);
    final old = _find(id);
    updated.add((id, input));
    final next = Transaction(
      id: id,
      type: input.type,
      amount: input.amount,
      walletId: input.walletId,
      toWalletId: input.toWalletId,
      fee: input.fee,
      categoryId: input.categoryId,
      occurredOn: input.occurredOn,
      occurredAt: input.occurredAt,
      note: input.note,
      affectsBalance: input.affectsBalance,
    );
    stored[stored.indexOf(old)] = next;
    return next;
  }

  @override
  Future<void> deleteTransaction(String id) async {
    if (changeFailure case final failure?) throw RepositoryException(failure);
    _find(id);
    deletedIds.add(id);
  }

  @override
  Future<void> restoreTransaction(String id) async {
    if (changeFailure case final failure?) throw RepositoryException(failure);
    restored.add(id);
    deletedIds.remove(id);
  }
}
