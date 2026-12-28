import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/app.dart';
import 'package:kantong_kita/app/home_placeholder_screen.dart';
import 'package:kantong_kita/app/l10n/app_language.dart';
import 'package:kantong_kita/app/l10n/language_providers.dart';
import 'package:kantong_kita/app/l10n/language_store.dart';
import 'package:kantong_kita/app/shell/app_shell.dart';
import 'package:kantong_kita/app/shell/shell_tab.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker.dart';
import 'package:kantong_kita/core/marker/marker_color_picker.dart';
import 'package:kantong_kita/core/marker/marker_view.dart';
import 'package:kantong_kita/core/money/amount_entry.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/core/time/calendar_date.dart';
import 'package:kantong_kita/core/widgets/amount_pad.dart';
import 'package:kantong_kita/core/widgets/amount_text.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';
import 'package:kantong_kita/features/auth/domain/auth_repository.dart';
import 'package:kantong_kita/features/auth/presentation/sign_in_screen.dart';
import 'package:kantong_kita/features/categories/application/category_providers.dart';
import 'package:kantong_kita/features/categories/domain/category.dart';
import 'package:kantong_kita/features/categories/presentation/categories_screen.dart';
import 'package:kantong_kita/features/categories/presentation/category_form_screen.dart';
import 'package:kantong_kita/features/categories/presentation/category_reorder_list.dart';
import 'package:kantong_kita/features/categories/presentation/category_subs_screen.dart';
import 'package:kantong_kita/features/more/coming_soon_screen.dart';
import 'package:kantong_kita/features/more/more_feature.dart';
import 'package:kantong_kita/features/more/more_screen.dart';
import 'package:kantong_kita/features/onboarding/application/onboarding_providers.dart';
import 'package:kantong_kita/features/onboarding/presentation/onboarding_screen.dart';
import 'package:kantong_kita/features/settings/about_screen.dart';
import 'package:kantong_kita/features/settings/app_version.dart';
import 'package:kantong_kita/features/settings/application/settings_providers.dart';
import 'package:kantong_kita/features/settings/month_start_sheet.dart';
import 'package:kantong_kita/features/settings/settings_screen.dart';
import 'package:kantong_kita/features/transactions/application/transaction_providers.dart';
import 'package:kantong_kita/features/transactions/domain/transaction.dart';
import 'package:kantong_kita/features/transactions/domain/transaction_list.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_calendar_view.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_day_list.dart';
import 'package:kantong_kita/features/transactions/presentation/transaction_form_screen.dart';
import 'package:kantong_kita/features/transactions/presentation/transactions_screen.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';
import 'package:kantong_kita/features/wallets/presentation/adjust_balance_sheet.dart';
import 'package:kantong_kita/features/wallets/presentation/group_form_screen.dart';
import 'package:kantong_kita/features/wallets/presentation/manage_groups_screen.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_detail_screen.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_form_screen.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_stats_view.dart';
import 'package:kantong_kita/features/wallets/presentation/wallets_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_repositories.dart';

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

/// Penyimpanan bahasa palsu (tanpa LocalStorage).
class FakeLanguageStore implements LanguageStore {
  AppLanguage? saved;

  @override
  Future<AppLanguage> read() async => saved ?? AppLanguage.system;

  @override
  Future<void> write(AppLanguage language) async => saved = language;
}

/// Default Indonesia agar teks yang dicek tidak bergantung bahasa mesin uji
/// (lingkungan test berbahasa Inggris).
Widget _app(
  FakeAuthRepository repo, {
  AppLanguage language = AppLanguage.id,
  LanguageStore? languageStore,
  FakeOnboardingRepository? onboarding,
  FakeWalletRepository? wallets,
  FakeCategoryRepository? categories,
  FakeTransactionRepository? transactions,
  FakeSettingsRepository? settings,
}) => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(repo),
    // Default: sudah onboarding, agar test lain langsung ke Beranda.
    onboardingRepositoryProvider.overrideWithValue(
      onboarding ?? FakeOnboardingRepository(),
    ),
    walletRepositoryProvider.overrideWithValue(
      wallets ?? FakeWalletRepository(),
    ),
    categoryRepositoryProvider.overrideWithValue(
      categories ?? FakeCategoryRepository(),
    ),
    transactionRepositoryProvider.overrideWithValue(
      transactions ?? FakeTransactionRepository(),
    ),
    settingsRepositoryProvider.overrideWithValue(
      settings ?? FakeSettingsRepository(),
    ),
    initialLanguageProvider.overrideWithValue(language),
    languageStoreProvider.overrideWithValue(
      languageStore ?? FakeLanguageStore(),
    ),
    appVersionProvider.overrideWith((ref) async => '1.0.0 (1)'),
  ],
  child: const KantongKitaApp(),
);

