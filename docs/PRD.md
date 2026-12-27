# PRD — Kantong Kita

> Product Requirements Document. Dibuat: 19 Desember 2026 · Pemilik: Fillian ·
> Status: **v1.1 — arah produk dikonfirmasi Fillian (19 Des 2026); revisi 26 Des: Fase 1 online (Flutter Web di Vercel + Supabase)**; pertanyaan sisa di §10.
>
> Dokumen terkait: [`ARCHITECTURE.md`](./ARCHITECTURE.md) (keputusan teknis & skema),
> [`ROADMAP.md`](./ROADMAP.md) (tahapan kerja), [`STYLEGUIDE.md`](./STYLEGUIDE.md) (tampilan & kustomisasi),
> [`STORE-COMPLIANCE.md`](./STORE-COMPLIANCE.md) (syarat store), [`chat-rule.md`](./chat-rule.md) (pola kerja),
> [`project_context.md`](./project_context.md) (state saat ini).

---

## 1. Latar Belakang

Uang pribadi dan uang usaha sering bercampur di rekening & e-wallet yang sama atau tersebar di
banyak sumber, sehingga saldo total, arus kas, dan "uangku ke mana" tidak pernah jelas. Aplikasi
pencatatan yang ada cenderung ramai teks, memisahkan pribadi/usaha jadi dua mode yang repot, atau
mewajibkan akun & internet.

**Kantong Kita** adalah satu aplikasi untuk pribadi **dan** usaha: semua sumber uang dicatat di satu
tempat, dikelompokkan bebas (mis. "Pribadi", "Toko"), dengan tampilan futuristik yang bersih, teks
minim, bisa dikustom sesuai selera, cepat, dan jalan tanpa internet maupun akun.

## 2. Tujuan

| # | Tujuan | Ukuran keberhasilan |
|---|---|---|
| G1 | **Mencatat secepat mungkin** | Transaksi tersimpan ≤ 3 ketukan setelah nominal diketik |
| G2 | **Semua sumber uang terlihat** | Saldo per dompet, per grup, dan total di Beranda |
| G3 | **Pribadi & usaha terpisah tanpa pindah mode** | Laporan & anggaran bisa per grup dompet atau gabungan |
| G4 | **Tampilan milik user** | Warna semua elemen, bentuk, dan font bisa diubah; tersimpan sebagai profil tema |
| G5 | **Cepat** | 60 fps di daftar 10.000 transaksi; cold start Android < 2 dtk (diukur, D-27) |
| G6 | **Data aman & tidak hilang** | DB Android terenkripsi; backup/restore file teruji round-trip |
| G7 | **Siap terbit kapan saja** | Semua butir STORE-COMPLIANCE §1–§3 terpenuhi saat build rilis |

## 3. Non-Goals (v1 tidak mengerjakan)

- **Mode offline** (database di perangkat + sinkron) → Fase 2, PRD D1. Fase 1 wajib internet.
- **App Android native (APK)** → Fase 2, PRD D10. Fase 1 Android memakai versi web.
- **Asisten AI** dalam bentuk apa pun → PRD D2.
- **App iOS native / App Store** → iPhone memakai versi web dulu (ARCHITECTURE D-01, D-26).
- Sinkron otomatis dengan bank/e-wallet; membaca SMS/notifikasi bank.
- Investasi, trading, kripto, produk pinjaman, pembayaran.
- Konversi kurs otomatis.
- Efek visual berat (blur, glow) — keputusan desain flat (D-09).

## 4. Pengguna & Lingkungan

**Pengguna v1:** Fillian sendiri (Android + iPhone), satu akun. Dibangun agar siap dipakai
publik: individu yang punya beberapa sumber uang, termasuk pelaku usaha kecil yang mencampur
keuangan pribadi & usaha.

| Komponen | Nilai |
|---|---|
| Android | **Fase 1:** versi web di Chrome (pasang ke layar utama) · Fase 2: app native (APK; AAB saat ke Play) |
| iPhone | Versi web di Vercel, dipasang ke Home Screen |
| Data | Supabase (cloud), satu akun untuk semua HP (ARCHITECTURE D-30) |
| Koneksi | **Fase 1: wajib internet** · Fase 2: offline |
| Bahasa | Indonesia + Inggris |
| Mata uang dasar | IDR (struktur siap mata uang lain — Q4) |
| Development | PC Windows, tanpa Mac |

## 5. Scope v1

### A. Pencatatan & Uang

