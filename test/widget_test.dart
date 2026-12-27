import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantong_kita/app/app.dart';
import 'package:kantong_kita/app/home_placeholder_screen.dart';
import 'package:kantong_kita/app/l10n/app_language.dart';
import 'package:kantong_kita/app/l10n/language_providers.dart';
import 'package:kantong_kita/app/l10n/language_store.dart';
import 'package:kantong_kita/app/shell/app_shell.dart';
import 'package:kantong_kita/app/shell/placeholder_screen.dart';
import 'package:kantong_kita/app/shell/shell_tab.dart';
import 'package:kantong_kita/app/theme/color_role.dart';
import 'package:kantong_kita/core/data/repository_exception.dart';
import 'package:kantong_kita/core/marker/marker_color_picker.dart';
import 'package:kantong_kita/core/money/money.dart';
import 'package:kantong_kita/features/auth/application/auth_providers.dart';
import 'package:kantong_kita/features/auth/domain/app_user.dart';
import 'package:kantong_kita/features/auth/domain/auth_repository.dart';
import 'package:kantong_kita/features/auth/presentation/sign_in_screen.dart';
import 'package:kantong_kita/features/more/coming_soon_screen.dart';
import 'package:kantong_kita/features/more/more_feature.dart';
import 'package:kantong_kita/features/more/more_screen.dart';
import 'package:kantong_kita/features/onboarding/application/onboarding_providers.dart';
import 'package:kantong_kita/features/onboarding/presentation/onboarding_screen.dart';
import 'package:kantong_kita/features/settings/about_screen.dart';
import 'package:kantong_kita/features/settings/app_version.dart';
import 'package:kantong_kita/features/settings/settings_screen.dart';
import 'package:kantong_kita/features/wallets/application/wallet_providers.dart';
import 'package:kantong_kita/features/wallets/domain/wallet.dart';
import 'package:kantong_kita/features/wallets/domain/wallet_group.dart';
import 'package:kantong_kita/features/wallets/presentation/wallet_form_screen.dart';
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
      expect(find.byType(PlaceholderScreen), findsOneWidget);
      expect(find.text('Transaksi'), findsWidgets);

      await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.home)));
      await tester.pumpAndSettle();
      expect(find.byType(HomePlaceholderScreen), findsOneWidget);
    });

    testWidgets('tombol ＋ membuka sheet, halaman tidak berpindah', (
      tester,
    ) async {
      await tester.pumpWidget(_app(repo));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.add)));
      await tester.pumpAndSettle();

      expect(find.text('Catat transaksi'), findsOneWidget);
      expect(find.text('Segera hadir'), findsOneWidget);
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

    Future<void> openPockets(WidgetTester tester) async {
      await tester.pumpWidget(_app(repo, wallets: wallets));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppShell.destinationKey(ShellTab.more)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MoreScreen.featureKey(MoreFeature.pockets)));
      await tester.pumpAndSettle();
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

    testWidgets(
      '＋ → kantong baru: nama & grup wajib, grup tidak dipilih otomatis',
      (tester) async {
        await openNewForm(tester);
        for (final id in ['g1', 'g2']) {
          final chip = tester.widget<ChoiceChip>(
            find.byKey(WalletFormScreen.groupKey(id)),
          );
          expect(chip.selected, isFalse, reason: id);
        }

        await tapAndSettle(tester, find.byKey(WalletFormScreen.saveKey));
        expect(find.text('Nama kantong belum diisi'), findsOneWidget);
        expect(find.text('Pilih grup dulu'), findsOneWidget);
        expect(wallets.storedWallets, hasLength(5));

        await tapAndSettle(tester, find.byKey(WalletFormScreen.groupKey('g1')));
        expect(find.text('Pilih grup dulu'), findsNothing);
      },
    );

    testWidgets('kantong baru tersimpan ke grup pilihan dengan warna', (
      tester,
    ) async {
      await openNewForm(tester);
      await tester.enterText(find.byKey(WalletFormScreen.nameKey), 'Tabungan');
      await tapAndSettle(
        tester,
        find.byKey(WalletFormScreen.kindKey(WalletKind.bank)),
      );
      await tapAndSettle(tester, find.byKey(WalletFormScreen.groupKey('g2')));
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
        await tapAndSettle(
          tester,
          find.byKey(WalletFormScreen.kindKey(WalletKind.credit)),
        );
        expect(find.text('Tagihan awal'), findsOneWidget);
        await tapAndSettle(tester, find.byKey(WalletFormScreen.ungroupedKey));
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
      await tapAndSettle(tester, find.text('BCA'));

      expect(find.text('Ubah kantong'), findsOneWidget);
      expect(find.text('2.800.000'), findsOneWidget);
      final groupChip = tester.widget<ChoiceChip>(
        find.byKey(WalletFormScreen.groupKey('g1')),
      );
      expect(groupChip.selected, isTrue);

      await tester.enterText(find.byKey(WalletFormScreen.nameKey), 'BCA Utama');
      await tapAndSettle(tester, find.byKey(WalletFormScreen.saveKey));

      final wallet = stored('BCA Utama');
      expect(wallet.id, 'w1');
      expect(wallet.groupId, 'g1');
      expect(wallet.openingBalance, Money.units(2800000));
      expect(find.text('BCA Utama'), findsOneWidget);
    });

    testWidgets('hapus kantong tanpa transaksi lewat konfirmasi', (
      tester,
    ) async {
      tallScreen(tester);
      await openPockets(tester);
      await tapAndSettle(tester, find.text('Dompet Saku'));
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
      await tapAndSettle(tester, find.text('GoPay Toko'));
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
      expect(find.text('Diarsipkan · 2'), findsOneWidget);
    });

    testWidgets('arsipkan & keluarkan dari arsip dari form', (tester) async {
      tallScreen(tester);
      await openPockets(tester);
      await tapAndSettle(tester, find.text('Dompet Saku'));
      await tapAndSettle(tester, find.byKey(WalletFormScreen.archiveKey));
      expect(
        wallets.storedWallets.singleWhere((w) => w.id == 'w2').archived,
        isTrue,
      );

      await tapAndSettle(tester, find.text('Diarsipkan · 2'));
      await tapAndSettle(tester, find.text('Rekening Lama'));
      expect(find.text('Keluarkan dari arsip'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(WalletFormScreen.archiveKey));
      final restored = wallets.storedWallets.singleWhere((w) => w.id == 'w5');
      expect(restored.archived, isFalse);
      expect(restored.includeInTotal, isTrue);
    });
  });
}
