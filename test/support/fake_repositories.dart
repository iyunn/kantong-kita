import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/features/onboarding/domain/onboarding_repository.dart';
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
  Future<List<WalletGroup>> groups() async => List.of(storedGroups);

  @override
  Future<WalletGroup> createGroup({
    required String name,
    Marker? marker,
    String? colorToken,
  }) async {
    final group = WalletGroup(
      id: _id('g'),
      name: name.trim(),
      marker: marker,
      colorToken: colorToken,
      sortOrder: storedGroups.length,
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
    storedGroups.removeWhere((g) => g.id == id);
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

  @override
  Future<WalletBalances> walletBalances() async => {
    for (final wallet in await wallets()) wallet.id: wallet.openingBalance,
  };

  @override
  Future<Map<String, Money>> groupBalances() async {
    final result = {for (final group in storedGroups) group.id: Money.zero};
    for (final wallet in await wallets()) {
      final groupId = wallet.groupId;
      if (groupId == null || !wallet.includeInTotal) continue;
      result[groupId] = result[groupId]! + wallet.openingBalance;
    }
    return result;
  }

  @override
  Future<Money> total() async {
    var sum = Money.zero;
    for (final wallet in await wallets()) {
      if (wallet.includeInTotal) sum += wallet.openingBalance;
    }
    return sum;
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
