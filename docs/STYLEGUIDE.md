# STYLEGUIDE — Kantong Kita

> Panduan tampilan & sistem token kustom. Flutter Material 3; semua nilai visual berasal dari
> **registri token** di `lib/app/theme/` (ARCHITECTURE D-08), tidak ada nilai hardcoded di widget.
> Dibuat: 19 Desember 2026 · Diterapkan Tahap 2a (token & preset), Tahap 6a (editor tema).
>
> Arahan Fillian: **futuristik, clean, premium, gaya Gen Z, teks seminim mungkin, flat tanpa efek,
> performa diutamakan; warna semua elemen, bentuk, dan font bisa dikustom user** (kecuali elemen yang
> nanti dikunci Fillian — PRD Q1). Preset di §2 adalah **draf** untuk direview (PRD Q2).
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
ikon, ilustrasi besar di layar kerja, animasi masuk di setiap bagian, teks abu-abu yang terlalu pudar.

---

## 2. Token Warna

### 2.1 Registri peran

Setiap peran = satu token yang bisa diubah user. Widget hanya memakai peran ini.

| Grup | Token | Dipakai untuk |
|---|---|---|
| Permukaan | `canvas`, `surface`, `surfaceAlt`, `surfaceRaised` | Latar layar, kartu/daftar, panel sekunder, sheet/dialog |
| Garis | `line`, `lineStrong` | Pemisah (dekoratif), border kontrol (≥ 3:1) |
| Teks | `textPrimary`, `textSecondary`, `textOnAccent` | Isi & judul, keterangan, teks di atas aksen |
| Aksen | `accent`, `accentSoft` | Tombol utama, ikon aktif, sorotan; latar chip/item terpilih |
| Uang | `income`, `expense`, `transfer`, `adjustment` | Tanda & ikon tipe transaksi, grafik |
| Status | `warning`, `danger`, `success` | Anggaran hampir habis, hapus/error, berhasil |
| Navigasi | `navBar`, `navActive`, `navInactive` | Navigasi bawah |
| Grafik | `chart1` … `chart6` | Seri/irisan grafik |

Turunan dihitung otomatis (tidak perlu diatur user): versi *soft* (12% di atas `surface`) untuk
`income`/`expense`/`transfer`/`warning`/`danger`; `pressed` & `disabled` dari peran dasarnya.

### 2.2 Preset bawaan (draf — PRD Q2)

**Midnight** (gelap, default saat sistem gelap) — hitam kebiruan, aksen ungu elektrik:

| Token | Hex | Kontras |
|---|---|---|
| `canvas` / `surface` / `surfaceAlt` | `#0B0D12` / `#14171F` / `#1B1F2A` | — |
| `line` / `lineStrong` | `#262B38` / `#677086` | dekoratif / 3,62:1 di `surface` |
| `textPrimary` | `#F2F4F8` | 16,27:1 `surface` · 17,65:1 `canvas` |
| `textSecondary` | `#9AA3B2` | 7,04:1 `surface` · 6,47:1 `surfaceAlt` |
| `accent` | `#9D8CFF` | 6,51:1 `surface` |
| `textOnAccent` | `#0B0D12` | 7,06:1 di `accent` |
| `income` / `expense` / `transfer` / `warning` | `#3DDC97` / `#FF7A8C` / `#5CC8FF` / `#FFC857` | 10,14 / 7,18 / 9,52 / 11,65 :1 di `surface` |

**Daylight** (terang, default saat sistem terang):

| Token | Hex | Kontras |
|---|---|---|
| `canvas` / `surface` / `surfaceAlt` | `#F6F7FB` / `#FFFFFF` / `#EEF0F6` | — |
| `line` / `lineStrong` | `#E2E5EE` / `#8A90A2` | dekoratif / 3,19:1 di `surface` |
| `textPrimary` | `#0E1116` | 18,91:1 `surface` · 17,67:1 `canvas` |
| `textSecondary` | `#5B6272` | 6,11:1 `surface` · 5,37:1 `surfaceAlt` |
| `accent` | `#5B3FF0` | 6,15:1 `surface` |
| `textOnAccent` | `#FFFFFF` | 6,15:1 di `accent` |
| `income` / `expense` / `transfer` / `warning` | `#0F7A55` / `#C62E47` / `#0A6FA8` / `#8A5A00` | 5,34 / 5,41 / 5,45 / 5,93 :1 di `surface` |

