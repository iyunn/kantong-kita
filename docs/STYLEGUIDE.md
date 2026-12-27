# STYLEGUIDE — Kantong Kita

> Panduan tampilan & sistem token kustom. Flutter Material 3; semua nilai visual berasal dari
> **registri token** di `lib/app/theme/` (ARCHITECTURE D-08), tidak ada nilai hardcoded di widget.
> Dibuat: 19 Desember 2026 · Diterapkan Tahap 2a-1 (token & preset, 27 Des), Tahap 6a (editor tema).
>
> Arahan Fillian: **futuristik, clean, premium, gaya Gen Z, teks seminim mungkin, flat tanpa efek,
> performa diutamakan; warna semua elemen, bentuk, dan font bisa dikustom user** (kecuali elemen yang
> nanti dikunci Fillian — PRD Q1). Preset di §2 **disetujui Fillian sebagai titik awal (27 Des)**; detail warna
> boleh disesuaikan kemudian (PRD Q2).
> Semua rasio kontras dihitung dengan rumus WCAG 2.x, bukan perkiraan.

---

## 1. Arah Desain

**Angka di depan, sisanya diam.** Layar terasa seperti dashboard pribadi yang rapi: kontras tegas,
bidang warna solid, tipografi geometris, ruang kosong lega.

1. **Flat** (D-09): tanpa blur, glow, gradasi dekoratif, atau bayangan berat. Kedalaman dibuat dari
   beda warna permukaan & garis tipis.
2. **Satu sorotan per layar**: Beranda = saldo; Laporan = selisih bulan ini; Anggaran = sisa.
3. **Teks minim**: ikon + angka + label 1–2 kata. Tidak ada paragraf penjelasan di layar utama (§6).
4. **Tegas tapi tidak berisik**: aksen dipakai untuk aksi & sorotan saja; warna pemasukan/pengeluaran
   untuk tanda & grafik, bukan untuk mewarnai seluruh daftar.
5. **Milik user**: semua yang terlihat bisa diubah lewat token; preset hanya titik awal.
6. **Cepat terasa cepat**: transisi pendek (≤ 200 ms) dan hanya sebagai respons aksi.

**Hindari:** kartu identik bertumpuk, HURUF KAPITAL ber-tracking lebar di mana-mana, emoji sebagai
ikon *tampilan app* (menu, tombol — emoji boleh untuk data milik user, §7.1), ilustrasi besar di layar kerja,
animasi masuk di setiap bagian, teks abu-abu yang terlalu pudar.

---

## 2. Token Warna

### 2.1 Registri peran

Setiap peran = satu token yang bisa diubah user. Widget hanya memakai peran ini.
Kode: `ColorRole` di `lib/app/theme/color_role.dart`; nama enum = kunci JSON profil tema.

| Grup | Token | Dipakai untuk |
|---|---|---|
| Permukaan | `canvas`, `surface`, `surfaceAlt`, `surfaceRaised` | Latar layar, kartu/daftar, panel sekunder, sheet/dialog |
| Garis | `line`, `lineStrong` | Pemisah (dekoratif), border kontrol (≥ 3:1) |
| Teks | `textPrimary`, `textSecondary`, `textOnAccent` | Isi & judul, keterangan, teks di atas aksen |
| Aksen | `accent`, `accentSoft` | Tombol utama, ikon aktif, sorotan; latar chip/item terpilih |
| Uang | `income`, `expense`, `transfer`, `adjustment` | Tanda & ikon tipe transaksi, grafik |
| Status | `warning`, `danger`, `success` | Anggaran hampir habis, hapus/error, berhasil |
| Navigasi | `navBar`, `navActive`, `navInactive` | Navigasi bawah |
| Grafik | `chart1` … `chart12` | Seri/irisan grafik (1–6 utama); 12 warna = pilihan warna kantong/grup (D-42) |

Turunan dihitung otomatis (tidak perlu diatur user): versi *soft* (12% di atas `surface`) untuk
`income`/`expense`/`transfer`/`warning`/`danger`; `pressed` & `disabled` dari peran dasarnya.

### 2.2 Preset bawaan (titik awal disetujui 27 Des — PRD Q2)

Tema awal **mengikuti tema HP** (keputusan Fillian 27 Des): HP gelap → Midnight, HP terang → Daylight.

**Midnight** (gelap) — hitam kebiruan, aksen ungu elektrik:

| Token | Hex | Kontras |
|---|---|---|
| `canvas` / `surface` / `surfaceAlt` | `#0B0D12` / `#14171F` / `#1B1F2A` | — |
| `line` / `lineStrong` | `#262B38` / `#677086` | dekoratif / 3,62:1 di `surface` |
| `textPrimary` | `#F2F4F8` | 16,27:1 `surface` · 17,65:1 `canvas` |
| `textSecondary` | `#9AA3B2` | 7,04:1 `surface` · 6,47:1 `surfaceAlt` |
| `accent` | `#9D8CFF` | 6,51:1 `surface` |
| `textOnAccent` | `#0B0D12` | 7,06:1 di `accent` |
| `income` / `expense` / `transfer` / `warning` | `#3DDC97` / `#FF7A8C` / `#5CC8FF` / `#FFC857` | 10,14 / 7,18 / 9,52 / 11,65 :1 di `surface` |
| `surfaceRaised` | `#20242F` | `textPrimary` 14,08:1 · `textSecondary` 6,09:1 |
| `accentSoft` | `#2A2550` | `textPrimary` 12,9:1 · `accent` 5,16:1 |
| `adjustment` | `#B8C0CE` | 9,79:1 di `surface` |
| `danger` / `success` | = `expense` / `income` | — |
| `navBar` / `navActive` / `navInactive` | = `surface` / `accent` / `textSecondary` | — |
| `chart1`…`chart6` | `accent`, `transfer`, `income`, `warning`, `expense`, `#F0A6FF` | semua ≥ 6,5:1 di `surface` |
| `chart7`…`chart12` | `#7AA2FF` indigo, `#3DD6D0` toska, `#B5E05A` hijau muda, `#FF9F5A` oranye, `#FF8FC7` merah muda, `#D2A679` cokelat | semua ≥ 7:1 di `surface` |

**Daylight** (terang, default saat sistem terang):

| Token | Hex | Kontras |
|---|---|---|
| `canvas` / `surface` / `surfaceAlt` | `#F6F7FB` / `#FFFFFF` / `#EEF0F6` | — |
| `line` / `lineStrong` | `#E2E5EE` / `#82889A` | dekoratif / 3,54 `surface` · 3,30 `canvas` · 3,10 `surfaceAlt` :1 |
| `textPrimary` | `#0E1116` | 18,91:1 `surface` · 17,67:1 `canvas` |
| `textSecondary` | `#5B6272` | 6,11:1 `surface` · 5,37:1 `surfaceAlt` |
| `accent` | `#5B3FF0` | 6,15:1 `surface` |
| `textOnAccent` | `#FFFFFF` | 6,15:1 di `accent` |
| `income` / `expense` / `transfer` / `warning` | `#0F7A55` / `#C62E47` / `#0A6FA8` / `#8A5A00` | 5,34 / 5,41 / 5,45 / 5,93 :1 di `surface` |
| `surfaceRaised` | `#FFFFFF` (sheet/dialog dibedakan garis `line`) | sama dengan `surface` |
| `accentSoft` | `#ECE8FE` | `textPrimary` 15,8:1 · `accent` 5,14:1 |
| `adjustment` | `#4A5060` | 8,05:1 di `surface` |
| `danger` / `success` | = `expense` / `income` | — |
| `navBar` / `navActive` / `navInactive` | = `surface` / `accent` / `textSecondary` | — |
| `chart1`…`chart6` | `accent`, `transfer`, `income`, `warning`, `expense`, `#A23BB5` | semua ≥ 5,3:1 di `surface` |
| `chart7`…`chart12` | `#2F5BD3` indigo, `#0B7A78` toska, `#557A0B` hijau muda, `#B34A00` oranye, `#B8296E` merah muda, `#8A5A3A` cokelat | semua ≥ 5:1 di `surface` |

Catatan 27 Des: `lineStrong` Daylight digelapkan sedikit dari draf `#8A90A2` → `#82889A` karena draf hanya
2,80:1 di `surfaceAlt` (latar kolom input). Peran tambahan (`surfaceRaised`, `accentSoft`, `adjustment`,
status, navigasi, grafik) diturunkan dari palet draf; semuanya diuji otomatis.