| ID | Requirement |
|---|---|
| A0 | **Login** email + password; sesi tersimpan (tidak perlu login ulang tiap buka); keluar (D-32) |
| A1 | **Onboarding singkat** (27 Des): satu layar — dompet pertama (nama, jenis Tunai/Bank/E-wallet, saldo awal) masuk grup Pribadi, bisa dilewati; grup & kategori bawaan selalu dibuat. Bahasa ikut HP (ganti di Pengaturan); mata uang v1 IDR |
| A2 | **Grup dompet** buatan user (nama, emoji/ikon, warna, urutan); dompet boleh tanpa grup |
| A3 | **Dompet/rekening**: cash, bank, e-wallet, kartu kredit, lainnya; saldo awal; arsip; urutan; **ikut dijumlah ke total atau tidak** (diarsipkan → default tidak) |
| A4 | **Kategori** pemasukan/pengeluaran, 1 tingkat sub-kategori, **emoji atau ikon** & warna (mis. "🚗 Maintenance Mobil"); set bawaan id/en (Q3) |
| A5 | **Transaksi**: pemasukan, pengeluaran, transfer antar-dompet/antar-grup (+ biaya admin), penyesuaian saldo; catatan & tag; ubah; hapus dengan Urungkan |
| A6 | **Daftar transaksi** per tanggal + total harian; filter grup/dompet/kategori/tipe/rentang; cari teks |
| A7 | **Anggaran bulanan** per kategori atau total, bisa dibatasi ke satu grup; peringatan 80% & 100%; rollover opsional |
| A8 | **Transaksi berulang** (harian/mingguan/bulanan/tahunan): otomatis dicatat atau diingatkan dulu |
| A9 | **Utang-piutang** (catatan pribadi antar-orang): pihak, jumlah, jatuh tempo, pelunasan sebagian |
| A10 | **Target tabungan** terhubung ke dompet; progres & perkiraan tanggal tercapai |
| A11 | **Laporan**: arus kas bulanan, per kategori, tren 6–12 bulan, saldo bersih; semua bisa per grup atau gabungan |
| A12 | **Ekspor** CSV (transaksi) & PDF (laporan bulanan) |

### B. Tampilan & Personalisasi

| ID | Requirement |
|---|---|
| B1 | **Tema kustom**: warna semua peran token, bentuk (radius, garis, bayangan), font & skala teks (STYLEGUIDE §2–§5) |
| B2 | **Preset bawaan** minimal 2 (gelap & terang) yang lolos kontras AA; ikut tema sistem atau dipilih manual |
| B3 | **Profil tema**: simpan beberapa, ganti cepat, ekspor/impor sebagai file |
| B4 | Indikator keterbacaan di editor + "Kembalikan tema bawaan" yang selalu bisa dijangkau (D-28) |
| B5 | Elemen tertentu dikunci sesuai keputusan Fillian (Q1) |
| B6 | Teks seminim mungkin: ikon + angka + label pendek; tanpa paragraf penjelasan di layar utama |

### C. Data, Keamanan & Platform

| ID | Requirement |
|---|---|
| C1 | **Fase 1 online** dengan akun; data sama di semua HP yang login. Offline penuh = Fase 2 (D1) |
| C2 | **Backup & restore** file JSON berversi + ekspor CSV; pengingat backup mingguan (free plan Supabase tanpa backup otomatis — D-12, D-36) |
| C3 | **Kunci aplikasi** PIN (Fase 1, web) + biometrik (Fase 2, Android native) (D-18) |
| C4 | Data terlindungi RLS per user di server (D-33); DB Android terenkripsi saat Fase 2 (D-03) |
| C5 | **Web/PWA untuk Android & iPhone**: bisa dipasang ke layar utama/Home Screen, panduan pemasangan |
| C6 | Pengingat di dalam app (berulang, jatuh tempo, anggaran); notifikasi HP di Fase 2 (D-11) |
| C7 | Dua bahasa id/en, bisa diganti di Pengaturan (D-17) |
| C8 | Izin perangkat: **tidak ada** di Fase 1 (web). Tanpa kamera, lokasi, kontak, SMS |
| C9 | **Hapus akun & semua data** dari dalam app (+ halaman web saat rilis publik) — STORE-COMPLIANCE §5 |

### D. Kandidat Pengembangan (BELUM DIKONFIRMASI)

Tidak dikerjakan sebelum Fillian memilih. Item baru ditambahkan di sini.

