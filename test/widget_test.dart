import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/app.dart';
import 'package:kantong_kita/app/home_placeholder_screen.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';
import 'package:kantong_kita/features/auth/domain/auth_repository.dart';
import 'package:kantong_kita/features/auth/presentation/sign_in_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Repository palsu: tidak menyentuh Supabase. Password yang benar = 'benar123'.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? signedIn}) : _current = signedIn;

  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? _current;
  int signInCalls = 0;

  @override
  AppUser? get currentUser => _current;

  @override
  Stream<AppUser?> watchUser() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    if (password != 'benar123') {
      throw const SignInException(SignInFailure.invalidCredentials);
    }
    _current = AppUser(id: 'user-1', email: email);
    _changes.add(_current);
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _changes.add(null);
  }

  Future<void> dispose() => _changes.close();
}

Widget _app(FakeAuthRepository repo) => ProviderScope(
  overrides: [authRepositoryProvider.overrideWithValue(repo)],
  child: const KantongKitaApp(),
);

Future<void> _fillAndSubmit(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  await tester.enterText(find.byKey(SignInScreen.emailFieldKey), email);
  await tester.enterText(find.byKey(SignInScreen.passwordFieldKey), password);
  await tester.tap(find.byKey(SignInScreen.submitKey));
  await tester.pumpAndSettle();
}

void main() {
  late FakeAuthRepository repo;

  setUp(() => repo = FakeAuthRepository());
  tearDown(() => repo.dispose());

  testWidgets('belum masuk → layar masuk tampil', (tester) async {
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byKey(SignInScreen.submitKey), findsOneWidget);
  });

  testWidgets('kolom kosong → pesan validasi, repository tidak dipanggil', (
    tester,
  ) async {
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SignInScreen.submitKey));
    await tester.pumpAndSettle();

    expect(find.text('Email belum diisi'), findsOneWidget);
    expect(find.text('Password belum diisi'), findsOneWidget);
    expect(repo.signInCalls, 0);
  });

  testWidgets('format email salah → ditolak sebelum dikirim', (tester) async {
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await _fillAndSubmit(tester, email: 'bukan-email', password: 'benar123');

    expect(find.text('Format email tidak valid'), findsOneWidget);
    expect(repo.signInCalls, 0);
  });

  testWidgets('password salah → pesan error, tetap di layar masuk', (
    tester,
  ) async {
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await _fillAndSubmit(tester, email: 'uji@kantongkita.test', password: 'x');

    expect(find.text('Email atau password salah'), findsOneWidget);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('masuk berhasil → Beranda sementara, lalu keluar', (
    tester,
  ) async {
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await _fillAndSubmit(
      tester,
      email: '  uji@kantongkita.test ',
      password: 'benar123',
    );

    expect(find.byType(HomePlaceholderScreen), findsOneWidget);
    expect(find.text('uji@kantongkita.test'), findsOneWidget);

    await tester.tap(find.byKey(HomePlaceholderScreen.signOutKey));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('sesi tersimpan → langsung ke Beranda', (tester) async {
    repo = FakeAuthRepository(
      signedIn: const AppUser(id: 'user-1', email: 'uji@kantongkita.test'),
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.byType(HomePlaceholderScreen), findsOneWidget);
  });
}