/// Beranda → Lainnya → Pengaturan.
Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.more)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(MoreScreen.settingsKey));
  await tester.pumpAndSettle();
}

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

  testWidgets(
    'masuk berhasil → Beranda sementara, lalu keluar dari Pengaturan',
    (tester) async {
      await tester.pumpWidget(_app(repo));
      await tester.pumpAndSettle();

      await _fillAndSubmit(
        tester,
        email: '  uji@kantongkita.test ',
        password: 'benar123',
      );

      expect(find.byType(HomePlaceholderScreen), findsOneWidget);
      expect(find.text('uji@kantongkita.test'), findsOneWidget);

      await _openSettings(tester);
      // Keluar ada di bagian bawah (di bawah Periode bulan) → gulir dulu agar
      // tidak tertutup menu bawah.
      await tester.ensureVisible(find.byKey(SettingsScreen.signOutKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SettingsScreen.signOutKey));
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.byType(AppNavBar), findsNothing);
    },
  );

  testWidgets('sesi tersimpan → langsung ke Beranda', (tester) async {
    repo = FakeAuthRepository(
      signedIn: const AppUser(id: 'user-1', email: 'uji@kantongkita.test'),
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.byType(HomePlaceholderScreen), findsOneWidget);
  });

  testWidgets('bahasa Inggris → teks layar masuk berbahasa Inggris', (
    tester,
  ) async {
    await tester.pumpWidget(_app(repo, language: AppLanguage.en));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
    await tester.tap(find.byKey(SignInScreen.submitKey));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email'), findsOneWidget);
  });

  testWidgets('ikut bahasa HP: HP berbahasa Inggris → Inggris', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(_app(repo, language: AppLanguage.system));
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('ikut bahasa HP: bahasa lain → Indonesia', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('ja', 'JP')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(_app(repo, language: AppLanguage.system));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
  });

  testWidgets('ganti bahasa langsung berlaku & tersimpan di HP', (
    tester,
  ) async {
    final store = FakeLanguageStore();
    await tester.pumpWidget(_app(repo, languageStore: store));
    await tester.pumpAndSettle();
    expect(find.text('Masuk'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(SignInScreen)),
    );
    await container.read(languageProvider.notifier).select(AppLanguage.en);
    await tester.pumpAndSettle();

    expect(find.text('Sign in'), findsOneWidget);
    expect(store.saved, AppLanguage.en);
  });

  group('navigasi bawah', () {
    setUp(
      () => repo = FakeAuthRepository(
        signedIn: const AppUser(id: 'user-1', email: 'uji@kantongkita.test'),
      ),
    );

    testWidgets('pindah ke Transaksi lalu kembali ke Beranda', (tester) async {
      await tester.pumpWidget(_app(repo));
      await tester.pumpAndSettle();
      expect(find.byType(HomePlaceholderScreen), findsOneWidget);
      // Navigasi bawah tetap pendek (regresi: pernah membengkak setinggi layar).
      expect(tester.getSize(find.byType(AppNavBar)).height, lessThan(100));

      // Label semua menu selalu tampil (gaya Bank Jago).
      for (final label in ['Beranda', 'Transaksi', 'Laporan', 'Lainnya']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }

      await tester.tap(
        find.byKey(AppShell.destinationKey(ShellTab.transactions)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TransactionsScreen), findsOneWidget);
      expect(find.byKey(TransactionsScreenKeys.empty), findsOneWidget);

      await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.home)));
      await tester.pumpAndSettle();
      expect(find.byType(HomePlaceholderScreen), findsOneWidget);
    });

    testWidgets(
      'tombol kembali HP: menu lain → Beranda; form → halaman semula',
      (tester) async {
        await tester.pumpWidget(_app(repo));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(AppShell.destinationKey(ShellTab.transactions)),
        );
        await tester.pumpAndSettle();

        // Form di atas menu Transaksi: kembali = tutup form saja.
        await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.add)));
        await tester.pumpAndSettle();
        expect(find.byType(TransactionFormScreen), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(TransactionFormScreen), findsNothing);
        expect(find.byType(TransactionsScreen), findsOneWidget);

        // Menu selain Beranda: kembali = ke Beranda (bukan keluar app).
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(HomePlaceholderScreen), findsOneWidget);
      },
    );

    testWidgets('tombol ＋ membuka Catat transaksi, kembali ke halaman semula', (
      tester,
    ) async {
      await tester.pumpWidget(_app(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.add)));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionFormScreen), findsOneWidget);
      expect(find.text('Catat transaksi'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(HomePlaceholderScreen), findsOneWidget);
    });
  });

  group('Lainnya', () {
    setUp(
      () => repo = FakeAuthRepository(
        signedIn: const AppUser(id: 'user-1', email: 'uji@kantongkita.test'),
      ),
    );

    testWidgets('kotak fitur → Segera hadir, lalu kembali', (tester) async {
      await tester.pumpWidget(_app(repo));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.more)));
      await tester.pumpAndSettle();

      for (final feature in MoreFeature.values) {
        expect(find.byKey(MoreScreen.featureKey(feature)), findsOneWidget);
      }

      await tester.tap(find.byKey(MoreScreen.featureKey(MoreFeature.budget)));
      await tester.pumpAndSettle();
      expect(find.byType(ComingSoonScreen), findsOneWidget);
      expect(find.byType(AppNavBar), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(MoreScreen), findsOneWidget);
    });

    testWidgets('Pengaturan › bahasa English → langsung berlaku & tersimpan', (
      tester,
    ) async {
      final store = FakeLanguageStore();
      await tester.pumpWidget(_app(repo, languageStore: store));
      await tester.pumpAndSettle();
      await _openSettings(tester);

      await tester.tap(find.byKey(SettingsScreen.languageKey(AppLanguage.en)));
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(store.saved, AppLanguage.en);
    });

    testWidgets('Pengaturan › Awal bulan → pilih 28, tersimpan', (
      tester,
    ) async {
      final settings = FakeSettingsRepository();
      await tester.pumpWidget(_app(repo, settings: settings));
      await tester.pumpAndSettle();
      await _openSettings(tester);

      final tile = find.byKey(SettingsScreen.monthStartKey);
      expect(
        find.descendant(of: tile, matching: find.text('Tanggal 1')),
        findsOneWidget,
      );
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.byKey(MonthStartSheetKeys.sheet), findsOneWidget);
      await tester.tap(find.byKey(MonthStartSheetKeys.day(28)));
      await tester.pumpAndSettle();

      expect(settings.saved, [28]);
      expect(find.byKey(MonthStartSheetKeys.sheet), findsNothing);
      expect(
        find.descendant(of: tile, matching: find.text('Tanggal 28')),
        findsOneWidget,
      );
    });

    testWidgets('Awal bulan gagal disimpan → pesan, tetap tanggal lama', (
      tester,
    ) async {
      final settings = FakeSettingsRepository(startDay: 5)
        ..saveFailure = RepositoryFailure.network;
      await tester.pumpWidget(_app(repo, settings: settings));
      await tester.pumpAndSettle();
      await _openSettings(tester);

      final tile = find.byKey(SettingsScreen.monthStartKey);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MonthStartSheetKeys.day(20)));
      await tester.pumpAndSettle();

      expect(find.text('Tidak ada koneksi. Coba lagi.'), findsOneWidget);
      expect(settings.saved, isEmpty);
      expect(
        find.descendant(of: tile, matching: find.text('Tanggal 5')),
        findsOneWidget,
      );
    });

    testWidgets('Tentang menampilkan versi & membuka daftar lisensi', (
      tester,
    ) async {
      await tester.pumpWidget(_app(repo));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.more)));
      await tester.pumpAndSettle();
      // Ketuk teksnya (kiri), bukan tengah baris yang tertutup tombol ＋.
      await tester.tap(find.text('Tentang'));
      await tester.pumpAndSettle();

      expect(find.text('Versi 1.0.0 (1)'), findsOneWidget);
      await tester.tap(find.byKey(AboutScreen.licensesKey));
      await tester.pumpAndSettle();
      expect(find.byType(LicensePage), findsOneWidget);
    });
  });

  group('onboarding', () {
    late FakeOnboardingRepository onboarding;
    late FakeWalletRepository wallets;

    setUp(() {
      repo = FakeAuthRepository(
        signedIn: const AppUser(id: 'user-1', email: 'uji@kantongkita.test'),
      );
      wallets = FakeWalletRepository();
      onboarding = FakeOnboardingRepository(onboarded: false)
        ..onSeed = (names) {
          for (final name in names) {
            wallets.storedGroups.add(WalletGroup(id: 'g-$name', name: name));
          }
        };
    });

    Widget app() => _app(repo, onboarding: onboarding, wallets: wallets);

    testWidgets('belum onboarding → layar onboarding, tanpa menu bawah', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.byType(AppNavBar), findsNothing);
      expect(find.text('Kantong Utama'), findsOneWidget);
    });

    testWidgets('Mulai → data bawaan + dompet pertama di Pribadi → Beranda', (
      tester,
    ) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(OnboardingScreen.kindKey(WalletKind.bank)));
      await tester.enterText(find.byKey(OnboardingScreen.nameKey), 'BCA');
      await tester.enterText(
        find.byKey(OnboardingScreen.balanceKey),
        '1500000',
      );
      expect(find.text('1.500.000'), findsOneWidget);
      await tester.tap(find.byKey(OnboardingScreen.startKey));
      await tester.pumpAndSettle();

      expect(onboarding.seededGroups, ['Pribadi', 'Usaha Sampingan']);
      expect(onboarding.seededCategories, hasLength(22));
      final wallet = wallets.storedWallets.single;
      expect(wallet.name, 'BCA');
      expect(wallet.kind, WalletKind.bank);
      expect(wallet.groupId, 'g-Pribadi');
      expect(wallet.openingBalance, Money.units(1500000));
      expect(find.byType(HomePlaceholderScreen), findsOneWidget);
    });

    testWidgets('Lewati → data bawaan saja, tanpa dompet', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(OnboardingScreen.skipKey));
      await tester.pumpAndSettle();

      expect(onboarding.seedCalls, 1);
      expect(wallets.storedWallets, isEmpty);
      expect(find.byType(HomePlaceholderScreen), findsOneWidget);
    });

    testWidgets('nominal diberi titik ribuan saat diketik', (tester) async {
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(OnboardingScreen.balanceKey),
        '2800000',
      );
      await tester.pump();
      expect(find.text('2.800.000'), findsOneWidget);

      await tester.enterText(find.byKey(OnboardingScreen.balanceKey), 'abc');
      await tester.pump();
      expect(find.text('abc'), findsNothing);
    });

    testWidgets('tanpa koneksi → pesan, tetap di onboarding, bisa diulang', (
      tester,
    ) async {
      onboarding.failWith = RepositoryFailure.network;
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(OnboardingScreen.startKey));
      await tester.pumpAndSettle();
      expect(find.text('Tidak ada koneksi. Coba lagi.'), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsOneWidget);

      onboarding.failWith = null;
      await tester.tap(find.byKey(OnboardingScreen.startKey));
      await tester.pumpAndSettle();
      expect(find.byType(HomePlaceholderScreen), findsOneWidget);
      expect(wallets.storedWallets, hasLength(1));
    });
  });

  group('Kantong', () {
    late FakeWalletRepository wallets;

    setUp(() {
      repo = FakeAuthRepository(
        signedIn: const AppUser(id: 'user-1', email: 'uji@kantongkita.test'),
      );
      wallets = FakeWalletRepository()
        ..storedGroups.addAll(const [
          WalletGroup(id: 'g1', name: 'Pribadi'),
          WalletGroup(id: 'g2', name: 'Usaha Sampingan', sortOrder: 1),
        ])
        ..storedWallets.addAll([
          Wallet(
            id: 'w1',
            groupId: 'g1',
            name: 'BCA',
            kind: WalletKind.bank,
            openingBalance: Money.units(2800000),
          ),
          Wallet(
            id: 'w2',
            groupId: 'g1',
            name: 'Dompet Saku',
            kind: WalletKind.cash,
            openingBalance: Money.units(320000),
          ),
          Wallet(
            id: 'w3',
            groupId: 'g2',
            name: 'GoPay Toko',
            kind: WalletKind.ewallet,
            openingBalance: Money.units(1200000),
          ),
          Wallet(
            id: 'w4',
            name: 'Kartu Kredit',
            kind: WalletKind.credit,
            openingBalance: Money.units(-450000),
            includeInTotal: false,
          ),
          Wallet(
            id: 'w5',
            groupId: 'g1',
            name: 'Rekening Lama',
            kind: WalletKind.bank,
            openingBalance: Money.units(100000),
            archived: true,
            includeInTotal: false,
          ),
        ]);
    });

    Future<void> openPockets(
      WidgetTester tester, {
      FakeTransactionRepository? transactions,
    }) async {
      await tester.pumpWidget(
        _app(repo, wallets: wallets, transactions: transactions),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.more)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MoreScreen.featureKey(MoreFeature.pockets)));
      await tester.pumpAndSettle();
    }

    /// Ketuk kantong → halaman kantong → ✏️ = form ubah (Tahap 2d-2b).
    Future<void> openWalletForm(WidgetTester tester, String name) async {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(find.byType(WalletDetailScreen), findsOneWidget);
      await tester.tap(find.byKey(WalletDetailScreen.editKey));
      await tester.pumpAndSettle();
      expect(find.byType(WalletFormScreen), findsOneWidget);
    }

    testWidgets('per grup dengan total; tanpa grup; arsip terlipat', (
      tester,
    ) async {
      await openPockets(tester);

      expect(find.byType(WalletsScreen), findsOneWidget);
      expect(find.text('Rp4.320.000'), findsOneWidget); // total
      expect(find.text('Rp3.120.000'), findsOneWidget); // grup Pribadi
      expect(find.text('Usaha Sampingan'), findsOneWidget);
      expect(find.text('Tanpa grup'), findsOneWidget);
      expect(find.text('Kartu kredit · Tidak dijumlah'), findsOneWidget);
      expect(find.text('\u2212Rp450.000'), findsOneWidget);

      expect(find.text('Diarsipkan · 1'), findsOneWidget);
      expect(find.text('Rekening Lama'), findsNothing);
      await tester.ensureVisible(find.byKey(WalletsScreen.archivedKey));
      await tester.tap(find.text('Diarsipkan · 1'));
      await tester.pumpAndSettle();
      expect(find.text('Rekening Lama'), findsOneWidget);
    });

    testWidgets('belum ada kantong → tampilan kosong', (tester) async {
      wallets
        ..storedGroups.clear()
        ..storedWallets.clear();
      await openPockets(tester);

      expect(find.text('Belum ada kantong'), findsOneWidget);
      expect(find.text('Tambah kantong'), findsOneWidget);
    });

    // Form kantong (Tahap 2c-3b-2). Layar dibuat tinggi agar seluruh form
    // terbangun tanpa digulir.
    void tallScreen(WidgetTester tester) {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openNewForm(WidgetTester tester) async {
      tallScreen(tester);
      await openPockets(tester);
      await tapAndSettle(tester, find.byKey(WalletsScreen.addKey));
      expect(find.text('Kantong baru'), findsOneWidget);
    }

    Wallet stored(String name) =>
        wallets.storedWallets.singleWhere((w) => w.name == name);

    Future<void> choose(WidgetTester tester, Key field, String option) async {
      await tapAndSettle(tester, find.byKey(field));
      await tapAndSettle(tester, find.text(option).last);
    }

    testWidgets(
      '＋ → kantong baru: nama & grup wajib, grup tidak dipilih otomatis',
      (tester) async {
        await openNewForm(tester);
        expect(find.text('Pilih grup'), findsOneWidget);
        expect(
          tester
              .state<FormFieldState<String>>(
                find.byKey(WalletFormScreen.groupKey),
              )
              .value,
          isNull,
        );

        await tapAndSettle(tester, find.byKey(WalletFormScreen.saveKey));
        expect(find.text('Nama kantong belum diisi'), findsOneWidget);
        expect(find.text('Pilih grup dulu'), findsOneWidget);
        expect(wallets.storedWallets, hasLength(5));

        await choose(tester, WalletFormScreen.groupKey, 'Pribadi');
        expect(find.text('Pilih grup dulu'), findsNothing);
      },
    );

    testWidgets('kantong baru tersimpan ke grup pilihan dengan warna', (
      tester,
    ) async {
      await openNewForm(tester);
      await tester.enterText(find.byKey(WalletFormScreen.nameKey), 'Tabungan');
      await choose(tester, WalletFormScreen.kindKey, 'Bank');
      await choose(tester, WalletFormScreen.groupKey, 'Usaha Sampingan');
      await tester.enterText(
        find.byKey(WalletFormScreen.balanceKey),
        '1500000',
      );
      expect(find.text('1.500.000'), findsOneWidget);
      await tapAndSettle(
        tester,
        find.byKey(MarkerColorPicker.optionKey(ColorRole.chart3)),
      );
      await tapAndSettle(tester, find.byKey(WalletFormScreen.saveKey));

      expect(find.byType(WalletFormScreen), findsNothing);
      final wallet = stored('Tabungan');
      expect(wallet.groupId, 'g2');
      expect(wallet.kind, WalletKind.bank);
      expect(wallet.openingBalance, Money.units(1500000));
      expect(wallet.colorToken, 'chart3');
      expect(wallet.includeInTotal, isTrue);
      expect(find.text('Tabungan'), findsOneWidget);
      expect(find.text('Rp2.700.000'), findsOneWidget); // total Usaha Sampingan
    });

    testWidgets(
      'kartu kredit: tagihan awal jadi minus; Tanpa grup; tidak dijumlah',
      (tester) async {
        await openNewForm(tester);
        await tester.enterText(
          find.byKey(WalletFormScreen.nameKey),
          'Kartu Toko',
        );
        await choose(tester, WalletFormScreen.kindKey, 'Kartu kredit');
        expect(find.text('Tagihan awal'), findsOneWidget);
        await choose(tester, WalletFormScreen.groupKey, 'Tanpa grup');
        await tester.enterText(
          find.byKey(WalletFormScreen.balanceKey),
          '450000',
        );
        await tapAndSettle(tester, find.byKey(WalletFormScreen.includeKey));
        await tapAndSettle(tester, find.byKey(WalletFormScreen.saveKey));

        final wallet = stored('Kartu Toko');
        expect(wallet.openingBalance, Money.units(-450000));
        expect(wallet.groupId, isNull);
        expect(wallet.includeInTotal, isFalse);
      },
    );

    testWidgets('ketuk kantong → form ubah terisi; perubahan tersimpan', (
      tester,
    ) async {
      tallScreen(tester);
      await openPockets(tester);
      await openWalletForm(tester, 'BCA');

      expect(find.text('Ubah kantong'), findsOneWidget);
      expect(find.text('2.800.000'), findsOneWidget);
      expect(
        tester
            .state<FormFieldState<String>>(
              find.byKey(WalletFormScreen.groupKey),
            )
            .value,
        'g1',
      );

      await tester.enterText(find.byKey(WalletFormScreen.nameKey), 'BCA Utama');
      await tapAndSettle(tester, find.byKey(WalletFormScreen.saveKey));

      final wallet = stored('BCA Utama');
      expect(wallet.id, 'w1');
      expect(wallet.groupId, 'g1');
      expect(wallet.openingBalance, Money.units(2800000));
      expect(find.text('BCA Utama'), findsOneWidget);
    });

    // --- Halaman per kantong (Tahap 2d-2b) -------------------------------

    String textIn(WidgetTester tester, Key key) => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(key),
            matching: find.byType(Text),
            matchRoot: true,
          ),
        )
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
        .join('|');

    Transaction tx(
      String id,
      TransactionType type, {
      required int amount,
      String walletId = 'w1',
      String? toWalletId,
      int fee = 0,
      String? categoryId,
      int hour = 9,
      bool affectsBalance = true,
    }) {
      final today = CalendarDate.today();
      return Transaction(
        id: id,
        type: type,
        amount: Money.units(amount),
        walletId: walletId,
        toWalletId: toWalletId,
        fee: Money.units(fee),
        categoryId: categoryId,
        occurredOn: today,
        occurredAt: occurredAtWithTime(today, hour, 0),
        affectsBalance: affectsBalance,
      );
    }

    testWidgets('halaman kantong › Kalender: dilihat dari kantong, catat '
        'langsung di kantong ini', (tester) async {
      final transactions = FakeTransactionRepository(wallets: wallets)
        ..stored.addAll([
          tx(
            'i1',
            TransactionType.income,
            amount: 100000,
            categoryId: 'x',
            hour: 8,
          ),
          tx(
            't1',
            TransactionType.transfer,
            amount: 50000,
            toWalletId: 'w2',
            fee: 2500,
            hour: 10,
          ),
        ]);
      final today = CalendarDate.today();
      tallScreen(tester);
      await openPockets(tester, transactions: transactions);
      await tapAndSettle(tester, find.text('BCA'));
      await tapAndSettle(
        tester,
        find.byKey(PeriodViewKeys.tab(PeriodView.calendar)),
      );

      expect(textIn(tester, TransactionCalendarKeys.income(today)), '100rb');
      expect(textIn(tester, TransactionCalendarKeys.expense(today)), '52,5rb');
      // Hari ini terpilih otomatis → daftarnya di bawah kalender.
      expect(find.byKey(TransactionListKeys.row('i1')), findsOneWidget);
      expect(find.byKey(TransactionListKeys.row('t1')), findsOneWidget);
      // Grafik & donat hanya di Harian.
      expect(find.byKey(WalletStatsKeys.donut), findsNothing);

      await tapAndSettle(tester, find.byKey(TransactionCalendarKeys.addOnDay));
      final form = tester.widget<TransactionFormScreen>(
        find.byType(TransactionFormScreen),
      );
      expect(form.initialDate, today);
      expect(form.initialWalletId, 'w1');
    });

    testWidgets('ketuk kantong → halaman kantong: ringkasan bulan & transfer '
        'berarah', (tester) async {
      final transactions = FakeTransactionRepository(wallets: wallets)
        ..stored.addAll([
          tx(
            'i1',
            TransactionType.income,
            amount: 100000,
            categoryId: 'x',
            hour: 8,
          ),
          tx(
            'e1',
            TransactionType.expense,
            amount: 25000,
            categoryId: 'x',
            hour: 9,
          ),
          tx(
            't1',
            TransactionType.transfer,
            amount: 50000,
            toWalletId: 'w2',
            fee: 2500,
            hour: 10,
          ),
          tx(
            't2',
            TransactionType.transfer,
            amount: 10000,
            walletId: 'w3',
            toWalletId: 'w1',
            hour: 11,
          ),
          tx('a1', TransactionType.adjustment, amount: 1000, hour: 12),
          tx(
            'a2',
            TransactionType.adjustment,
            amount: -7000,
            hour: 13,
            affectsBalance: false,
          ),
          // Kantong lain: tidak tampil.
          tx(
            'o1',
            TransactionType.expense,
            amount: 9000,
            walletId: 'w2',
            categoryId: 'x',
          ),
        ]);
      final first = TransactionMonth.of(CalendarDate.today()).first;
      wallets.balancesOn['w1@${first.addDays(-1).toIso()}'] = Money.units(
        2000000,
      );
      tallScreen(tester);
      await openPockets(tester, transactions: transactions);
      await tapAndSettle(tester, find.text('BCA'));

      expect(find.byType(WalletDetailScreen), findsOneWidget);
      expect(find.byType(WalletFormScreen), findsNothing);
      expect(textIn(tester, WalletDetailScreen.balanceKey), 'Rp2.800.000');
      expect(textIn(tester, WalletDetailScreen.incomeKey), 'Rp100.000');
      expect(textIn(tester, WalletDetailScreen.expenseKey), 'Rp25.000');
      expect(textIn(tester, WalletDetailScreen.transferInKey), 'Rp10.000');
      // Transfer keluar = nominal + biaya admin.
      expect(textIn(tester, WalletDetailScreen.transferOutKey), 'Rp52.500');
      // Hanya penyesuaian yang dihitung.
      expect(textIn(tester, WalletDetailScreen.adjustmentKey), 'Rp1.000');
      expect(textIn(tester, WalletDetailScreen.openingKey), 'Rp2.000.000');
      expect(textIn(tester, WalletDetailScreen.closingKey), 'Rp2.033.500');

      final out = textIn(tester, TransactionListKeys.row('t1'));
      expect(out, contains('Ke Dompet Saku'));
      expect(out, contains('biaya Rp2.500'));
      final incoming = textIn(tester, TransactionListKeys.row('t2'));
      expect(incoming, contains('Dari GoPay Toko'));
      expect(incoming, isNot(contains('biaya')));
      // Nama kantong ini tidak diulang di tiap baris.
      expect(
        textIn(tester, TransactionListKeys.row('e1')),
        isNot(contains('BCA')),
      );
      expect(
        textIn(tester, TransactionListKeys.row('a2')),
        contains('hanya catatan'),
      );
      expect(find.byKey(TransactionListKeys.row('o1')), findsNothing);
      // Total harian dari sudut kantong ini: masuk 100.000 + 10.000.
      final day = textIn(tester, TransactionListKeys.day(CalendarDate.today()));
      expect(day, contains('Rp110.000'));
      expect(day, contains('Rp77.500'));

      // Grafik saldo (2d-2b-2): titik terakhir = saldo akhir hari ini.
      expect(find.byKey(WalletStatsKeys.chart), findsOneWidget);
      expect(
        textIn(tester, WalletStatsKeys.chartLabel),
        contains('Rp2.033.500'),
      );
      if (CalendarDate.today().day > 1) {
        // Sentuh ujung kiri = tanggal 1 (belum ada transaksi) = saldo awal.
        final chart = tester.getRect(find.byKey(WalletStatsKeys.chart));
        final gesture = await tester.startGesture(
          chart.centerLeft + const Offset(1, 0),
        );
        // Tap menunggu sebentar (bersaing dengan geser daftar).
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          textIn(tester, WalletStatsKeys.chartLabel),
          contains('Rp2.000.000'),
        );
        await gesture.up();
        await tester.pump();
        expect(
          textIn(tester, WalletStatsKeys.chartLabel),
          contains('Rp2.033.500'),
        );
      }

      // Pengeluaran per kategori: hanya pengeluaran kantong ini.
      final share = textIn(tester, WalletStatsKeys.category('x'));
      expect(share, contains('Rp25.000'));
      expect(share, contains('100%'));
    });

    testWidgets('per kategori: sub digabung ke induk, ketuk = rincian', (
      tester,
    ) async {
      final transactions = FakeTransactionRepository(wallets: wallets)
        ..stored.addAll([
          tx('f1', TransactionType.expense, amount: 50000, categoryId: 'fuel'),
          tx('f2', TransactionType.expense, amount: 10000, categoryId: 'park'),
          tx('m1', TransactionType.expense, amount: 20000, categoryId: 'food'),
        ]);
      final categories = FakeCategoryRepository()
        ..stored.addAll(const [
          Category(id: 'car', kind: CategoryKind.expense, name: 'Mobil'),
          Category(
            id: 'fuel',
            kind: CategoryKind.expense,
            name: 'Bensin',
            parentId: 'car',
          ),
          Category(
            id: 'park',
            kind: CategoryKind.expense,
            name: 'Parkir',
            parentId: 'car',
          ),
          Category(id: 'food', kind: CategoryKind.expense, name: 'Makan'),
        ]);
      tallScreen(tester);
      await tester.pumpWidget(
        _app(
          repo,
          wallets: wallets,
          transactions: transactions,
          categories: categories,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.more)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MoreScreen.featureKey(MoreFeature.pockets)));
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.text('BCA'));

      expect(find.byKey(WalletStatsKeys.donut), findsOneWidget);
      double top(Key key) => tester.getTopLeft(find.byKey(key)).dy;
      // Terbesar dulu: Mobil (60.000) di atas Makan (20.000).
      expect(
        top(WalletStatsKeys.category('car')),
        lessThan(top(WalletStatsKeys.category('food'))),
      );
      expect(textIn(tester, WalletStatsKeys.category('car')), contains('75%'));
      expect(find.byKey(WalletStatsKeys.sub('fuel')), findsNothing);

      await tapAndSettle(tester, find.byKey(WalletStatsKeys.category('car')));
      expect(textIn(tester, WalletStatsKeys.sub('fuel')), contains('Rp50.000'));
      expect(find.byKey(WalletStatsKeys.sub('park')), findsOneWidget);
      // Kategori tanpa sub tidak bisa dibuka.
      await tapAndSettle(tester, find.byKey(WalletStatsKeys.category('food')));
      expect(find.byKey(WalletStatsKeys.sub('food')), findsNothing);
    });

    testWidgets('ketuk saldo → Sesuaikan saldo: selisih jadi penyesuaian', (
      tester,
    ) async {
      final transactions = FakeTransactionRepository(wallets: wallets);
      tallScreen(tester);
      await openPockets(tester, transactions: transactions);
      await tapAndSettle(tester, find.text('BCA'));
      await tapAndSettle(tester, find.byKey(WalletDetailScreen.balanceKey));
      expect(find.byKey(AdjustBalanceKeys.sheet), findsOneWidget);
      expect(find.text('Saldo sebenarnya'), findsOneWidget);

      // Belum diisi → diminta isi.
      await tapAndSettle(tester, find.byKey(AmountPad.submitKey));
      expect(find.text('Isi nominal dulu'), findsOneWidget);

      for (final key in ['3', '000', '000']) {
        await tester.tap(find.byKey(AmountPad.digitKey(key)));
        await tester.pump();
      }
      expect(
        textIn(tester, AdjustBalanceKeys.info),
        contains('selisih +Rp200.000'),
      );
      await tapAndSettle(tester, find.byKey(AmountPad.submitKey));

      final input = transactions.created.single;
      expect(input.type, TransactionType.adjustment);
      expect(input.amount, Money.units(200000));
      expect(input.walletId, 'w1');
      expect(input.affectsBalance, isTrue);
      expect(input.occurredOn, CalendarDate.today());
      expect(find.byKey(AdjustBalanceKeys.sheet), findsNothing);
      expect(find.text('Tersimpan'), findsOneWidget);
      // Saldo & riwayat langsung diperbarui.
      expect(textIn(tester, WalletDetailScreen.balanceKey), 'Rp3.000.000');
      expect(find.byKey(TransactionListKeys.row('t-1')), findsOneWidget);
    });

    testWidgets('Sesuaikan saldo: sama = ditolak; hanya catatan; kartu kredit '
        '= tagihan', (tester) async {
      final transactions = FakeTransactionRepository(wallets: wallets);
      tallScreen(tester);
      await openPockets(tester, transactions: transactions);
      await tapAndSettle(tester, find.text('Kartu Kredit'));
      await tapAndSettle(tester, find.byKey(WalletDetailScreen.adjustKey));
      expect(find.text('Tagihan sebenarnya'), findsOneWidget);

      // Tagihan sama dengan di app → tidak ada yang disesuaikan.
      for (final key in ['4', '5', '0', '000']) {
        await tester.tap(find.byKey(AmountPad.digitKey(key)));
        await tester.pump();
      }
      await tapAndSettle(tester, find.byKey(AmountPad.submitKey));
      expect(
        find.text('Saldo sudah sama, tidak ada yang perlu disesuaikan'),
        findsOneWidget,
      );
      expect(transactions.created, isEmpty);

      // Tagihan sebenarnya 500.000 → selisih −50.000, hanya dicatat.
      await tester.longPress(find.byKey(AmountPad.backspaceKey));
      await tester.pump();
      for (final key in ['5', '0', '0', '000']) {
        await tester.tap(find.byKey(AmountPad.digitKey(key)));
        await tester.pump();
      }
      await tapAndSettle(tester, find.byKey(AdjustBalanceKeys.affectsBalance));
      await tapAndSettle(tester, find.byKey(AmountPad.submitKey));
      final input = transactions.created.single;
      expect(input.amount, Money.units(-50000));
      expect(input.affectsBalance, isFalse);
      // Hanya catatan: saldo tidak berubah.
      expect(textIn(tester, WalletDetailScreen.balanceKey), '\u2212Rp450.000');
    });

    testWidgets('form ubah kantong juga punya Sesuaikan saldo', (tester) async {
      tallScreen(tester);
      await openPockets(tester);
      await openWalletForm(tester, 'BCA');
      await tester.ensureVisible(find.byKey(WalletFormScreen.adjustKey));
      await tapAndSettle(tester, find.byKey(WalletFormScreen.adjustKey));
      expect(find.byKey(AdjustBalanceKeys.sheet), findsOneWidget);
      expect(textIn(tester, AdjustBalanceKeys.info), contains('Rp2.800.000'));
    });

    testWidgets('hapus kantong tanpa transaksi lewat konfirmasi', (
      tester,
    ) async {
      tallScreen(tester);
      await openPockets(tester);
      await openWalletForm(tester, 'Dompet Saku');
      await tapAndSettle(tester, find.byKey(WalletFormScreen.deleteKey));

      expect(find.text('Hapus kantong?'), findsOneWidget);
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Hapus'),
        ),
      );
      expect(find.byType(WalletFormScreen), findsNothing);
      expect(find.text('Dompet Saku'), findsNothing);
    });

    testWidgets('kantong bertransaksi tidak dihapus, ditawari arsip', (
      tester,
    ) async {
      wallets.walletsWithTransactions.add('w3');
      tallScreen(tester);
      await openPockets(tester);
      await openWalletForm(tester, 'GoPay Toko');
      await tapAndSettle(tester, find.byKey(WalletFormScreen.deleteKey));

      expect(find.text('Kantong ini sudah punya transaksi'), findsOneWidget);
      expect(find.text('Hapus kantong?'), findsNothing);
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Arsipkan'),
        ),
      );

      final wallet = wallets.storedWallets.singleWhere((w) => w.id == 'w3');
      expect(wallet.archived, isTrue);
      expect(wallet.includeInTotal, isFalse);
      // Form tertutup → halaman kantong → kembali ke daftar.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Diarsipkan · 2'), findsOneWidget);
    });

    testWidgets('arsipkan & keluarkan dari arsip dari form', (tester) async {
      tallScreen(tester);
      await openPockets(tester);
      await openWalletForm(tester, 'Dompet Saku');
      await tapAndSettle(tester, find.byKey(WalletFormScreen.archiveKey));
      expect(
        wallets.storedWallets.singleWhere((w) => w.id == 'w2').archived,
        isTrue,
      );
      // Form tertutup → halaman kantong → kembali ke daftar.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tapAndSettle(tester, find.text('Diarsipkan · 2'));
      await openWalletForm(tester, 'Rekening Lama');
      expect(find.text('Keluarkan dari arsip'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(WalletFormScreen.archiveKey));
      final restored = wallets.storedWallets.singleWhere((w) => w.id == 'w5');
      expect(restored.archived, isFalse);
      expect(restored.includeInTotal, isTrue);
    });

    testWidgets('total per grup rata kanan, sejajar saldo kantong', (
      tester,
    ) async {
      await openPockets(tester);
      // Pribadi (nama pendek), Usaha Sampingan (nama panjang), Tanpa grup.
      final rights = [
        for (final key in [
          WalletsScreen.groupHeaderKey('g1'),
          WalletsScreen.groupHeaderKey('g2'),
        ])
          tester
              .getTopRight(
                find.descendant(
                  of: find.byKey(key),
                  matching: find.byType(AmountText),
                ),
              )
              .dx,
        tester.getTopRight(find.text('Rp0')).dx,
      ];
      expect(rights[1], moreOrLessEquals(rights[0], epsilon: 0.5));
      expect(rights[2], moreOrLessEquals(rights[0], epsilon: 0.5));
      // ...dan sejajar dengan saldo kantong di kartu (BCA).
      final walletRight = tester.getTopRight(find.text('Rp2.800.000')).dx;
      expect(rights[0], moreOrLessEquals(walletRight, epsilon: 0.5));
    });

    // Kelola grup (Tahap 2c-3c).
    testWidgets('total memakai kartu yang sama dengan kartu kantong', (
      tester,
    ) async {
      await openPockets(tester);
      expect(
        find.ancestor(of: find.text('Total'), matching: find.byType(Card)),
        findsOneWidget,
      );
    });

    testWidgets('ketuk judul grup → ubah nama & warna grup', (tester) async {
      tallScreen(tester);
      await openPockets(tester);
      await tapAndSettle(
        tester,
        find.byKey(WalletsScreen.groupHeaderKey('g1')),
      );

      expect(find.text('Ubah grup'), findsOneWidget);
      expect(find.text('Pribadi'), findsOneWidget);
      await tester.enterText(find.byKey(GroupFormScreen.nameKey), 'Rumah');
      await tapAndSettle(
        tester,
        find.byKey(MarkerColorPicker.optionKey(ColorRole.chart5)),
      );
      await tapAndSettle(tester, find.byKey(GroupFormScreen.saveKey));

      final group = wallets.storedGroups.singleWhere((g) => g.id == 'g1');
      expect(group.name, 'Rumah');
      expect(group.colorToken, 'chart5');
      expect(find.byType(GroupFormScreen), findsNothing);
      expect(find.text('Rumah'), findsOneWidget);
    });

    testWidgets('tambah grup dari bawah daftar → masuk paling bawah', (
      tester,
    ) async {
      tallScreen(tester);
      await openPockets(tester);
      await tapAndSettle(tester, find.byKey(WalletsScreen.addGroupKey));

      expect(find.text('Grup baru'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(GroupFormScreen.saveKey));
      expect(find.text('Nama grup belum diisi'), findsOneWidget);

      await tester.enterText(find.byKey(GroupFormScreen.nameKey), 'Tabungan');
      await tapAndSettle(tester, find.byKey(GroupFormScreen.saveKey));

      final group = wallets.storedGroups.singleWhere(
        (g) => g.name == 'Tabungan',
      );
      expect(group.sortOrder, 2);
      final usaha = tester.getTopLeft(find.text('Usaha Sampingan')).dy;
      final tabungan = tester.getTopLeft(find.text('Tabungan')).dy;
      expect(tabungan, greaterThan(usaha));
    });

    testWidgets('hapus grup → kantongnya pindah ke Tanpa grup', (tester) async {
      tallScreen(tester);
      await openPockets(tester);
      await tapAndSettle(
        tester,
        find.byKey(WalletsScreen.groupHeaderKey('g1')),
      );
      await tapAndSettle(tester, find.byKey(GroupFormScreen.deleteKey));

      // BCA, Dompet Saku + Rekening Lama (diarsipkan).
      expect(
        find.text(
          '3 kantong di dalamnya pindah ke "Tanpa grup". Saldonya tidak berubah.',
        ),
        findsOneWidget,
      );
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Hapus'),
        ),
      );

      expect(wallets.storedGroups.map((g) => g.id), ['g2']);
      for (final id in ['w1', 'w2', 'w5']) {
        final wallet = wallets.storedWallets.singleWhere((w) => w.id == id);
        expect(wallet.groupId, isNull, reason: id);
      }
      expect(find.text('Pribadi'), findsNothing);
      expect(find.text('BCA'), findsOneWidget);
    });

    Future<void> openManageGroups(WidgetTester tester) async {
      tallScreen(tester);
      await openPockets(tester);
      await tapAndSettle(tester, find.byKey(WalletsScreen.manageGroupsKey));
      expect(find.byType(ManageGroupsScreen), findsOneWidget);
    }

    double rowTop(WidgetTester tester, String id) =>
        tester.getTopLeft(find.byKey(ManageGroupsScreen.rowKey(id))).dy;

    testWidgets(
      'Kelola grup: jumlah kantong, pegangan geser, urutan tersimpan',
      (tester) async {
        await openManageGroups(tester);
        expect(find.text('3 kantong'), findsOneWidget);
        expect(find.text('1 kantong'), findsOneWidget);
        expect(find.byKey(ManageGroupsScreen.handleKey('g1')), findsOneWidget);
        expect(rowTop(tester, 'g1'), lessThan(rowTop(tester, 'g2')));

        tester
            .widget<ReorderableListView>(find.byType(ReorderableListView))
            .onReorderItem!(1, 0);
        await tester.pumpAndSettle();

        expect(wallets.reorderCalls, [
          ['g2', 'g1'],
        ]);
        expect(rowTop(tester, 'g2'), lessThan(rowTop(tester, 'g1')));

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        final usaha = tester.getTopLeft(find.text('Usaha Sampingan')).dy;
        final pribadi = tester.getTopLeft(find.text('Pribadi')).dy;
        expect(usaha, lessThan(pribadi));
      },
    );

    testWidgets('urutan gagal disimpan → kembali semula + pesan', (
      tester,
    ) async {
      wallets.reorderFailure = RepositoryFailure.network;
      await openManageGroups(tester);
      tester
          .widget<ReorderableListView>(find.byType(ReorderableListView))
          .onReorderItem!(1, 0);
      await tester.pumpAndSettle();

      expect(find.text('Tidak ada koneksi. Coba lagi.'), findsOneWidget);
      expect(rowTop(tester, 'g1'), lessThan(rowTop(tester, 'g2')));
      expect(wallets.storedGroups.map((g) => g.id), ['g1', 'g2']);
    });

    testWidgets('Kelola grup: ketuk baris → ubah; ＋ → grup baru', (
      tester,
    ) async {
      await openManageGroups(tester);
      await tapAndSettle(tester, find.byKey(ManageGroupsScreen.rowKey('g2')));
      expect(find.text('Ubah grup'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.byKey(ManageGroupsScreen.addKey));
      expect(find.text('Grup baru'), findsOneWidget);
    });
  });

  group('Kategori', () {
    late FakeCategoryRepository categories;

    setUp(() {
      repo = FakeAuthRepository(
        signedIn: const AppUser(id: 'user-1', email: 'uji@kantongkita.test'),
      );
      categories = FakeCategoryRepository()
        ..stored.addAll([
          // Bawaan: nama tampil dari system_key (terjemahan), bukan `name`.
          Category(
            id: 'food',
            kind: CategoryKind.expense,
            name: 'Makan & Minum',
            systemKey: 'food',
            marker: EmojiMarker.tryCreate('🍜'),
          ),
          const Category(
            id: 'car',
            kind: CategoryKind.expense,
            name: 'Mobil',
            sortOrder: 1,
          ),
          const Category(
            id: 'fuel',
            kind: CategoryKind.expense,
            name: 'Bensin',
            parentId: 'car',
            sortOrder: 2,
          ),
          const Category(
            id: 'service',
            kind: CategoryKind.expense,
            name: 'Servis',
            parentId: 'car',
            sortOrder: 3,
          ),
          const Category(
            id: 'old',
            kind: CategoryKind.expense,
            name: 'Rokok',
            archived: true,
            sortOrder: 4,
          ),
          const Category(
            id: 'salary',
            kind: CategoryKind.income,
            name: 'Gaji',
            systemKey: 'salary',
          ),
        ]);
    });

    void tallScreen(WidgetTester tester) {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> openCategories(WidgetTester tester) async {
      tallScreen(tester);
      await tester.pumpWidget(_app(repo, categories: categories));
      await tester.pumpAndSettle();
      await tapAndSettle(
        tester,
        find.byKey(AppShell.destinationKey(ShellTab.more)),
      );
      await tapAndSettle(
        tester,
        find.byKey(MoreScreen.featureKey(MoreFeature.categories)),
      );
      expect(find.byType(CategoriesScreen), findsOneWidget);
    }

    double left(WidgetTester tester, String id) => tester
        .getTopLeft(
          find.descendant(
            of: find.byKey(CategoriesScreen.rowKey(id)),
            matching: find.byType(MarkerView),
          ),
        )
        .dx;

    testWidgets('tab Pengeluaran: sub-kategori menjorok, arsip terlipat', (
      tester,
    ) async {
      await openCategories(tester);
      expect(find.text('Pengeluaran'), findsOneWidget);
      expect(find.text('Pemasukan'), findsOneWidget);
      expect(find.text('Makan & Minum'), findsOneWidget);
      // Daftar kategori utama saja; jumlah sub di bawah namanya.
      expect(find.text('2 sub-kategori'), findsOneWidget);
      expect(find.text('Bensin'), findsNothing);
      expect(find.byKey(CategoryListKeys.deleteKey('car')), findsOneWidget);
      expect(find.byKey(CategoryListKeys.editKey('car')), findsOneWidget);
      expect(find.byKey(CategoryListKeys.handleKey('car')), findsOneWidget);
      expect(find.text('Gaji'), findsNothing);

      expect(find.text('Diarsipkan · 1'), findsOneWidget);
      expect(find.text('Rokok'), findsNothing);
      await tapAndSettle(tester, find.text('Diarsipkan · 1'));
      expect(find.text('Rokok'), findsOneWidget);

      await tapAndSettle(tester, find.text('Pemasukan'));
      expect(find.text('Gaji'), findsOneWidget);
    });

    testWidgets('ubah beberapa sub lalu tombol kembali HP → daftar kategori', (
      tester,
    ) async {
      await openCategories(tester);
      await tapAndSettle(tester, find.text('Mobil'));
      for (final id in ['fuel', 'service']) {
        await tapAndSettle(tester, find.byKey(CategoryListKeys.editKey(id)));
        expect(find.byType(CategoryFormScreen), findsOneWidget);
        await tapAndSettle(tester, find.byKey(CategoryFormScreen.saveKey));
        expect(find.byType(CategorySubsScreen), findsOneWidget);
      }
      // Satu kali kembali = naik satu tingkat, bukan ke form yang tadi.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(CategoryFormScreen), findsNothing);
      expect(find.byType(CategorySubsScreen), findsNothing);
      expect(find.byType(CategoriesScreen), findsOneWidget);
    });

    testWidgets('ketuk kategori → halaman sub-kategori (bukan langsung ubah)', (
      tester,
    ) async {
      await openCategories(tester);
      await tapAndSettle(tester, find.text('Mobil'));
      expect(find.byType(CategorySubsScreen), findsOneWidget);
      expect(find.byType(CategoryFormScreen), findsNothing);
      expect(find.text('Bensin'), findsOneWidget);
      expect(find.text('Servis'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Bensin')).dy,
        lessThan(tester.getTopLeft(find.text('Servis')).dy),
      );

      // ＋ di halaman sub → "Sub dari" sudah terisi induknya.
      await tapAndSettle(tester, find.byKey(CategorySubsScreen.addKey));
      expect(find.text('Kategori baru · Pengeluaran'), findsOneWidget);
      await tester.enterText(find.byKey(CategoryFormScreen.nameKey), 'Tol');
      await tapAndSettle(tester, find.byKey(CategoryFormScreen.saveKey));
      final created = categories.stored.singleWhere((c) => c.name == 'Tol');
      expect(created.parentId, 'car');
      expect(find.byType(CategorySubsScreen), findsOneWidget);
      expect(find.text('Tol'), findsOneWidget);

      // Urutan sub tersimpan.
      tester
          .widget<ReorderableListView>(find.byType(ReorderableListView))
          .onReorderItem!(1, 0);
      await tester.pumpAndSettle();
      expect(categories.reorderCalls.last.take(2).toList(), [
        'service',
        'fuel',
      ]);
      expect(
        tester.getTopLeft(find.text('Servis')).dy,
        lessThan(tester.getTopLeft(find.text('Bensin')).dy),
      );

      // 🗑 sub → konfirmasi → hilang.
      await tapAndSettle(
        tester,
        find.byKey(CategoryListKeys.deleteKey('fuel')),
      );
      expect(
        find.text('Transaksi lama tetap memakai kategori ini.'),
        findsOneWidget,
      );
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Hapus'),
        ),
      );
      expect(categories.stored.where((c) => c.id == 'fuel'), isEmpty);
      expect(find.text('Bensin'), findsNothing);
    });

    testWidgets('tahan & geser kategori utama → urutan tersimpan', (
      tester,
    ) async {
      await openCategories(tester);
      tester
          .widget<ReorderableListView>(find.byType(ReorderableListView).first)
          .onReorderItem!(1, 0);
      await tester.pumpAndSettle();
      expect(categories.reorderCalls, [
        ['car', 'food'],
      ]);
      expect(
        tester.getTopLeft(find.text('Mobil')).dy,
        lessThan(tester.getTopLeft(find.text('Makan & Minum')).dy),
      );
    });

    testWidgets('＋ di tab Pemasukan → kategori pemasukan baru, paling bawah', (
      tester,
    ) async {
      await openCategories(tester);
      await tapAndSettle(tester, find.text('Pemasukan'));
      await tapAndSettle(tester, find.byKey(CategoriesScreen.addKey));
      expect(find.byType(CategoryFormScreen), findsOneWidget);
      expect(find.text('Kategori baru · Pemasukan'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(CategoryFormScreen.saveKey));
      expect(find.text('Nama kategori belum diisi'), findsOneWidget);

      await tester.enterText(
        find.byKey(CategoryFormScreen.nameKey),
        'Freelance',
      );
      await tapAndSettle(tester, find.byKey(CategoryFormScreen.saveKey));

      final created = categories.stored.singleWhere(
        (c) => c.name == 'Freelance',
      );
      expect(created.kind, CategoryKind.income);
      expect(created.parentId, isNull);
      expect(created.sortOrder, 1);
      expect(find.byType(CategoryFormScreen), findsNothing);
      expect(find.text('Freelance'), findsOneWidget);
    });

    testWidgets('sub-kategori baru lewat "Sub dari"', (tester) async {
      await openCategories(tester);
      await tapAndSettle(tester, find.byKey(CategoriesScreen.addKey));
      await tester.enterText(find.byKey(CategoryFormScreen.nameKey), 'Parkir');
      await tapAndSettle(tester, find.byKey(CategoryFormScreen.parentKey));
      // Hanya kategori utama aktif berjenis sama yang bisa dipilih.
      expect(find.text('Bensin'), findsNothing);
      expect(find.text('Rokok'), findsNothing);
      await tapAndSettle(tester, find.text('Mobil').last);
      await tapAndSettle(tester, find.byKey(CategoryFormScreen.saveKey));

      final created = categories.stored.singleWhere((c) => c.name == 'Parkir');
      expect(created.parentId, 'car');
      expect(created.kind, CategoryKind.expense);
      expect(find.text('3 sub-kategori'), findsOneWidget);
      await tapAndSettle(tester, find.text('Mobil'));
      expect(find.text('Parkir'), findsOneWidget);
    });

    testWidgets(
      'kategori bawaan: nama tetap → tetap bawaan; diganti → nama user',
      (tester) async {
        await openCategories(tester);
        await tapAndSettle(
          tester,
          find.byKey(CategoryListKeys.editKey('food')),
        );
        expect(find.text('Ubah kategori · Pengeluaran'), findsOneWidget);
        await tapAndSettle(
          tester,
          find.byKey(MarkerColorPicker.optionKey(ColorRole.chart10)),
        );
        await tapAndSettle(tester, find.byKey(CategoryFormScreen.saveKey));
        var food = categories.byId('food');
        expect(food.systemKey, 'food');
        expect(food.name, 'Makan & Minum');
        expect(food.colorToken, 'chart10');

        await tapAndSettle(
          tester,
          find.byKey(CategoryListKeys.editKey('food')),
        );
        await tester.enterText(find.byKey(CategoryFormScreen.nameKey), 'Jajan');
        await tapAndSettle(tester, find.byKey(CategoryFormScreen.saveKey));
        food = categories.byId('food');
        expect(food.systemKey, isNull);
        expect(food.name, 'Jajan');
        expect(find.text('Jajan'), findsOneWidget);
      },
    );

    testWidgets('induk punya sub → "Sub dari" dikunci', (tester) async {
      await openCategories(tester);
      await tapAndSettle(tester, find.text('Mobil'));
      await tapAndSettle(tester, find.byKey(CategorySubsScreen.editParentKey));
      expect(
        find.text('Punya sub-kategori, jadi tetap kategori utama'),
        findsOneWidget,
      );
      final field = tester.widget<DropdownButtonFormField<String>>(
        find.byKey(CategoryFormScreen.parentKey),
      );
      expect(field.onChanged, isNull);
    });

    testWidgets('arsip induk → sub-kategorinya ikut; keluar arsip lagi', (
      tester,
    ) async {
      await openCategories(tester);
      await tapAndSettle(tester, find.byKey(CategoryListKeys.editKey('car')));
      await tapAndSettle(tester, find.byKey(CategoryFormScreen.archiveKey));

      for (final id in ['car', 'fuel', 'service']) {
        expect(categories.byId(id).archived, isTrue, reason: id);
      }
      expect(find.text('Diarsipkan · 4'), findsOneWidget);
      await tapAndSettle(tester, find.text('Diarsipkan · 4'));
      expect(find.text('Mobil › Bensin'), findsOneWidget);

      await tapAndSettle(tester, find.text('Mobil › Bensin'));
      expect(find.text('Keluarkan dari arsip'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(CategoryFormScreen.archiveKey));
      expect(categories.byId('fuel').archived, isFalse);
      expect(categories.byId('car').archived, isFalse);
      expect(categories.byId('service').archived, isTrue);
    });

    testWidgets('hapus induk → sub-kategorinya jadi kategori utama', (
      tester,
    ) async {
      await openCategories(tester);
      await tapAndSettle(tester, find.byKey(CategoryListKeys.deleteKey('car')));
      expect(
        find.text(
          '2 sub-kategorinya jadi kategori utama. Transaksi lama tetap memakai '
          'kategori ini.',
        ),
        findsOneWidget,
      );
      await tapAndSettle(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Hapus'),
        ),
      );

      expect(categories.stored.where((c) => c.id == 'car'), isEmpty);
      expect(categories.byId('fuel').parentId, isNull);
      expect(find.text('Mobil'), findsNothing);
      expect(left(tester, 'fuel'), moreOrLessEquals(left(tester, 'food')));
    });
  });

  group('Catat transaksi', () {
    late FakeWalletRepository wallets;
    late FakeCategoryRepository categories;
    late FakeTransactionRepository transactions;

    setUp(() {
      repo = FakeAuthRepository(
        signedIn: const AppUser(id: 'user-1', email: 'uji@kantongkita.test'),
      );
      wallets = FakeWalletRepository()
        ..storedGroups.add(const WalletGroup(id: 'g1', name: 'Pribadi'))
        ..storedWallets.addAll([
          Wallet(
            id: 'w1',
            groupId: 'g1',
            name: 'BCA',
            kind: WalletKind.bank,
            openingBalance: Money.units(1000000),
          ),
          Wallet(
            id: 'w2',
            groupId: 'g1',
            name: 'Dompet',
            kind: WalletKind.cash,
            openingBalance: Money.units(200000),
          ),
          Wallet(
            id: 'w3',
            name: 'Kartu',
            kind: WalletKind.credit,
            openingBalance: Money.units(-300000),
          ),
        ]);
      categories = FakeCategoryRepository()
        ..stored.addAll(const [
          Category(
            id: 'food',
            kind: CategoryKind.expense,
            name: 'Makan & Minum',
            systemKey: 'food',
          ),
          Category(
            id: 'car',
            kind: CategoryKind.expense,
            name: 'Mobil',
            sortOrder: 1,
          ),
          Category(
            id: 'fuel',
            kind: CategoryKind.expense,
            name: 'Bensin',
            parentId: 'car',
            sortOrder: 2,
          ),
          Category(
            id: 'salary',
            kind: CategoryKind.income,
            name: 'Gaji',
            systemKey: 'salary',
          ),
        ]);
      transactions = FakeTransactionRepository(wallets: wallets);
    });

    Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    /// [phone] = layar HP Fillian (360×800dp, status bar & garis navigasi).
    Future<void> openForm(WidgetTester tester, {bool phone = false}) async {
      if (phone) {
        tester.view
          ..physicalSize = const Size(1080, 2400)
          ..devicePixelRatio = 3
          ..padding = const FakeViewPadding(top: 108, bottom: 45)
          ..viewPadding = const FakeViewPadding(top: 108, bottom: 45);
      } else {
        tester.view
          ..physicalSize = const Size(800, 2400)
          ..devicePixelRatio = 1;
      }
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          repo,
          wallets: wallets,
          categories: categories,
          transactions: transactions,
        ),
      );
      await tester.pumpAndSettle();
      await tapAndSettle(
        tester,
        find.byKey(AppShell.destinationKey(ShellTab.add)),
      );
      expect(find.byType(TransactionFormScreen), findsOneWidget);
    }

    /// Ketik di keypad, mis. `['2', '5', '000']`; `+ - * / =` = operator,
    /// `<` = hapus.
    Future<void> type(WidgetTester tester, List<String> keys) async {
      for (final key in keys) {
        await tester.tap(
          find.byKey(switch (key) {
            '<' => AmountPad.backspaceKey,
            '=' => AmountPad.equalsKey,
            '+' => AmountPad.operatorKey(CalcOp.add),
            '-' => AmountPad.operatorKey(CalcOp.subtract),
            '*' => AmountPad.operatorKey(CalcOp.multiply),
            '/' => AmountPad.operatorKey(CalcOp.divide),
            _ => AmountPad.digitKey(key),
          }),
        );
        await tester.pump();
      }
    }

    /// Tombol besar keypad (> / ✓) atau tombol Simpan lebar (Catatan).
    Finder submitButton() {
      final pad = find.byKey(AmountPad.submitKey);
      return pad.evaluate().isNotEmpty
          ? pad
          : find.byKey(TransactionFormKeys.save);
    }

    Future<void> submit(WidgetTester tester) =>
        tapAndSettle(tester, submitButton());

    /// Hanya baris kolom aktif yang terlihat: lompat lewat titik penanda.
    Future<void> goTo(WidgetTester tester, TransactionField field) =>
        tapAndSettle(tester, find.byKey(TransactionFormKeys.stepKey(field)));

    /// Benar-benar terlihat (tidak terpotong laci).
    Finder visible(Key key) => find.byKey(key).hitTestable();

    Finder from(String id) =>
        find.byKey(TransactionFormKeys.walletKey('from', id));
    Finder to(String id) => find.byKey(TransactionFormKeys.walletKey('to', id));
    Finder category(String id) =>
        find.byKey(TransactionFormKeys.categoryKey(id));
    Finder sub(String id) => find.byKey(TransactionFormKeys.subKey(id));

    /// Nominal → kategori → kantong; berakhir di Catatan (tombol Simpan).
    Future<void> fillExpense(
      WidgetTester tester, {
      List<String> amount = const ['9'],
    }) async {
      await type(tester, amount);
      await submit(tester);
      await tapAndSettle(tester, category('food'));
      await tapAndSettle(tester, from('w1'));
    }

    testWidgets('pengeluaran: Nominal > kartu kategori > kantong > Simpan', (
      tester,
    ) async {
      await openForm(tester);
      expect(find.text('KELUAR'), findsOneWidget);
      expect(find.text('MASUK'), findsOneWidget);
      expect(find.text('TRANSFER'), findsOneWidget);
      expect(find.byType(AmountPad), findsOneWidget);
      await type(tester, ['2', '5', '000']);
      expect(find.text('\u2212Rp25.000'), findsOneWidget);

      await submit(tester);
      // Keypad hanya untuk Nominal; kartu kategori tanpa tombol ">".
      expect(find.byType(AmountPad), findsNothing);
      expect(find.byKey(TransactionFormKeys.save), findsNothing);
      // Kategori tanpa sub → langsung ke Kantong.
      await tapAndSettle(tester, category('food'));
      expect(from('w2'), findsOneWidget);
      // Kantong dipilih → ke Catatan (tanpa memunculkan keyboard).
      await tapAndSettle(tester, from('w2'));
      expect(from('w2'), findsNothing);
      // Semua kolom tetap terlihat (bawaan); kantong terisi.
      expect(visible(TransactionFormKeys.note), findsOneWidget);
      expect(visible(TransactionFormKeys.walletField), findsOneWidget);
      expect(find.text('Dompet'), findsOneWidget);
      expect(find.byKey(TransactionFormKeys.save), findsOneWidget);
      await tester.enterText(
        find.byKey(TransactionFormKeys.note),
        'Nasi padang',
      );
      await submit(tester);

      final input = transactions.created.single;
      expect(input.type, TransactionType.expense);
      expect(input.amount, Money.units(25000));
      expect(input.walletId, 'w2');
      expect(input.categoryId, 'food');
      expect(input.note, 'Nasi padang');
      expect(input.occurredOn, CalendarDate.today());
      expect(input.affectsBalance, isTrue);
      expect(find.byType(TransactionFormScreen), findsNothing);
      expect(find.text('Tersimpan'), findsOneWidget);
      expect(wallets.movements['w2'], Money.units(-25000));
    });

    testWidgets('tombol kirim keyboard di Catatan = Simpan', (tester) async {
      await openForm(tester);
      await fillExpense(tester);
      await goTo(tester, TransactionField.note);
      await tester.enterText(find.byKey(TransactionFormKeys.note), 'Parkir');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(transactions.created.single.note, 'Parkir');
    });

    testWidgets('Simpan dengan kolom kosong → kembali ke kolom + pesan', (
      tester,
    ) async {
      await openForm(tester);
      await submit(tester); // Nominal kosong → Kategori (belum ada pesan)
      expect(category('food'), findsOneWidget);
      expect(find.byKey(TransactionFormKeys.error), findsNothing);

      await goTo(tester, TransactionField.note);
      await submit(tester); // tidak ada lagi di depan → Nominal + pesan
      expect(find.byType(AmountPad), findsOneWidget);
      expect(find.text('Isi nominal dulu'), findsOneWidget);
      await type(tester, ['5']);
      expect(find.text('Isi nominal dulu'), findsNothing);

      await goTo(tester, TransactionField.note);
      await submit(tester);
      expect(find.text('Pilih kategori dulu'), findsOneWidget);
      await tapAndSettle(tester, category('food')); // → Kantong
      await goTo(tester, TransactionField.note);
      await submit(tester);
      expect(find.text('Pilih kantong dulu'), findsOneWidget);
      expect(from('w1'), findsOneWidget);
      expect(transactions.created, isEmpty);
    });

    testWidgets('HP 360×800: keypad utuh; pesan di kolom tidak menggeser', (
      tester,
    ) async {
      await openForm(tester, phone: true);
      final one = find.byKey(AmountPad.digitKey('1'));
      // Keypad tidak perlu digulir dan tidak terpotong pegangan laci.
      expect(
        find.ancestor(of: one, matching: find.byType(SingleChildScrollView)),
        findsNothing,
      );
      final handle = tester.getRect(
        find.byKey(TransactionFormKeys.drawerHandle),
      );
      final before = tester.getRect(one);
      expect(before.top, greaterThanOrEqualTo(handle.bottom - 0.5));
      expect(
        tester.getRect(find.byKey(AmountPad.digitKey('0'))).bottom,
        lessThanOrEqualTo(800 - 15 + 0.5),
      );
      // Semua kolom tetap terlihat.
      expect(visible(TransactionFormKeys.note), findsOneWidget);

      // Isi Catatan dulu lalu ✓ → kembali ke Nominal + pesan di kolomnya.
      await goTo(tester, TransactionField.note);
      await tester.enterText(find.byKey(TransactionFormKeys.note), 'Parkir');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(TransactionFormKeys.amountField),
          matching: find.text('Isi nominal dulu'),
        ),
        findsOneWidget,
      );
      expect(tester.getRect(one), before);
    });

    testWidgets('geser kanan/kiri di area bawah = ganti tipe', (tester) async {
      await openForm(tester);
      Future<void> swipe(Finder on, double dx) async {
        await tester.fling(on, Offset(dx, 0), 1000);
        await tester.pumpAndSettle();
      }

      await type(tester, ['5', '000']);
      // Kiri di keypad: Keluar → Masuk (nominal tetap; keypad tetap bisa
      // diketuk).
      await swipe(find.byKey(AmountPad.digitKey('5')), -200);
      await goTo(tester, TransactionField.category);
      expect(category('salary'), findsOneWidget);
      expect(category('food'), findsNothing);
      // Kiri di kolom isian: Masuk → Transfer (Dari | Ke muncul).
      await swipe(find.byKey(TransactionFormKeys.amountField), -200);
      expect(find.byKey(TransactionFormKeys.toWalletField), findsOneWidget);
      // Ujung: tetap Transfer.
      await swipe(find.byKey(TransactionFormKeys.amountField), -200);
      expect(find.byKey(TransactionFormKeys.toWalletField), findsOneWidget);
      // Kanan dua kali: Transfer → Masuk → Keluar.
      await swipe(find.byKey(TransactionFormKeys.amountField), 200);
      expect(find.byKey(TransactionFormKeys.toWalletField), findsNothing);
      await swipe(find.byKey(TransactionFormKeys.amountField), 200);
      await goTo(tester, TransactionField.category);
      expect(category('food'), findsOneWidget);
      // Ketukan biasa tetap jalan.
      await goTo(tester, TransactionField.amount);
      await type(tester, ['1']);
      // Nominal tidak hilang saat ganti tipe.
      expect(find.text('\u2212Rp50.001'), findsOneWidget);
    });

    testWidgets('bawaan semua kolom terlihat; Perbesar = satu kolom aktif', (
      tester,
    ) async {
      await openForm(tester);
      for (final key in [
        TransactionFormKeys.amountField,
        TransactionFormKeys.categoryField,
        TransactionFormKeys.walletField,
        TransactionFormKeys.note,
      ]) {
        expect(visible(key), findsOneWidget, reason: '$key');
      }
      expect(find.text('Catatan (opsional)'), findsOneWidget);
      expect(find.text('Perbesar'), findsOneWidget);

      // Perbesar area input → hanya kolom aktif.
      await tapAndSettle(tester, find.byKey(TransactionFormKeys.drawerHandle));
      expect(find.text('Perkecil'), findsOneWidget);
      expect(visible(TransactionFormKeys.amountField), findsOneWidget);
      expect(visible(TransactionFormKeys.categoryField), findsNothing);

      // Geser baris kolom isian ke atas = kolom berikutnya.
      await tester.fling(
        find.byKey(TransactionFormKeys.rows),
        const Offset(0, -60),
        800,
      );
      await tester.pumpAndSettle();
      expect(visible(TransactionFormKeys.categoryField), findsOneWidget);
      expect(visible(TransactionFormKeys.amountField), findsNothing);
      expect(category('food'), findsOneWidget);

      // Tarik pegangan ke bawah = Perkecil lagi (semua kolom).
      await tester.fling(
        find.byKey(TransactionFormKeys.drawerHandle),
        const Offset(0, 200),
        800,
      );
      await tester.pumpAndSettle();
      expect(visible(TransactionFormKeys.amountField), findsOneWidget);
      expect(visible(TransactionFormKeys.note), findsOneWidget);
      // Tarik ke atas = Perbesar.
      await tester.fling(
        find.byKey(TransactionFormKeys.drawerHandle),
        const Offset(0, -200),
        800,
      );
      await tester.pumpAndSettle();
      expect(visible(TransactionFormKeys.note), findsNothing);
    });

    testWidgets('mengetik Catatan: kolom Catatan naik ke atas, lalu kembali', (
      tester,
    ) async {
      await openForm(tester);
      final before = tester.getRect(find.byKey(TransactionFormKeys.note)).top;
      await tapAndSettle(tester, find.byKey(TransactionFormKeys.note));
      final focused = tester.getRect(find.byKey(TransactionFormKeys.note)).top;
      expect(focused, lessThan(before));
      expect(visible(TransactionFormKeys.amountField), findsNothing);
      // Selesai mengetik (fokus pindah) → semua kolom lagi.
      await goTo(tester, TransactionField.amount);
      expect(visible(TransactionFormKeys.note), findsOneWidget);
      expect(visible(TransactionFormKeys.amountField), findsOneWidget);
    });

    testWidgets('keypad: operator ÷ × + − di kolom 4, ⌫ = ✓ di kolom 5', (
      tester,
    ) async {
      await openForm(tester);
      Offset at(Key key) => tester.getCenter(find.byKey(key));
      // Baris 000 (lebar 2) membagi sisa lebar sedikit berbeda: toleransi 2px.
      Matcher near(double v) => moreOrLessEquals(v, epsilon: 2);
      final ops = [
        at(AmountPad.operatorKey(CalcOp.divide)),
        at(AmountPad.operatorKey(CalcOp.multiply)),
        at(AmountPad.operatorKey(CalcOp.add)),
        at(AmountPad.operatorKey(CalcOp.subtract)),
      ];
      for (var i = 1; i < ops.length; i++) {
        expect(ops[i].dy, greaterThan(ops[i - 1].dy));
        expect(ops[i].dx, near(ops[0].dx));
      }
      final back = at(AmountPad.backspaceKey);
      final equals = at(AmountPad.equalsKey);
      final submit = at(AmountPad.submitKey);
      expect(back.dx, greaterThan(ops[0].dx));
      expect(equals.dx, near(back.dx));
      expect(submit.dx, near(back.dx));
      expect(back.dy, lessThan(equals.dy));
      expect(equals.dy, lessThan(submit.dy));
      expect(at(AmountPad.digitKey('3')).dy, near(ops[0].dy));
    });

    testWidgets('kalkulator: + − × ÷ =, hapus, tahan = kosongkan', (
      tester,
    ) async {
      await openForm(tester);
      await type(tester, ['2', '5', '000']);
      await type(tester, ['+', '1', '2', '5', '0', '0', '*', '2']);
      expect(find.text('25.000 + 12.500 \u00d7 2'), findsOneWidget);
      expect(find.text('\u2212Rp50.000'), findsOneWidget);

      await type(tester, ['=']);
      expect(find.byKey(TransactionFormKeys.expression), findsNothing);
      expect(find.text('\u2212Rp50.000'), findsOneWidget);

      await type(tester, ['<']);
      expect(find.text('\u2212Rp5.000'), findsOneWidget);
      await tester.longPress(find.byKey(AmountPad.backspaceKey));
      await tester.pump();
      expect(find.text('Rp0'), findsOneWidget);
    });

    testWidgets('keypad membesar mengisi ruang di bawah kolom isian', (
      tester,
    ) async {
      await openForm(tester);
      final key = tester.getSize(find.byKey(AmountPad.digitKey('1')));
      expect(key.height, greaterThan(AmountPad.minKeyHeight));
      // Tombol tidak tertutup: baris terakhir di dalam layar.
      final zero = tester.getRect(find.byKey(AmountPad.digitKey('0')));
      expect(zero.bottom, lessThanOrEqualTo(2400));
    });

    testWidgets('ketuk kolom → area input berganti; ✏️ membuka Kategori', (
      tester,
    ) async {
      await openForm(tester);
      await goTo(tester, TransactionField.category);
      expect(find.byType(AmountPad), findsNothing);
      expect(category('food'), findsOneWidget);
      await tapAndSettle(
        tester,
        find.byKey(TransactionFormKeys.manageCategories),
      );
      expect(find.byType(CategoriesScreen), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionFormScreen), findsOneWidget);
      expect(category('food'), findsOneWidget);

      await goTo(tester, TransactionField.wallet);
      expect(from('w1'), findsOneWidget);
      await goTo(tester, TransactionField.amount);
      expect(find.byType(AmountPad), findsOneWidget);
    });

    testWidgets('hasil hitungan minus tidak bisa disimpan', (tester) async {
      await openForm(tester);
      await fillExpense(tester, amount: ['5', '-', '8']);
      await submit(tester);
      expect(
        find.text('Hasil hitungan tidak valid (minus atau terlalu besar)'),
        findsOneWidget,
      );
      expect(find.byType(AmountPad), findsOneWidget);
      expect(transactions.created, isEmpty);
    });

    testWidgets('induk bersub = dropdown: buka → sub menjorok; sub wajib', (
      tester,
    ) async {
      await openForm(tester);
      await type(tester, ['1', '0', '0', '000']);
      await submit(tester);
      // Tertutup: sub belum tampil.
      expect(sub('fuel'), findsNothing);
      await tapAndSettle(tester, category('car'));
      // Terbuka: sub di bawah induknya, menjorok; induk tidak terpilih.
      expect(sub('fuel'), findsOneWidget);
      expect(
        tester.getRect(sub('fuel')).top,
        greaterThan(tester.getRect(category('car')).top),
      );
      expect(
        tester
            .getTopLeft(
              find.descendant(
                of: sub('fuel'),
                matching: find.byType(MarkerView),
              ),
            )
            .dx,
        greaterThan(
          tester
              .getTopLeft(
                find.descendant(
                  of: category('car'),
                  matching: find.byType(MarkerView),
                ),
              )
              .dx,
        ),
      );
      expect(find.text('Pilih kategori'), findsWidgets);
      // Ketuk lagi → tertutup.
      await tapAndSettle(tester, category('car'));
      expect(sub('fuel'), findsNothing);
      await tapAndSettle(tester, category('car'));

      await tapAndSettle(tester, sub('fuel')); // → Kantong
      await tapAndSettle(tester, from('w1'));

      // Buka lagi kolom Kategori → dropdown induknya sudah terbuka.
      await goTo(tester, TransactionField.category);
      expect(find.text('Mobil › Bensin'), findsOneWidget);
      expect(sub('fuel'), findsOneWidget);
      await goTo(tester, TransactionField.note);
      await submit(tester);
      expect(transactions.created.single.categoryId, 'fuel');
    });

    testWidgets('pemasukan memakai kategori pemasukan', (tester) async {
      await openForm(tester);
      await tapAndSettle(
        tester,
        find.byKey(TransactionFormKeys.typeKey(TransactionType.income)),
      );
      await type(tester, ['5', '000', '000']);
      await submit(tester);
      expect(category('food'), findsNothing);
      await tapAndSettle(tester, category('salary'));
      await tapAndSettle(tester, from('w1'));
      await submit(tester);
      final input = transactions.created.single;
      expect(input.type, TransactionType.income);
      expect(input.categoryId, 'salary');
      expect(wallets.movements['w1'], Money.units(5000000));
    });

    testWidgets('transfer: dari | ke, tujuan harus beda, biaya admin', (
      tester,
    ) async {
      await openForm(tester);
      await tapAndSettle(
        tester,
        find.byKey(TransactionFormKeys.typeKey(TransactionType.transfer)),
      );
      expect(
        find.byKey(TransactionFormKeys.stepKey(TransactionField.category)),
        findsNothing,
      );
      expect(
        find.byKey(TransactionFormKeys.stepKey(TransactionField.fee)),
        findsOneWidget,
      );
      await type(tester, ['5', '0', '0', '000']);
      await submit(tester);
      await tapAndSettle(tester, from('w1'));
      // Langsung ke "Ke kantong"; kantong asal tidak bisa dipilih.
      await tapAndSettle(tester, to('w1'));
      expect(to('w2'), findsOneWidget);
      await tapAndSettle(tester, to('w2'));
      // → Biaya admin (keypad lagi).
      expect(find.byType(AmountPad), findsOneWidget);
      await type(tester, ['2', '5', '0', '0']);
      expect(find.text('Rp2.500'), findsOneWidget);
      // Tidak langsung simpan: ">" ke Catatan dulu (Fillian 27 Des).
      await submit(tester);
      expect(transactions.created, isEmpty);
      expect(find.byKey(TransactionFormKeys.note), findsOneWidget);
      expect(find.text('Catatan (opsional)'), findsOneWidget);
      await submit(tester);

      final input = transactions.created.single;
      expect(input.type, TransactionType.transfer);
      expect(input.amount, Money.units(500000));
      expect(input.fee, Money.units(2500));
      expect(input.toWalletId, 'w2');
      expect(input.categoryId, isNull);
      expect(wallets.movements['w1'], Money.units(-502500));
      expect(wallets.movements['w2'], Money.units(500000));
    });

    testWidgets('penyesuaian tidak ada di form; Tag masih nonaktif', (
      tester,
    ) async {
      await openForm(tester);
      expect(
        find.byKey(TransactionFormKeys.typeKey(TransactionType.adjustment)),
        findsNothing,
      );
      await goTo(tester, TransactionField.category);
      await tapAndSettle(tester, find.byKey(TransactionFormKeys.tagField));
      expect(find.text('Segera hadir'), findsWidgets);
      expect(category('food'), findsOneWidget);
    });

    testWidgets(
      'baris tanggal: SEN…MIN, hari ini terpilih, geser = pekan lalu',
      (tester) async {
        await openForm(tester);
        final today = CalendarDate.today();
        for (final name in ['SEN', 'SEL', 'RAB', 'KAM', 'JUM', 'SAB', 'MIN']) {
          expect(find.text(name), findsOneWidget);
        }
        expect(find.byKey(TransactionFormKeys.dayKey(today)), findsOneWidget);

        // Tanggal depan di pekan ini tidak bisa dipilih.
        if (today.weekday < DateTime.sunday) {
          await tapAndSettle(
            tester,
            find.byKey(TransactionFormKeys.dayKey(today.addDays(1))),
          );
        }

        // Pekan lalu: geser ke kanan, pilih hari yang sama pekan lalu.
        final lastWeek = today.addDays(-7);
        await tester.drag(
          find.byKey(TransactionFormKeys.weekPager),
          const Offset(500, 0),
        );
        await tester.pumpAndSettle();
        await tapAndSettle(
          tester,
          find.byKey(TransactionFormKeys.dayKey(lastWeek)),
        );

        await fillExpense(tester);
        // Jam = jam yang tampil di form (bawaan: saat form dibuka).
        final shown = tester
            .widget<Text>(find.byKey(TransactionFormKeys.time))
            .data!;
        await submit(tester);
        final input = transactions.created.single;
        expect(input.occurredOn, lastWeek);
        final local = input.occurredAt.toLocal();
        expect(
          '${local.hour.toString().padLeft(2, '0')}:'
          '${local.minute.toString().padLeft(2, '0')}',
          shown,
        );
      },
    );

    testWidgets('jam transaksi bisa diubah', (tester) async {
      await openForm(tester);
      // Judul bulan di kiri, jam & kalender di kanan.
      final title = tester.getRect(find.byKey(TransactionFormKeys.weekTitle));
      final clock = tester.getRect(find.byKey(TransactionFormKeys.timeChip));
      expect(title.left, lessThan(clock.left));
      expect(title.left, lessThan(40));
      await tapAndSettle(tester, find.byKey(TransactionFormKeys.timeChip));
      final dialog = find.byType(TimePickerDialog);
      expect(dialog, findsOneWidget);
      await tapAndSettle(
        tester,
        find.descendant(
          of: dialog,
          matching: find.byIcon(Icons.keyboard_outlined),
        ),
      );
      final fields = find.descendant(
        of: dialog,
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.at(0), '07');
      await tester.enterText(fields.at(1), '05');
      await tapAndSettle(
        tester,
        find.descendant(of: dialog, matching: find.byType(TextButton)).last,
      );
      expect(find.text('07:05'), findsOneWidget);

      await fillExpense(tester);
      await submit(tester);
      final local = transactions.created.single.occurredAt.toLocal();
      expect((local.hour, local.minute), (7, 5));
      expect(transactions.created.single.occurredOn, CalendarDate.today());
    });

    testWidgets('tanggal dari kalender; tanggal depan tidak tersedia', (
      tester,
    ) async {
      await openForm(tester);
      final today = CalendarDate.today();
      // Tanggal 1 bulan ini (hari ini bila memang tanggal 1).
      final target = CalendarDate(today.year, today.month, 1);
      await tapAndSettle(tester, find.byKey(TransactionFormKeys.calendar));
      final dialog = find.byType(DatePickerDialog);
      // Tanggal depan tidak ada di kalender (batas = hari ini).
      if (today.day < today.lastOfMonth.day) {
        final tomorrow = find.descendant(
          of: dialog,
          matching: find.text('${today.day + 1}'),
        );
        if (tomorrow.evaluate().isNotEmpty) {
          await tapAndSettle(tester, tomorrow);
          expect(find.byType(DatePickerDialog), findsOneWidget);
        }
      }
      await tapAndSettle(
        tester,
        find.descendant(of: dialog, matching: find.text('${target.day}')),
      );
      await tapAndSettle(
        tester,
        find.descendant(of: dialog, matching: find.byType(TextButton)).last,
      );
      expect(find.byKey(TransactionFormKeys.dayKey(target)), findsOneWidget);

      await fillExpense(tester);
      await submit(tester);
      expect(transactions.created.single.occurredOn, target);
    });

    testWidgets('gagal menyimpan → pesan, form tetap terbuka', (tester) async {
      transactions.failWith = RepositoryFailure.network;
      await openForm(tester);
      await fillExpense(tester);
      await submit(tester);
      expect(find.text('Tidak ada koneksi. Coba lagi.'), findsOneWidget);
      expect(find.byType(TransactionFormScreen), findsOneWidget);
    });

    // --- Tab Transaksi (Tahap 2d-2a) ---------------------------------------

    Future<void> openList(WidgetTester tester) async {
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          repo,
          wallets: wallets,
          categories: categories,
          transactions: transactions,
        ),
      );
      await tester.pumpAndSettle();
      await tapAndSettle(
        tester,
        find.byKey(AppShell.destinationKey(ShellTab.transactions)),
      );
      expect(find.byType(TransactionsScreen), findsOneWidget);
    }

    Transaction tx(
      String id,
      TransactionType type,
      CalendarDate day,
      int hour,
      int minute, {
      required int amount,
      String walletId = 'w1',
      String? toWalletId,
      int fee = 0,
      String? categoryId,
      String? note,
    }) => Transaction(
      id: id,
      type: type,
      amount: Money.units(amount),
      walletId: walletId,
      toWalletId: toWalletId,
      fee: Money.units(fee),
      categoryId: categoryId,
      occurredOn: day,
      occurredAt: occurredAtWithTime(day, hour, minute),
      note: note,
    );

    String textOf(WidgetTester tester, Key key) => tester
        .widgetList<Text>(
          find.descendant(of: find.byKey(key), matching: find.byType(Text)),
        )
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
        .join('|');

    testWidgets('Kalender: masuk/keluar per tanggal, ketuk → daftar hari itu, '
        'catat di tanggal itu', (tester) async {
      final d = TransactionMonth.of(CalendarDate.today()).first;
      transactions.stored.addAll([
        tx(
          'in1',
          TransactionType.income,
          d,
          8,
          0,
          amount: 150000,
          categoryId: 'salary',
        ),
        tx(
          'ex1',
          TransactionType.expense,
          d,
          9,
          0,
          amount: 1200000,
          categoryId: 'fuel',
        ),
      ]);
      await openList(tester);
      await tapAndSettle(
        tester,
        find.byKey(PeriodViewKeys.tab(PeriodView.calendar)),
      );

      expect(find.byKey(TransactionCalendarKeys.grid), findsOneWidget);
      String cellText(Key key) => tester.widget<Text>(find.byKey(key)).data!;
      expect(cellText(TransactionCalendarKeys.income(d)), '150rb');
      expect(cellText(TransactionCalendarKeys.expense(d)), '1,2jt');
      // Ringkasan periode tetap tampil di atas kalender.
      expect(textOf(tester, TransactionsScreenKeys.expense), 'Rp1.200.000');

      // Tanggal kosong → pesan.
      await tapAndSettle(
        tester,
        find.byKey(TransactionCalendarKeys.cell(d.addDays(1))),
      );
      expect(find.byKey(TransactionCalendarKeys.dayEmpty), findsOneWidget);
      expect(find.byKey(TransactionsScreenKeys.row('in1')), findsNothing);

      await tapAndSettle(tester, find.byKey(TransactionCalendarKeys.cell(d)));
      expect(find.byKey(TransactionsScreenKeys.row('in1')), findsOneWidget);
      expect(find.byKey(TransactionsScreenKeys.row('ex1')), findsOneWidget);
      expect(find.byKey(TransactionCalendarKeys.dayEmpty), findsNothing);

      await tapAndSettle(tester, find.byKey(TransactionCalendarKeys.addOnDay));
      final form = tester.widget<TransactionFormScreen>(
        find.byType(TransactionFormScreen),
      );
      expect(form.initialDate, d);
      expect(form.initialWalletId, isNull);
      expect(find.byKey(TransactionFormKeys.dayKey(d)), findsOneWidget);
    });

    testWidgets('Kalender tetap terpilih saat ganti periode; Harian kembali', (
      tester,
    ) async {
      await openList(tester);
      await tapAndSettle(
        tester,
        find.byKey(PeriodViewKeys.tab(PeriodView.calendar)),
      );
      await tapAndSettle(
        tester,
        find.byKey(TransactionsScreenKeys.previousMonth),
      );
      expect(find.byKey(TransactionCalendarKeys.grid), findsOneWidget);
      // Bulan lalu: tanggal terpilih = hari terakhir periode (bukan depan).
      expect(find.byKey(TransactionCalendarKeys.addOnDay), findsOneWidget);

      await tapAndSettle(
        tester,
        find.byKey(PeriodViewKeys.tab(PeriodView.daily)),
      );
      expect(find.byKey(TransactionCalendarKeys.grid), findsNothing);
      expect(find.byKey(TransactionsScreenKeys.empty), findsOneWidget);
    });

    testWidgets('awal bulan 25 → periode 25 s.d. 24, rentang tampil', (
      tester,
    ) async {
      final period = TransactionMonth.of(CalendarDate.today(), startDay: 25);
      transactions.stored.addAll([
        tx(
          'in1',
          TransactionType.expense,
          period.first,
          9,
          0,
          amount: 1000,
          categoryId: 'fuel',
        ),
        tx(
          'out1',
          TransactionType.expense,
          period.first.addDays(-1),
          9,
          0,
          amount: 2000,
          categoryId: 'fuel',
        ),
      ]);
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          repo,
          wallets: wallets,
          categories: categories,
          transactions: transactions,
          settings: FakeSettingsRepository(startDay: 25),
        ),
      );
      await tester.pumpAndSettle();
      await tapAndSettle(
        tester,
        find.byKey(AppShell.destinationKey(ShellTab.transactions)),
      );

      expect(find.byKey(MonthSwitcher.rangeKey), findsOneWidget);
      expect(find.byKey(TransactionsScreenKeys.row('in1')), findsOneWidget);
      expect(find.byKey(TransactionsScreenKeys.row('out1')), findsNothing);
      expect(textOf(tester, TransactionsScreenKeys.expense), 'Rp1.000');

      await tapAndSettle(
        tester,
        find.byKey(TransactionsScreenKeys.previousMonth),
      );
      expect(find.byKey(TransactionsScreenKeys.row('out1')), findsOneWidget);
      expect(find.byKey(TransactionsScreenKeys.row('in1')), findsNothing);
    });

    testWidgets('daftar: per tanggal + jam, ringkasan bulan, ‹ › bulan', (
      tester,
    ) async {
      final prev = TransactionMonth.of(CalendarDate.today()).previous;
      final d10 = CalendarDate(prev.year, prev.month, 10);
      final d12 = CalendarDate(prev.year, prev.month, 12);
      categories.deleted.add(
        const Category(id: 'old', kind: CategoryKind.expense, name: 'Lama'),
      );
      transactions.stored.addAll([
        tx(
          'e1',
          TransactionType.expense,
          d12,
          8,
          30,
          amount: 25000,
          categoryId: 'fuel',
          note: 'Pertamina',
        ),
        tx(
          'i1',
          TransactionType.income,
          d12,
          22,
          10,
          amount: 100000,
          walletId: 'w2',
          categoryId: 'salary',
        ),
        tx(
          't1',
          TransactionType.transfer,
          d12,
          12,
          0,
          amount: 50000,
          toWalletId: 'w2',
          fee: 2500,
        ),
        tx(
          'o1',
          TransactionType.expense,
          d10,
          9,
          0,
          amount: 4000,
          categoryId: 'old',
        ),
      ]);

      await openList(tester);
      // Bulan ini kosong; › nonaktif (bulan depan belum terjadi).
      expect(find.byKey(TransactionsScreenKeys.empty), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(find.byKey(TransactionsScreenKeys.nextMonth))
            .onPressed,
        isNull,
      );
      expect(categories.deletedCalls, 0);

      await tapAndSettle(
        tester,
        find.byKey(TransactionsScreenKeys.previousMonth),
      );
      // Ringkasan: biaya admin ikut pengeluaran, nominal transfer tidak.
      // Tanpa tanda +/−, dibedakan warna (Fillian 27 Des).
      expect(textOf(tester, TransactionsScreenKeys.income), 'Rp100.000');
      expect(textOf(tester, TransactionsScreenKeys.expense), 'Rp31.500');
      expect(textOf(tester, TransactionsScreenKeys.net), 'Rp68.500');

      // Tanggal terbaru di atas; dalam sehari jam terbaru di atas.
      double top(Key key) => tester.getTopLeft(find.byKey(key)).dy;
      expect(
        top(TransactionsScreenKeys.day(d12)),
        lessThan(top(TransactionsScreenKeys.day(d10))),
      );
      final rows = [
        for (final id in ['i1', 't1', 'e1', 'o1'])
          top(TransactionsScreenKeys.row(id)),
      ];
      for (var i = 1; i < rows.length; i++) {
        expect(rows[i], greaterThan(rows[i - 1]));
      }

      final e1 = textOf(tester, TransactionsScreenKeys.row('e1'));
      expect(e1, contains('08:30'));
      expect(e1, contains('Mobil › Bensin'));
      expect(e1, contains('Pertamina · BCA'));
      expect(e1, contains('Rp25.000'));
      expect(e1, isNot(contains('\u2212')));
      final t1 = textOf(tester, TransactionsScreenKeys.row('t1'));
      expect(t1, contains('BCA → Dompet'));
      expect(t1, contains('biaya Rp2.500'));
      expect(t1, contains('Rp50.000'));
      // Kategori yang sudah dihapus: namanya tetap tampil.
      expect(
        textOf(tester, TransactionsScreenKeys.row('o1')),
        contains('Lama'),
      );
      expect(categories.deletedCalls, 1);
      // Total harian di header tanggal.
      final day12 = textOf(tester, TransactionsScreenKeys.day(d12));
      // Nama hari di atas tanggal (gaya baris tanggal form catat).
      expect(day12, matches(RegExp(r'^[A-Z]+\|12\|')));
      expect(day12, contains('Rp100.000'));
      expect(day12, contains('Rp27.500'));
      expect(day12, isNot(contains('+')));
      // Total harian bertumpuk: masuk di atas keluar; tahun di bawah bulan.
      Finder inDay12(String text) => find.descendant(
        of: find.byKey(TransactionsScreenKeys.day(d12)),
        matching: find.text(text),
      );
      expect(
        tester.getTopLeft(inDay12('Rp100.000')).dy,
        lessThan(tester.getTopLeft(inDay12('Rp27.500')).dy),
      );
      expect(inDay12('${d12.year}'), findsOneWidget);

      // › kembali ke bulan ini.
      await tapAndSettle(tester, find.byKey(TransactionsScreenKeys.nextMonth));
      expect(find.byKey(TransactionsScreenKeys.empty), findsOneWidget);
    });

    testWidgets('daftar: catat dari ＋ → langsung muncul di daftar', (
      tester,
    ) async {
      await openList(tester);
      expect(find.byKey(TransactionsScreenKeys.empty), findsOneWidget);
      await tapAndSettle(
        tester,
        find.byKey(AppShell.destinationKey(ShellTab.add)),
      );
      await fillExpense(tester);
      await submit(tester);
      expect(find.byType(TransactionsScreen), findsOneWidget);
      expect(find.byKey(TransactionsScreenKeys.row('t-1')), findsOneWidget);
      expect(
        textOf(tester, TransactionsScreenKeys.row('t-1')),
        contains('Makan & Minum'),
      );
      expect(textOf(tester, TransactionsScreenKeys.expense), 'Rp9');
    });

    testWidgets('daftar: gagal memuat → Coba lagi', (tester) async {
      transactions.listFailure = RepositoryFailure.network;
      await openList(tester);
      expect(find.text('Gagal memuat'), findsOneWidget);
      transactions.listFailure = null;
      await tapAndSettle(tester, find.text('Coba lagi'));
      expect(find.byKey(TransactionsScreenKeys.empty), findsOneWidget);
    });

    // --- Ubah & hapus (Tahap 2d-2a-2) ---------------------------------------

    testWidgets('daftar: geser kiri → 🗑 → dihapus, Urungkan mengembalikan', (
      tester,
    ) async {
      final today = CalendarDate.today();
      transactions.stored.add(
        tx(
          'e1',
          TransactionType.expense,
          today,
          8,
          30,
          amount: 25000,
          categoryId: 'food',
        ),
      );
      await openList(tester);
      expect(find.byKey(TransactionsScreenKeys.row('e1')), findsOneWidget);

      await tester.drag(
        find.byKey(TransactionsScreenKeys.row('e1')),
        const Offset(-120, 0),
      );
      await tester.pumpAndSettle();
      await tapAndSettle(
        tester,
        find.byKey(TransactionsScreenKeys.delete('e1')),
      );
      expect(transactions.deletedIds, {'e1'});
      expect(find.byKey(TransactionsScreenKeys.row('e1')), findsNothing);
      expect(find.text('Transaksi dihapus'), findsOneWidget);
      // Tanpa dialog konfirmasi.
      expect(find.byType(AlertDialog), findsNothing);

      await tapAndSettle(tester, find.text('Urungkan'));
      expect(transactions.restored, ['e1']);
      expect(find.byKey(TransactionsScreenKeys.row('e1')), findsOneWidget);
    });

    testWidgets('daftar: geser sedikit lalu lepas → 🗑 tertutup lagi', (
      tester,
    ) async {
      final today = CalendarDate.today();
      transactions.stored.add(
        tx(
          'e1',
          TransactionType.expense,
          today,
          8,
          30,
          amount: 25000,
          categoryId: 'food',
        ),
      );
      await openList(tester);
      final row = find.byKey(TransactionsScreenKeys.row('e1'));
      final left = tester.getTopLeft(row).dx;
      final gesture = await tester.startGesture(tester.getCenter(row));
      await gesture.moveBy(const Offset(-20, 0));
      await gesture.moveBy(const Offset(-10, 0));
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(row).dx, left);
      expect(transactions.deletedIds, isEmpty);
    });

    testWidgets(
      'ketuk baris → Ubah transaksi terisi → simpan = ubah, bukan baru',
      (tester) async {
        final today = CalendarDate.today();
        transactions.stored.add(
          tx(
            'e1',
            TransactionType.expense,
            today,
            8,
            30,
            amount: 25000,
            categoryId: 'fuel',
            note: 'Pertamina',
          ),
        );
        await openList(tester);
        await tapAndSettle(
          tester,
          find.byKey(TransactionsScreenKeys.row('e1')),
        );

        expect(find.byType(TransactionFormScreen), findsOneWidget);
        expect(find.text('Ubah transaksi'), findsOneWidget);
        expect(find.text('\u2212Rp25.000'), findsOneWidget);
        expect(find.text('Mobil › Bensin'), findsOneWidget);
        expect(find.text('Pertamina'), findsOneWidget);
        expect(find.text('BCA'), findsWidgets);
        expect(find.byKey(TransactionFormKeys.time), findsOneWidget);
        expect(find.text('08:30'), findsOneWidget);

        await goTo(tester, TransactionField.amount);
        await tester.longPress(find.byKey(AmountPad.backspaceKey));
        await tester.pump();
        await type(tester, ['3', '0', '000']);
        await goTo(tester, TransactionField.note);
        await submit(tester);

        expect(transactions.created, isEmpty);
        final (id, input) = transactions.updated.single;
        expect(id, 'e1');
        expect(input.amount, Money.units(30000));
        expect(input.categoryId, 'fuel');
        expect(input.walletId, 'w1');
        expect(input.note, 'Pertamina');
        // Tanggal & jam tetap.
        expect(input.occurredOn, today);
        expect(input.occurredAt, occurredAtWithTime(today, 8, 30));

        expect(find.byType(TransactionsScreen), findsOneWidget);
        expect(
          textOf(tester, TransactionsScreenKeys.row('e1')),
          contains('Rp30.000'),
        );
      },
    );

    testWidgets('form ubah: 🗑 → kembali ke daftar, Urungkan tersedia', (
      tester,
    ) async {
      final today = CalendarDate.today();
      transactions.stored.add(
        tx(
          't1',
          TransactionType.transfer,
          today,
          9,
          0,
          amount: 50000,
          toWalletId: 'w2',
          fee: 2500,
        ),
      );
      await openList(tester);
      await tapAndSettle(tester, find.byKey(TransactionsScreenKeys.row('t1')));
      // Transfer: Dari | Ke + biaya admin terisi.
      expect(find.text('TRANSFER'), findsOneWidget);
      expect(find.byKey(TransactionFormKeys.toWalletField), findsOneWidget);
      expect(find.text('Rp2.500'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(TransactionFormKeys.delete));
      expect(find.byType(TransactionFormScreen), findsNothing);
      expect(find.byType(TransactionsScreen), findsOneWidget);
      expect(find.byKey(TransactionsScreenKeys.row('t1')), findsNothing);
      expect(find.text('Transaksi dihapus'), findsOneWidget);
      await tapAndSettle(tester, find.text('Urungkan'));
      expect(find.byKey(TransactionsScreenKeys.row('t1')), findsOneWidget);
    });

    testWidgets('gagal menghapus → pesan, baris tetap', (tester) async {
      final today = CalendarDate.today();
      transactions
        ..stored.add(
          tx(
            'e1',
            TransactionType.expense,
            today,
            8,
            30,
            amount: 25000,
            categoryId: 'food',
          ),
        )
        ..changeFailure = RepositoryFailure.network;
      await openList(tester);
      await tester.drag(
        find.byKey(TransactionsScreenKeys.row('e1')),
        const Offset(-120, 0),
      );
      await tester.pumpAndSettle();
      await tapAndSettle(
        tester,
        find.byKey(TransactionsScreenKeys.delete('e1')),
      );
      expect(find.text('Tidak ada koneksi. Coba lagi.'), findsOneWidget);
      expect(find.byKey(TransactionsScreenKeys.row('e1')), findsOneWidget);
    });

    testWidgets(
      'baris penyesuaian tidak membuka form (diubah di halaman kantong)',
      (tester) async {
        final today = CalendarDate.today();
        transactions.stored.add(
          tx('a1', TransactionType.adjustment, today, 10, 0, amount: -7000),
        );
        await openList(tester);
        await tapAndSettle(
          tester,
          find.byKey(TransactionsScreenKeys.row('a1')),
        );
        expect(find.byType(TransactionFormScreen), findsNothing);
        expect(find.byType(TransactionsScreen), findsOneWidget);
      },
    );
  });
}
