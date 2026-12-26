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

  @override
  String get categoryFood => 'Makan & Minum';

  @override
  String get categoryGroceries => 'Belanja Harian';

  @override
  String get categoryTransport => 'Transportasi';

  @override
  String get categoryHousing => 'Tempat Tinggal';

  @override
  String get categoryBills => 'Tagihan';

  @override
  String get categoryPhoneInternet => 'Pulsa & Internet';

  @override
  String get categoryHealth => 'Kesehatan';

  @override
  String get categoryEducation => 'Pendidikan';

  @override
  String get categoryEntertainment => 'Hiburan';

  @override
  String get categoryClothingCare => 'Pakaian & Perawatan';

  @override
  String get categoryGiftsSocial => 'Hadiah & Sosial';

  @override
  String get categoryCharity => 'Sedekah & Donasi';

  @override
  String get categoryInstallments => 'Cicilan';

  @override
  String get categoryInventory => 'Stok Barang';

  @override
  String get categoryBusinessOperations => 'Operasional Usaha';

  @override
  String get categoryOtherExpense => 'Lainnya';

  @override
  String get categorySalary => 'Gaji';

  @override
  String get categorySales => 'Penjualan';

  @override
  String get categoryBonusGifts => 'Bonus & Hadiah';

  @override
  String get categoryInvestment => 'Investasi';

  @override
  String get categoryRefund => 'Pengembalian Dana';

  @override
  String get categoryOtherIncome => 'Lainnya';

  @override
  String get groupPersonal => 'Pribadi';

  @override
  String get groupSideBusiness => 'Usaha Sampingan';

  @override
  String get onboardingTitle => 'Selamat datang';

  @override
  String get onboardingSubtitle => 'Buat kantong pertamamu';

  @override
  String get walletNameLabel => 'Nama kantong';

  @override
  String get onboardingWalletNameDefault => 'Kantong Utama';

  @override
  String get walletKindCash => 'Tunai';

  @override
  String get walletKindBank => 'Bank';

  @override
  String get walletKindEwallet => 'E-wallet';

  @override
  String get walletKindCredit => 'Kartu kredit';

  @override
  String get walletKindOther => 'Lainnya';

  @override
  String get openingBalanceLabel => 'Saldo awal';

  @override
  String get onboardingStart => 'Mulai';

  @override
  String get onboardingSkip => 'Lewati';

  @override
  String get walletNameRequired => 'Nama kantong belum diisi';

  @override
  String get amountInvalid => 'Nominal tidak valid';

  @override
  String get errorNetwork => 'Tidak ada koneksi. Coba lagi.';

  @override
  String get errorSaveFailed => 'Gagal menyimpan. Coba lagi.';

  @override
  String get pocketsTitle => 'Kantong';

  @override
  String get categoriesTitle => 'Kategori';

  @override
  String get totalLabel => 'Total';

  @override
  String get ungroupedLabel => 'Tanpa grup';

  @override
  String get notCountedLabel => 'Tidak dijumlah';

  @override
  String get groupEmpty => 'Belum ada kantong';

  @override
  String get pocketsEmpty => 'Belum ada kantong';

  @override
  String get errorLoadFailed => 'Gagal memuat';

  @override
  String get retry => 'Coba lagi';

  @override
  String archivedSection(int count) {
    return 'Diarsipkan · $count';
  }
}