**Warna kantong/grup** (keputusan Fillian 27 Des, D-42): "Tanpa warna" (bawaan) + 12 warna, urutan tampil
Ungu `chart1` · Indigo `chart7` · Biru langit `chart2` · Toska `chart8` · Hijau `chart3` · Hijau muda `chart9` ·
Kuning `chart4` · Oranye `chart10` · Merah `chart5` · Merah muda `chart11` · Lembayung `chart6` · Cokelat `chart12`.
Kotak penanda = warna 16% di atas `surfaceAlt`, ikon berwarna penuh (emoji tidak diwarnai). Diuji otomatis:
ikon ≥ 3:1 terhadap latar kotaknya di kedua preset.

**Katalog ikon penanda** (disetujui 27 Des, D-39): 63 ikon Phosphor dalam 8 bagian — Keuangan, Makan & belanja,
Transportasi, Rumah & tagihan, Keluarga & kesehatan, Hiburan & gaya hidup, Usaha, Lainnya (`CatalogIcon`). Pemilih
penanda = lembar bawah: kotak emoji (diketik dari keyboard HP, tepat 1 emoji) di atas, grid ikon 6 kolom per bagian
di bawah, "Hapus penanda" bila sudah terisi. Setiap ikon punya nama untuk pembaca layar.

**Form kantong & grup** (keputusan Fillian 27 Des): penanda dan kolom nama **sejajar, lebar 1:5** (penanda persegi,
ketuk untuk memilih); pilihan dengan banyak opsi (Jenis, "Masuk grup mana?") memakai **dropdown** supaya form tidak
memanjang; warna tetap 13 bulatan. Kartu **Total** di layar Kantong memakai kartu yang sama dengan kartu kantong
(bergaris tepi). Judul grup yang bisa diketuk diberi tanda › kecil.

### 2.3 Aturan

- **Preset bawaan wajib AA**: teks < 18sp ≥ 4,5:1; teks besar ≥ 3:1; kontrol ≥ 3:1. Catat rasio di tabel saat menambah preset.
  Daftar pasangan yang dicek ada di `contrastChecks` (`lib/app/theme/contrast.dart`) dan diuji di
  `test/app/theme/presets_contrast_test.dart` — preset yang gagal membuat test merah.
- **Tema buatan user tidak dipaksa** (D-28): editor menampilkan indikator keterbacaan per pasangan
  penting (teks utama, teks sekunder, teks di aksen) — tidak memblokir.
- Uang tidak hanya dibedakan warna: selalu ada tanda (`−Rp25.000`, `+Rp8.500.000`) atau ikon tipe.
- Nominal di daftar memakai `textPrimary`; warna tipe hanya di tanda/ikon. Ringkasan & grafik boleh berwarna penuh.
- **Pengecualian tab Transaksi** (keputusan Fillian 27 Des, 2d-2a-1): nominal ringkasan bulan, header tanggal & baris
  **tanpa tanda +/−, hanya warna** (`income` hijau, `expense` merah, `transfer`); pembeda selain warna = label kolom
  ringkasan, urutan tetap (masuk kiri, keluar kanan) dan penanda kategori/ikon tipe di baris; pembaca layar tetap
  membaca "Pemasukan …"/"Pengeluaran …". Selisih & penyesuaian tetap bertanda minus bila negatif.

---

## 3. Token Bentuk

| Token | Default | Rentang editor | Dipakai untuk |
|---|---|---|---|
| `radiusSm` | 8 | 0–16 | Chip, badge, input kecil |
| `radiusMd` | 14 | 0–24 | Tombol, input, item daftar terpisah |
| `radiusLg` | 22 | 0–32 | Kartu, sheet (sudut atas), dialog |
| `radiusXl` | 28 | 0–40 | Kartu sorotan (saldo) |
| `pill` | on | on/off | Tombol & segmented berbentuk pil (off = pakai `radiusMd`) |
| `borderWidth` | 1 | 0–2 | Garis kartu & kontrol (0 = kartu tanpa garis, dibedakan warna permukaan) |
| `shadowLevel` | 0 | 0–2 | Bayangan kartu (0 = flat sesuai D-09; 1–2 = bayangan tipis, satu lapis, tanpa blur besar) |
| `iconWeight` | regular | thin / light / regular / bold | Ketebalan garis ikon app (Phosphor); menu aktif memakai versi isi (*fill*) |

Satu kontrol "Kelengkungan" di editor menggeser keempat radius sekaligus secara proporsional;
mode lanjutan membuka nilai per token.

---

## 4. Token Tipografi