| ID | Kandidat | Catatan |
|---|---|---|
| D1 | **Offline + sinkron** (database di perangkat, Fase 2) | ARCHITECTURE §6; akun & server sudah ada sejak Fase 1 |
| D2 | **Asisten AI**: input bahasa alami, kategori otomatis, tanya-jawab data, insight | Rancangan awal (sebelum konfirmasi) disimpan di journal 19 Des; memunculkan syarat persetujuan AI App Store |
| D3 | **App iOS native** di App Store | ARCHITECTURE D-26 |
| D4 | Input cepat berbasis aturan tanpa AI ("makan 25rb gopay") | Bisa offline & gratis |
| D5 | Scan struk / **foto nota** (OCR di HP atau AI vision di server) | Butuh izin kamera. Fillian 27 Des: disebut **fitur unggulan** (masalah utama app sejenis: user malas input manual), tapi **ditunda** — perlu kajian arsitektur & mesin (OCR di HP baru bisa di APK; AI vision lewat Edge Function bisa di web tapi berbayar per foto & mengirim foto ke pihak ketiga). Hasil scan selalu membuka form terisi untuk dicek |
| D6 | Buku bersama keluarga/tim | Butuh D1 |
| D7 | Widget Home Screen Android | Saldo / tambah cepat |
| D8 | Impor CSV dari aplikasi lain / e-statement bank | Format tiap sumber berbeda |
| D9 | Tata letak Beranda bisa diatur user | Tidak dipilih di konfirmasi 19 Des; kandidat |
| D10 | **App Android native (APK)** | Fase 2; butuh Android SDK (lokal atau di CI) |
| D11 | Login Google / Sign in with Apple | Memicu syarat Apple 4.8 bila ada login pihak ketiga |

## 6. Kebutuhan Non-Fungsional

Target diukur saat uji, bukan hasil yang sudah terbukti.

**Prinsip performance first** (permintaan Fillian 27 Des): setiap keputusan arsitektur & fitur ditimbang dari
dampaknya ke kecepatan dan berat app. Hitungan berat dikerjakan database (view/RPC), bukan app; permintaan data
seperlunya dan dijalankan bersamaan; dependensi baru hanya bila manfaatnya jelas; aset di-tree-shake; daftar panjang
dibangun malas (*lazy*). Versi web yang bisa dibuka offline (service worker) ditunda sampai sesudah Fase 2.

| Aspek | Target |
|---|---|
| Kinerja | 60 fps scroll 10.000 transaksi; simpan transaksi < 500 ms (online, Fase 1); web termuat < 4 dtk pertama kali di 4G, < 1,5 dtk berikutnya (cache) — diukur di Chrome Android & Safari iPhone |
| Ukuran | APK per ABI < 25 MB; bundel web seringan mungkin (renderer & aset diukur Tahap 1b) |
| Offline | Fase 1: tidak (pesan jelas saat tanpa sinyal, input tidak hilang diam-diam). Fase 2: semua fitur offline |
| Keamanan | RLS teruji di semua tabel; tidak ada secret di repo/app; PIN di-hash; pendaftaran publik dimatikan (D-32, D-33, D-37) |
| Aksesibilitas | Preset bawaan kontras AA; target sentuh ≥ 48dp; ikut ukuran teks sistem; label aksesibilitas walau teks di layar minim |
| Maintainability | Lint ketat; unit test logika uang/jadwal/backup; migrasi SQL terversi + uji RLS; dokumentasi sesuai `chat-rule.md` |

## 7. Definition of Done — v1.0

- [ ] Semua fitur §5.A–C jalan di HP Android (Chrome) **dan** iPhone (Safari, Home Screen)
- [ ] Transaksi yang dicatat di satu HP muncul di HP lain setelah dimuat ulang
- [ ] Skrip uji RLS lolos (user lain tidak bisa membaca/mengubah data)
- [ ] Ekspor backup → restore ke akun uji menghasilkan data identik
- [ ] Unit test uang, saldo, anggaran, jadwal berulang, utang, backup lolos
- [ ] Target performa §6 terukur di kedua HP
- [ ] Preset bawaan lolos audit kontras di kedua tema
- [ ] Semua butir STORE-COMPLIANCE §1–§3 berstatus ✅ (siap terbit walau belum diunggah)

## 8. Risiko & Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Tanpa internet tidak bisa mencatat (Fase 1) | Transaksi terlupa | Pesan jelas; Fase 2 offline (D1) |
| Supabase free di-pause / tanpa backup otomatis | App tidak bisa dipakai / data hilang | Pemakaian harian, ekspor backup mingguan, `supabase db dump` opsional (D-36) |
| RLS salah konfigurasi | Data terbuka untuk publik | RLS di semua tabel + skrip uji per tabel (D-33) |
| Flutter Web lebih berat/lambat di Safari | Pengalaman iPhone kurang mulus | Flat tanpa blur (D-09); ukur renderer & ukuran bundel di Tahap 1b; app native iOS = D3 |
| Kustomisasi penuh membuat UI tidak terbaca | User bingung/terkunci | Preset AA, indikator keterbacaan, reset darurat (D-28) |
| Kustomisasi penuh menurunkan performa | Lambat | Token dibaca dari `ThemeExtension`, tema baru diterapkan sekali (D-27) |
| Aturan store berubah sebelum rilis | Build ditolak | STORE-COMPLIANCE dicek ulang sebelum rilis; Flutter di-upgrade berkala |
| Scope creep | v1 tidak selesai | Kandidat §5.D baru setelah DoD §7 |

