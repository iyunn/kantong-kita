// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Kantong Kita';

  @override
  String get signInEmailLabel => 'Email';

  @override
  String get signInPasswordLabel => 'Password';

  @override
  String get signInShowPassword => 'Tampilkan password';

  @override
  String get signInHidePassword => 'Sembunyikan password';

  @override
  String get signInSubmit => 'Masuk';

  @override
  String get signInEmailRequired => 'Email belum diisi';

  @override
  String get signInEmailInvalid => 'Format email tidak valid';

  @override
  String get signInPasswordRequired => 'Password belum diisi';

  @override
  String get signInErrorInvalidCredentials => 'Email atau password salah';

  @override
  String get signInErrorEmailNotConfirmed => 'Email belum dikonfirmasi';

  @override
  String get signInErrorRateLimited =>
      'Terlalu banyak percobaan. Tunggu sebentar.';

  @override
  String get signInErrorNetwork => 'Tidak ada koneksi. Coba lagi.';

  @override
  String get signInErrorUnknown => 'Gagal masuk. Coba lagi.';

  @override
  String get signOut => 'Keluar';

  @override
  String get languageSystem => 'Ikuti bahasa HP';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get navHome => 'Beranda';

  @override
  String get navTransactions => 'Transaksi';

  @override
  String get navAdd => 'Catat';

  @override
  String get navReports => 'Laporan';

  @override
  String get navMore => 'Lainnya';

  @override
  String get comingSoon => 'Segera hadir';

  @override
  String get addSheetTitle => 'Catat transaksi';

  @override
  String get moreBudget => 'Anggaran';

  @override
  String get moreRecurring => 'Berulang';

  @override
  String get moreDebts => 'Utang';

  @override
  String get moreGoals => 'Target';

  @override
  String get moreSectionApp => 'Aplikasi';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get aboutTitle => 'Tentang';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get settingsAccount => 'Akun';

  @override
  String get aboutTagline =>
      'Catat keuangan pribadi dan usaha dalam satu aplikasi.';

  @override
  String get aboutLicenses => 'Lisensi';

  @override
  String aboutVersion(String version) {
    return 'Versi $version';
  }

  @override
  String amountIncomeSemantics(String amount) {
    return 'Pemasukan $amount';
  }

  @override
  String amountExpenseSemantics(String amount) {
    return 'Pengeluaran $amount';
  }

  @override
  String amountNegativeSemantics(String amount) {
    return 'Minus $amount';
  }
}
