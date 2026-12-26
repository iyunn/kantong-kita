import 'package:kantong_kita/features/auth/domain/app_user.dart';
import 'package:kantong_kita/features/auth/domain/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Implementasi [AuthRepository] dengan Supabase Auth (ARCHITECTURE D-32).
class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._auth);

  final GoTrueClient _auth;

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  @override
  Stream<AppUser?> watchUser() async* {
    yield currentUser;
    // Error di stream (mis. refresh token kedaluwarsa) diabaikan: Supabase juga
    // mengirim event signedOut, jadi UI tetap kembali ke layar masuk.
    yield* _auth.onAuthStateChange
        .map((state) => _toAppUser(state.session?.user))
        .handleError((Object _) {});
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
    } on AuthRetryableFetchException {
      throw const SignInException(SignInFailure.network);
    } on AuthException catch (e) {
      throw SignInException(mapAuthErrorCode(e.code, e.statusCode));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  static AppUser? _toAppUser(User? user) =>
      user == null ? null : AppUser(id: user.id, email: user.email);
}

/// Kode error Supabase Auth → [SignInFailure].
/// Daftar kode: https://supabase.com/docs/guides/auth/debugging/error-codes
SignInFailure mapAuthErrorCode(String? code, String? statusCode) =>
    switch (code) {
      'invalid_credentials' => SignInFailure.invalidCredentials,
      'email_not_confirmed' => SignInFailure.emailNotConfirmed,
      'over_request_rate_limit' => SignInFailure.rateLimited,
      _ when statusCode == '429' => SignInFailure.rateLimited,
      _ => SignInFailure.unknown,
    };