## 9. Milestone

Rincian & status: [`ROADMAP.md`](./ROADMAP.md).

| Milestone | Isi |
|---|---|
| M0 | Keputusan arah produk ✅ + repo & dokumen |
| M1 | Fondasi: proyek Flutter, CI, deploy web ke Vercel, Supabase + skema + RLS, login, sistem token tema |
| M2 | Pencatatan: grup dompet, dompet, kategori, transaksi |
| M3 | Fitur keuangan: anggaran, berulang, utang-piutang, target |
| M4 | Laporan & ekspor, backup/restore |
| M5 | Editor tema, kunci aplikasi, kebijakan privasi, poles performa |
| M6 | Rilis v1 web produksi (Fase 1 selesai) |
| M6b | Fase 2: offline + sinkron, APK Android |
| M7 | Store (terpisah, keputusan Fillian) |

## 10. Asumsi & Pertanyaan Terbuka

| # | Hal | Status / default |
|---|---|---|
| Q1 | **Elemen desain yang dikunci** (tidak bisa dikustom user) | Menunggu Fillian — "desain tertentu yang akan saya tetapkan nanti" |
| Q2 | **Arah visual & preset bawaan** ("Midnight" gelap & "Daylight" terang di STYLEGUIDE §2) | 27 Des: draf disetujui sebagai titik awal ("nanti aku sesuaikan"); tema awal ikut HP; font & navigasi bawah dikonfirmasi. Review akhir di kedua HP setelah 2a-2 |
| Q3 | Daftar kategori bawaan | 27 Des: **disetujui** — 16 pengeluaran (🍜 Makan & Minum … 🧩 Lainnya, termasuk 📦 Stok Barang & 🧾 Operasional Usaha) + 6 pemasukan (💰 Gaji, 🏪 Penjualan, …); daftar di `default_catalog.dart` |
| Q4 | Mata uang selain IDR di v1 | Default: IDR saja; skema siap multi-mata uang |
| Q5 | **Versi minimum** yang didukung (Android `minSdk`, iOS deployment target) + model & versi OS HP uji | Target sudah dipastikan terbaru: Android 17 (API 37), iOS 27 SDK (D-29, 20 Des 2026). Minimum menunggu Fillian |
| Q6 | Kapan masuk store (akun Play US$25 sekali, Apple US$99/tahun) | Ditunda — "publish belakangan" |
| Q7 | Laporan crash (mis. Sentry/Crashlytics) | Default v1: **tanpa** |
| Q8 | Hosting kebijakan privasi | Default: halaman statis di project Vercel yang sama |
| Q9 | Model bisnis bila publik | Ditunda; tidak memengaruhi v1 |
| Q10 | Paket Supabase bila dipakai orang lain / publik | Free untuk fase pribadi; dinilai ulang sebelum publik (D-36) |

### Keputusan yang sudah dijawab (19 Des 2026)

