/// Alamat halaman app. Satu tempat agar tidak ada string alamat tersebar.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const onboarding = '/onboarding';
  static const home = '/';
  static const transactions = '/transactions';
  static const reports = '/reports';
  static const more = '/more';

  /// Sub-halaman Lainnya (relatif terhadap [more]).
  static const settingsSegment = 'settings';
  static const aboutSegment = 'about';
  static const settings = '$more/$settingsSegment';
  static const about = '$more/$aboutSegment';
}
