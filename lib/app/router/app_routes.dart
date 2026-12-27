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

  /// Form kantong — halaman penuh di atas shell (tanpa bilah navigasi).
  static const pocketNew = '/pocket/new';
  static const pocketEditPattern = '/pocket/:id';
  static String pocketEdit(String id) => '/pocket/$id';

  /// Kelola grup & form grup — halaman penuh di atas shell (Tahap 2c-3c).
  static const groups = '/groups';
  static const groupNew = '/group/new';
  static const groupEditPattern = '/group/:id';
  static String groupEdit(String id) => '/group/$id';
}
