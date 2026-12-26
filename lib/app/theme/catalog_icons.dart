import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/icon_weight.dart';
import 'package:material_ui/material_ui.dart';

// Dibuat dari daftar yang disetujui Fillian (27 Des 2026, Tahap 2c-3b). Glyph
// Phosphor yang sama dengan app_icons.dart; kode glyph dicek ke cmap keempat
// font. Menambah ikon: tambahkan di bagian yang sesuai + label di ARB
// (`icon<Nama>`), jangan mengganti nama (nama = nilai tersimpan `ph:<nama>`).
const _thin = 'PhosphorThin';
const _light = 'PhosphorLight';
const _regular = 'PhosphorRegular';
const _bold = 'PhosphorBold';

/// Kelompok di pemilih penanda (urutan tampil).
enum CatalogSection {
  finance,
  foodShopping,
  transport,
  home,
  familyHealth,
  lifestyle,
  business,
  other,
}

/// Katalog ikon yang bisa dipilih user sebagai penanda kantong, grup &
/// kategori (D-39). Nama enum disimpan di kolom `icon` sebagai `ph:<nama>`.
/// Tanpa versi isi — penanda selalu mengikuti token ketebalan ikon.
enum CatalogIcon {
  /// Phosphor `wallet`.
  wallet(
    CatalogSection.finance,
    IconData(0xe68a, fontFamily: _thin),
    IconData(0xe68a, fontFamily: _light),
    IconData(0xe68a, fontFamily: _regular),
    IconData(0xe68a, fontFamily: _bold),
  ),

  /// Phosphor `bank`.
  bank(
    CatalogSection.finance,
    IconData(0xe0b4, fontFamily: _thin),
    IconData(0xe0b4, fontFamily: _light),
    IconData(0xe0b4, fontFamily: _regular),
    IconData(0xe0b4, fontFamily: _bold),
  ),

  /// Phosphor `money`.
  money(
    CatalogSection.finance,
    IconData(0xe588, fontFamily: _thin),
    IconData(0xe588, fontFamily: _light),
    IconData(0xe588, fontFamily: _regular),
    IconData(0xe588, fontFamily: _bold),
  ),

  /// Phosphor `coins`.
  coins(
    CatalogSection.finance,
    IconData(0xe78e, fontFamily: _thin),
    IconData(0xe78e, fontFamily: _light),
    IconData(0xe78e, fontFamily: _regular),
    IconData(0xe78e, fontFamily: _bold),
  ),

  /// Phosphor `credit-card`.
  creditCard(
    CatalogSection.finance,
    IconData(0xe1d2, fontFamily: _thin),
    IconData(0xe1d2, fontFamily: _light),
    IconData(0xe1d2, fontFamily: _regular),
    IconData(0xe1d2, fontFamily: _bold),
  ),

  /// Phosphor `piggy-bank`.
  piggyBank(
    CatalogSection.finance,
    IconData(0xea04, fontFamily: _thin),
    IconData(0xea04, fontFamily: _light),
    IconData(0xea04, fontFamily: _regular),
    IconData(0xea04, fontFamily: _bold),
  ),

  /// Phosphor `vault`.
  vault(
    CatalogSection.finance,
    IconData(0xe76e, fontFamily: _thin),
    IconData(0xe76e, fontFamily: _light),
    IconData(0xe76e, fontFamily: _regular),
    IconData(0xe76e, fontFamily: _bold),
  ),

  /// Phosphor `hand-coins`.
  handCoins(
    CatalogSection.finance,
    IconData(0xea8c, fontFamily: _thin),
    IconData(0xea8c, fontFamily: _light),
    IconData(0xea8c, fontFamily: _regular),
    IconData(0xea8c, fontFamily: _bold),
  ),

  /// Phosphor `receipt`.
  receipt(
    CatalogSection.finance,
    IconData(0xe3ec, fontFamily: _thin),
    IconData(0xe3ec, fontFamily: _light),
    IconData(0xe3ec, fontFamily: _regular),
    IconData(0xe3ec, fontFamily: _bold),
  ),

  /// Phosphor `chart-line-up`.
  chartLineUp(
    CatalogSection.finance,
    IconData(0xe156, fontFamily: _thin),
    IconData(0xe156, fontFamily: _light),
    IconData(0xe156, fontFamily: _regular),
    IconData(0xe156, fontFamily: _bold),
  ),