| Topik | Jawaban Fillian |
|---|---|
| Pengguna | Pribadi + usaha dalam satu app, tanpa mode; terpisah lewat sumber uang (grup dompet bebas) |
| AI | Tanpa AI dulu |
| Data & akun | 19 Des: offline + sinkron nanti, v1 lokal per HP. **Diubah 25–26 Des:** Fase 1 online — Flutter Web di Vercel (Android & iPhone) + Supabase dengan login email; offline & APK menyusul (alasan: setup Android Studio memberatkan) |
| Ikon & penanda | 27 Des: ikon app **Phosphor**; kategori, grup dompet, dompet, target & utang boleh **emoji (dari keyboard HP) atau ikon**; font hanya Space Grotesk + Plus Jakarta Sans dulu |
| Bahasa | 27 Des: bahasa awal ikut HP (Inggris → Inggris, lainnya → Indonesia); pilihan disimpan per HP; pemilih bahasa hanya di Pengaturan |
| Navigasi | 27 Des: label menu bawah awalnya hanya menu aktif → **direvisi setelah dicoba di HP: label selalu tampil, gaya Bank Jago, tanpa latar pil**; Lainnya = kotak (fitur keuangan) + daftar (Pengaturan, Tentang); ＋ membuka sheet "Segera hadir" sampai Tahap 2d |
| Format uang | 27 Des: format Indonesia di kedua bahasa (`Rp25.000`); ringkas `Rp25rb` / `Rp1,5jt` di grafik & chip |
| Total saldo | 27 Des: tiap dompet bisa diatur **ikut dijumlah ke total atau tidak**; dompet diarsipkan otomatis tidak ikut (bisa dinyalakan lagi) |
| Onboarding & grup | 27 Des: Dompet & Kategori di Lainnya; login pertama → onboarding singkat (dompet pertama, bisa dilewati); grup bawaan Pribadi + Usaha Sampingan |
| Istilah | 27 Des: tempat uang disebut **Kantong** (en: **Pocket**), kumpulannya **Grup** — selaras nama & logo. Kode/database tetap `wallet` (STYLEGUIDE §6.1) |
| Layar Kantong | 27 Des: daftar per grup + total grup; form halaman penuh (nama, jenis, grup, saldo awal, emoji/ikon, warna, ikut dijumlah); arsip di bagian "Diarsipkan" terlipat |
| Form Kantong | 27 Des: katalog 63 ikon (8 bagian) disetujui; pemilih penanda = lembar bawah (emoji di atas, ikon di bawah); warna 12 + "Tanpa warna" (bawaan); tombol tambah ＋ di pojok kanan atas; hapus hanya bila belum ada transaksi, selain itu Arsipkan |
| Isian form kantong | 27 Des: kartu kredit diisi "Tagihan awal" (tersimpan minus); grup ditanya "Masuk grup mana?" tanpa pilihan otomatis, ada "Tanpa grup", wajib dijawab; Arsipkan & Hapus di bawah form, terpisah dari Simpan |
| Revisi form & daftar | 27 Des (uji HP): kartu Total bergaris tepi seperti kartu kantong; penanda + nama sejajar 1:5; Jenis & grup jadi dropdown |
| Kelola grup | 27 Des: dibuka dari judul grup **dan** layar Kelola grup; urutan tahan & geser; hapus grup → kantong ke Tanpa grup; isian penanda + nama + warna |
| Kategori | 27 Des (revisi 2c-4b, referensi): daftar kategori utama dengan 🗑 hapus · ✏️ ubah · ≡ geser urutan; ketuk = halaman sub-kategori (✏️ ubah induk, ＋ sub baru) — form hanya lewat ✏️. Sebelumnya: tab Pengeluaran / Pemasukan; sub-kategori menjorok di bawah induk; isian penanda + nama + "Sub dari" + warna; hapus selalu boleh (transaksi lama tetap memakai kategorinya) |
| Catat transaksi | 27 Des (2d-1e + 2d-1g): tanggal & tipe tetap di atas, satu baris kolom isian aktif + area input; **jam transaksi** (bawaan = saat form dibuka, bisa diubah, menentukan urutan dalam sehari). Riwayat 2d-1d: baris tanggal mingguan SEN…MIN di paling atas (geser = pekan lalu, tanggal depan tidak bisa), lalu Keluar/Masuk/Transfer dan kolom isian (Nominal, Kategori, Tag nonaktif, Kantong, Catatan) + area input di bawah yang mengikuti kolom aktif; keypad hanya untuk nominal (tombol `>` seperti Tab, ✓ = Simpan); kategori & kantong berupa kartu, cukup diketuk; kategori induk bersub → wajib pilih sub; Catatan → tombol Simpan lebar / tombol kirim keyboard; kantong wajib dipilih (tanpa bawaan); sesudah Simpan tutup. **Penyesuaian saldo pindah ke halaman per kantong** (statistik kantong + edit saldo berkategori otomatis "Penyesuaian saldo"; tetap pilihan dihitung / hanya catatan) |
| Fitur v1 | Anggaran, berulang, utang-piutang, target tabungan (+ catat & laporan) |
| Perangkat | Android + iPhone, keduanya lewat web di Vercel pada Fase 1 |
| Tampilan | Futuristik, clean, premium, gaya Gen Z, teks minim; kustom warna semua elemen + bentuk + font; flat tanpa efek; performa diutamakan |
| Tujuan | Pakai sendiri dulu, tapi siap terbit kapan saja |
| Nama / ID | Kantong Kita · `id.kantongkita.app` |
| Target OS (20 Des) | Terbaru: Android 17 (API 37); iOS 27 SDK untuk app iOS native nanti |
| Repo | Publik |
| Bahasa | Indonesia + Inggris |
