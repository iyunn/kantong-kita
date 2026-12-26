/// User yang sedang masuk — model domain, tidak bergantung pada Supabase
/// (ARCHITECTURE D-34). Nama `AppUser` dipakai karena paket Supabase sudah
/// punya kelas `AuthUser`.
class AppUser {
  const AppUser({required this.id, this.email});

  final String id;
  final String? email;
}

/// Jenis kegagalan masuk yang perlu dibedakan di UI.
enum SignInFailure {
  invalidCredentials,
  emailNotConfirmed,
  rateLimited,
  network,
  unknown,
}

class SignInException implements Exception {
  const SignInException(this.failure);

  final SignInFailure failure;

  @override
  String toString() => 'SignInException($failure)';
}
