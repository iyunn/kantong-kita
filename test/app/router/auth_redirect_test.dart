import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/router/app_router.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';

void main() {
  const user = AppUser(id: 'user-1', email: 'uji@kantongkita.test');

  test('status login dimuat → splash', () {
    const auth = AsyncLoading<AppUser?>();
    expect(
      authRedirect(auth: auth, location: AppRoutes.home),
      AppRoutes.splash,
    );
    expect(authRedirect(auth: auth, location: AppRoutes.splash), isNull);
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
        authRedirect(auth: auth, location: location),
        AppRoutes.signIn,
        reason: location,
      );
    }
    expect(authRedirect(auth: auth, location: AppRoutes.signIn), isNull);
  });

  test('sudah masuk → splash & layar masuk diarahkan ke Beranda', () {
    const auth = AsyncData<AppUser?>(user);
    expect(
      authRedirect(auth: auth, location: AppRoutes.signIn),
      AppRoutes.home,
    );
    expect(
      authRedirect(auth: auth, location: AppRoutes.splash),
      AppRoutes.home,
    );
    expect(authRedirect(auth: auth, location: AppRoutes.reports), isNull);
  });

  test('error status login = dianggap belum masuk', () {
    final auth = AsyncError<AppUser?>(Exception('x'), StackTrace.empty);
    expect(
      authRedirect(auth: auth, location: AppRoutes.home),
      AppRoutes.signIn,
    );
  });
}