  /// Phosphor `fork-knife`.
  forkKnife(
    CatalogSection.foodShopping,
    IconData(0xe262, fontFamily: _thin),
    IconData(0xe262, fontFamily: _light),
    IconData(0xe262, fontFamily: _regular),
    IconData(0xe262, fontFamily: _bold),
  ),

  /// Phosphor `coffee`.
  coffee(
    CatalogSection.foodShopping,
    IconData(0xe1c2, fontFamily: _thin),
    IconData(0xe1c2, fontFamily: _light),
    IconData(0xe1c2, fontFamily: _regular),
    IconData(0xe1c2, fontFamily: _bold),
  ),

  /// Phosphor `hamburger`.
  hamburger(
    CatalogSection.foodShopping,
    IconData(0xe790, fontFamily: _thin),
    IconData(0xe790, fontFamily: _light),
    IconData(0xe790, fontFamily: _regular),
    IconData(0xe790, fontFamily: _bold),
  ),

  /// Phosphor `bowl-food`.
  bowlFood(
    CatalogSection.foodShopping,
    IconData(0xeaa4, fontFamily: _thin),
    IconData(0xeaa4, fontFamily: _light),
    IconData(0xeaa4, fontFamily: _regular),
    IconData(0xeaa4, fontFamily: _bold),
  ),

  /// Phosphor `cooking-pot`.
  cookingPot(
    CatalogSection.foodShopping,
    IconData(0xe764, fontFamily: _thin),
    IconData(0xe764, fontFamily: _light),
    IconData(0xe764, fontFamily: _regular),
    IconData(0xe764, fontFamily: _bold),
  ),

  /// Phosphor `shopping-cart`.
  shoppingCart(
    CatalogSection.foodShopping,
    IconData(0xe41e, fontFamily: _thin),
    IconData(0xe41e, fontFamily: _light),
    IconData(0xe41e, fontFamily: _regular),
    IconData(0xe41e, fontFamily: _bold),
  ),

  /// Phosphor `shopping-bag`.
  shoppingBag(
    CatalogSection.foodShopping,
    IconData(0xe416, fontFamily: _thin),
    IconData(0xe416, fontFamily: _light),
    IconData(0xe416, fontFamily: _regular),
    IconData(0xe416, fontFamily: _bold),
  ),

  /// Phosphor `basket`.
  basket(
    CatalogSection.foodShopping,
    IconData(0xe964, fontFamily: _thin),
    IconData(0xe964, fontFamily: _light),
    IconData(0xe964, fontFamily: _regular),
    IconData(0xe964, fontFamily: _bold),
  ),

  /// Phosphor `t-shirt`.
  tShirt(
    CatalogSection.foodShopping,
    IconData(0xe670, fontFamily: _thin),
    IconData(0xe670, fontFamily: _light),
    IconData(0xe670, fontFamily: _regular),
    IconData(0xe670, fontFamily: _bold),
  ),

  /// Phosphor `gift`.
  gift(
    CatalogSection.foodShopping,
    IconData(0xe276, fontFamily: _thin),
    IconData(0xe276, fontFamily: _light),
    IconData(0xe276, fontFamily: _regular),
    IconData(0xe276, fontFamily: _bold),
  ),

  /// Phosphor `car`.
  car(
    CatalogSection.transport,
    IconData(0xe112, fontFamily: _thin),
    IconData(0xe112, fontFamily: _light),
    IconData(0xe112, fontFamily: _regular),
    IconData(0xe112, fontFamily: _bold),
  ),

  /// Phosphor `motorcycle`.
  motorcycle(
    CatalogSection.transport,
    IconData(0xe80a, fontFamily: _thin),
    IconData(0xe80a, fontFamily: _light),
    IconData(0xe80a, fontFamily: _regular),
    IconData(0xe80a, fontFamily: _bold),
  ),

  /// Phosphor `gas-pump`.
  gasPump(
    CatalogSection.transport,
    IconData(0xe768, fontFamily: _thin),
    IconData(0xe768, fontFamily: _light),
    IconData(0xe768, fontFamily: _regular),
    IconData(0xe768, fontFamily: _bold),
  ),

  /// Phosphor `bus`.
  bus(
    CatalogSection.transport,
    IconData(0xe106, fontFamily: _thin),
    IconData(0xe106, fontFamily: _light),
    IconData(0xe106, fontFamily: _regular),
    IconData(0xe106, fontFamily: _bold),
  ),

  /// Phosphor `train`.
  train(
    CatalogSection.transport,
    IconData(0xe496, fontFamily: _thin),
    IconData(0xe496, fontFamily: _light),
    IconData(0xe496, fontFamily: _regular),
    IconData(0xe496, fontFamily: _bold),
  ),

