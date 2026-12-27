import 'package:shared_preferences/shared_preferences.dart';

/// Kantong terakhir dipakai saat mencatat — dipilih otomatis di form
/// berikutnya (keputusan Fillian 27 Des). Disimpan per HP (LocalStorage di
/// web), bukan per akun.
abstract interface class LastWalletStore {
  Future<String?> read();

  Future<void> write(String walletId);
}

class SharedPreferencesLastWalletStore implements LastWalletStore {
  SharedPreferencesLastWalletStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences;

  static const storageKey = 'transaction.lastWalletId';

  SharedPreferencesAsync? _preferences;

  /// Tidak bisa dibaca (mis. mode privat) = tidak ada pilihan otomatis.
  @override
  Future<String?> read() async {
    try {
      return await (_preferences ??= SharedPreferencesAsync()).getString(
        storageKey,
      );
    } on Object {
      return null;
    }
  }

  /// Gagal menyimpan tidak menghentikan pencatatan.
  @override
  Future<void> write(String walletId) async {
    try {
      await (_preferences ??= SharedPreferencesAsync()).setString(
        storageKey,
        walletId,
      );
    } on Object {
      return;
    }
  }
}

/// Untuk test & cadangan: hanya di memori.
class MemoryLastWalletStore implements LastWalletStore {
  String? walletId;

  @override
  Future<String?> read() async => walletId;

  @override
  Future<void> write(String walletId) async {
    this.walletId = walletId;
  }
}