| Token | Default | Pilihan |
|---|---|---|
| `fontDisplay` (judul & angka) | **Space Grotesk** (dikonfirmasi 27 Des) | Font yang dibundel (`AppTypography.availableFonts`); nama lain di profil diabaikan |
| `fontBody` (isi) | **Plus Jakarta Sans** (dikonfirmasi 27 Des) | Set yang sama |
| `textScale` | 1,0 | 0,85–1,3 (dikalikan lagi dengan skala teks sistem) |

**Font dibundel (Tahap 2a-2, 27 Des):** hanya dua font ini dulu (keputusan Fillian, app tetap ringan; font lain
bisa ditambah kapan saja). Sumber `google/fonts` (OFL 1.1, tanpa *Reserved Font Name*), dijadikan bobot statis
dengan fontTools: Space Grotesk 500/600/700, Plus Jakarta Sans 400/500/600 (±0,5 MB total). Keduanya punya
fitur angka tabular (`tnum`) dan tanda minus `−` (U+2212). File OFL.txt ikut dibundel & tampil di daftar lisensi.

Peran ukuran (sebelum `textScale`):

| Peran | sp | Font · bobot |
|---|---|---|
| Angka sorotan | 40 | Display · Bold, angka tabular |
| Judul layar | 24 | Display · SemiBold |
| Judul bagian | 17 | Display · Medium |
| Isi / item daftar / input | 16 | Body · Regular–Medium |
| Nominal daftar | 16 | Display · Medium, angka tabular |
| Label & keterangan | 13 (minimum) | Body · Medium |

- Angka selalu **tabular** agar kolom nominal rata (font tanpa fitur ini tidak masuk daftar pilihan).
- **Kolom nominal**: titik pemisah ribuan muncul langsung saat mengetik (`2800000` → `2.800.000`, permintaan Fillian 27 Des) lewat `RupiahInputFormatter`; hanya angka, keyboard angka. Singkatan `rb`/`jt` lewat tombol cepat keypad (Tahap 2d).
- Format (keputusan Fillian 27 Des): **format Indonesia di kedua bahasa app** — `Rp25.000`, `+Rp8.500.000`, `−Rp25.000` (minus U+2212); ringkas `Rp25rb` · `Rp1,5jt` · `Rp2M` · `Rp1,2T` hanya di grafik & chip. Kode: `lib/core/money/money_format.dart` (masukan satuan terkecil, D-05).
- Sentence case di semua label.

---

## 5. Spasi & Ukuran (tidak dikustom)

Skala spasi tetap 4-8-12-16-24-32 dp agar tata letak stabil apa pun temanya. Target sentuh ≥ 48dp.
Tinggi tombol utama 52dp. Kepadatan tidak termasuk kustomisasi (tidak dipilih di konfirmasi 19 Des).

---

## 6. Aturan Teks Minim

| Lakukan | Jangan |
|---|---|
| Ikon + label 1–2 kata ("Transfer", "Anggaran") | Kalimat penjelasan di bawah setiap judul |
| Angka besar + satuan ("Sisa Rp350rb") | "Anggaran kamu untuk kategori ini masih tersisa sebesar…" |
| Empty state: ikon + 3–5 kata + satu tombol ("Belum ada transaksi" · [＋ Catat]) | Paragraf tutorial |
| Detail lewat ketuk/tahan (tooltip, sheet) | Menampilkan semua informasi sekaligus |
| Label aksesibilitas lengkap di `Semantics` | Mengorbankan pembaca layar demi tampilan minim |

Pesan error: apa yang salah + satu aksi ("Nominal kosong", "Gagal memulihkan · Coba lagi").

### 6.1 Istilah (keputusan Fillian 27 Des)

| Konsep | Tampilan app (id / en) | Di kode & database | Catatan |
|---|---|---|---|
| Tempat uang (tunai, rekening, e-wallet, kartu kredit) | **Kantong / Pocket** — "Kantong Utama", "Tambah kantong" | `wallet`, `wallets`, `Wallet` | Selaras nama & logo app. Dokumen lama yang menulis "dompet" = kantong. Jenis "E-wallet" tetap disebut E-wallet |
| Kumpulan kantong | **Grup / Group** — "Pribadi", "Usaha Sampingan" | `wallet_groups`, `WalletGroup` | |

---

## 7. Komponen (target)

Di `lib/core/widgets/`, semuanya membaca token (Tahap 2a dan seterusnya).