  /// Phosphor `airplane`.
  airplane(
    CatalogSection.transport,
    IconData(0xe002, fontFamily: _thin),
    IconData(0xe002, fontFamily: _light),
    IconData(0xe002, fontFamily: _regular),
    IconData(0xe002, fontFamily: _bold),
  ),

  /// Phosphor `bicycle`.
  bicycle(
    CatalogSection.transport,
    IconData(0xe0d6, fontFamily: _thin),
    IconData(0xe0d6, fontFamily: _light),
    IconData(0xe0d6, fontFamily: _regular),
    IconData(0xe0d6, fontFamily: _bold),
  ),

  /// Phosphor `house`.
  house(
    CatalogSection.home,
    IconData(0xe2c2, fontFamily: _thin),
    IconData(0xe2c2, fontFamily: _light),
    IconData(0xe2c2, fontFamily: _regular),
    IconData(0xe2c2, fontFamily: _bold),
  ),

  /// Phosphor `lightning`.
  lightning(
    CatalogSection.home,
    IconData(0xe2de, fontFamily: _thin),
    IconData(0xe2de, fontFamily: _light),
    IconData(0xe2de, fontFamily: _regular),
    IconData(0xe2de, fontFamily: _bold),
  ),

  /// Phosphor `drop`.
  drop(
    CatalogSection.home,
    IconData(0xe210, fontFamily: _thin),
    IconData(0xe210, fontFamily: _light),
    IconData(0xe210, fontFamily: _regular),
    IconData(0xe210, fontFamily: _bold),
  ),

  /// Phosphor `wifi-high`.
  wifiHigh(
    CatalogSection.home,
    IconData(0xe4ea, fontFamily: _thin),
    IconData(0xe4ea, fontFamily: _light),
    IconData(0xe4ea, fontFamily: _regular),
    IconData(0xe4ea, fontFamily: _bold),
  ),

  /// Phosphor `device-mobile`.
  deviceMobile(
    CatalogSection.home,
    IconData(0xe1e0, fontFamily: _thin),
    IconData(0xe1e0, fontFamily: _light),
    IconData(0xe1e0, fontFamily: _regular),
    IconData(0xe1e0, fontFamily: _bold),
  ),

  /// Phosphor `television`.
  television(
    CatalogSection.home,
    IconData(0xe754, fontFamily: _thin),
    IconData(0xe754, fontFamily: _light),
    IconData(0xe754, fontFamily: _regular),
    IconData(0xe754, fontFamily: _bold),
  ),

  /// Phosphor `wrench`.
  wrench(
    CatalogSection.home,
    IconData(0xe5d4, fontFamily: _thin),
    IconData(0xe5d4, fontFamily: _light),
    IconData(0xe5d4, fontFamily: _regular),
    IconData(0xe5d4, fontFamily: _bold),
  ),

  /// Phosphor `first-aid`.
  firstAid(
    CatalogSection.familyHealth,
    IconData(0xe56e, fontFamily: _thin),
    IconData(0xe56e, fontFamily: _light),
    IconData(0xe56e, fontFamily: _regular),
    IconData(0xe56e, fontFamily: _bold),
  ),

  /// Phosphor `heartbeat`.
  heartbeat(
    CatalogSection.familyHealth,
    IconData(0xe2ac, fontFamily: _thin),
    IconData(0xe2ac, fontFamily: _light),
    IconData(0xe2ac, fontFamily: _regular),
    IconData(0xe2ac, fontFamily: _bold),
  ),

  /// Phosphor `pill`.
  pill(
    CatalogSection.familyHealth,
    IconData(0xe700, fontFamily: _thin),
    IconData(0xe700, fontFamily: _light),
    IconData(0xe700, fontFamily: _regular),
    IconData(0xe700, fontFamily: _bold),
  ),

  /// Phosphor `baby`.
  baby(
    CatalogSection.familyHealth,
    IconData(0xe774, fontFamily: _thin),
    IconData(0xe774, fontFamily: _light),
    IconData(0xe774, fontFamily: _regular),
    IconData(0xe774, fontFamily: _bold),
  ),

  /// Phosphor `paw-print`.
  pawPrint(
    CatalogSection.familyHealth,
    IconData(0xe648, fontFamily: _thin),
    IconData(0xe648, fontFamily: _light),
    IconData(0xe648, fontFamily: _regular),
    IconData(0xe648, fontFamily: _bold),
  ),

