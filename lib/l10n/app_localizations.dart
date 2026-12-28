import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('id'),
    Locale('en'),
  ];

  /// Nama app (judul tab, layar masuk). Tidak diterjemahkan.
  ///
  /// In id, this message translates to:
  /// **'Kantong Kita'**
  String get appTitle;

  /// Label kolom email di layar masuk.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get signInEmailLabel;

  /// Label kolom password di layar masuk.
  ///
  /// In id, this message translates to:
  /// **'Password'**
  String get signInPasswordLabel;

  /// Tooltip ikon mata saat password tersembunyi.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan password'**
  String get signInShowPassword;

  /// Tooltip ikon mata saat password terlihat.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan password'**
  String get signInHidePassword;

  /// Tombol utama layar masuk.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get signInSubmit;

  /// Validasi: kolom email kosong.
  ///
  /// In id, this message translates to:
  /// **'Email belum diisi'**
  String get signInEmailRequired;

  /// Validasi: format email salah.
  ///
  /// In id, this message translates to:
  /// **'Format email tidak valid'**
  String get signInEmailInvalid;

  /// Validasi: kolom password kosong.
  ///
  /// In id, this message translates to:
  /// **'Password belum diisi'**
  String get signInPasswordRequired;

  /// Error masuk: email/password salah.
  ///
  /// In id, this message translates to:
  /// **'Email atau password salah'**
  String get signInErrorInvalidCredentials;

  /// Error masuk: email belum dikonfirmasi.
  ///
  /// In id, this message translates to:
  /// **'Email belum dikonfirmasi'**
  String get signInErrorEmailNotConfirmed;

  /// Error masuk: dibatasi karena terlalu sering.
  ///
  /// In id, this message translates to:
  /// **'Terlalu banyak percobaan. Tunggu sebentar.'**
  String get signInErrorRateLimited;

  /// Error masuk: tanpa koneksi.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi. Coba lagi.'**
  String get signInErrorNetwork;

  /// Error masuk: penyebab lain.
  ///
  /// In id, this message translates to:
  /// **'Gagal masuk. Coba lagi.'**
  String get signInErrorUnknown;

  /// Tombol keluar dari akun.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get signOut;

  /// Pilihan bahasa: ikut bahasa HP (Pengaturan, Tahap 2a-4).
  ///
  /// In id, this message translates to:
  /// **'Ikuti bahasa HP'**
  String get languageSystem;

  /// Pilihan bahasa Indonesia — ditulis dalam bahasanya sendiri.
  ///
  /// In id, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageIndonesian;

  /// Pilihan bahasa Inggris — ditulis dalam bahasanya sendiri.
  ///
  /// In id, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Menu bawah: Beranda.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// Menu bawah: Transaksi.
  ///
  /// In id, this message translates to:
  /// **'Transaksi'**
  String get navTransactions;

  /// Menu bawah: tombol ＋ (label untuk pembaca layar & tooltip).
  ///
  /// In id, this message translates to:
  /// **'Catat'**
  String get navAdd;

  /// Menu bawah: Laporan.
  ///
  /// In id, this message translates to:
  /// **'Laporan'**
  String get navReports;

  /// Menu bawah: Lainnya.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get navMore;

  /// Penanda fitur yang belum dibuat.
  ///
  /// In id, this message translates to:
  /// **'Segera hadir'**
  String get comingSoon;

  /// Judul sheet dari tombol ＋.
  ///
  /// In id, this message translates to:
  /// **'Catat transaksi'**
  String get addSheetTitle;

  /// Fitur: anggaran bulanan.
  ///
  /// In id, this message translates to:
  /// **'Anggaran'**
  String get moreBudget;

  /// Fitur: transaksi berulang.
  ///
  /// In id, this message translates to:
  /// **'Berulang'**
  String get moreRecurring;

  /// Fitur: utang-piutang.
  ///
  /// In id, this message translates to:
  /// **'Utang'**
  String get moreDebts;

  /// Fitur: target tabungan.
  ///
  /// In id, this message translates to:
  /// **'Target'**
  String get moreGoals;

  /// Judul bagian Pengaturan & Tentang di layar Lainnya.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi'**
  String get moreSectionApp;

  /// Judul layar Pengaturan.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsTitle;

  /// Judul layar Tentang.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get aboutTitle;

  /// Judul bagian bahasa di Pengaturan.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get settingsLanguage;

  /// Judul bagian akun di Pengaturan.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get settingsAccount;

  /// Kalimat singkat di layar Tentang.
  ///
  /// In id, this message translates to:
  /// **'Catat keuangan pribadi dan usaha dalam satu aplikasi.'**
  String get aboutTagline;

  /// Menu daftar lisensi pihak ketiga.
  ///
  /// In id, this message translates to:
  /// **'Lisensi'**
  String get aboutLicenses;

  /// Versi app di layar Tentang.
  ///
  /// In id, this message translates to:
  /// **'Versi {version}'**
  String aboutVersion(String version);

  /// Label pembaca layar untuk nominal pemasukan.
  ///
  /// In id, this message translates to:
  /// **'Pemasukan {amount}'**
  String amountIncomeSemantics(String amount);

  /// Label pembaca layar untuk nominal pengeluaran.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran {amount}'**
  String amountExpenseSemantics(String amount);

  /// Label pembaca layar untuk nominal negatif.
  ///
  /// In id, this message translates to:
  /// **'Minus {amount}'**
  String amountNegativeSemantics(String amount);

  /// Kategori bawaan (expense), system_key "food".
  ///
  /// In id, this message translates to:
  /// **'Makan & Minum'**
  String get categoryFood;

  /// Kategori bawaan (expense), system_key "groceries".
  ///
  /// In id, this message translates to:
  /// **'Belanja Harian'**
  String get categoryGroceries;

  /// Kategori bawaan (expense), system_key "transport".
  ///
  /// In id, this message translates to:
  /// **'Transportasi'**
  String get categoryTransport;

  /// Kategori bawaan (expense), system_key "housing".
  ///
  /// In id, this message translates to:
  /// **'Tempat Tinggal'**
  String get categoryHousing;

  /// Kategori bawaan (expense), system_key "bills".
  ///
  /// In id, this message translates to:
  /// **'Tagihan'**
  String get categoryBills;

  /// Kategori bawaan (expense), system_key "phone_internet".
  ///
  /// In id, this message translates to:
  /// **'Pulsa & Internet'**
  String get categoryPhoneInternet;

  /// Kategori bawaan (expense), system_key "health".
  ///
  /// In id, this message translates to:
  /// **'Kesehatan'**
  String get categoryHealth;

  /// Kategori bawaan (expense), system_key "education".
  ///
  /// In id, this message translates to:
  /// **'Pendidikan'**
  String get categoryEducation;

  /// Kategori bawaan (expense), system_key "entertainment".
  ///
  /// In id, this message translates to:
  /// **'Hiburan'**
  String get categoryEntertainment;

  /// Kategori bawaan (expense), system_key "clothing_care".
  ///
  /// In id, this message translates to:
  /// **'Pakaian & Perawatan'**
  String get categoryClothingCare;

  /// Kategori bawaan (expense), system_key "gifts_social".
  ///
  /// In id, this message translates to:
  /// **'Hadiah & Sosial'**
  String get categoryGiftsSocial;

  /// Kategori bawaan (expense), system_key "charity".
  ///
  /// In id, this message translates to:
  /// **'Sedekah & Donasi'**
  String get categoryCharity;

  /// Kategori bawaan (expense), system_key "installments".
  ///
  /// In id, this message translates to:
  /// **'Cicilan'**
  String get categoryInstallments;

  /// Kategori bawaan (expense), system_key "inventory".
  ///
  /// In id, this message translates to:
  /// **'Stok Barang'**
  String get categoryInventory;

  /// Kategori bawaan (expense), system_key "business_operations".
  ///
  /// In id, this message translates to:
  /// **'Operasional Usaha'**
  String get categoryBusinessOperations;

  /// Kategori bawaan (expense), system_key "other_expense".
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get categoryOtherExpense;

  /// Kategori bawaan (income), system_key "salary".
  ///
  /// In id, this message translates to:
  /// **'Gaji'**
  String get categorySalary;

  /// Kategori bawaan (income), system_key "sales".
  ///
  /// In id, this message translates to:
  /// **'Penjualan'**
  String get categorySales;

  /// Kategori bawaan (income), system_key "bonus_gifts".
  ///
  /// In id, this message translates to:
  /// **'Bonus & Hadiah'**
  String get categoryBonusGifts;

  /// Kategori bawaan (income), system_key "investment".
  ///
  /// In id, this message translates to:
  /// **'Investasi'**
  String get categoryInvestment;

  /// Kategori bawaan (income), system_key "refund".
  ///
  /// In id, this message translates to:
  /// **'Pengembalian Dana'**
  String get categoryRefund;

  /// Kategori bawaan (income), system_key "other_income".
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get categoryOtherIncome;

  /// Nama grup dompet bawaan (dibuat saat onboarding).
  ///
  /// In id, this message translates to:
  /// **'Pribadi'**
  String get groupPersonal;

  /// Nama grup dompet bawaan (dibuat saat onboarding).
  ///
  /// In id, this message translates to:
  /// **'Usaha Sampingan'**
  String get groupSideBusiness;

  /// Judul layar onboarding.
  ///
  /// In id, this message translates to:
  /// **'Selamat datang'**
  String get onboardingTitle;

  /// Subjudul onboarding (3–5 kata).
  ///
  /// In id, this message translates to:
  /// **'Buat kantong pertamamu'**
  String get onboardingSubtitle;

  /// Label kolom nama kantong (istilah UI untuk dompet/wallet — keputusan Fillian 27 Des).
  ///
  /// In id, this message translates to:
  /// **'Nama kantong'**
  String get walletNameLabel;

  /// Nama kantong pertama yang sudah terisi.
  ///
  /// In id, this message translates to:
  /// **'Kantong Utama'**
  String get onboardingWalletNameDefault;

  /// Jenis dompet: tunai.
  ///
  /// In id, this message translates to:
  /// **'Tunai'**
  String get walletKindCash;

  /// Jenis dompet: bank.
  ///
  /// In id, this message translates to:
  /// **'Bank'**
  String get walletKindBank;

  /// Jenis dompet: dompet digital.
  ///
  /// In id, this message translates to:
  /// **'E-wallet'**
  String get walletKindEwallet;

  /// Jenis dompet: kartu kredit.
  ///
  /// In id, this message translates to:
  /// **'Kartu kredit'**
  String get walletKindCredit;

  /// Jenis dompet: lainnya.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get walletKindOther;

  /// Label kolom saldo awal dompet.
  ///
  /// In id, this message translates to:
  /// **'Saldo awal'**
  String get openingBalanceLabel;

  /// Tombol utama onboarding.
  ///
  /// In id, this message translates to:
  /// **'Mulai'**
  String get onboardingStart;

  /// Lewati pembuatan dompet pertama.
  ///
  /// In id, this message translates to:
  /// **'Lewati'**
  String get onboardingSkip;

  /// Validasi nama kantong kosong.
  ///
  /// In id, this message translates to:
  /// **'Nama kantong belum diisi'**
  String get walletNameRequired;

  /// Validasi nominal yang tidak bisa dibaca.
  ///
  /// In id, this message translates to:
  /// **'Nominal tidak valid'**
  String get amountInvalid;

  /// Error umum: tanpa koneksi.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi. Coba lagi.'**
  String get errorNetwork;

  /// Error umum: gagal menyimpan.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan. Coba lagi.'**
  String get errorSaveFailed;

  /// Judul layar & kotak Kantong (istilah UI untuk wallet — STYLEGUIDE §6.1).
  ///
  /// In id, this message translates to:
  /// **'Kantong'**
  String get pocketsTitle;

  /// Judul layar & kotak Kategori.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get categoriesTitle;

  /// Label total saldo semua kantong yang ikut dijumlah.
  ///
  /// In id, this message translates to:
  /// **'Total'**
  String get totalLabel;

  /// Bagian kantong yang tidak masuk grup mana pun.
  ///
  /// In id, this message translates to:
  /// **'Tanpa grup'**
  String get ungroupedLabel;

  /// Penanda kantong yang tidak ikut dijumlah ke total.
  ///
  /// In id, this message translates to:
  /// **'Tidak dijumlah'**
  String get notCountedLabel;

  /// Grup tanpa kantong aktif.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kantong'**
  String get groupEmpty;

  /// Layar Kantong saat kosong.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kantong'**
  String get pocketsEmpty;

  /// Error umum: data gagal dimuat.
  ///
  /// In id, this message translates to:
  /// **'Gagal memuat'**
  String get errorLoadFailed;

  /// Tombol ulangi.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get retry;

  /// Judul bagian kantong yang diarsipkan (terlipat).
  ///
  /// In id, this message translates to:
  /// **'Diarsipkan · {count}'**
  String archivedSection(int count);

  /// Judul pemilih penanda (emoji/ikon) kantong, grup, kategori.
  ///
  /// In id, this message translates to:
  /// **'Penanda'**
  String get markerTitle;

  /// Kolom emoji di pemilih penanda.
  ///
  /// In id, this message translates to:
  /// **'Emoji'**
  String get markerEmojiLabel;

  /// Petunjuk kolom emoji.
  ///
  /// In id, this message translates to:
  /// **'Ketik 1 emoji dari keyboard'**
  String get markerEmojiHint;

  /// Error kolom emoji: kosong / lebih dari satu / bukan satu grafem.
  ///
  /// In id, this message translates to:
  /// **'Isi tepat 1 emoji'**
  String get markerEmojiInvalid;

  /// Tombol memakai emoji yang diketik.
  ///
  /// In id, this message translates to:
  /// **'Pakai'**
  String get markerUseEmoji;

  /// Judul bagian katalog ikon di pemilih penanda.
  ///
  /// In id, this message translates to:
  /// **'Ikon'**
  String get markerIconsLabel;

  /// Tombol mengosongkan penanda (kembali ke ikon bawaan).
  ///
  /// In id, this message translates to:
  /// **'Hapus penanda'**
  String get markerRemove;

  /// Label pilihan warna kantong/grup.
  ///
  /// In id, this message translates to:
  /// **'Warna'**
  String get markerColorLabel;

  /// Bagian katalog ikon.
  ///
  /// In id, this message translates to:
  /// **'Keuangan'**
  String get catalogFinance;

  /// No description provided for @catalogFoodShopping.
  ///
  /// In id, this message translates to:
  /// **'Makan & belanja'**
  String get catalogFoodShopping;

  /// No description provided for @catalogTransport.
  ///
  /// In id, this message translates to:
  /// **'Transportasi'**
  String get catalogTransport;

  /// No description provided for @catalogHome.
  ///
  /// In id, this message translates to:
  /// **'Rumah & tagihan'**
  String get catalogHome;

  /// No description provided for @catalogFamilyHealth.
  ///
  /// In id, this message translates to:
  /// **'Keluarga & kesehatan'**
  String get catalogFamilyHealth;

  /// No description provided for @catalogLifestyle.
  ///
  /// In id, this message translates to:
  /// **'Hiburan & gaya hidup'**
  String get catalogLifestyle;

  /// No description provided for @catalogBusiness.
  ///
  /// In id, this message translates to:
  /// **'Usaha'**
  String get catalogBusiness;

  /// No description provided for @catalogOther.
  ///
  /// In id, this message translates to:
  /// **'Lainnya'**
  String get catalogOther;

  /// Nama ikon katalog untuk pembaca layar (mis. Mobil).
  ///
  /// In id, this message translates to:
  /// **'Dompet'**
  String get iconWallet;

  /// No description provided for @iconBank.
  ///
  /// In id, this message translates to:
  /// **'Bank'**
  String get iconBank;

  /// No description provided for @iconMoney.
  ///
  /// In id, this message translates to:
  /// **'Uang tunai'**
  String get iconMoney;

  /// No description provided for @iconCoins.
  ///
  /// In id, this message translates to:
  /// **'Koin'**
  String get iconCoins;

  /// No description provided for @iconCreditCard.
  ///
  /// In id, this message translates to:
  /// **'Kartu'**
  String get iconCreditCard;

  /// No description provided for @iconPiggyBank.
  ///
  /// In id, this message translates to:
  /// **'Celengan'**
  String get iconPiggyBank;

  /// No description provided for @iconVault.
  ///
  /// In id, this message translates to:
  /// **'Brankas'**
  String get iconVault;

  /// No description provided for @iconHandCoins.
  ///
  /// In id, this message translates to:
  /// **'Pinjaman'**
  String get iconHandCoins;

  /// No description provided for @iconReceipt.
  ///
  /// In id, this message translates to:
  /// **'Struk'**
  String get iconReceipt;

  /// No description provided for @iconChartLineUp.
  ///
  /// In id, this message translates to:
  /// **'Investasi'**
  String get iconChartLineUp;

  /// No description provided for @iconForkKnife.
  ///
  /// In id, this message translates to:
  /// **'Makan'**
  String get iconForkKnife;

  /// No description provided for @iconCoffee.
  ///
  /// In id, this message translates to:
  /// **'Kopi'**
  String get iconCoffee;

  /// No description provided for @iconHamburger.
  ///
  /// In id, this message translates to:
  /// **'Jajan'**
  String get iconHamburger;

  /// No description provided for @iconBowlFood.
  ///
  /// In id, this message translates to:
  /// **'Mangkuk'**
  String get iconBowlFood;

  /// No description provided for @iconCookingPot.
  ///
  /// In id, this message translates to:
  /// **'Masak'**
  String get iconCookingPot;

  /// No description provided for @iconShoppingCart.
  ///
  /// In id, this message translates to:
  /// **'Belanja harian'**
  String get iconShoppingCart;

  /// No description provided for @iconShoppingBag.
  ///
  /// In id, this message translates to:
  /// **'Belanja'**
  String get iconShoppingBag;

  /// No description provided for @iconBasket.
  ///
  /// In id, this message translates to:
  /// **'Keranjang'**
  String get iconBasket;

  /// No description provided for @iconTShirt.
  ///
  /// In id, this message translates to:
  /// **'Pakaian'**
  String get iconTShirt;

  /// No description provided for @iconGift.
  ///
  /// In id, this message translates to:
  /// **'Hadiah'**
  String get iconGift;

  /// No description provided for @iconCar.
  ///
  /// In id, this message translates to:
  /// **'Mobil'**
  String get iconCar;

  /// No description provided for @iconMotorcycle.
  ///
  /// In id, this message translates to:
  /// **'Motor'**
  String get iconMotorcycle;

  /// No description provided for @iconGasPump.
  ///
  /// In id, this message translates to:
  /// **'Bensin'**
  String get iconGasPump;

  /// No description provided for @iconBus.
  ///
  /// In id, this message translates to:
  /// **'Bus'**
  String get iconBus;

  /// No description provided for @iconTrain.
  ///
  /// In id, this message translates to:
  /// **'Kereta'**
  String get iconTrain;

  /// No description provided for @iconAirplane.
  ///
  /// In id, this message translates to:
  /// **'Pesawat'**
  String get iconAirplane;

  /// No description provided for @iconBicycle.
  ///
  /// In id, this message translates to:
  /// **'Sepeda'**
  String get iconBicycle;

  /// No description provided for @iconHouse.
  ///
  /// In id, this message translates to:
  /// **'Rumah'**
  String get iconHouse;

  /// No description provided for @iconLightning.
  ///
  /// In id, this message translates to:
  /// **'Listrik'**
  String get iconLightning;

  /// No description provided for @iconDrop.
  ///
  /// In id, this message translates to:
  /// **'Air'**
  String get iconDrop;

  /// No description provided for @iconWifiHigh.
  ///
  /// In id, this message translates to:
  /// **'Internet'**
  String get iconWifiHigh;

  /// No description provided for @iconDeviceMobile.
  ///
  /// In id, this message translates to:
  /// **'Pulsa & HP'**
  String get iconDeviceMobile;

  /// No description provided for @iconTelevision.
  ///
  /// In id, this message translates to:
  /// **'TV'**
  String get iconTelevision;

  /// No description provided for @iconWrench.
  ///
  /// In id, this message translates to:
  /// **'Perbaikan'**
  String get iconWrench;

  /// No description provided for @iconFirstAid.
  ///
  /// In id, this message translates to:
  /// **'Kesehatan'**
  String get iconFirstAid;

  /// No description provided for @iconHeartbeat.
  ///
  /// In id, this message translates to:
  /// **'Jantung'**
  String get iconHeartbeat;

  /// No description provided for @iconPill.
  ///
  /// In id, this message translates to:
  /// **'Obat'**
  String get iconPill;

  /// No description provided for @iconBaby.
  ///
  /// In id, this message translates to:
  /// **'Anak'**
  String get iconBaby;

  /// No description provided for @iconPawPrint.
  ///
  /// In id, this message translates to:
  /// **'Hewan peliharaan'**
  String get iconPawPrint;

  /// No description provided for @iconUsers.
  ///
  /// In id, this message translates to:
  /// **'Keluarga'**
  String get iconUsers;

  /// No description provided for @iconGraduationCap.
  ///
  /// In id, this message translates to:
  /// **'Pendidikan'**
  String get iconGraduationCap;

  /// No description provided for @iconBookOpen.
  ///
  /// In id, this message translates to:
  /// **'Buku'**
  String get iconBookOpen;

  /// No description provided for @iconGameController.
  ///
  /// In id, this message translates to:
  /// **'Game'**
  String get iconGameController;

  /// No description provided for @iconFilmSlate.
  ///
  /// In id, this message translates to:
  /// **'Film'**
  String get iconFilmSlate;

  /// No description provided for @iconMusicNotes.
  ///
  /// In id, this message translates to:
  /// **'Musik'**
  String get iconMusicNotes;

  /// No description provided for @iconTicket.
  ///
  /// In id, this message translates to:
  /// **'Tiket'**
  String get iconTicket;

  /// No description provided for @iconUmbrella.
  ///
  /// In id, this message translates to:
  /// **'Liburan'**
  String get iconUmbrella;

  /// No description provided for @iconBarbell.
  ///
  /// In id, this message translates to:
  /// **'Olahraga'**
  String get iconBarbell;

  /// No description provided for @iconScissors.
  ///
  /// In id, this message translates to:
  /// **'Perawatan diri'**
  String get iconScissors;

  /// No description provided for @iconCake.
  ///
  /// In id, this message translates to:
  /// **'Perayaan'**
  String get iconCake;

  /// No description provided for @iconPottedPlant.
  ///
  /// In id, this message translates to:
  /// **'Tanaman'**
  String get iconPottedPlant;

  /// No description provided for @iconStorefront.
  ///
  /// In id, this message translates to:
  /// **'Toko'**
  String get iconStorefront;

  /// No description provided for @iconBriefcase.
  ///
  /// In id, this message translates to:
  /// **'Kerja'**
  String get iconBriefcase;

  /// No description provided for @iconPackage.
  ///
  /// In id, this message translates to:
  /// **'Paket'**
  String get iconPackage;

  /// No description provided for @iconTruck.
  ///
  /// In id, this message translates to:
  /// **'Pengiriman'**
  String get iconTruck;

  /// No description provided for @iconHandshake.
  ///
  /// In id, this message translates to:
  /// **'Kerja sama'**
  String get iconHandshake;

  /// No description provided for @iconLaptop.
  ///
  /// In id, this message translates to:
  /// **'Laptop'**
  String get iconLaptop;

  /// No description provided for @iconHandHeart.
  ///
  /// In id, this message translates to:
  /// **'Donasi'**
  String get iconHandHeart;

  /// No description provided for @iconStar.
  ///
  /// In id, this message translates to:
  /// **'Bintang'**
  String get iconStar;

  /// No description provided for @iconHeart.
  ///
  /// In id, this message translates to:
  /// **'Hati'**
  String get iconHeart;

  /// No description provided for @iconSparkle.
  ///
  /// In id, this message translates to:
  /// **'Kilau'**
  String get iconSparkle;

  /// No description provided for @iconTag.
  ///
  /// In id, this message translates to:
  /// **'Label'**
  String get iconTag;

  /// No description provided for @iconBookmarkSimple.
  ///
  /// In id, this message translates to:
  /// **'Penanda buku'**
  String get iconBookmarkSimple;

  /// Nama warna kantong untuk pembaca layar.
  ///
  /// In id, this message translates to:
  /// **'Tanpa warna'**
  String get colorNone;

  /// No description provided for @colorViolet.
  ///
  /// In id, this message translates to:
  /// **'Ungu'**
  String get colorViolet;

  /// No description provided for @colorIndigo.
  ///
  /// In id, this message translates to:
  /// **'Indigo'**
  String get colorIndigo;

  /// No description provided for @colorSky.
  ///
  /// In id, this message translates to:
  /// **'Biru langit'**
  String get colorSky;

  /// No description provided for @colorTeal.
  ///
  /// In id, this message translates to:
  /// **'Toska'**
  String get colorTeal;

  /// No description provided for @colorGreen.
  ///
  /// In id, this message translates to:
  /// **'Hijau'**
  String get colorGreen;

  /// No description provided for @colorLime.
  ///
  /// In id, this message translates to:
  /// **'Hijau muda'**
  String get colorLime;

  /// No description provided for @colorYellow.
  ///
  /// In id, this message translates to:
  /// **'Kuning'**
  String get colorYellow;

  /// No description provided for @colorOrange.
  ///
  /// In id, this message translates to:
  /// **'Oranye'**
  String get colorOrange;

  /// No description provided for @colorRed.
  ///
  /// In id, this message translates to:
  /// **'Merah'**
  String get colorRed;

  /// No description provided for @colorPink.
  ///
  /// In id, this message translates to:
  /// **'Merah muda'**
  String get colorPink;

  /// No description provided for @colorOrchid.
  ///
  /// In id, this message translates to:
  /// **'Lembayung'**
  String get colorOrchid;

  /// No description provided for @colorBrown.
  ///
  /// In id, this message translates to:
  /// **'Cokelat'**
  String get colorBrown;

  /// Tombol ＋ di layar Kantong & aksi tampilan kosong.
  ///
  /// In id, this message translates to:
  /// **'Tambah kantong'**
  String get pocketAdd;

  /// Judul form tambah kantong.
  ///
  /// In id, this message translates to:
  /// **'Kantong baru'**
  String get pocketNewTitle;

  /// Judul form ubah kantong.
  ///
  /// In id, this message translates to:
  /// **'Ubah kantong'**
  String get pocketEditTitle;

  /// Tombol di samping penanda di form kantong.
  ///
  /// In id, this message translates to:
  /// **'Ubah penanda'**
  String get pocketMarkerChange;

  /// Label pilihan jenis kantong.
  ///
  /// In id, this message translates to:
  /// **'Jenis'**
  String get pocketKindLabel;

  /// Pertanyaan pilihan grup di form kantong (wajib dipilih, termasuk Tanpa grup).
  ///
  /// In id, this message translates to:
  /// **'Masuk grup mana?'**
  String get pocketGroupQuestion;

  /// Error bila grup belum dipilih.
  ///
  /// In id, this message translates to:
  /// **'Pilih grup dulu'**
  String get pocketGroupRequired;

  /// Label saldo awal untuk kartu kredit (disimpan minus).
  ///
  /// In id, this message translates to:
  /// **'Tagihan awal'**
  String get creditOpeningLabel;

  /// Penjelasan di bawah kolom tagihan awal.
  ///
  /// In id, this message translates to:
  /// **'Utang kartu saat ini, disimpan sebagai minus'**
  String get creditOpeningHelper;

  /// Saklar ikut dijumlah (D-40).
  ///
  /// In id, this message translates to:
  /// **'Ikut dijumlah ke total'**
  String get includeInTotalLabel;

  /// Penjelasan saklar ikut dijumlah.
  ///
  /// In id, this message translates to:
  /// **'Kalau dimatikan, saldonya tidak masuk total grup & total'**
  String get includeInTotalHelper;

  /// Tombol simpan umum.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// Tombol batal umum.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// Aksi mengarsipkan kantong.
  ///
  /// In id, this message translates to:
  /// **'Arsipkan'**
  String get archiveAction;

  /// Aksi mengeluarkan kantong dari arsip.
  ///
  /// In id, this message translates to:
  /// **'Keluarkan dari arsip'**
  String get unarchiveAction;

  /// Tombol hapus (merah) di form ubah kantong.
  ///
  /// In id, this message translates to:
  /// **'Hapus kantong'**
  String get pocketDelete;

  /// Tombol konfirmasi hapus.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get deleteAction;

  /// Judul dialog konfirmasi hapus kantong.
  ///
  /// In id, this message translates to:
  /// **'Hapus kantong?'**
  String get pocketDeleteTitle;

  /// Isi dialog konfirmasi hapus kantong.
  ///
  /// In id, this message translates to:
  /// **'\"{name}\" akan dihapus dari daftar.'**
  String pocketDeleteBody(String name);

  /// Judul dialog saat hapus ditolak karena ada transaksi (D-43).
  ///
  /// In id, this message translates to:
  /// **'Kantong ini sudah punya transaksi'**
  String get pocketHasTransactionsTitle;

  /// Isi dialog saat hapus ditolak.
  ///
  /// In id, this message translates to:
  /// **'Supaya riwayat dan laporan tidak berubah, kantong ini tidak bisa dihapus. Arsipkan saja?'**
  String get pocketHasTransactionsBody;

  /// Form ubah dibuka untuk kantong yang sudah tidak ada.
  ///
  /// In id, this message translates to:
  /// **'Kantong tidak ditemukan'**
  String get pocketNotFound;

  /// Petunjuk dropdown grup di form kantong (belum dipilih).
  ///
  /// In id, this message translates to:
  /// **'Pilih grup'**
  String get pocketGroupHint;

  /// Judul layar kelola grup & tooltip ikon di layar Kantong.
  ///
  /// In id, this message translates to:
  /// **'Kelola grup'**
  String get groupsManageTitle;

  /// Tombol tambah grup.
  ///
  /// In id, this message translates to:
  /// **'Tambah grup'**
  String get groupAdd;

  /// Judul form tambah grup.
  ///
  /// In id, this message translates to:
  /// **'Grup baru'**
  String get groupNewTitle;

  /// Judul form ubah grup.
  ///
  /// In id, this message translates to:
  /// **'Ubah grup'**
  String get groupEditTitle;

  /// Kolom nama grup.
  ///
  /// In id, this message translates to:
  /// **'Nama grup'**
  String get groupNameLabel;

  /// Error nama grup kosong.
  ///
  /// In id, this message translates to:
  /// **'Nama grup belum diisi'**
  String get groupNameRequired;

  /// Tombol hapus (merah) di form ubah grup.
  ///
  /// In id, this message translates to:
  /// **'Hapus grup'**
  String get groupDelete;

  /// Judul dialog konfirmasi hapus grup.
  ///
  /// In id, this message translates to:
  /// **'Hapus grup?'**
  String get groupDeleteTitle;

  /// Isi dialog hapus grup; count = kantong di grup itu (termasuk yang diarsipkan).
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =0{Grup ini belum punya kantong.} other{{count} kantong di dalamnya pindah ke \"Tanpa grup\". Saldonya tidak berubah.}}'**
  String groupDeleteBody(int count);

  /// Jumlah kantong di baris kelola grup.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =0{Belum ada kantong} other{{count} kantong}}'**
  String groupWalletCount(int count);

  /// Petunjuk di atas daftar kelola grup.
  ///
  /// In id, this message translates to:
  /// **'Tahan lalu geser untuk mengubah urutan'**
  String get groupsReorderHint;

  /// Tampilan kosong kelola grup.
  ///
  /// In id, this message translates to:
  /// **'Belum ada grup'**
  String get groupsEmpty;

  /// Form ubah dibuka untuk grup yang sudah tidak ada.
  ///
  /// In id, this message translates to:
  /// **'Grup tidak ditemukan'**
  String get groupNotFound;

  /// Label pembaca layar untuk judul grup yang bisa diketuk.
  ///
  /// In id, this message translates to:
  /// **'Ubah grup {name}'**
  String groupEditSemantics(String name);

  /// Label pembaca layar pegangan geser.
  ///
  /// In id, this message translates to:
  /// **'Geser untuk mengubah urutan'**
  String get dragHandleLabel;

  /// Tab & label jenis kategori pengeluaran.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran'**
  String get categoryKindExpense;

  /// Tab & label jenis kategori pemasukan.
  ///
  /// In id, this message translates to:
  /// **'Pemasukan'**
  String get categoryKindIncome;

  /// Tombol ＋ di layar Kategori & aksi tampilan kosong.
  ///
  /// In id, this message translates to:
  /// **'Tambah kategori'**
  String get categoryAdd;

  /// Judul form tambah kategori.
  ///
  /// In id, this message translates to:
  /// **'Kategori baru'**
  String get categoryNewTitle;

  /// Judul form ubah kategori.
  ///
  /// In id, this message translates to:
  /// **'Ubah kategori'**
  String get categoryEditTitle;

  /// Kolom nama kategori.
  ///
  /// In id, this message translates to:
  /// **'Nama kategori'**
  String get categoryNameLabel;

  /// Error nama kategori kosong.
  ///
  /// In id, this message translates to:
  /// **'Nama kategori belum diisi'**
  String get categoryNameRequired;

  /// Dropdown induk di form kategori.
  ///
  /// In id, this message translates to:
  /// **'Sub dari'**
  String get categoryParentLabel;

  /// Pilihan dropdown induk: bukan sub-kategori.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada (kategori utama)'**
  String get categoryParentNone;

  /// Penjelasan saat dropdown induk dikunci.
  ///
  /// In id, this message translates to:
  /// **'Punya sub-kategori, jadi tetap kategori utama'**
  String get categoryParentLocked;

  /// Tombol hapus (merah) di form ubah kategori.
  ///
  /// In id, this message translates to:
  /// **'Hapus kategori'**
  String get categoryDelete;

  /// Judul dialog konfirmasi hapus kategori.
  ///
  /// In id, this message translates to:
  /// **'Hapus kategori?'**
  String get categoryDeleteTitle;

  /// Isi dialog hapus kategori; count = jumlah sub-kategori.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =0{Transaksi lama tetap memakai kategori ini.} other{{count} sub-kategorinya jadi kategori utama. Transaksi lama tetap memakai kategori ini.}}'**
  String categoryDeleteBody(int count);

  /// Penjelasan di bawah tombol Arsipkan kategori.
  ///
  /// In id, this message translates to:
  /// **'Kategori yang diarsipkan tidak muncul saat mencatat transaksi'**
  String get categoryArchiveHelper;

  /// Tampilan kosong tab kategori.
  ///
  /// In id, this message translates to:
  /// **'Belum ada kategori'**
  String get categoriesEmpty;

  /// Keterangan baris kategori utama di halaman Kategori.
  ///
  /// In id, this message translates to:
  /// **'{count, plural, =0{Belum ada sub-kategori} other{{count} sub-kategori}}'**
  String categorySubCount(int count);

  /// No description provided for @categorySubsEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada sub-kategori'**
  String get categorySubsEmpty;

  /// No description provided for @categorySubAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah sub-kategori'**
  String get categorySubAdd;

  /// No description provided for @categoryEditAction.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get categoryEditAction;

  /// Petunjuk di atas daftar halaman Kategori (Tahap 2c-4b).
  ///
  /// In id, this message translates to:
  /// **'Ketuk untuk melihat sub-kategori · tahan lalu geser untuk mengubah urutan'**
  String get categoryRowHint;

  /// Form ubah dibuka untuk kategori yang sudah tidak ada.
  ///
  /// In id, this message translates to:
  /// **'Kategori tidak ditemukan'**
  String get categoryNotFound;

  /// Tab tipe transaksi.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran'**
  String get transactionTypeExpense;

  /// No description provided for @transactionTypeIncome.
  ///
  /// In id, this message translates to:
  /// **'Pemasukan'**
  String get transactionTypeIncome;

  /// No description provided for @transactionTypeTransfer.
  ///
  /// In id, this message translates to:
  /// **'Transfer'**
  String get transactionTypeTransfer;

  /// Penyesuaian saldo (isi saldo sebenarnya).
  ///
  /// In id, this message translates to:
  /// **'Penyesuaian'**
  String get transactionTypeAdjustment;

  /// Label pilihan kantong (wajib dipilih).
  ///
  /// In id, this message translates to:
  /// **'Kantong'**
  String get transactionWalletLabel;

  /// Transfer: kantong asal.
  ///
  /// In id, this message translates to:
  /// **'Dari kantong'**
  String get transactionFromLabel;

  /// Transfer: kantong tujuan.
  ///
  /// In id, this message translates to:
  /// **'Ke kantong'**
  String get transactionToLabel;

  /// Transfer: biaya, dipotong dari kantong asal.
  ///
  /// In id, this message translates to:
  /// **'Biaya admin (opsional)'**
  String get transactionFeeLabel;

  /// No description provided for @transactionCategoryLabel.
  ///
  /// In id, this message translates to:
  /// **'Kategori'**
  String get transactionCategoryLabel;

  /// No description provided for @transactionDateLabel.
  ///
  /// In id, this message translates to:
  /// **'Tanggal'**
  String get transactionDateLabel;

  /// No description provided for @transactionDateToday.
  ///
  /// In id, this message translates to:
  /// **'Hari ini'**
  String get transactionDateToday;

  /// No description provided for @transactionDateYesterday.
  ///
  /// In id, this message translates to:
  /// **'Kemarin'**
  String get transactionDateYesterday;

  /// Chip pembuka kalender; diganti tanggal terpilih.
  ///
  /// In id, this message translates to:
  /// **'Pilih tanggal'**
  String get transactionDatePick;

  /// Tombol jam transaksi di form catat (ketuk = ubah jam).
  ///
  /// In id, this message translates to:
  /// **'Jam'**
  String get transactionTimeLabel;

  /// Saklar penyesuaian: dihitung atau hanya catatan (D-46).
  ///
  /// In id, this message translates to:
  /// **'Hitung ke saldo'**
  String get transactionAffectsBalanceLabel;

  /// No description provided for @transactionAffectsBalanceHelper.
  ///
  /// In id, this message translates to:
  /// **'Kalau dimatikan, hanya dicatat — saldo kantong tidak berubah'**
  String get transactionAffectsBalanceHelper;

  /// Label nominal saat penyesuaian.
  ///
  /// In id, this message translates to:
  /// **'Saldo sebenarnya'**
  String get transactionActualBalanceLabel;

  /// Label nominal saat penyesuaian kartu kredit (disimpan minus).
  ///
  /// In id, this message translates to:
  /// **'Tagihan sebenarnya'**
  String get transactionActualBillLabel;

  /// Info di bawah nominal penyesuaian.
  ///
  /// In id, this message translates to:
  /// **'Saldo di app {balance} · selisih {difference}'**
  String transactionAdjustmentInfo(String balance, String difference);

  /// No description provided for @transactionAdjustmentSame.
  ///
  /// In id, this message translates to:
  /// **'Saldo sudah sama, tidak ada yang perlu disesuaikan'**
  String get transactionAdjustmentSame;

  /// No description provided for @transactionAmountRequired.
  ///
  /// In id, this message translates to:
  /// **'Isi nominal dulu'**
  String get transactionAmountRequired;

  /// No description provided for @transactionWalletRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih kantong dulu'**
  String get transactionWalletRequired;

  /// No description provided for @transactionToWalletRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih kantong tujuan'**
  String get transactionToWalletRequired;

  /// No description provided for @transactionSameWallet.
  ///
  /// In id, this message translates to:
  /// **'Kantong tujuan harus berbeda'**
  String get transactionSameWallet;

  /// No description provided for @transactionCategoryRequired.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori dulu'**
  String get transactionCategoryRequired;

  /// Pesan singkat sesudah transaksi disimpan.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan'**
  String get transactionSaved;

  /// No description provided for @transactionNoWallets.
  ///
  /// In id, this message translates to:
  /// **'Buat kantong dulu untuk mencatat transaksi'**
  String get transactionNoWallets;

  /// Label pembaca layar tombol hapus keypad (tahan = kosongkan).
  ///
  /// In id, this message translates to:
  /// **'Hapus angka'**
  String get keypadBackspace;

  /// Error nominal: hasil kalkulator minus/terlalu besar/bagi nol.
  ///
  /// In id, this message translates to:
  /// **'Hasil hitungan tidak valid (minus atau terlalu besar)'**
  String get transactionAmountInvalid;

  /// Petunjuk kolom catatan (opsional).
  ///
  /// In id, this message translates to:
  /// **'Catatan…'**
  String get transactionNoteHint;

  /// No description provided for @transactionNoteOptionalLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan (opsional)'**
  String get transactionNoteOptionalLabel;

  /// Pegangan area input form catat: perbesar area input (kolom isian jadi satu kolom aktif).
  ///
  /// In id, this message translates to:
  /// **'Perbesar'**
  String get transactionInputEnlarge;

  /// Pegangan area input form catat: perkecil area input (semua kolom isian terlihat).
  ///
  /// In id, this message translates to:
  /// **'Perkecil'**
  String get transactionInputShrink;

  /// Tombol tipe di form transaksi (mockup: KELUAR | MASUK | TRANSFER).
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get transactionTypeShortExpense;

  /// No description provided for @transactionTypeShortIncome.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get transactionTypeShortIncome;

  /// No description provided for @transactionAmountLabel.
  ///
  /// In id, this message translates to:
  /// **'Nominal'**
  String get transactionAmountLabel;

  /// No description provided for @transactionNoteLabel.
  ///
  /// In id, this message translates to:
  /// **'Catatan'**
  String get transactionNoteLabel;

  /// Kolom tag di form transaksi; masih nonaktif (Segera hadir).
  ///
  /// In id, this message translates to:
  /// **'Tag'**
  String get transactionTagLabel;

  /// No description provided for @transactionPickCategoryHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori'**
  String get transactionPickCategoryHint;

  /// No description provided for @transactionPickWalletHint.
  ///
  /// In id, this message translates to:
  /// **'Pilih kantong'**
  String get transactionPickWalletHint;

  /// Tombol > di form transaksi: pindah ke kolom berikutnya (seperti Tab).
  ///
  /// In id, this message translates to:
  /// **'Berikutnya'**
  String get transactionNext;

  /// Tanggal transaksi di form, mis. Senin, 15 Des 2026.
  ///
  /// In id, this message translates to:
  /// **'{date}'**
  String transactionDateFull(DateTime date);

  /// Judul baris tanggal mingguan (referensi Fillian: "Week of May 18"), mis. Pekan 21 Des.
  ///
  /// In id, this message translates to:
  /// **'Pekan {date}'**
  String transactionWeekOf(DateTime date);

  /// Judul panel sub-kategori di form transaksi.
  ///
  /// In id, this message translates to:
  /// **'Sub Kategori'**
  String get transactionSubCategoryLabel;

  /// Panel sub kosong sebelum induk dipilih.
  ///
  /// In id, this message translates to:
  /// **'Pilih kategori di sebelah kiri'**
  String get transactionPickCategoryFirst;

  /// Panel sub untuk induk tanpa sub.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada sub-kategori'**
  String get transactionNoSubCategories;

  /// Tooltip tombol ✏️ panel kategori.
  ///
  /// In id, this message translates to:
  /// **'Kelola kategori'**
  String get transactionManageCategories;

  /// Tooltip ‹ di tab Transaksi.
  ///
  /// In id, this message translates to:
  /// **'Bulan sebelumnya'**
  String get transactionsPreviousMonth;

  /// Tooltip › di tab Transaksi (nonaktif di bulan ini).
  ///
  /// In id, this message translates to:
  /// **'Bulan berikutnya'**
  String get transactionsNextMonth;

  /// Ringkasan bulan di tab Transaksi.
  ///
  /// In id, this message translates to:
  /// **'Pemasukan'**
  String get transactionsMonthIncome;

  /// Ringkasan bulan: pengeluaran + biaya admin transfer.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran'**
  String get transactionsMonthExpense;

  /// Ringkasan bulan: pemasukan − pengeluaran.
  ///
  /// In id, this message translates to:
  /// **'Selisih'**
  String get transactionsMonthNet;

  /// Tab Transaksi, bulan tanpa transaksi.
  ///
  /// In id, this message translates to:
  /// **'Belum ada transaksi di bulan ini'**
  String get transactionsEmptyMonth;

  /// Nama pengganti bila kategori transaksi lama tidak ditemukan.
  ///
  /// In id, this message translates to:
  /// **'Kategori dihapus'**
  String get transactionsDeletedCategory;

  /// Nama pengganti bila kantong tidak ditemukan.
  ///
  /// In id, this message translates to:
  /// **'Kantong tidak ditemukan'**
  String get transactionsUnknownWallet;

  /// Judul baris transfer di tab Transaksi.
  ///
  /// In id, this message translates to:
  /// **'{from} → {to}'**
  String transactionsTransferRoute(String from, String to);

  /// Keterangan biaya admin transfer di tab Transaksi.
  ///
  /// In id, this message translates to:
  /// **'biaya {amount}'**
  String transactionsTransferFee(String amount);

  /// Judul form ubah transaksi (ketuk baris di tab Transaksi).
  ///
  /// In id, this message translates to:
  /// **'Ubah transaksi'**
  String get transactionEditTitle;

  /// Pesan sesudah hapus transaksi, bersama tombol Urungkan.
  ///
  /// In id, this message translates to:
  /// **'Transaksi dihapus'**
  String get transactionDeleted;

  /// Tombol membatalkan hapus (5 detik).
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get undoAction;

  /// Penyesuaian saldo tidak diubah lewat form catat.
  ///
  /// In id, this message translates to:
  /// **'Penyesuaian diubah dari halaman kantong'**
  String get transactionsAdjustmentNotEditable;

  /// Label saldo besar di halaman kantong (ketuk = sesuaikan).
  ///
  /// In id, this message translates to:
  /// **'Saldo'**
  String get walletBalanceLabel;

  /// Tombol penyesuaian saldo (halaman kantong & form ubah kantong).
  ///
  /// In id, this message translates to:
  /// **'Sesuaikan saldo'**
  String get walletAdjustAction;

  /// Penanda kantong arsip di halaman kantong.
  ///
  /// In id, this message translates to:
  /// **'Diarsipkan'**
  String get walletArchivedBadge;

  /// Ringkasan bulan halaman kantong: pemasukan.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get walletFlowIncome;

  /// Ringkasan bulan halaman kantong: pengeluaran.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get walletFlowExpense;

  /// Ringkasan bulan halaman kantong.
  ///
  /// In id, this message translates to:
  /// **'Transfer masuk'**
  String get walletFlowTransferIn;

  /// Ringkasan bulan halaman kantong: nominal + biaya admin.
  ///
  /// In id, this message translates to:
  /// **'Transfer keluar'**
  String get walletFlowTransferOut;

  /// Saldo akhir hari sebelum tanggal 1.
  ///
  /// In id, this message translates to:
  /// **'Saldo awal bulan'**
  String get walletMonthOpening;

  /// Saldo awal bulan + arus bulan ini.
  ///
  /// In id, this message translates to:
  /// **'Saldo akhir bulan'**
  String get walletMonthClosing;

  /// Keterangan baris penyesuaian yang tidak dihitung ke saldo.
  ///
  /// In id, this message translates to:
  /// **'hanya catatan'**
  String get walletAdjustmentNoteOnly;

  /// Transfer keluar di riwayat kantong.
  ///
  /// In id, this message translates to:
  /// **'Ke {wallet}'**
  String walletTransferTo(String wallet);

  /// Transfer masuk di riwayat kantong.
  ///
  /// In id, this message translates to:
  /// **'Dari {wallet}'**
  String walletTransferFrom(String wallet);

  /// Info saldo app di lembar Sesuaikan saldo.
  ///
  /// In id, this message translates to:
  /// **'Saldo di app {balance}'**
  String walletAdjustCurrent(String balance);

  /// Judul grafik saldo di halaman kantong.
  ///
  /// In id, this message translates to:
  /// **'Saldo harian'**
  String get walletChartTitle;

  /// Judul donat pengeluaran di halaman kantong.
  ///
  /// In id, this message translates to:
  /// **'Pengeluaran per kategori'**
  String get walletCategoryTitle;

  /// Halaman kantong: bulan tanpa pengeluaran.
  ///
  /// In id, this message translates to:
  /// **'Belum ada pengeluaran'**
  String get walletCategoryEmpty;

  /// Label titik grafik saldo (tanggal · saldo).
  ///
  /// In id, this message translates to:
  /// **'{date} · {balance}'**
  String walletChartPoint(String date, String balance);

  /// Judul bagian periode bulan di Pengaturan.
  ///
  /// In id, this message translates to:
  /// **'Periode bulan'**
  String get settingsPeriod;

  /// Baris pengaturan tanggal mulai periode bulan.
  ///
  /// In id, this message translates to:
  /// **'Awal bulan'**
  String get settingsMonthStart;

  /// Nilai awal bulan, mis. Tanggal 25.
  ///
  /// In id, this message translates to:
  /// **'Tanggal {day}'**
  String settingsMonthStartValue(int day);

  /// Contoh periode berjalan di bawah baris Awal bulan.
  ///
  /// In id, this message translates to:
  /// **'Sekarang: {name} ({range})'**
  String settingsMonthStartCurrent(String name, String range);

  /// Judul lembar pilihan tanggal mulai periode.
  ///
  /// In id, this message translates to:
  /// **'Bulan dimulai tanggal'**
  String get settingsMonthStartSheetTitle;

  /// Penjelasan cara kerja awal bulan.
  ///
  /// In id, this message translates to:
  /// **'Periode dinamai menurut bulan akhirnya. Contoh: mulai tanggal 25 → \"Desember\" = 25 Nov – 24 Des. Tanggal 1 = bulan kalender biasa.'**
  String get settingsMonthStartInfo;

  /// Rentang tanggal periode, mis. 28 Nov – 27 Des.
  ///
  /// In id, this message translates to:
  /// **'{from} – {to}'**
  String periodRange(String from, String to);

  /// Tab tampilan daftar per tanggal.
  ///
  /// In id, this message translates to:
  /// **'Harian'**
  String get periodViewDaily;

  /// Tab tampilan kalender periode.
  ///
  /// In id, this message translates to:
  /// **'Kalender'**
  String get periodViewCalendar;

  /// Tombol catat transaksi pada tanggal terpilih di Kalender.
  ///
  /// In id, this message translates to:
  /// **'Catat di tanggal ini'**
  String get calendarAddOnDay;

  /// Tanggal terpilih di Kalender tanpa transaksi.
  ///
  /// In id, this message translates to:
  /// **'Belum ada transaksi di tanggal ini.'**
  String get calendarDayEmpty;

  /// Label pembaca layar kotak tanggal Kalender.
  ///
  /// In id, this message translates to:
  /// **'{date}: masuk {income}, keluar {expense}'**
  String calendarCellLabel(String date, String income, String expense);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
