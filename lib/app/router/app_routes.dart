import 'package:kantong_kita/core/time/calendar_date.dart';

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

  /// Halaman per kantong — ketuk kantong di layar Kantong (Tahap 2d-2b).
  static const pocketDetailPattern = '/pocket/:id/view';
  static String pocketDetail(String id) => '/pocket/$id/view';

  /// Catat transaksi — halaman penuh dari tombol ＋ (Tahap 2d-1).
  static const transactionNew = '/transaction/new';

  /// Catat baru dengan tanggal (dan kantong) sudah terisi — tombol "Catat di
  /// tanggal ini" di tab Kalender (Tahap 2d-2c-2).
  static String transactionNewOn(CalendarDate date, {String? walletId}) => Uri(
    path: transactionNew,
    queryParameters: {'date': date.toIso(), 'wallet': ?walletId},
  ).toString();

  /// Ubah transaksi — ketuk baris di tab Transaksi (Tahap 2d-2a-2). Didaftar
  /// sesudah [transactionNew] agar `/transaction/new` tidak dianggap id.
  static const transactionEditPattern = '/transaction/:id';
  static String transactionEdit(String id) => '/transaction/$id';

  /// Daftar kategori sebagai halaman penuh di atas form transaksi (✏️).
  /// Rute tingkat atas — mendorong rute shell (`/more/categories`) dari
  /// halaman tingkat atas membuat shell dibangun dua kali (kunci halaman
  /// ganda di go_router).
  static const categoriesManage = '/categories';

  /// Daftar sub-kategori satu kategori utama (Tahap 2c-4b): ketuk kategori di
  /// halaman Kategori → halaman ini; ✏️ baru membuka form.
  static const categorySubsPattern = '/categories/:id';
  static String categorySubs(String id) => '/categories/$id';

  /// Form kategori — halaman penuh di atas shell (Tahap 2c-4). Kategori baru
  /// membawa jenisnya, opsional induknya: `/category/new?kind=income&parent=…`.
  static const categoryNew = '/category/new';
  static const categoryEditPattern = '/category/:id';
  static String categoryNewOf(String kind, {String? parentId}) => Uri(
    path: categoryNew,
    queryParameters: {'kind': kind, 'parent': ?parentId},
  ).toString();
  static String categoryEdit(String id) => '/category/$id';

  /// Kelola grup & form grup — halaman penuh di atas shell (Tahap 2c-3c).
  static const groups = '/groups';
  static const groupNew = '/group/new';
  static const groupEditPattern = '/group/:id';
  static String groupEdit(String id) => '/group/$id';
}
