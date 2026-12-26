import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/router/app_router.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';

const _done = AsyncData<bool>(true);

final _signedInAs = NotifierProvider<_SignedInAs, int>(_SignedInAs.new);

class _SignedInAs extends Notifier<int> {
  @override
  int build() => 0;

  void change() => state++;
}

/// Status onboarding yang sedang dimuat ulang dengan nilai lama [previous] —
/// keadaan nyata saat app dibuka ulang (Riverpod menyimpan nilai lama).
Future<AsyncValue<bool>> _reloading({required bool previous}) async {
  final pending = Completer<bool>();
  final status = FutureProvider<bool>((ref) async {
    if (ref.watch(_signedInAs) == 0) return previous;
    return pending.future;
  });
  final container = ProviderContainer.test()..listen(status, (_, _) {});
  await container.read(status.future);
  container.read(_signedInAs.notifier).change();
  return container.read(status);
}

void main() {
  const user = AppUser(id: 'user-1', email: 'uji@kantongkita.test');

  test('status login dimuat → splash', () {
    const auth = AsyncLoading<AppUser?>();
    expect(
      authRedirect(auth: auth, onboarded: _done, location: AppRoutes.home),
      AppRoutes.splash,
    );
    expect(
      authRedirect(auth: auth, onboarded: _done, location: AppRoutes.splash),
      isNull,
    );
  });

  test('belum masuk → layar masuk dari halaman mana pun', () {
    const auth = AsyncData<AppUser?>(null);
    for (final location in [
      AppRoutes.splash,
      AppRoutes.home,
      AppRoutes.transactions,
      AppRoutes.more,
    ]) {
      expect(
        authRedirect(auth: auth, onboarded: _done, location: location),
        AppRoutes.signIn,
        reason: location,
      );
    }
    expect(
      authRedirect(auth: auth, onboarded: _done, location: AppRoutes.signIn),
      isNull,
    );
  });

  test('sudah masuk → splash & layar masuk diarahkan ke Beranda', () {
    const auth = AsyncData<AppUser?>(user);
    expect(
      authRedirect(auth: auth, onboarded: _done, location: AppRoutes.signIn),
      AppRoutes.home,
    );
    expect(
      authRedirect(auth: auth, onboarded: _done, location: AppRoutes.splash),
      AppRoutes.home,
    );
    expect(
      authRedirect(auth: auth, onboarded: _done, location: AppRoutes.reports),
      isNull,
    );
  });

  test('error status login = dianggap belum masuk', () {
    final auth = AsyncError<AppUser?>(Exception('x'), StackTrace.empty);
    expect(
      authRedirect(auth: auth, onboarded: _done, location: AppRoutes.home),
      AppRoutes.signIn,
    );
  });

  group('onboarding', () {
    const auth = AsyncData<AppUser?>(user);

    test('status onboarding dimuat → splash', () {
      expect(
        authRedirect(
          auth: auth,
          onboarded: const AsyncLoading<bool>(),
          location: AppRoutes.home,
        ),
        AppRoutes.splash,
      );
    });

    test(
      'status onboarding dimuat ulang → tetap di tempat (tanpa kilasan)',
      () async {
        final reloading = await _reloading(previous: false);
        expect(reloading.isLoading, isTrue);
        expect(reloading.hasValue, isTrue);
        for (final location in [
          AppRoutes.splash,
          AppRoutes.signIn,
          AppRoutes.home,
          AppRoutes.more,
          AppRoutes.onboarding,
        ]) {
          expect(
            authRedirect(auth: auth, onboarded: reloading, location: location),
            isNull,
            reason: location,
          );
        }
      },
    );

    test('belum onboarding → layar onboarding dari halaman mana pun', () {
      const notYet = AsyncData<bool>(false);
      for (final location in [
        AppRoutes.splash,
        AppRoutes.signIn,
        AppRoutes.home,
        AppRoutes.more,
      ]) {
        expect(
          authRedirect(auth: auth, onboarded: notYet, location: location),
          AppRoutes.onboarding,
          reason: location,
        );
      }
      expect(
        authRedirect(
          auth: auth,
          onboarded: notYet,
          location: AppRoutes.onboarding,
        ),
        isNull,
      );
    });

    test('sudah onboarding → layar onboarding diarahkan ke Beranda', () {
      expect(
        authRedirect(
          auth: auth,
          onboarded: _done,
          location: AppRoutes.onboarding,
        ),
        AppRoutes.home,
      );
    });

    test('status onboarding error (offline) → tidak dipaksa onboarding', () {
      final failed = AsyncError<bool>(Exception('offline'), StackTrace.empty);
      expect(
        authRedirect(auth: auth, onboarded: failed, location: AppRoutes.home),
        isNull,
      );
    });
  });
}