| Komponen | Catatan |
|---|---|
| `AppButton` ✅ 2a-5 | `primary` (`accent` + `textOnAccent`), `secondary` (`surfaceAlt`), `danger`, `ghost`; ikon opsional; `loading` |
| `AmountText` ✅ 2a-5 | Format rupiah + tanda + versi ringkas; `colored` hanya untuk ringkasan; `.highlight` 40sp; label aksesibilitas berbunyi nominal penuh ("Pengeluaran Rp25.000") |
| `AmountPad` | 2d-1i (mockup Fillian): `1 2 3 ÷ ⌫` · `4 5 6 × =` · `7 8 9 + ✓` · `[000] 0 − ✓` (✓ tinggi 2 baris) — tombol `surface` bergaris `lineStrong` radius `radiusMd`; `=` & ✓ `accentSoft` + garis aksen 1,5; tahan ⌫ = kosongkan; tinggi mengisi ruang 44–88dp |
| Form isian + area input | Form catat transaksi (2d-1e): satu baris kolom isian 64dp (hanya kolom aktif; geser vertikal + titik penanda) — kotak `surfaceAlt` radius `radiusMd` bergaris `line`, label kecil di dalam, aktif = latar `accentSoft` + garis aksen 1,5; area input di bawah (latar sama dengan halaman) berganti mengikuti kolom aktif; pilihan = kartu 4 kolom `surface` bergaris `line` radius `radiusLg` (terpilih `accentSoft` + garis aksen); segmen tipe = pil `surfaceAlt` dengan penanda bergeser berwarna tipe; tanggal = kartu hari berpita (biasa `accentSoft`/teks aksen, terpilih `accent`, akhir pekan `expense`, depan `surfaceAlt`) dengan judul "Pekan …" di tengah |
| `TxTile` | Ikon kategori (latar *soft*), judul (catatan/kategori), dompet · jam, nominal |
| `WalletChip` / `GroupChip` | Pemilih dompet & grup, warna dari token grup |
| `BudgetRing` / `BudgetBar` | Sisa anggaran; ≥ 80% `warning`, ≥ 100% `danger` + "Lewat Rp50rb" |
| `StatTile` ✅ 2a-5 | Angka berwarna + label 1 kata (pemasukan, pengeluaran, selisih), latar `surfaceAlt` |
| `SegmentedTabs` | Pilih tipe / periode |
| `AppSheet` | Bottom sheet untuk form & detail |
| `UndoSnack` | Hapus + Urungkan (pengganti dialog konfirmasi untuk aksi yang bisa dibatalkan) |
| `ConfirmDialog` | Hanya untuk aksi permanen (hapus dompet beserta transaksinya, restore yang menimpa data) |
| `EmptyState` ✅ 2a-5 | Ikon + 3–5 kata + satu tombol opsional |
| Ikon | **Phosphor** (MIT, dipilih Fillian 27 Des) lewat `AppIcon` + `TokenIcon` (`lib/app/theme/app_icons.dart`): nama = makna di app, ketebalan dari token `iconWeight`. Font ikon Phosphor dibundel sendiri di `assets/fonts/phosphor/` (tanpa paket pub). Widget tidak memakai `Icons…` langsung |

### 7.1 Penanda data milik user (keputusan Fillian 27 Des)

- Kategori, grup dompet, dompet, target tabungan, dan utang bisa diberi **emoji atau ikon** — contoh "🚗 Maintenance Mobil".
- **Emoji** diketik lewat keyboard HP (tanpa pemilih emoji di app → app tetap ringan). **Ikon** dipilih dari daftar Phosphor terkurasi di app.
- Tampilan emoji mengikuti sistem (Android & iPhone sedikit berbeda); di web, font emoji diunduh browser/Flutter saat pertama tampil.
- Penyimpanan & validasi: ARCHITECTURE D-39. Default kategori bawaan diberi emoji (daftar di Tahap 2c, PRD Q3).

---

## 7.2 Logo (disetujui Fillian 27 Des)

Uang kertas hijau yang berantakan + koin kuning masuk ke **kantong** ungu yang rapi (jahitan putus-putus) — keuangan
yang kacau jadi teratur. Latar `#0B0D12`, kantong `#9D8CFF`, uang `#3DDC97`/`#2FB97C`, koin `#FFC857`. Flat, tanpa gradasi.
Sumber: `assets/brand/logo.svg` (sudut membulat), `logo-full-bleed.svg` (iPhone), `logo-maskable.svg` (isi 80% untuk
ikon bulat Android). PNG di `web/icons/` + `web/favicon.png` dirender dari SVG ini (rsvg-convert); ubah SVG dulu, lalu render ulang.
Nama di bawah ikon: **Kantong Kita**.