  /// Phosphor `users`.
  users(
    CatalogSection.familyHealth,
    IconData(0xe4d6, fontFamily: _thin),
    IconData(0xe4d6, fontFamily: _light),
    IconData(0xe4d6, fontFamily: _regular),
    IconData(0xe4d6, fontFamily: _bold),
  ),

  /// Phosphor `graduation-cap`.
  graduationCap(
    CatalogSection.familyHealth,
    IconData(0xe62c, fontFamily: _thin),
    IconData(0xe62c, fontFamily: _light),
    IconData(0xe62c, fontFamily: _regular),
    IconData(0xe62c, fontFamily: _bold),
  ),

  /// Phosphor `book-open`.
  bookOpen(
    CatalogSection.familyHealth,
    IconData(0xe0e6, fontFamily: _thin),
    IconData(0xe0e6, fontFamily: _light),
    IconData(0xe0e6, fontFamily: _regular),
    IconData(0xe0e6, fontFamily: _bold),
  ),

  /// Phosphor `game-controller`.
  gameController(
    CatalogSection.lifestyle,
    IconData(0xe26e, fontFamily: _thin),
    IconData(0xe26e, fontFamily: _light),
    IconData(0xe26e, fontFamily: _regular),
    IconData(0xe26e, fontFamily: _bold),
  ),

  /// Phosphor `film-slate`.
  filmSlate(
    CatalogSection.lifestyle,
    IconData(0xe8c2, fontFamily: _thin),
    IconData(0xe8c2, fontFamily: _light),
    IconData(0xe8c2, fontFamily: _regular),
    IconData(0xe8c2, fontFamily: _bold),
  ),

  /// Phosphor `music-notes`.
  musicNotes(
    CatalogSection.lifestyle,
    IconData(0xe340, fontFamily: _thin),
    IconData(0xe340, fontFamily: _light),
    IconData(0xe340, fontFamily: _regular),
    IconData(0xe340, fontFamily: _bold),
  ),

  /// Phosphor `ticket`.
  ticket(
    CatalogSection.lifestyle,
    IconData(0xe490, fontFamily: _thin),
    IconData(0xe490, fontFamily: _light),
    IconData(0xe490, fontFamily: _regular),
    IconData(0xe490, fontFamily: _bold),
  ),

  /// Phosphor `umbrella`.
  umbrella(
    CatalogSection.lifestyle,
    IconData(0xe684, fontFamily: _thin),
    IconData(0xe684, fontFamily: _light),
    IconData(0xe684, fontFamily: _regular),
    IconData(0xe684, fontFamily: _bold),
  ),

  /// Phosphor `barbell`.
  barbell(
    CatalogSection.lifestyle,
    IconData(0xe0b6, fontFamily: _thin),
    IconData(0xe0b6, fontFamily: _light),
    IconData(0xe0b6, fontFamily: _regular),
    IconData(0xe0b6, fontFamily: _bold),
  ),

  /// Phosphor `scissors`.
  scissors(
    CatalogSection.lifestyle,
    IconData(0xeae0, fontFamily: _thin),
    IconData(0xeae0, fontFamily: _light),
    IconData(0xeae0, fontFamily: _regular),
    IconData(0xeae0, fontFamily: _bold),
  ),

  /// Phosphor `cake`.
  cake(
    CatalogSection.lifestyle,
    IconData(0xe780, fontFamily: _thin),
    IconData(0xe780, fontFamily: _light),
    IconData(0xe780, fontFamily: _regular),
    IconData(0xe780, fontFamily: _bold),
  ),

  /// Phosphor `potted-plant`.
  pottedPlant(
    CatalogSection.lifestyle,
    IconData(0xec22, fontFamily: _thin),
    IconData(0xec22, fontFamily: _light),
    IconData(0xec22, fontFamily: _regular),
    IconData(0xec22, fontFamily: _bold),
  ),

  /// Phosphor `storefront`.
  storefront(
    CatalogSection.business,
    IconData(0xe470, fontFamily: _thin),
    IconData(0xe470, fontFamily: _light),
    IconData(0xe470, fontFamily: _regular),
    IconData(0xe470, fontFamily: _bold),
  ),

  /// Phosphor `briefcase`.
  briefcase(
    CatalogSection.business,
    IconData(0xe0ee, fontFamily: _thin),
    IconData(0xe0ee, fontFamily: _light),
    IconData(0xe0ee, fontFamily: _regular),
    IconData(0xe0ee, fontFamily: _bold),
  ),

