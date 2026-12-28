import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kantong_kita/app/home_placeholder_screen.dart';
import 'package:kantong_kita/app/router/app_routes.dart';
import 'package:kantong_kita/app/router/in_app_back_history.dart';
import 'package:kantong_kita/app/shell/app_shell.dart';
import 'package:kantong_kita/app/shell/placeholder_screen.dart';
import 'package:kantong_kita/app/shell/shell_tab.dart';
import 'package:kantong_kita/app/splash_screen.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/auth/presentation/sign_in_screen.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/presentation/categories_screen.dart';
import 'package:kantong_kita/features/categories/presentation/category_form_screen.dart';
import 'package:kantong_kita/features/categories/presentation/category_subs_screen.dart';
import 'package:kantong_kita/features/more/coming_soon_screen.dart';
import 'package:kantong_kita/features/more/more_feature.dart';
import 'package:kantong_kita/features/more/more_screen.dart';
import 'package:kantong_kita/features/onboarding/application/onboarding_controller.dart';
import 'package:kantong_kita/features/onboarding/presentation/onboarding_screen.dart';
import 'package:kantong_kita/features/settings/about_screen.dart';
import 'package:kantong_kita/features/settings/settings_screen.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_form_screen.dart';
import 'package:kantong_kita/features/transactions/presentation/transactions_screen.dart';
import 'package:kantong_kita/features/wallets/presentation/group_form_screen.dart';
import 'package:kantong_kita/features/wallets/presentation/manage_groups_screen.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_detail_screen.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_form_screen.dart';
import 'package:kantong_kita/features/wallets/presentation/wallets_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Router dibuat sekali per ProviderScope (bukan di `build`) dan dievaluasi
/// ulang setiap status login berubah.
final routerProvider = Provider<GoRouter>((ref) {
  final authChanges = ValueNotifier<int>(0);
  ref
    ..listen(authUserProvider, (_, _) => authChanges.value++)
    ..listen(onboardingStatusProvider, (_, _) => authChanges.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authChanges,
    redirect: (context, state) => authRedirect(
      auth: ref.read(authUserProvider),
      onboarded: ref.read(onboardingStatusProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.pocketNew,
        builder: (_, _) => const WalletFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.transactionNew,
        builder: (_, state) => TransactionFormScreen(
          initialDate: _pastOrToday(state.uri.queryParameters['date']),
          initialWalletId: state.uri.queryParameters['wallet'],
        ),
      ),
      GoRoute(
        path: AppRoutes.transactionEditPattern,
        builder: (_, state) =>
            TransactionFormScreen(transactionId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.categoriesManage,
        builder: (_, _) => const CategoriesScreen(),
      ),
      GoRoute(
        path: AppRoutes.categorySubsPattern,
        builder: (_, state) =>
            CategorySubsScreen(parentId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.categoryNew,
        builder: (_, state) => CategoryFormScreen(
          kind:
              CategoryKind.values
                  .asNameMap()[state.uri.queryParameters['kind']] ??
              CategoryKind.expense,
          initialParentId: state.uri.queryParameters['parent'],
        ),
      ),
      GoRoute(
        path: AppRoutes.categoryEditPattern,
        builder: (_, state) =>
            CategoryFormScreen(categoryId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.groups,
        builder: (_, _) => const ManageGroupsScreen(),
      ),
      GoRoute(
        path: AppRoutes.groupNew,
        builder: (_, _) => const GroupFormScreen(),
      ),
      GoRoute(
        path: AppRoutes.groupEditPattern,
        builder: (_, state) =>
            GroupFormScreen(groupId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.pocketEditPattern,
        builder: (_, state) =>
            WalletFormScreen(walletId: state.pathParameters['id']),
      ),
      GoRoute(
        path: AppRoutes.pocketDetailPattern,
        builder: (_, state) =>
            WalletDetailScreen(walletId: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomePlaceholderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                builder: (_, _) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                builder: (_, _) =>
                    const PlaceholderScreen(tab: ShellTab.reports),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (_, _) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: MoreFeature.pockets.segment,
                    builder: (_, _) => const WalletsScreen(),
                  ),
                  GoRoute(
                    path: MoreFeature.categories.segment,
                    builder: (_, _) => const CategoriesScreen(),
                  ),
                  for (final feature in MoreFeature.values)
                    if (feature != MoreFeature.pockets &&
                        feature != MoreFeature.categories)
                      GoRoute(
                        path: feature.segment,
                        builder: (_, _) => ComingSoonScreen(feature: feature),
                      ),
                  GoRoute(
                    path: AppRoutes.settingsSegment,
                    builder: (_, _) => const SettingsScreen(),
                  ),
                  GoRoute(
                    path: AppRoutes.aboutSegment,
                    builder: (_, _) => const AboutScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authChanges.dispose();
  });
  return router;
});

/// Konfigurasi router untuk `MaterialApp.router`. Di web, tombol kembali HP =
/// kembali satu langkah di dalam app (lihat `in_app_back_history.dart`); di
/// Android/iOS native perilakunya sudah begitu, jadi [routerProvider] dipakai
/// apa adanya.
final appRouterConfigProvider = Provider<RouterConfig<Object>>((ref) {
  final router = ref.watch(routerProvider);
  if (!kIsWeb) return router;
  final information = InAppBackRouteInformationProvider(
    router.routeInformationProvider,
    home: AppRoutes.home,
    tabRoots: const {
      AppRoutes.home,
      AppRoutes.transactions,
      AppRoutes.reports,
      AppRoutes.more,
    },
    entryPages: const {
      AppRoutes.splash,
      AppRoutes.signIn,
      AppRoutes.onboarding,
    },
  );
  ref.onDispose(information.dispose);
  return RouterConfig<Object>(
    routeInformationProvider: information,
    routeInformationParser: router.routeInformationParser,
    routerDelegate: router.routerDelegate,
    backButtonDispatcher: router.backButtonDispatcher,
  );
});

/// Guard login & onboarding:
/// * status login dimuat → splash; belum masuk → layar masuk;
/// * sudah masuk: status onboarding dimuat pertama kali → splash; dimuat
///   ulang → tetap di tempat; belum onboarding → layar onboarding; sudah →
///   Beranda (bila sedang di splash/masuk/onboarding).
/// Error status login = dianggap belum masuk. Error status onboarding (mis.
/// tanpa koneksi) = tidak memaksa onboarding; diperiksa lagi saat app dibuka.
String? authRedirect({
  required AsyncValue<Object?> auth,
  required AsyncValue<bool> onboarded,
  required String location,
}) {
  if (auth.isLoading && !auth.hasValue) {
    return location == AppRoutes.splash ? null : AppRoutes.splash;
  }
  // `.value` hanya dibaca bila ada nilai & tanpa error (aman di semua versi Riverpod).
  final signedIn = !auth.hasError && auth.hasValue && auth.value != null;
  if (!signedIn) {
    return location == AppRoutes.signIn ? null : AppRoutes.signIn;
  }

  if (onboarded.isLoading) {
    if (!onboarded.hasValue) {
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    }
    // Dimuat ulang (sesudah login, buka ulang app, token diperbarui): nilai
    // lama bisa basi — mis. `false` dari saat status login belum terbaca —
    // jadi jangan dipakai untuk pindah halaman. Tunggu hasil barunya.
    return null;
  }
  final needsOnboarding =
      !onboarded.hasError && onboarded.hasValue && onboarded.value == false;
  if (needsOnboarding) {
    return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
  }

  const entryPages = {AppRoutes.signIn, AppRoutes.splash, AppRoutes.onboarding};
  return entryPages.contains(location) ? AppRoutes.home : null;
}

/// `?date=` dari tab Kalender: tanggal valid yang bukan hari depan, selain
/// itu diabaikan (form memakai hari ini).
CalendarDate? _pastOrToday(String? iso) {
  if (iso == null) return null;
  final CalendarDate date;
  try {
    date = CalendarDate.parse(iso);
  } on Object {
    return null; // bukan YYYY-MM-DD atau tanggal tidak ada
  }
  return date.isAfter(CalendarDate.today()) ? null : date;
}
