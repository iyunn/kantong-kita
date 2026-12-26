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
}
