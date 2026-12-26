import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/router/app_router.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';

const _done = AsyncData<bool>(true);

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
