import 'package:kantong_kita/app/theme/app_tokens.dart';
import 'package:kantong_kita/app/theme/icon_weight.dart';
import 'package:material_ui/material_ui.dart';

// Font ikon Phosphor (MIT) dibundel sendiri di assets/fonts/phosphor/ — paket
// phosphor_flutter 2.1.0 tidak bisa dikompilasi di Flutter 3.50 (IconData kini
// final class). Kode glyph diambil dari font yang sama dan dicek ke cmap-nya.
// Menambah ikon: cari namanya di phosphoricons.com, ambil kode glyph per gaya.
const _thin = 'PhosphorThin';
const _light = 'PhosphorLight';
const _regular = 'PhosphorRegular';
const _bold = 'PhosphorBold';
const _fill = 'PhosphorFill';

/// Ikon tampilan app (Phosphor — STYLEGUIDE §7). Widget memakai [AppIcon] lewat
/// [TokenIcon], tidak memakai `Icons…` langsung, supaya ketebalan ikon mengikuti
/// token dan set ikon bisa diganti di satu tempat.
///
/// Nama = makna di app, bukan nama gambar. Semua glyph `const` agar font ikon
/// di-tree-shake saat build (hanya glyph yang dipakai ikut terkirim).
enum AppIcon {
  /// Phosphor `house`.
  home(
    IconData(0xe2c2, fontFamily: _thin),
    IconData(0xe2c2, fontFamily: _light),
    IconData(0xe2c2, fontFamily: _regular),
    IconData(0xe2c2, fontFamily: _bold),
    IconData(0xe2c2, fontFamily: _fill),
  ),

  /// Phosphor `listBullets`.
  transactions(
    IconData(0xe2f2, fontFamily: _thin),
    IconData(0xe2f2, fontFamily: _light),
    IconData(0xe2f2, fontFamily: _regular),
    IconData(0xe2f2, fontFamily: _bold),
    IconData(0xe2f2, fontFamily: _fill),
  ),

  /// Phosphor `plus`.
  add(
    IconData(0xe3d4, fontFamily: _thin),
    IconData(0xe3d4, fontFamily: _light),
    IconData(0xe3d4, fontFamily: _regular),
    IconData(0xe3d4, fontFamily: _bold),
    IconData(0xe3d4, fontFamily: _fill),
  ),

  /// Phosphor `chartBar`.
  reports(
    IconData(0xe150, fontFamily: _thin),
    IconData(0xe150, fontFamily: _light),
    IconData(0xe150, fontFamily: _regular),
    IconData(0xe150, fontFamily: _bold),
    IconData(0xe150, fontFamily: _fill),
  ),

  /// Phosphor `dotsThree`.
  more(
    IconData(0xe1fe, fontFamily: _thin),
    IconData(0xe1fe, fontFamily: _light),
    IconData(0xe1fe, fontFamily: _regular),
    IconData(0xe1fe, fontFamily: _bold),
    IconData(0xe1fe, fontFamily: _fill),
  ),

  /// Phosphor `gear`.
  settings(
    IconData(0xe270, fontFamily: _thin),
    IconData(0xe270, fontFamily: _light),
    IconData(0xe270, fontFamily: _regular),
    IconData(0xe270, fontFamily: _bold),
    IconData(0xe270, fontFamily: _fill),
  ),

  /// Phosphor `arrowLeft`.
  back(
    IconData(0xe058, fontFamily: _thin),
    IconData(0xe058, fontFamily: _light),
    IconData(0xe058, fontFamily: _regular),
    IconData(0xe058, fontFamily: _bold),
    IconData(0xe058, fontFamily: _fill),
  ),

  /// Phosphor `x`.
  close(
    IconData(0xe4f6, fontFamily: _thin),
    IconData(0xe4f6, fontFamily: _light),
    IconData(0xe4f6, fontFamily: _regular),
    IconData(0xe4f6, fontFamily: _bold),
    IconData(0xe4f6, fontFamily: _fill),
  ),

  /// Phosphor `magnifyingGlass`.
  search(
    IconData(0xe30c, fontFamily: _thin),
    IconData(0xe30c, fontFamily: _light),
    IconData(0xe30c, fontFamily: _regular),
    IconData(0xe30c, fontFamily: _bold),
    IconData(0xe30c, fontFamily: _fill),
  ),

  /// Phosphor `funnel`.
  filter(
    IconData(0xe266, fontFamily: _thin),
    IconData(0xe266, fontFamily: _light),
    IconData(0xe266, fontFamily: _regular),
    IconData(0xe266, fontFamily: _bold),
    IconData(0xe266, fontFamily: _fill),
  ),

