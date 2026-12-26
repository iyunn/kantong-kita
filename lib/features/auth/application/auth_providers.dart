import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kantong_kita/features/auth/data/supabase_auth_repository.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';
import 'package:kantong_kita/features/auth/domain/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

/// Satu-satunya tempat yang menyentuh Supabase untuk urusan akun.
/// Di test, provider ini di-override dengan repository palsu.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(Supabase.instance.client.auth),
);

/// User yang sedang masuk (`null` = belum masuk).
final authUserProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);

/// Aksi masuk/keluar untuk UI. `state` = status aksi terakhir
/// (loading / error berisi [SignInException]).
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .signInWithPassword(email: email.trim(), password: password),
    );
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signOut(),
    );
  }
}
