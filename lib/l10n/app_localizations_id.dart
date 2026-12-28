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

  @override
  String get markerTitle => 'Penanda';

  @override
  String get markerEmojiLabel => 'Emoji';

  @override
  String get markerEmojiHint => 'Ketik 1 emoji dari keyboard';

  @override
  String get markerEmojiInvalid => 'Isi tepat 1 emoji';

  @override
  String get markerUseEmoji => 'Pakai';

  @override
  String get markerIconsLabel => 'Ikon';

  @override
  String get markerRemove => 'Hapus penanda';

  @override
  String get markerColorLabel => 'Warna';

  @override
  String get catalogFinance => 'Keuangan';

  @override
  String get catalogFoodShopping => 'Makan & belanja';

  @override
  String get catalogTransport => 'Transportasi';

  @override
  String get catalogHome => 'Rumah & tagihan';

  @override
  String get catalogFamilyHealth => 'Keluarga & kesehatan';

  @override
  String get catalogLifestyle => 'Hiburan & gaya hidup';

  @override
  String get catalogBusiness => 'Usaha';

  @override
  String get catalogOther => 'Lainnya';

  @override
  String get iconWallet => 'Dompet';

  @override
  String get iconBank => 'Bank';

  @override
  String get iconMoney => 'Uang tunai';

  @override
  String get iconCoins => 'Koin';

  @override
  String get iconCreditCard => 'Kartu';

  @override
  String get iconPiggyBank => 'Celengan';

  @override
  String get iconVault => 'Brankas';

  @override
  String get iconHandCoins => 'Pinjaman';

  @override
  String get iconReceipt => 'Struk';

  @override
  String get iconChartLineUp => 'Investasi';

  @override
  String get iconForkKnife => 'Makan';

  @override
  String get iconCoffee => 'Kopi';

  @override
  String get iconHamburger => 'Jajan';

  @override
  String get iconBowlFood => 'Mangkuk';

  @override
  String get iconCookingPot => 'Masak';

  @override
  String get iconShoppingCart => 'Belanja harian';

  @override
  String get iconShoppingBag => 'Belanja';

  @override
  String get iconBasket => 'Keranjang';

  @override
  String get iconTShirt => 'Pakaian';

  @override
  String get iconGift => 'Hadiah';

  @override
  String get iconCar => 'Mobil';

  @override
  String get iconMotorcycle => 'Motor';

  @override
  String get iconGasPump => 'Bensin';

  @override
  String get iconBus => 'Bus';

  @override
  String get iconTrain => 'Kereta';

  @override
  String get iconAirplane => 'Pesawat';

  @override
  String get iconBicycle => 'Sepeda';

  @override
  String get iconHouse => 'Rumah';

  @override
  String get iconLightning => 'Listrik';

  @override
  String get iconDrop => 'Air';

  @override
  String get iconWifiHigh => 'Internet';

  @override
  String get iconDeviceMobile => 'Pulsa & HP';

  @override
  String get iconTelevision => 'TV';

  @override
  String get iconWrench => 'Perbaikan';

  @override
  String get iconFirstAid => 'Kesehatan';

  @override
  String get iconHeartbeat => 'Jantung';

  @override
  String get iconPill => 'Obat';

  @override
  String get iconBaby => 'Anak';

  @override
  String get iconPawPrint => 'Hewan peliharaan';

  @override
  String get iconUsers => 'Keluarga';

  @override
  String get iconGraduationCap => 'Pendidikan';

  @override
  String get iconBookOpen => 'Buku';

  @override
  String get iconGameController => 'Game';

  @override
  String get iconFilmSlate => 'Film';

  @override
  String get iconMusicNotes => 'Musik';

  @override
  String get iconTicket => 'Tiket';

  @override
  String get iconUmbrella => 'Liburan';

  @override
  String get iconBarbell => 'Olahraga';

  @override
  String get iconScissors => 'Perawatan diri';

  @override
  String get iconCake => 'Perayaan';

  @override
  String get iconPottedPlant => 'Tanaman';

  @override
  String get iconStorefront => 'Toko';

  @override
  String get iconBriefcase => 'Kerja';

  @override
  String get iconPackage => 'Paket';

  @override
  String get iconTruck => 'Pengiriman';

  @override
  String get iconHandshake => 'Kerja sama';

  @override
  String get iconLaptop => 'Laptop';

  @override
  String get iconHandHeart => 'Donasi';

  @override
  String get iconStar => 'Bintang';

  @override
  String get iconHeart => 'Hati';

  @override
  String get iconSparkle => 'Kilau';

  @override
  String get iconTag => 'Label';

  @override
  String get iconBookmarkSimple => 'Penanda buku';

  @override
  String get colorNone => 'Tanpa warna';

  @override
  String get colorViolet => 'Ungu';

  @override
  String get colorIndigo => 'Indigo';

  @override
  String get colorSky => 'Biru langit';

  @override
  String get colorTeal => 'Toska';

  @override
  String get colorGreen => 'Hijau';

  @override
  String get colorLime => 'Hijau muda';

  @override
  String get colorYellow => 'Kuning';

  @override
  String get colorOrange => 'Oranye';

  @override
  String get colorRed => 'Merah';

  @override
  String get colorPink => 'Merah muda';

  @override
  String get colorOrchid => 'Lembayung';

  @override
  String get colorBrown => 'Cokelat';

  @override
  String get pocketAdd => 'Tambah kantong';

  @override
  String get pocketNewTitle => 'Kantong baru';

  @override
  String get pocketEditTitle => 'Ubah kantong';

  @override
  String get pocketMarkerChange => 'Ubah penanda';

  @override
  String get pocketKindLabel => 'Jenis';

  @override
  String get pocketGroupQuestion => 'Masuk grup mana?';

  @override
  String get pocketGroupRequired => 'Pilih grup dulu';

  @override
  String get creditOpeningLabel => 'Tagihan awal';

  @override
  String get creditOpeningHelper =>
      'Utang kartu saat ini, disimpan sebagai minus';

  @override
  String get includeInTotalLabel => 'Ikut dijumlah ke total';

  @override
  String get includeInTotalHelper =>
      'Kalau dimatikan, saldonya tidak masuk total grup & total';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get archiveAction => 'Arsipkan';

  @override
  String get unarchiveAction => 'Keluarkan dari arsip';

  @override
  String get pocketDelete => 'Hapus kantong';

  @override
  String get deleteAction => 'Hapus';

  @override
  String get pocketDeleteTitle => 'Hapus kantong?';

  @override
  String pocketDeleteBody(String name) {
    return '\"$name\" akan dihapus dari daftar.';
  }

  @override
  String get pocketHasTransactionsTitle => 'Kantong ini sudah punya transaksi';

  @override
  String get pocketHasTransactionsBody =>
      'Supaya riwayat dan laporan tidak berubah, kantong ini tidak bisa dihapus. Arsipkan saja?';

  @override
  String get pocketNotFound => 'Kantong tidak ditemukan';

  @override
  String get pocketGroupHint => 'Pilih grup';

  @override
  String get groupsManageTitle => 'Kelola grup';

  @override
  String get groupAdd => 'Tambah grup';

  @override
  String get groupNewTitle => 'Grup baru';

  @override
  String get groupEditTitle => 'Ubah grup';

  @override
  String get groupNameLabel => 'Nama grup';

  @override
  String get groupNameRequired => 'Nama grup belum diisi';

  @override
  String get groupDelete => 'Hapus grup';

  @override
  String get groupDeleteTitle => 'Hapus grup?';

  @override
  String groupDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kantong di dalamnya pindah ke \"Tanpa grup\". Saldonya tidak berubah.',
      zero: 'Grup ini belum punya kantong.',
    );
    return '$_temp0';
  }

  @override
  String groupWalletCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kantong',
      zero: 'Belum ada kantong',
    );
    return '$_temp0';
  }

  @override
  String get groupsReorderHint => 'Tahan lalu geser untuk mengubah urutan';

  @override
  String get groupsEmpty => 'Belum ada grup';

  @override
  String get groupNotFound => 'Grup tidak ditemukan';

  @override
  String groupEditSemantics(String name) {
    return 'Ubah grup $name';
  }

  @override
  String get dragHandleLabel => 'Geser untuk mengubah urutan';

  @override
  String get categoryKindExpense => 'Pengeluaran';

  @override
  String get categoryKindIncome => 'Pemasukan';

  @override
  String get categoryAdd => 'Tambah kategori';

  @override
  String get categoryNewTitle => 'Kategori baru';

  @override
  String get categoryEditTitle => 'Ubah kategori';

  @override
  String get categoryNameLabel => 'Nama kategori';

  @override
  String get categoryNameRequired => 'Nama kategori belum diisi';

  @override
  String get categoryParentLabel => 'Sub dari';

  @override
  String get categoryParentNone => 'Tidak ada (kategori utama)';

  @override
  String get categoryParentLocked =>
      'Punya sub-kategori, jadi tetap kategori utama';

  @override
  String get categoryDelete => 'Hapus kategori';

  @override
  String get categoryDeleteTitle => 'Hapus kategori?';

  @override
  String categoryDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sub-kategorinya jadi kategori utama. Transaksi lama tetap memakai kategori ini.',
      zero: 'Transaksi lama tetap memakai kategori ini.',
    );
    return '$_temp0';
  }

  @override
  String get categoryArchiveHelper =>
      'Kategori yang diarsipkan tidak muncul saat mencatat transaksi';

  @override
  String get categoriesEmpty => 'Belum ada kategori';

  @override
  String categorySubCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sub-kategori',
      zero: 'Belum ada sub-kategori',
    );
    return '$_temp0';
  }

  @override
  String get categorySubsEmpty => 'Belum ada sub-kategori';

  @override
  String get categorySubAdd => 'Tambah sub-kategori';

  @override
  String get categoryEditAction => 'Ubah';

  @override
  String get categoryRowHint =>
      'Ketuk untuk melihat sub-kategori · tahan lalu geser untuk mengubah urutan';

  @override
  String get categoryNotFound => 'Kategori tidak ditemukan';

  @override
  String get transactionTypeExpense => 'Pengeluaran';

  @override
  String get transactionTypeIncome => 'Pemasukan';

  @override
  String get transactionTypeTransfer => 'Transfer';

  @override
  String get transactionTypeAdjustment => 'Penyesuaian';

  @override
  String get transactionWalletLabel => 'Kantong';

  @override
  String get transactionFromLabel => 'Dari kantong';

  @override
  String get transactionToLabel => 'Ke kantong';

  @override
  String get transactionFeeLabel => 'Biaya admin (opsional)';

  @override
  String get transactionCategoryLabel => 'Kategori';

  @override
  String get transactionDateLabel => 'Tanggal';

  @override
  String get transactionDateToday => 'Hari ini';

  @override
  String get transactionDateYesterday => 'Kemarin';

  @override
  String get transactionDatePick => 'Pilih tanggal';

  @override
  String get transactionTimeLabel => 'Jam';

  @override
  String get transactionAffectsBalanceLabel => 'Hitung ke saldo';

  @override
  String get transactionAffectsBalanceHelper =>
      'Kalau dimatikan, hanya dicatat — saldo kantong tidak berubah';

  @override
  String get transactionActualBalanceLabel => 'Saldo sebenarnya';

  @override
  String get transactionActualBillLabel => 'Tagihan sebenarnya';

  @override
  String transactionAdjustmentInfo(String balance, String difference) {
    return 'Saldo di app $balance · selisih $difference';
  }

  @override
  String get transactionAdjustmentSame =>
      'Saldo sudah sama, tidak ada yang perlu disesuaikan';

  @override
  String get transactionAmountRequired => 'Isi nominal dulu';

  @override
  String get transactionWalletRequired => 'Pilih kantong dulu';

  @override
  String get transactionToWalletRequired => 'Pilih kantong tujuan';

  @override
  String get transactionSameWallet => 'Kantong tujuan harus berbeda';

  @override
  String get transactionCategoryRequired => 'Pilih kategori dulu';

  @override
  String get transactionSaved => 'Tersimpan';

  @override
  String get transactionNoWallets =>
      'Buat kantong dulu untuk mencatat transaksi';

  @override
  String get keypadBackspace => 'Hapus angka';

  @override
  String get transactionAmountInvalid =>
      'Hasil hitungan tidak valid (minus atau terlalu besar)';

  @override
  String get transactionNoteHint => 'Catatan…';

  @override
  String get transactionNoteOptionalLabel => 'Catatan (opsional)';

  @override
  String get transactionInputEnlarge => 'Perbesar';

  @override
  String get transactionInputShrink => 'Perkecil';

  @override
  String get transactionTypeShortExpense => 'Keluar';

  @override
  String get transactionTypeShortIncome => 'Masuk';

  @override
  String get transactionAmountLabel => 'Nominal';

  @override
  String get transactionNoteLabel => 'Catatan';

  @override
  String get transactionTagLabel => 'Tag';

  @override
  String get transactionPickCategoryHint => 'Pilih kategori';

  @override
  String get transactionPickWalletHint => 'Pilih kantong';

  @override
  String get transactionNext => 'Berikutnya';

  @override
  String transactionDateFull(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat(
      'EEEE, d MMM y',
      localeName,
    );
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String transactionWeekOf(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat('d MMM', localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Pekan $dateString';
  }

  @override
  String get transactionSubCategoryLabel => 'Sub Kategori';

  @override
  String get transactionPickCategoryFirst => 'Pilih kategori di sebelah kiri';

  @override
  String get transactionNoSubCategories => 'Tidak ada sub-kategori';

  @override
  String get transactionManageCategories => 'Kelola kategori';

  @override
  String get transactionsPreviousMonth => 'Bulan sebelumnya';

  @override
  String get transactionsNextMonth => 'Bulan berikutnya';

  @override
  String get transactionsMonthIncome => 'Pemasukan';

  @override
  String get transactionsMonthExpense => 'Pengeluaran';

  @override
  String get transactionsMonthNet => 'Selisih';

  @override
  String get transactionsEmptyMonth => 'Belum ada transaksi di bulan ini';

  @override
  String get transactionsDeletedCategory => 'Kategori dihapus';

  @override
  String get transactionsUnknownWallet => 'Kantong tidak ditemukan';

  @override
  String transactionsTransferRoute(String from, String to) {
    return '$from → $to';
  }

  @override
  String transactionsTransferFee(String amount) {
    return 'biaya $amount';
  }

  @override
  String get transactionEditTitle => 'Ubah transaksi';

  @override
  String get transactionDeleted => 'Transaksi dihapus';

  @override
  String get undoAction => 'Urungkan';

  @override
  String get transactionsAdjustmentNotEditable =>
      'Penyesuaian diubah dari halaman kantong';

  @override
  String get walletBalanceLabel => 'Saldo';

  @override
  String get walletAdjustAction => 'Sesuaikan saldo';

  @override
  String get walletArchivedBadge => 'Diarsipkan';

  @override
  String get walletFlowIncome => 'Masuk';

  @override
  String get walletFlowExpense => 'Keluar';

  @override
  String get walletFlowTransferIn => 'Transfer masuk';

  @override
  String get walletFlowTransferOut => 'Transfer keluar';

  @override
  String get walletMonthOpening => 'Saldo awal bulan';

  @override
  String get walletMonthClosing => 'Saldo akhir bulan';

  @override
  String get walletAdjustmentNoteOnly => 'hanya catatan';

  @override
  String walletTransferTo(String wallet) {
    return 'Ke $wallet';
  }

  @override
  String walletTransferFrom(String wallet) {
    return 'Dari $wallet';
  }

  @override
  String walletAdjustCurrent(String balance) {
    return 'Saldo di app $balance';
  }

  @override
  String get walletChartTitle => 'Saldo harian';

  @override
  String get walletCategoryTitle => 'Pengeluaran per kategori';

  @override
  String get walletCategoryEmpty => 'Belum ada pengeluaran';

  @override
  String walletChartPoint(String date, String balance) {
    return '$date · $balance';
  }

  @override
  String get settingsPeriod => 'Periode bulan';

  @override
  String get settingsMonthStart => 'Awal bulan';

  @override
  String settingsMonthStartValue(int day) {
    return 'Tanggal $day';
  }

  @override
  String settingsMonthStartCurrent(String name, String range) {
    return 'Sekarang: $name ($range)';
  }

  @override
  String get settingsMonthStartSheetTitle => 'Bulan dimulai tanggal';

  @override
  String get settingsMonthStartInfo =>
      'Periode dinamai menurut bulan akhirnya. Contoh: mulai tanggal 25 → \"Desember\" = 25 Nov – 24 Des. Tanggal 1 = bulan kalender biasa.';

  @override
  String periodRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get periodViewDaily => 'Harian';

  @override
  String get periodViewCalendar => 'Kalender';

  @override
  String get calendarAddOnDay => 'Catat di tanggal ini';

  @override
  String get calendarDayEmpty => 'Belum ada transaksi di tanggal ini.';

  @override
  String calendarCellLabel(String date, String income, String expense) {
    return '$date: masuk $income, keluar $expense';
  }
}