  /// Phosphor `eye`.
  show(
    IconData(0xe220, fontFamily: _thin),
    IconData(0xe220, fontFamily: _light),
    IconData(0xe220, fontFamily: _regular),
    IconData(0xe220, fontFamily: _bold),
    IconData(0xe220, fontFamily: _fill),
  ),

  /// Phosphor `eyeSlash`.
  hide(
    IconData(0xe224, fontFamily: _thin),
    IconData(0xe224, fontFamily: _light),
    IconData(0xe224, fontFamily: _regular),
    IconData(0xe224, fontFamily: _bold),
    IconData(0xe224, fontFamily: _fill),
  ),

  /// Phosphor `calculator` — mode kalkulator di keypad nominal.
  calculator(
    IconData(0xe538, fontFamily: _thin),
    IconData(0xe538, fontFamily: _light),
    IconData(0xe538, fontFamily: _regular),
    IconData(0xe538, fontFamily: _bold),
    IconData(0xe538, fontFamily: _fill),
  ),

  /// Phosphor `minus`.
  minus(
    IconData(0xe32a, fontFamily: _thin),
    IconData(0xe32a, fontFamily: _light),
    IconData(0xe32a, fontFamily: _regular),
    IconData(0xe32a, fontFamily: _bold),
    IconData(0xe32a, fontFamily: _fill),
  ),

  /// Phosphor `backspace`.
  backspace(
    IconData(0xe0ae, fontFamily: _thin),
    IconData(0xe0ae, fontFamily: _light),
    IconData(0xe0ae, fontFamily: _regular),
    IconData(0xe0ae, fontFamily: _bold),
    IconData(0xe0ae, fontFamily: _fill),
  ),

  /// Phosphor `checks` — simpan & catat lagi (input cepat`.
  checks(
    IconData(0xe53a, fontFamily: _thin),
    IconData(0xe53a, fontFamily: _light),
    IconData(0xe53a, fontFamily: _regular),
    IconData(0xe53a, fontFamily: _bold),
    IconData(0xe53a, fontFamily: _fill),
  ),

  /// Phosphor `hash` — tag`.
  tag(
    IconData(0xe2a2, fontFamily: _thin),
    IconData(0xe2a2, fontFamily: _light),
    IconData(0xe2a2, fontFamily: _regular),
    IconData(0xe2a2, fontFamily: _bold),
    IconData(0xe2a2, fontFamily: _fill),
  ),

  /// Phosphor `calendarBlank`.
  calendar(
    IconData(0xe10a, fontFamily: _thin),
    IconData(0xe10a, fontFamily: _light),
    IconData(0xe10a, fontFamily: _regular),
    IconData(0xe10a, fontFamily: _bold),
    IconData(0xe10a, fontFamily: _fill),
  ),

  /// Phosphor `repeat`.
  recurring(
    IconData(0xe3f6, fontFamily: _thin),
    IconData(0xe3f6, fontFamily: _light),
    IconData(0xe3f6, fontFamily: _regular),
    IconData(0xe3f6, fontFamily: _bold),
    IconData(0xe3f6, fontFamily: _fill),
  ),

  /// Phosphor `chartPieSlice`.
  budget(
    IconData(0xe15a, fontFamily: _thin),
    IconData(0xe15a, fontFamily: _light),
    IconData(0xe15a, fontFamily: _regular),
    IconData(0xe15a, fontFamily: _bold),
    IconData(0xe15a, fontFamily: _fill),
  ),

  /// Phosphor `handCoins`.
  debt(
    IconData(0xea8c, fontFamily: _thin),
    IconData(0xea8c, fontFamily: _light),
    IconData(0xea8c, fontFamily: _regular),
    IconData(0xea8c, fontFamily: _bold),
    IconData(0xea8c, fontFamily: _fill),
  ),

  /// Phosphor `target`.
  goal(
    IconData(0xe47c, fontFamily: _thin),
    IconData(0xe47c, fontFamily: _light),
    IconData(0xe47c, fontFamily: _regular),
    IconData(0xe47c, fontFamily: _bold),
    IconData(0xe47c, fontFamily: _fill),
  ),

  /// Phosphor `piggyBank`.
  savings(
    IconData(0xea04, fontFamily: _thin),
    IconData(0xea04, fontFamily: _light),
    IconData(0xea04, fontFamily: _regular),
    IconData(0xea04, fontFamily: _bold),
    IconData(0xea04, fontFamily: _fill),
  ),

  /// Phosphor `arrowDown`.
  income(
    IconData(0xe03e, fontFamily: _thin),
    IconData(0xe03e, fontFamily: _light),
    IconData(0xe03e, fontFamily: _regular),
    IconData(0xe03e, fontFamily: _bold),
    IconData(0xe03e, fontFamily: _fill),
  ),

