import 'package:kantong_kita/features/auth/domain/app_user.dart';

/// Kontrak akses akun. UI hanya mengenal antarmuka ini (ARCHITECTURE D-34),
/// sehingga implementasinya bisa diganti tanpa mengubah layar.
abstract interface class AuthRepository {
  /// User yang sedang masuk, atau `null`.
  AppUser? get currentUser;

  /// Nilai awal = [currentUser], lalu setiap kali status masuk berubah.
  Stream<AppUser?> watchUser();

  /// Melempar [SignInException] bila gagal.
  Future<void> signInWithPassword({
    required String email,
    required String password,
  });

  Future<void> signOut();
}