### 2.3 Aturan

- **Preset bawaan wajib AA**: teks < 18sp ≥ 4,5:1; teks besar ≥ 3:1; kontrol ≥ 3:1. Catat rasio di tabel saat menambah preset.
- **Tema buatan user tidak dipaksa** (D-28): editor menampilkan indikator keterbacaan per pasangan
  penting (teks utama, teks sekunder, teks di aksen) — tidak memblokir.
- Uang tidak hanya dibedakan warna: selalu ada tanda (`−Rp25.000`, `+Rp8.500.000`) atau ikon tipe.
- Nominal di daftar memakai `textPrimary`; warna tipe hanya di tanda/ikon. Ringkasan & grafik boleh berwarna penuh.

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

Satu kontrol "Kelengkungan" di editor menggeser keempat radius sekaligus secara proporsional;
mode lanjutan membuka nilai per token.

---

## 4. Token Tipografi

| Token | Default | Pilihan |
|---|---|---|
| `fontDisplay` (judul & angka) | **Space Grotesk** | 3–4 font variable berlisensi terbuka yang dibundel (D-10), dipilih & dicek lisensi + dukungan angka tabular di Tahap 2a |
| `fontBody` (isi) | **Plus Jakarta Sans** | Set yang sama |
| `textScale` | 1,0 | 0,85–1,3 (dikalikan lagi dengan skala teks sistem) |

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
- Format: `Rp25.000` (id) / `IDR 25,000` atau `Rp25,000` sesuai locale (en) — ditetapkan di Tahap 2a; versi ringkas `25rb` / `1,5jt` (id) dan `25K` / `1.5M` (en) hanya di grafik & chip.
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

---

## 7. Komponen (target)

Di `lib/core/widgets/`, semuanya membaca token (Tahap 2a dan seterusnya).

| Komponen | Catatan |
|---|---|
| `AppButton` | `primary` (`accent` + `textOnAccent`), `secondary` (`surfaceAlt`), `danger`, `ghost`; ikon opsional |
| `AmountText` | Format `Money` + tanda + versi ringkas; label aksesibilitas berbunyi nominal penuh |
| `AmountPad` | Keypad nominal + tombol cepat `000`, `rb`, `jt` (id) / `K`, `M` (en) |
| `TxTile` | Ikon kategori (latar *soft*), judul (catatan/kategori), dompet · jam, nominal |
| `WalletChip` / `GroupChip` | Pemilih dompet & grup, warna dari token grup |
| `BudgetRing` / `BudgetBar` | Sisa anggaran; ≥ 80% `warning`, ≥ 100% `danger` + "Lewat Rp50rb" |
| `StatTile` | Angka + label 1 kata (pemasukan, pengeluaran, selisih) |
| `SegmentedTabs` | Pilih tipe / periode |
| `AppSheet` | Bottom sheet untuk form & detail |
| `UndoSnack` | Hapus + Urungkan (pengganti dialog konfirmasi untuk aksi yang bisa dibatalkan) |
| `ConfirmDialog` | Hanya untuk aksi permanen (hapus dompet beserta transaksinya, restore yang menimpa data) |
| `EmptyState` | Ikon + 3–5 kata + satu tombol |
| Ikon | Satu set ikon garis konsisten (dipilih Tahap 2a), ikut warna token |

---

## 8. Layout & Navigasi

| Elemen | Aturan |
|---|---|
| Navigasi bawah | **Beranda · Transaksi · [＋] · Laporan · Lainnya** (Lainnya: Anggaran, Berulang, Utang, Target, Pengaturan) |
| Tombol ＋ | Langsung ke `AmountPad` (pengeluaran default); tipe diganti dengan `SegmentedTabs` di atas |
| Beranda | Saldo total (sorotan) → chip grup (geser) → anggaran bulan ini → jatuh tempo/berulang terdekat → transaksi terbaru |
| Transaksi | Daftar per tanggal (header: tanggal + total harian), filter di app bar, geser = hapus + Urungkan |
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
