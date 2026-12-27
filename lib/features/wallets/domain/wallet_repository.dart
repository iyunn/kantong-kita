import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';

/// Akses data grup dompet & dompet (ARCHITECTURE D-34). Semua method melempar
/// `RepositoryException` bila gagal. Hapus = soft delete (D-33).
abstract interface class WalletRepository {
  /// Grup yang belum dihapus, urut `sortOrder`.
  Future<List<WalletGroup>> groups();

  Future<WalletGroup> createGroup({
    required String name,
    Marker? marker,
    String? colorToken,
  });

  Future<WalletGroup> updateGroup(WalletGroup group);

  /// Dompet di grup ini dipindah ke "tanpa grup" dulu, lalu grup dihapus.
  Future<void> deleteGroup(String id);

  /// Dompet yang belum dihapus (termasuk yang diarsipkan), urut `sortOrder`.
  Future<List<Wallet>> wallets();

  Future<Wallet> createWallet(WalletInput input);

  Future<Wallet> updateWallet(String id, WalletInput input);

  /// Aksi terpisah dari [setIncludeInTotal]: perubahan arsip mereset
  /// "ikut dijumlah" ke bawaan di database (D-40).
  Future<void> setArchived(String id, {required bool archived});

  Future<void> setIncludeInTotal(String id, {required bool include});

  /// Soft delete. Database menolak (`RepositoryFailure.invalid`) bila dompet
  /// masih dipakai transaksi aktif (D-43) — tawarkan arsip sebagai gantinya.
  Future<void> deleteWallet(String id);

  /// Apakah dompet dipakai transaksi yang belum dihapus (sebagai asal atau
  /// tujuan transfer). Satu baris saja yang dibaca.
  Future<bool> hasTransactions(String id);

  /// Saldo per dompet (id → saldo), dihitung database.
  Future<WalletBalances> walletBalances();

  /// Saldo per grup (id grup → saldo), hanya dompet yang ikut dijumlah.
  Future<Map<String, Money>> groupBalances();

  /// Total semua dompet yang ikut dijumlah (v1: IDR).
  Future<Money> total();
}