## 8. Layout & Navigasi

| Elemen | Aturan |
|---|---|
| Navigasi bawah | **Beranda · Transaksi · [＋] · Laporan · Lainnya** — dikonfirmasi 27 Des. **Revisi 27 Des (setelah dicoba di HP, acuan gaya Bank Jago):** label **selalu tampil** di bawah ikon, 12sp (pengecualian dari minimum 13sp), mengecil bila tidak muat; menu aktif = ikon isi + warna `navActive`, **tanpa latar pil**; posisi ikon & label sama di semua menu. ＋ = lingkaran `accent` **60dp mengapung melewati garis atas** navigasi bawah (±30% menonjol di atas garis, revisi 27 Des), bukan halaman. Widget sendiri `AppNavBar` + `floatingActionButton` |
| Lainnya | **Kotak** 2 kolom untuk fitur keuangan (Kantong, Kategori, Anggaran, Berulang, Utang, Target) + **daftar** untuk Pengaturan & Tentang (dikonfirmasi 27 Des) |
| Tombol ＋ | Langsung ke halaman Catat transaksi (pengeluaran bawaan); tipe diganti lewat tab di atas (Tahap 2d-1) |
| Beranda | Saldo total (sorotan) → chip grup (geser) → anggaran bulan ini → jatuh tempo/berulang terdekat → transaksi terbaru |
| Transaksi | Daftar per tanggal (header: tanggal + total harian), filter di app bar, geser = hapus + Urungkan |
| Tarik untuk muat ulang | Di semua halaman menu (permintaan Fillian 27 Des) — `PullToRefresh` (`lib/core/widgets/`): indikator warna `accent`. Sekarang = muat ulang app (versi web terbaru terambil); halaman berdata nanti = ambil ulang data |
| Area aman | Selalu hormati inset (edge-to-edge Android 16, notch iPhone, gesture bar) |
| Layar besar & landscape | Target API 37 membuat tablet/foldable bebas memutar & mengubah ukuran jendela (D-29) → konten maks. 600dp di tengah, tidak ada layar yang rusak di landscape |
| Web/iPhone | Tata letak sama; banner pasang-ke-Home-Screen bila dibuka di tab Safari |

---

## 9. Grafik

- Library dipilih Tahap 5 (kandidat `fl_chart`); warna dari `chart1…6`, `income`, `expense`.
- Tanpa gradasi isi; garis 2dp; grid `line`; label sumbu 13sp `textSecondary`.
- Donat maks. 6 irisan + "Lainnya", selalu disertai daftar angka.
- Animasi ≤ 200 ms saat data berganti; mati bila "kurangi gerakan" aktif.

---

## 10. Aksesibilitas & Gerak

- Target sentuh ≥ 48dp, jarak ≥ 8dp.
- Ikon tanpa teks wajib `Semantics`/`tooltip` (teks minim di layar ≠ teks minim untuk pembaca layar).
- Ikut skala teks sistem; layout diuji di 130% dan 200%.
- Hormati "kurangi gerakan".
- Getar ringan saat simpan & hapus (Android).

---

## 11. Editor Tema (Tahap 6a)

- Pengaturan › Tampilan: pilih preset/profil → **Warna** (per grup token §2.1, roda/HEX) · **Bentuk** (§3) · **Font** (§4).
- Pratinjau langsung di layar contoh mini (Beranda + daftar) sebelum disimpan.
- Simpan sebagai profil; ekspor/impor file `.json` profil.
- Token yang dikunci Fillian (PRD Q1) tampil terkunci dengan ikon gembok.
- "Kembalikan bawaan" di editor + jalan darurat (D-28).
- Perubahan tema diterapkan sekali ke `ThemeData`/`ThemeExtension` (tidak ada perhitungan warna per frame).

---

## 12. Perbedaan dari SmartWMS V2

| SmartWMS V2 | Kantong Kita | Alasan |
|---|---|---|
| Netral hangat + kaca untuk bingkai | Flat futuristik, tanpa kaca | Arahan Fillian; performa di HP & web |
| Kustom warna dasar saja (D-37) | Kustom warna semua peran + bentuk + font | Permintaan Fillian |
| Sidebar + Topbar (desktop) | Navigasi bawah + tombol ＋ | Aplikasi HP |
| Body 14px, padat tabel | Body 16sp, teks minim | Layar kecil, dipakai satu tangan |
| Satu bahasa | id + en | Keputusan Fillian |