  /// Phosphor `package`.
  package(
    CatalogSection.business,
    IconData(0xe390, fontFamily: _thin),
    IconData(0xe390, fontFamily: _light),
    IconData(0xe390, fontFamily: _regular),
    IconData(0xe390, fontFamily: _bold),
  ),

  /// Phosphor `truck`.
  truck(
    CatalogSection.business,
    IconData(0xe4b4, fontFamily: _thin),
    IconData(0xe4b4, fontFamily: _light),
    IconData(0xe4b4, fontFamily: _regular),
    IconData(0xe4b4, fontFamily: _bold),
  ),

  /// Phosphor `handshake`.
  handshake(
    CatalogSection.business,
    IconData(0xe582, fontFamily: _thin),
    IconData(0xe582, fontFamily: _light),
    IconData(0xe582, fontFamily: _regular),
    IconData(0xe582, fontFamily: _bold),
  ),

  /// Phosphor `laptop`.
  laptop(
    CatalogSection.business,
    IconData(0xe586, fontFamily: _thin),
    IconData(0xe586, fontFamily: _light),
    IconData(0xe586, fontFamily: _regular),
    IconData(0xe586, fontFamily: _bold),
  ),

  /// Phosphor `hand-heart`.
  handHeart(
    CatalogSection.other,
    IconData(0xe810, fontFamily: _thin),
    IconData(0xe810, fontFamily: _light),
    IconData(0xe810, fontFamily: _regular),
    IconData(0xe810, fontFamily: _bold),
  ),

  /// Phosphor `star`.
  star(
    CatalogSection.other,
    IconData(0xe46a, fontFamily: _thin),
    IconData(0xe46a, fontFamily: _light),
    IconData(0xe46a, fontFamily: _regular),
    IconData(0xe46a, fontFamily: _bold),
  ),

  /// Phosphor `heart`.
  heart(
    CatalogSection.other,
    IconData(0xe2a8, fontFamily: _thin),
    IconData(0xe2a8, fontFamily: _light),
    IconData(0xe2a8, fontFamily: _regular),
    IconData(0xe2a8, fontFamily: _bold),
  ),

  /// Phosphor `sparkle`.
  sparkle(
    CatalogSection.other,
    IconData(0xe6a2, fontFamily: _thin),
    IconData(0xe6a2, fontFamily: _light),
    IconData(0xe6a2, fontFamily: _regular),
    IconData(0xe6a2, fontFamily: _bold),
  ),

  /// Phosphor `tag`.
  tag(
    CatalogSection.other,
    IconData(0xe478, fontFamily: _thin),
    IconData(0xe478, fontFamily: _light),
    IconData(0xe478, fontFamily: _regular),
    IconData(0xe478, fontFamily: _bold),
  ),

  /// Phosphor `bookmark-simple`.
  bookmarkSimple(
    CatalogSection.other,
    IconData(0xe0ea, fontFamily: _thin),
    IconData(0xe0ea, fontFamily: _light),
    IconData(0xe0ea, fontFamily: _regular),
    IconData(0xe0ea, fontFamily: _bold),
  );

  const CatalogIcon(
    this.section,
    this.thin,
    this.light,
    this.regular,
    this.bold,
  );

  final CatalogSection section;
  final IconData thin;
  final IconData light;
  final IconData regular;
  final IconData bold;

  /// Nama keluarga font per gaya (harus sama dengan `pubspec.yaml` › `fonts`).
  static const Map<String, String> fontFamilies = {
    'thin': _thin,
    'light': _light,
    'regular': _regular,
    'bold': _bold,
  };

  static final Map<String, CatalogIcon> _byName = {
    for (final icon in values) icon.name: icon,
  };

  /// Nama tersimpan → ikon; `null` bila tidak ada di katalog.
  static CatalogIcon? byName(String name) => _byName[name];

  /// Ikon dalam satu bagian, urut katalog.
  static List<CatalogIcon> inSection(CatalogSection section) =>
      values.where((icon) => icon.section == section).toList();

  IconData resolve(IconWeight weight) => switch (weight) {
    IconWeight.thin => thin,
    IconWeight.light => light,
    IconWeight.regular => regular,
    IconWeight.bold => bold,
  };
}

/// Ikon katalog yang mengikuti token ketebalan ikon.
class CatalogIconView extends StatelessWidget {
  const CatalogIconView(this.icon, {this.size, this.color, super.key});

  final CatalogIcon icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Icon(
    icon.resolve(context.tokens.shape.iconWeight),
    size: size,
    color: color,
  );
}