  /// Phosphor `arrowUp`.
  expense(
    IconData(0xe08e, fontFamily: _thin),
    IconData(0xe08e, fontFamily: _light),
    IconData(0xe08e, fontFamily: _regular),
    IconData(0xe08e, fontFamily: _bold),
    IconData(0xe08e, fontFamily: _fill),
  ),

  /// Phosphor `arrowsLeftRight`.
  transfer(
    IconData(0xe0a0, fontFamily: _thin),
    IconData(0xe0a0, fontFamily: _light),
    IconData(0xe0a0, fontFamily: _regular),
    IconData(0xe0a0, fontFamily: _bold),
    IconData(0xe0a0, fontFamily: _fill),
  ),

  /// Phosphor `slidersHorizontal`.
  adjustment(
    IconData(0xe434, fontFamily: _thin),
    IconData(0xe434, fontFamily: _light),
    IconData(0xe434, fontFamily: _regular),
    IconData(0xe434, fontFamily: _bold),
    IconData(0xe434, fontFamily: _fill),
  ),

  /// Phosphor `wallet`.
  wallet(
    IconData(0xe68a, fontFamily: _thin),
    IconData(0xe68a, fontFamily: _light),
    IconData(0xe68a, fontFamily: _regular),
    IconData(0xe68a, fontFamily: _bold),
    IconData(0xe68a, fontFamily: _fill),
  ),

  /// Phosphor `money`.
  cash(
    IconData(0xe588, fontFamily: _thin),
    IconData(0xe588, fontFamily: _light),
    IconData(0xe588, fontFamily: _regular),
    IconData(0xe588, fontFamily: _bold),
    IconData(0xe588, fontFamily: _fill),
  ),

  /// Phosphor `bank`.
  bank(
    IconData(0xe0b4, fontFamily: _thin),
    IconData(0xe0b4, fontFamily: _light),
    IconData(0xe0b4, fontFamily: _regular),
    IconData(0xe0b4, fontFamily: _bold),
    IconData(0xe0b4, fontFamily: _fill),
  ),

  /// Phosphor `deviceMobile`.
  eWallet(
    IconData(0xe1e0, fontFamily: _thin),
    IconData(0xe1e0, fontFamily: _light),
    IconData(0xe1e0, fontFamily: _regular),
    IconData(0xe1e0, fontFamily: _bold),
    IconData(0xe1e0, fontFamily: _fill),
  ),

  /// Phosphor `creditCard`.
  card(
    IconData(0xe1d2, fontFamily: _thin),
    IconData(0xe1d2, fontFamily: _light),
    IconData(0xe1d2, fontFamily: _regular),
    IconData(0xe1d2, fontFamily: _bold),
    IconData(0xe1d2, fontFamily: _fill),
  ),

  /// Phosphor `receipt`.
  receipt(
    IconData(0xe3ec, fontFamily: _thin),
    IconData(0xe3ec, fontFamily: _light),
    IconData(0xe3ec, fontFamily: _regular),
    IconData(0xe3ec, fontFamily: _bold),
    IconData(0xe3ec, fontFamily: _fill),
  ),

  /// Phosphor `bell`.
  reminder(
    IconData(0xe0ce, fontFamily: _thin),
    IconData(0xe0ce, fontFamily: _light),
    IconData(0xe0ce, fontFamily: _regular),
    IconData(0xe0ce, fontFamily: _bold),
    IconData(0xe0ce, fontFamily: _fill),
  ),

  /// Phosphor `lockSimple`.
  lock(
    IconData(0xe308, fontFamily: _thin),
    IconData(0xe308, fontFamily: _light),
    IconData(0xe308, fontFamily: _regular),
    IconData(0xe308, fontFamily: _bold),
    IconData(0xe308, fontFamily: _fill),
  ),

  /// Phosphor `info`.
  info(
    IconData(0xe2ce, fontFamily: _thin),
    IconData(0xe2ce, fontFamily: _light),
    IconData(0xe2ce, fontFamily: _regular),
    IconData(0xe2ce, fontFamily: _bold),
    IconData(0xe2ce, fontFamily: _fill),
  ),

  /// Phosphor `check`.
  check(
    IconData(0xe182, fontFamily: _thin),
    IconData(0xe182, fontFamily: _light),
    IconData(0xe182, fontFamily: _regular),
    IconData(0xe182, fontFamily: _bold),
    IconData(0xe182, fontFamily: _fill),
  ),

  /// Phosphor `warning`.
  warning(
    IconData(0xe4e0, fontFamily: _thin),
    IconData(0xe4e0, fontFamily: _light),
    IconData(0xe4e0, fontFamily: _regular),
    IconData(0xe4e0, fontFamily: _bold),
    IconData(0xe4e0, fontFamily: _fill),
  ),

  /// Phosphor `trash`.
  delete(
    IconData(0xe4a6, fontFamily: _thin),
    IconData(0xe4a6, fontFamily: _light),
    IconData(0xe4a6, fontFamily: _regular),
    IconData(0xe4a6, fontFamily: _bold),
    IconData(0xe4a6, fontFamily: _fill),
  ),

  /// Phosphor `pencilSimple`.
  edit(
    IconData(0xe3b4, fontFamily: _thin),
    IconData(0xe3b4, fontFamily: _light),
    IconData(0xe3b4, fontFamily: _regular),
    IconData(0xe3b4, fontFamily: _bold),
    IconData(0xe3b4, fontFamily: _fill),
  ),

  /// Phosphor `signOut`.
  signOut(
    IconData(0xe42a, fontFamily: _thin),
    IconData(0xe42a, fontFamily: _light),
    IconData(0xe42a, fontFamily: _regular),
    IconData(0xe42a, fontFamily: _bold),
    IconData(0xe42a, fontFamily: _fill),
  ),

  /// Phosphor `tray`.
  empty(
    IconData(0xe4aa, fontFamily: _thin),
    IconData(0xe4aa, fontFamily: _light),
    IconData(0xe4aa, fontFamily: _regular),
    IconData(0xe4aa, fontFamily: _bold),
    IconData(0xe4aa, fontFamily: _fill),
  ),

  /// Phosphor `caretRight`.
  chevronRight(
    IconData(0xe13a, fontFamily: _thin),
    IconData(0xe13a, fontFamily: _light),
    IconData(0xe13a, fontFamily: _regular),
    IconData(0xe13a, fontFamily: _bold),
    IconData(0xe13a, fontFamily: _fill),
  ),

  /// Phosphor `caretDown`.
  chevronDown(
    IconData(0xe136, fontFamily: _thin),
    IconData(0xe136, fontFamily: _light),
    IconData(0xe136, fontFamily: _regular),
    IconData(0xe136, fontFamily: _bold),
    IconData(0xe136, fontFamily: _fill),
  ),

  /// Phosphor `tag`.
  category(
    IconData(0xe478, fontFamily: _thin),
    IconData(0xe478, fontFamily: _light),
    IconData(0xe478, fontFamily: _regular),
    IconData(0xe478, fontFamily: _bold),
    IconData(0xe478, fontFamily: _fill),
  ),

  /// Phosphor `dots-six-vertical` — pegangan tahan & geser.
  dragHandle(
    IconData(0xeae2, fontFamily: _thin),
    IconData(0xeae2, fontFamily: _light),
    IconData(0xeae2, fontFamily: _regular),
    IconData(0xeae2, fontFamily: _bold),
    IconData(0xeae2, fontFamily: _fill),
  ),

  /// Phosphor `stack`.
  group(
    IconData(0xe466, fontFamily: _thin),
    IconData(0xe466, fontFamily: _light),
    IconData(0xe466, fontFamily: _regular),
    IconData(0xe466, fontFamily: _bold),
    IconData(0xe466, fontFamily: _fill),
  );

  const AppIcon(this.thin, this.light, this.regular, this.bold, this.fill);

  final IconData thin;
  final IconData light;
  final IconData regular;
  final IconData bold;

  /// Versi isi, mis. menu aktif di navigasi bawah.
  final IconData fill;

  /// Nama keluarga font per gaya (harus sama dengan `pubspec.yaml` › `fonts`).
  static const Map<String, String> fontFamilies = {
    'thin': _thin,
    'light': _light,
    'regular': _regular,
    'bold': _bold,
    'fill': _fill,
  };

  IconData resolve(IconWeight weight, {bool filled = false}) {
    if (filled) return fill;
    return switch (weight) {
      IconWeight.thin => thin,
      IconWeight.light => light,
      IconWeight.regular => regular,
      IconWeight.bold => bold,
    };
  }
}

/// Ikon app yang mengikuti token ketebalan ikon.
class TokenIcon extends StatelessWidget {
  const TokenIcon(
    this.icon, {
    this.filled = false,
    this.size,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final AppIcon icon;
  final bool filled;
  final double? size;
  final Color? color;

  /// Wajib untuk ikon tanpa teks di sebelahnya (STYLEGUIDE §10).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Icon(
    icon.resolve(context.tokens.shape.iconWeight, filled: filled),
    size: size,
    color: color,
    semanticLabel: semanticLabel,
  );
}
