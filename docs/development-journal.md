# Development Journal — Kantong Kita

> **Append-only.** Entry baru ditambahkan di akhir; entry lama tidak diedit (`chat-rule.md` §8).

---

## 2026-12-19 — Tahap 0 & 1a: arah produk + dokumen perancangan

**Kronologi.**
1. Diskusi awal: Expo/React Native vs Flutter → Fillian memilih **Flutter**. Rilis di dua store dinilai
   ribet → **"bikin sistem dulu, publish belakangan"**, tapi app disiapkan memenuhi syarat store.
   Distribusi APK langsung & versi web dibahas.
2. Claude sempat menulis paket dokumen lengkap (nama kerja "Kantong") **dari asumsinya sendiri**:
   Supabase + sinkron, asisten AI sebagai pembeda, mode tanpa akun, gaya hangat ala SmartWMS.
   Fillian mengoreksi: arah produk, desain, dan arsitektur belum dikonfirmasi. Paket itu **tidak
   di-push**; dijadikan pelajaran di `chat-rule.md` §3 (keputusan produk & desain ditanyakan dulu).
3. Konfirmasi lewat 4 putaran pertanyaan (jawaban lengkap di PRD §10). Inti:
   - Satu app untuk pribadi + usaha tanpa mode; pemisahan lewat **grup dompet bebas**
   - **Tanpa AI** dulu; **tanpa sinkron/akun** dulu (lokal per HP + backup file)
   - Fitur v1: catat, laporan, anggaran, berulang, utang-piutang, target tabungan
   - Android native + **iPhone lewat web di Vercel**
   - Tampilan **futuristik, clean, premium, Gen Z, teks minim, flat tanpa efek**; kustom **warna semua
     elemen + bentuk + font**; performa diutamakan
   - Pakai sendiri dulu, siap terbit kapan saja; nama **Kantong Kita**, ID `id.kantongkita.app`;
     repo publik; bahasa id + en
4. Dokumen ditulis ulang dari jawaban tersebut.

**Keputusan teknis utama (ARCHITECTURE).** v1 tanpa backend (D-02); drift dengan SQLCipher di Android
dan WASM di web (D-03); skema siap-sinkron sejak awal (D-04); uang integer (D-05); grup dompet (D-06);
registri token tema yang bisa dikustom penuh (D-08); flat (D-09); adapter kemampuan platform (D-11);
backup JSON berversi (D-12); ketahanan data web di iPhone (D-13); nilai turunan dihitung (D-15).

**Fakta yang dicek ke sumber (19 Des 2026).** Play: target API 36 sejak 31 Agu 2026, closed test
12 tester × 14 hari untuk akun personal baru, 16 KB page size, edge-to-edge wajib di API 36,
verifikasi developer Android di Indonesia sejak 30 Sep 2026. Apple: Xcode 26 / iOS 26 SDK sejak
28 Apr 2026, 5.1.2(i) AI pihak ketiga (untuk nanti), US$99/tahun. Safari: penyimpanan situs bisa
dihapus setelah 7 hari pemakaian Safari tanpa interaksi; web app di Home Screen punya penghitung &
wadah penyimpanan sendiri.

**Rancangan awal yang disimpan sebagai referensi kandidat** (tidak berlaku v1): sinkron
local-first LWW ke Supabase dengan RLS per buku; asisten dengan parser lokal + AI lewat Edge
Function yang hanya memanggil tool SQL (AI tidak menghitung angka) + layar persetujuan AI.
Ringkasannya di ARCHITECTURE §6 (sinkron) dan PRD D1/D2.

**Menunggu.** Push dokumen (Tahap 1a). Berikutnya Tahap 1b. Pertanyaan terbuka: PRD Q1, Q2 (Tahap 2a), Q5.

---

## 2026-12-20 — Target OS terbaru

Fillian meminta target Android & iOS versi terbaru. Dicek ke sumber resmi: versi terbaru adalah
**Android 17 (API 37, rilis 16 Jun 2026)** — bukan Android 16 — dan **iOS 27 / Xcode 27 (rilis 14 Sep 2026)**;
Apple mewajibkan iOS 27 SDK mulai April 2027. Dicatat sebagai **D-29**: target/SDK selalu terbaru,
sedangkan versi minimum (`minSdk`, iOS deployment target) diputuskan terpisah (PRD Q5).
Konsekuensi target API 37: tata letak wajib adaptif di layar besar (STORE-COMPLIANCE P3b).
Dokumen belum di-push (Fillian sedang di HP).

---

## 2026-12-20 — Tahap 1a selesai

Repo `github.com/iyunn/kantong-kita` dibuat di `D:\BABAYAGA\HMM\project\kantong-kita`; dokumen ter-push
(commit `d7f0a41`). Catatan setup Git di MSYS2:
- Identitas Git belum ada di MSYS2 (home terpisah dari Git for Windows) → `git config --global user.name/email`.
- Push pertama 403 "denied to ayamsmartdev": Git Credential Manager memakai login akun lain yang tersimpan.
  Solusi: remote `https://iyunn@github.com/iyunn/kantong-kita.git` (dicatat di chat-rule §2).
- Judul commit menyatu dengan bullets karena template tanpa baris kosong → di-amend; template chat-rule diperbaiki.
- Push pertama ternyata memuat dokumen sebelum update D-29 → disusulkan lewat commit update ini.

---

## 2026-12-21 s.d. 26 — Tahap 1b-1 di PC + revisi Fase 1 online

**1b-1 di PC Fillian.** Flutter 3.50.3 terpasang; `flutter create --org id.kantongkita --project-name
kantong_kita --platforms android,ios,web .` berhasil (README tidak tertimpa). Zip 1b-1 sempat tidak
ter-extract karena belum terunduh (dikirim ulang). `flutter analyze` memberi info: `package:flutter/material.dart`
**deprecated** sejak Flutter 3.50 → diganti paket `material_ui` (`flutter pub add material_ui` +
`dart fix --apply --code=migrate_design_widgets`). HP Android tidak terdeteksi karena Android SDK
belum ada; instalasi Android Studio dinilai Fillian terlalu lama.

**Revisi arah (25–26 Des).** Fillian mengusulkan Vercel + Supabase dulu, migrasi ke perangkat
belakangan. Dibandingkan 4 opsi (Flutter Web + Supabase; lokal + sinkron; Firebase; Next.js PWA) →
dipilih **Flutter Web + Supabase dengan login email** sebagai Fase 1, berkembang ke offline + sinkron
(Fase 2) memakai Supabase yang sama. Dicatat sebagai ARCHITECTURE D-30–D-37 (D-02 diganti, D-03
ditunda). Supabase Free (dicek 25 Des): 500 MB per project, 2 project aktif, pause setelah ~1 minggu
aktivitas rendah, tanpa backup otomatis → satu project + ekspor backup rutin (D-31, D-36).
STORE-COMPLIANCE: syarat hapus akun & data di server kini berlaku saat terbit (Tahap 5).
ROADMAP disusun ulang (1b-2 Vercel, 1c Supabase, 1d login, ..., 8a offline, 8b APK).
Aturan kerja baru: langkah lapangan diberikan **satu per satu** (chat-rule §3).

---

## 2026-12-26 — Tahap 1b-1 selesai

`flutter analyze` bersih setelah migrasi `material_ui`, tes lolos. Push: `2db8f2d` (proyek + dokumen Fase 1)
dan `e096464` (`.gitignore`: aturan `env/*` kecuali `env/example.json` — sempat terlewat karena blok
rahasia sudah ada lebih dulu). Dicek lewat clone: hanya `env/example.json` yang ter-track dari `env/`.
CI GitHub Actions **hijau** (dikonfirmasi Fillian; status Actions tidak bisa dibaca dari sesi Claude).
Folder proyek kini tersambung ke sesi Claude (baca/tulis file; perintah tetap dijalankan Fillian).

---

## 2026-12-27 — Tahap 1b-2 selesai

`flutter build web --release` berhasil (hasil dicek Claude langsung dari `build/web`: index.html,
manifest.json, vercel.json ada; `main.dart.js` ±1,8 MB). Deploy pertama gagal "No existing credentials"
→ Vercel CLI 69 butuh `npx vercel login` terpisah. Setup project: tidak dihubungkan ke repo Git
(server Vercel tidak punya Flutter) dan tanpa kustom setting (static). App terbuka dari ikon layar
utama di Android & iPhone; menurut Fillian muatnya cepat.
Aturan kerja: output terminal tidak perlu dikirim bila berhasil (chat-rule §4).

---

## 2026-12-27 — Tahap 1c selesai

Project Supabase `kantong-kita` (Singapore, PostgreSQL 17) dibuat Fillian. Diputuskan tetap **Supabase Auth**
(batas yang ketat hanya email bawaan: 2/jam & hanya ke anggota tim → SMTP sendiri sebelum ada pengguna lain,
STORE-COMPLIANCE X5; auth pihak ketiga ditolak karena mengubah `user_id` jadi teks & RLS).
Supabase CLI ternyata **v3**: `config.jsonc`, dan `db push` default ke database lokal Docker → wajib `--remote`
(dicatat di chat-rule/ROADMAP/ARCHITECTURE). `supabase link` tanpa argumen dipakai untuk memilih project.
Migrasi `20261227000100_core.sql` + `20261227000200_rls.sql` diuji dulu di PostgreSQL 16 di workspace Claude
dengan tiruan `auth` (termasuk validasi kategori), lalu di-push. Skrip `rls_core.sql` (13 skenario) **lulus** di SQL Editor.

---

## 2026-12-27 — Tahap 1d: login (Android ✅, iPhone menyusul)

Versi dicek dari repo sumber: `supabase_flutter` 2.18.6 (`Supabase.initialize` memakai **`publishableKey`**;
`anonKey` deprecated), `flutter_riverpod` 3.5.0. Paket Supabase mengekspor kelas `AuthUser` → model domain
dinamai **`AppUser`** agar tidak bentrok. Struktur `features/auth` mengikuti D-34 (UI → provider → repository).
Akun dibuat lewat dashboard (auto confirm) — app tanpa layar daftar (D-32 diperbarui). Pendaftaran publik
dimatikan; dibuktikan dengan `curl` ke `/auth/v1/signup` → ditolak. `env/prod.json` dibuat Claude (URL),
key ditempel Fillian; format dicek tanpa menampilkan key. `flutter analyze` & `flutter test` lolos di PC
(Flutter tidak tersedia di workspace Claude). Login diuji di Chrome PC (salah password, masuk, tetap masuk
setelah reload) dan di Android lewat Vercel. **iPhone belum diuji** (Fillian: besok).

---

## 2026-12-27 — Tahap 2a dimulai: 2a-1 token & preset

Sebelum menulis kode, preset draf ditampilkan sebagai pratinjau Beranda lalu dikonfirmasi Fillian:
preset Midnight/Daylight dipakai sebagai titik awal ("nanti aku sesuaikan"), tema awal **ikut tema HP**,
font Space Grotesk + Plus Jakarta Sans, navigasi bawah Beranda · Transaksi · ＋ · Laporan · Lainnya.
Tahap 2a dipecah jadi 2a-1…2a-5 (setiap sub-tahap STOP) sesuai aturan tahap kecil.
2a-1: model token D-38 (`ColorRole` enum, `AppTokens` sebagai `ThemeExtension`, JSON toleran) +
`buildThemeData`. API `material_ui` 1.14.0 (`AppBarThemeData`, `InputDecorationThemeData`, `CardThemeData`, dst.)
dicek dari repo sumber `flutter/packages` karena Flutter tidak bisa dijalankan di workspace Claude.
Peran tambahan diturunkan dari palet draf; semua pasangan kontras dihitung ulang — `lineStrong` Daylight
`#8A90A2` hanya 2,80:1 di latar input → diganti `#82889A` (≥ 3,1:1 di semua permukaan).
`flutter analyze` + `flutter test` lolos di PC; deploy ke Vercel, di Android layar masuk tampil Midnight/Daylight
sesuai mode HP dan ikut berganti saat mode HP diubah. **2a-1 selesai.**

---

## 2026-12-27 — Tahap 2a-2: font & ikon

Empat set ikon ditampilkan (Lucide, Phosphor, Tabler, Material Symbols); Fillian memilih **Phosphor** dan
menambahkan kebutuhan baru: penanda **emoji** untuk data user ("🚗 Maintenance Mobil"). Dikonfirmasi: kategori
boleh emoji **atau** ikon; grup dompet, dompet, target & utang juga; emoji diketik dari keyboard HP (tanpa
pemilih di app). Aturan STYLEGUIDE "hindari emoji sebagai ikon" dipersempit ke tampilan app saja. Font tambahan
ditunda (hanya Space Grotesk + Plus Jakarta Sans). Dicek dari sumber: `phosphor_flutter` 2.1.0 (MIT, hanya
bergantung `flutter`, kelas ikon `@staticIconProvider` → tree-shake jalan; rilis terakhir Mei 2024 — dicatat sebagai
risiko kecil). Font google/fonts hanya tersedia variable → dibuat bobot statis dengan fontTools; OFL tanpa RFN,
fitur `tnum` & U+2212 ada di keduanya. PlusJakartaSans Bold tidak dibundel (tidak dipakai tema) untuk menghemat ±94 KB.
**Koreksi (01:16):** `flutter analyze` lolos, tapi `flutter test` gagal kompilasi: `phosphor_flutter` 2.1.0 meng-*extend*
`IconData`, yang di Flutter 3.50 sudah `final class` + `@RecordUse`. Analyzer tidak memeriksa kode paket, jadi baru
ketahuan saat kompilasi; pengecekan sumber paket sebelumnya melewatkan perubahan ini. Solusi: paket dihapus, lima font
ikon Phosphor (MIT, dari repo yang sama) dibundel di `assets/fonts/phosphor/`, `AppIcon` memakai `IconData` `const`
sendiri; kode glyph setiap ikon dicek ke cmap font-nya. LICENSE Phosphor ikut didaftarkan.
Setelah perbaikan: analyze + test lolos; deploy, di Android judul tampil Space Grotesk, teks isi Plus Jakarta Sans,
ikon mata Phosphor berganti saat ditekan. **2a-2 selesai.** Fillian minta logo app bertema "kantong" (dikerjakan sebelum 2a-3).

---

## 2026-12-27 — Logo app

Tiga konsep (jahitan, koin, huruf K) → Fillian memilih koin dengan revisi: koin kuning + uang kertas hijau berantakan
ikut masuk kantong ("keuangan kacau-balau lalu jadi teratur rapi masuk kantong"). Dicek terbaca sampai 32 px.
SVG sumber di `assets/brand/`; PNG web dirender dengan rsvg-convert (maskable: isi diperkecil 80% agar aman di
masker bulat; apple-touch-icon tanpa transparansi). Ditemukan `web/index.html` masih bawaan template: judul &
nama ikon iPhone `kantong_kita` → "Kantong Kita".

---

## 2026-12-27 — Tahap 2a-3: bahasa id/en

Rancangan D-17 ("ikut bahasa sistem") ternyata asumsi Claude, sedangkan `user_settings.locale` di database default `id`
tanpa opsi "ikut HP" → ditanyakan. Keputusan Fillian: ikut HP (Inggris → Inggris, lainnya → Indonesia), simpan
**per HP**, pemilih hanya di Pengaturan. Dicek dari sumber Flutter: gen-l10n tidak lagi memakai paket sintetis
(file ke `lib/l10n/`, ikut di-commit, `format: true` agar cocok dengan cek format CI) dan mengenali `material_ui`;
delegasi lokal Material diambil dari `material_ui` (`GlobalMaterialLocalizations.delegates`), bukan
`flutter_localizations`, agar tipe `MaterialLocalizations` cocok. `shared_preferences` 2.5.6 (`SharedPreferencesAsync`;
di web memakai LocalStorage). Widget test kini memaksa bahasa Indonesia karena mesin uji berbahasa Inggris.
`flutter analyze` + `flutter test` lolos; deploy, di Android (bahasa Indonesia) layar masuk tetap berbahasa Indonesia. **2a-3 selesai.**

---

## 2026-12-27 — Tahap 2a-4a: router & menu bawah

Pratinjau tiga gaya label menu bawah + dua bentuk layar Lainnya → Fillian memilih label hanya menu aktif, Lainnya
kotak + daftar, ＋ membuka sheet "Segera hadir". 2a-4 dipecah jadi 2a-4a (router, menu bawah) dan 2a-4b
(Lainnya, Pengaturan, Tentang) agar tahap tetap kecil. Dicek dari sumber `flutter/packages`: go_router 18
sudah bermigrasi ke `material_ui` (changelog 18.0.0), jadi tidak ada campuran `flutter/material`.
Tombol ＋ dibuat sebagai destinasi `NavigationBar` yang membuka sheet tanpa berpindah halaman (tetap
aksesibel & ikut tema). Guard login dipisah jadi fungsi murni `authRedirect` agar bisa diuji tanpa widget.
**Revisi setelah dicoba di HP (01:53):** `NavigationBar` Material dengan label hanya di menu aktif terlihat aneh:
label "Transactions" terpotong dua baris, ikon menu aktif terdorong ke atas, latar pil mengganggu. Fillian
meminta gaya Bank Jago (label selalu tampil, ukuran proporsional) → navigasi bawah dibuat sendiri (`AppNavBar`):
label 12sp selalu tampil & mengecil bila tidak muat, menu aktif hanya berubah warna + ikon isi.
Catatan: screenshot menunjukkan app berbahasa Inggris di Chrome HP — kemungkinan bahasa utama Chrome HP Inggris
(Flutter web membaca bahasa browser, bukan bahasa sistem); pilihan bahasa manual menyusul di 2a-4b.
**Perbaikan (01:57):** test "masuk → keluar" gagal: tombol ＋ dibungkus `Center` tanpa `heightFactor`, sehingga
`AppNavBar` mengambil tinggi maksimal dan menutupi halaman. Diperbaiki (`heightFactor: 1`) + test tinggi navigasi < 100.
Setelah perbaikan: analyze + test lolos; deploy, di Android label menu bawah tampil semua, menu aktif ungu tanpa pil,
ikon tidak mepet, menu tidak menutupi halaman. Build release: font ikon Phosphor di-tree-shake 99,5% (±2,5 MB → ±12 KB). **2a-4a selesai.**
**Revisi tombol ＋ (02:06):** Fillian minta ＋ lebih besar dan menonjol melewati garis (contoh gambar) → 60dp sebagai
`floatingActionButton` dengan posisi `centerDocked` diturunkan 20% ukurannya (±30% menonjol). Slot tengah `AppNavBar` dikosongkan.
**Tarik untuk muat ulang (02:09):** app dari ikon layar utama berjalan tanpa bilah browser, jadi gestur muat ulang
Chrome tidak ada → `PullToRefresh` sendiri di semua halaman menu; di web memanggil `location.reload()` lewat
`dart:js_interop` (impor bersyarat, kosong di VM/test). Sesi Supabase & bahasa tersimpan di browser, jadi tetap.

---

## 2026-12-27 — Tahap 2a-4b: Lainnya, Pengaturan, Tentang

Mengikuti keputusan sebelumnya (kotak + daftar). Fitur keuangan jadi sub-halaman `/more/<fitur>` di cabang
Lainnya, jadi menu bawah tetap tampil dan tombol kembali otomatis. Pilihan bahasa memakai `ListTile` + centang
(tidak memakai `RadioListTile` agar tidak bergantung API radio yang sedang berubah). Keluar pindah dari Beranda
sementara ke Pengaturan › Akun. Versi lewat `package_info_plus` 10.2.2 (di web membaca `version.json` hasil build;
versi baru berubah bila `pubspec.yaml` dinaikkan, D-22). Tombol kembali/tutup bawaan diganti ikon Phosphor lewat
`actionIconTheme`. Lisensi dibuka dengan `showLicensePage` → STORE-COMPLIANCE X4 lengkap setelah diuji.
`flutter analyze` + `flutter test` lolos; deploy, di Android kotak fitur, ganti bahasa dari Pengaturan, Lisensi, dan Keluar jalan. **2a-4b selesai.**

---

## 2026-12-27 — Tahap 2a-5: komponen dasar & format rupiah

Format uang ditanyakan dulu (masih terbuka di STYLEGUIDE §4) → Fillian: format Indonesia di kedua bahasa (`Rp25.000`),
ringkas selalu `Rp25rb`/`Rp1,5jt`. Formatter ditulis sendiri tanpa `intl` (aturan tetap, tidak ikut locale).
Saat mengecek dokumen ditemukan formatter versi pertama menganggap 1 = Rp1, padahal **D-05** menyimpan IDR dalam
satuan terkecil berekspoen 2 (Rp25.000 = 2500000) → diperbaiki sebelum diserahkan (`minorToRupiah`, test ×100).
Komponen: `AppButton`, `AmountText`, `StatTile`, `EmptyState`; langsung dipakai di tombol Masuk dan halaman "Segera hadir".
`flutter analyze` + `flutter test` lolos. **2a-5 selesai.** Tahap 2a tinggal review preset di iPhone (bersama uji login 1d).

---

## 2026-12-27 — Tahap 2b dimulai: 2b-1 Money & waktu

2b dipecah tiga (Money & waktu · saldo di database · repository). 2b-1 murni Dart tanpa keputusan baru: v1 hanya IDR
(PRD Q4) tapi `Currency` siap ditambah. `parseRupiahInput` memakai aritmetika bilangan bulat (tanpa `double`), batas
Rp10 triliun agar satuan terkecil tetap di bawah batas aman bilangan bulat JavaScript (Flutter Web). `CalendarDate`
menghitung di UTC agar pergantian jam musim panas tidak menggeser tanggal.
`flutter analyze` + `flutter test` lolos. **2b-1 selesai.**

---

## 2026-12-27 — Tahap 2b-2: saldo di database

Tiga view `security_invoker` (dompet, grup, total). Diuji di PostgreSQL 16 workspace Claude dengan tiruan `auth`:
`balances.sql` lulus, `rls_core.sql` tetap lulus, tidak ada baris tertinggal setelah ROLLBACK. Uji negatif: rumus biaya
transfer sengaja dirusak → test berhenti di "GAGAL 1" (test benar-benar mendeteksi kesalahan). Keputusan Claude yang
perlu Fillian ketahui (D-40): dompet diarsipkan tidak ikut total grup & total, saldonya tetap terlihat di dompet itu.Migrasi `…000300` di-push. Fillian meminta tiap dompet bisa diatur ikut dijumlah atau tidak (arsip → default tidak)
→ migrasi `…000400`. Rancangan pertama ("pilihan eksplisit user menang bila dikirim bersamaan") tidak bisa dibedakan
di database dari "tidak memilih" bila nilainya sama → disederhanakan: setiap perubahan arsip mereset ke bawaan,
sesudahnya bebas diubah. Diuji ulang di database bersih: `rls_core.sql` & `balances.sql` lulus.
Migrasi `…000400` di-push; `balances.sql` **lulus di Supabase SQL Editor**. **2b-2 selesai.**

---

## 2026-12-27 — Tahap 2b-3: repository

Versi API dicek dari sumber `supabase-flutter` pada tag `supabase_flutter-v2.18.6` (postgrest 2.9.2), bukan cabang
`main` yang sudah berganti ke postgrest 3.0-dev dengan bentuk error berbeda. Catatan: di postgrest 2.9.2
`order()` default **descending** → semua query memakai `ascending: true`; error jaringan tidak dibungkus
(`ClientException`/`TimeoutException` mentah) → paket `http` jadi dependensi langsung untuk mengenalinya.
Arsip & "ikut dijumlah" dikirim sebagai update terpisah agar cocok dengan trigger D-40. Hapus grup = dompet dipindah
ke "tanpa grup" lalu grup di-soft delete (dua langkah, aman diulang).
`flutter analyze` + `flutter test` lolos. **2b-3 selesai — Tahap 2b selesai.**

---

## 2026-12-27 — Tahap 2c dimulai: 2c-1 data bawaan

Draf kategori bawaan ditampilkan → disetujui Fillian (PRD Q3 selesai). Keputusan lain: Dompet & Kategori di Lainnya,
onboarding singkat, grup bawaan "Pribadi" + "Usaha Sampingan". 2c dipecah empat. Data bawaan dibuat lewat RPC
`seed_defaults` (D-41) agar atomik & sekali jalan. Diuji di PostgreSQL workspace: `onboarding.sql` (7 skenario,
termasuk kegagalan di tengah tidak menyisakan data) lulus; `rls_core.sql` & `balances.sql` tetap lulus.
`flutter analyze` + `flutter test` lolos; migrasi `…000500` di-push; `onboarding.sql` **lulus di Supabase**. **2c-1 selesai.**

---

## 2026-12-27 — Tahap 2c-2: onboarding

Layar mengikuti keputusan 2c; tambahan Claude (disampaikan ke Fillian): pilihan jenis Tunai/Bank/E-wallet karena dompet
wajib punya jenis. Guard router kini dua tingkat (login → onboarding). Urutan aksi: `seed_defaults` dulu, lalu dompet
di grup bawaan pertama; status onboarding baru di-refresh setelah semuanya berhasil, sehingga kegagalan di tengah
bisa diulang (seed tidak dobel). Test widget memakai repository palsu di memori.
**Istilah (03:21):** Fillian mempertanyakan "dompet" — istilah itu asumsi Claude dari rancangan awal, tidak pernah ditanyakan, dan tidak selaras dengan nama/logo. Diputuskan: UI **Kantong / Pocket**, kumpulan **Grup**; kode & database tetap `wallet` (tanpa migrasi). Teks onboarding diganti ("Kantong Utama").
**Kolom nominal (03:27):** setelah mencoba onboarding di HP, Fillian minta titik pemisah ribuan langsung saat mengetik → `RupiahInputFormatter` (hanya angka, kursor tetap di digit yang sama, backspace di titik menghapus digit di kirinya, maks. 14 digit). Dipakai di saldo awal onboarding; nanti di semua kolom nominal.
analyze + test lolos; deploy, di Android titik ribuan muncul saat mengetik & onboarding selesai di akun asli Fillian. **2c-2 selesai.**

---

## 2026-12-27 — Tahap 2c-3a: daftar Kantong

Pratinjau dua bentuk daftar → Fillian memilih per grup, form halaman penuh, isian lengkap (emoji/ikon, warna, ikut
dijumlah), arsip terlipat. 2c-3 dipecah 3a–3c. Kotak Kantong & Kategori ditambah di depan menu Lainnya. Ditemukan di
test: baris paling bawah yang diketuk di tengah bisa tertutup tombol ＋ yang mengapung → layar berisi daftar diberi
ruang bawah 96dp, dan test mengetuk teks baris. Ikon baru: `category` (tag), `group` (stack).
analyze + test lolos; deploy, di Android kantong hasil onboarding tampil di grup Pribadi. **2c-3a selesai.**

---

## 2026-12-27 — Tahap 2c-3b-1: palet, katalog, pemilih + bug kilasan onboarding

**Bug dari Fillian:** saat app dibuka ulang, layar onboarding muncul sekilas. Sebab: `onboardingStatusProvider`
bergantung pada status login; selama login belum terbaca nilainya `false`, lalu saat login terbaca provider dimuat
ulang dan Riverpod menyimpan nilai lama (`isLoading` + `hasValue` + `false`). Guard hanya menganggap "dimuat" bila
belum ada nilai, jadi nilai lama dipakai → pindah ke onboarding, lalu ke Beranda begitu server menjawab. Hal yang
sama bisa terjadi saat token login diperbarui. Perbaikan: selama dimuat ulang, router tetap di tempat; test
regresi memakai `ProviderContainer` sungguhan untuk membentuk keadaan "dimuat ulang".

**Keputusan:** katalog 63 ikon disetujui; warna 12 + tanpa warna (pratinjau di dua tema, kontras ≥ 4,2:1 di latar
kotak); ＋ di pojok kanan atas; hapus hanya bila belum ada transaksi. 2c-3b dipecah 3b-1 (fondasi) & 3b-2 (form).
analyze + test lolos, deploy; kilasan onboarding hilang. **2c-3b-1 selesai.** Catatan PWA: app web sudah bisa dipasang ke layar utama (manifest, `standalone`, ikon), tapi tanpa service worker — loader service worker Flutter sudah dihapus — jadi tidak bisa dibuka tanpa internet; offline direncanakan di Fase 2 (drift + APK).
Fillian 27 Des: offline versi web nanti saja; fokus membangun dengan prinsip **performance first** (dicatat di PRD §6).

---

## 2026-12-27 — Tahap 2c-3b-2: form kantong

Fillian di HP (laptop mati): kode disiapkan dulu, kirim + analyze/test + deploy + push digabung satu langkah saat
laptop menyala. Keputusan: tagihan awal kartu kredit (minus), grup wajib ditanya tanpa pilihan otomatis (ada Tanpa
grup), Arsipkan/Hapus di bawah form. Hapus kantong bertransaksi dijaga dua lapis: cek di app (tawarkan arsip) +
trigger database (D-43), diuji di PostgreSQL lokal bersama tes lama (saldo, onboarding, RLS) — semua lulus. Form
dipasang di atas shell (bukan di cabang Lainnya) supaya tombol ＋ transaksi & bilah navigasi tidak menutupi Simpan.
analyze + 220 test lolos, `db push` 000600, deploy & push (`be26481`). Dua putaran perbaikan sebelum lolos: (1) dua
info lint `use_null_aware_elements` → `'key': ?value` / `?section.group`; (2) dialog hapus dibuka di dalam status
"memproses" sehingga spinner Simpan berputar di belakang dialog (test `pumpAndSettle` habis waktu) → status hanya
selama permintaan ke server; test pemilih penanda kini menyeret seperti jari + test baru "lembar ≤ 85% & bisa
digulir". Fillian menguji di HP: **2c-3b-2 selesai**.

---

## 2026-12-27 — Tahap 2c-3b-3 (revisi tampilan) + 2c-3c (kelola grup)

Dari uji HP Fillian: kartu Total diberi garis tepi seperti kartu kantong; penanda + nama sejajar 1:5; Jenis & grup jadi
dropdown. Kelola grup: pintu masuk dua-duanya, tahan & geser, hapus → Tanpa grup, penanda + nama + warna. Hapus grup
yang dulu dua permintaan terpisah dijadikan satu RPC atomik; urutan disimpan satu permintaan (D-44). `onReorder`
sudah usang di material_ui → `onReorderItem` (indeks sudah disesuaikan). `DropdownButtonFormField.value` usang →
`initialValue`.
`db push` 000700, analyze + test lolos, deploy & push. Uji HP Fillian: total per grup tidak rata kanan — sebab
`Flexible` (nama) + `Spacer` membagi sisa ruang sama rata, jadi nominal bergeser mengikuti panjang nama. Perbaikan:
nama + › dibungkus `Expanded`, nominal menempel kanan; test membandingkan tepi kanan nominal tiga grup.
**2c-3 selesai.**
Fillian: masih belum rata. Posisi di screenshot sama persis dengan build lama → HP masih memakai versi lama (tarik
untuk muat ulang hanya memuat ulang data, bukan kode app; perlu tutup & buka ulang). Sekalian: padding kanan judul
grup 24 = padding kanan ListTile M3, jadi total grup sejajar dengan saldo kantong; test ikut memeriksanya.
Fillian: setelah app ditutup & dibuka ulang, versi baru tampil — total grup sudah sejajar. **2c-3 selesai.**

---

## 2026-12-27 — Tahap 2c-4: Kategori

Keputusan: tab Pengeluaran | Pemasukan, sub-kategori menjorok, isian penanda + nama + Sub dari + warna, hapus
selalu boleh. Dua hal kuputuskan sendiri dan kucatat sebagai bacaan Claude: hapus induk → sub naik jadi kategori
utama; arsip induk ikut mengarsipkan sub (sub keluar arsip → induk ikut keluar). Ditemukan saat menulis migrasi:
`validate_category` lama ikut menghitung sub-kategori yang sudah dihapus (induk bisa terkunci selamanya) dan
mengizinkan memilih induk yang sudah dihapus → diperbaiki. Hapus & arsip jadi RPC satu transaksi (D-45). Kategori
bawaan: nama yang tidak diubah tetap memakai `system_key` (ikut bahasa app).
`db push` 000800, analyze + test lolos, deploy & push (`11ab9bc`); Fillian menguji di HP. **2c-4 selesai** — Tahap 2c lengkap di Android; kriteria "kedua HP" menunggu uji iPhone (bareng 1d & review preset 2a).

---

## 2026-12-27 — Tahap 2d-1: Catat transaksi

2d dipecah 4. Keputusan form (lihat ROADMAP 2d-1). Fillian memilih kantong **wajib dipilih tanpa bawaan**; supaya
target ≤ 3 ketukan sesudah nominal tetap tercapai, kantong berupa chip (sekali ketuk): nominal → kantong → kategori →
Simpan. Penyesuaian: Fillian menambah pilihan "dihitung ke saldo / hanya catatan" → kolom `affects_balance` + view
saldo (D-46). Sheet "Segera hadir" dari ＋ dibuang (`add_sheet.dart` dihapus). Repository transaksi baru berisi
`createTransaction` saja; daftar/ubah/hapus menyusul 2d-2.
`db push` 000900, analyze + test lolos, deploy & push (`d353ea4`). Fillian menguji di HP.

---

## 2026-12-27 — Tahap 2d-1b: revisi form & keypad dari mockup Fillian

Fillian mengirim mockup form (kotak Kantong ikon, panel Kategori | Sub Kategori dengan ✏️, Catatan) & keypad dengan
kalkulator. Tanggapan Claude: tinggi layar paling kritis (±340dp tersisa di HP 800dp) → panel kategori mengisi sisa
ruang & bergulir sendiri, halaman tidak bergulir (hindari gulir di dalam gulir); 6 kolom kantong memotong nama →
Fillian memilih 5 terlihat + geser ke samping tanpa scroll bar; tanggal diusulkan jadi chip di samping Catatan.
Keypad: ＋ = selesai input, rb/jt dibuang. Foto nota: Fillian menyebutnya fitur unggulan tetapi menundanya (perlu
kajian arsitektur & mesin) — dicatat di PRD D5 bersama pertimbangannya.

Lanjutan: test 2d-1b gagal 9 — satu sebab (✏️ mendorong `/more/categories`, rute di dalam shell, dari halaman tingkat
atas → shell dibangun dua kali, assertion kunci halaman ganda; 8 lainnya gagal berantai). Perbaikan: rute tingkat
atas `/categories`. Lolos, deploy & push (`2077288`). Untuk output test yang panjang, Fillian menyimpannya ke
`build/test-output.txt` dan Claude membacanya langsung lewat folder tersambung.

## 2026-12-27 — Tahap 2d-1c: kolom isian atas + area input bawah

Fillian: tampilan 2d-1b terlalu sempit; mengirim 3 mockup — kolom isian (KELUAR/MASUK/TRANSFER, tanggal + ikon,
Nominal, Kategori | Tag, Kantong, Catatan) dan area input bawah yang berganti (panel kategori; grid kantong 4 kolom),
tombol ">" = Tab, jadi Simpan/OK bila selesai; keypad kalkulator hanya saat mengisi nominal. Jawaban: penyesuaian
saldo nanti di halaman per kantong (statistik + edit saldo, kategori otomatis "Penyesuaian saldo"); Tag tampil
nonaktif; otomatis pindah kolom sesudah memilih; transfer Dari | Ke berdampingan. Pilihan Claude (Fillian:
"terserah bagusnya"): tombol akhir = ikon ✓ dengan label aksesibilitas "Simpan" (sama dengan istilah di seluruh
app); ">" melompat ke kolom wajib berikutnya yang belum diisi, bila habis kembali ke yang pertama + pesannya.
Biaya admin memakai keypad yang sama (bukan keyboard HP). Jenis transaksi `adjustment` tetap ada di domain &
database (D-46) — hanya pintu masuknya yang pindah.

Hasil: lolos, deploy & push (`fdce6c6`); Fillian: "sudah bisa".

## 2026-12-27 — Tahap 2d-1d: poles form catat

Masukan Fillian (8 poin, 2 lampiran layar + referensi): area input jangan beda warna; ruang kosong di tengah → keypad
dibesarkan sampai di bawah Catatan; ">" dihapus di Kategori, Kantong, Catatan (aneh ikut naik bersama keyboard);
kategori jadi kartu seperti kantong, induk bersub → kartu sub + tombol kembali; tanggal pindah ke atas berupa baris
mingguan SEN…MIN dengan Sabtu & Minggu merah (referensi); tampilan dipoles "kekinian"; halaman Kategori meniru
referensi daftar (ketuk = daftar sub dulu, ✏️ baru ubah) → dipisah jadi 2c-4b. Jawaban: Catatan = tombol kirim
keyboard atau tombol "Simpan" memanjang di bawah (dibuat keduanya); sub **wajib** dipilih; tanggal digeser tanpa
scroll bar, tanggal depan tidak bisa diinput; baris kategori 2c-4b: 🗑 hapus, ✏️, ≡ geser. Tafsiran Claude: geser =
per pekan, mundur tanpa batas (ikon kalender tetap untuk lompat jauh); pindah otomatis ke Catatan tidak membuka
keyboard (tombol Simpan langsung terlihat).

Hasil: lolos, deploy & push (`02061a0`).

## 2026-12-27 — Tahap 2d-1e: satu baris kolom isian + area input besar

Masukan Fillian (6 poin + referensi tanggal): tanggal disamakan gayanya dengan referensi; baris operator kalkulator
terpotong (perlu digulir) & tombol keypad kurang terlihat → garis tepi; kartu kategori/sub tidak rapi (isi tidak di
tengah — penyebab: `Stack` meratakan isi ke kiri atas), › dihapus, beri garis tepi, teks dikecilkan; solusi ruang:
area input naik sampai tepat di bawah satu kolom isian aktif, kolom isian jadi bisa digulir (tanggal & tipe tetap);
kolom Catatan aneh (kotak lonjong — penyebab: `InputDecoration.collapsed` masih memakai `enabledBorder` & latar dari
tema) dan tertutup keyboard. Tafsiran Claude: baris kolom = PageView vertikal (satu kolom per halaman), menggeser =
memilih kolom itu, ditambah titik penanda yang bisa diketuk; judul tanggal "Pekan 21 Des" (terjemahan "Week of May
18" dari referensi).

Hasil: lolos (sesudah perbaikan jarak dalam kolom Catatan), deploy & push (`2d1824d`).

## 2026-12-27 — Tahap 2d-1f dibatalkan; 2d-1g: jam transaksi

2d-1f (tata letak meniru screenshot app lain) sempat ter-push (`17da766`); Fillian: "gajadi bro, balikin" → `git
revert` (`1a817a4`), kembali ke 2d-1e. Lalu: judul "Desember 2026" kembali ke kiri, dan **jam transaksi** bisa
diinput & diubah "buat urutan data nanti". Pilihan Claude: jam ada di baris judul tanggal (sebelum ikon kalender),
bawaan jam saat form dibuka, pemilih 24 jam; berlaku juga untuk tanggal lampau (aturan lama pukul 12.00 dibuang).

Hasil 2d-1g: lolos (test sempat salah membaca jam sesudah form tertutup), deploy & push (`345b290`).

## 2026-12-27 — Tahap 2d-1h: laci kolom isian & daftar kategori

Masukan Fillian: urutan operator ÷ × − + =; kategori di area input berupa daftar seperti halaman Kategori (sub
menjorok, bergulir); area input seperti laci yang bisa diturunkan untuk melihat semua kolom isian (user baru tidak
tahu kolomnya apa saja); "Catatan (opsional)"; transfer tanpa biaya admin langsung tersimpan dari keypad — seharusnya
ke Catatan dulu. Pilihan Claude: laci tertutup saat form dibuka dengan pegangan bertulisan "Lihat semua kolom";
">" sekarang selalu berakhir di Catatan; label "(opsional)" juga untuk transfer.

Hasil 2d-1h: lolos, deploy & push (`af110eb`).

## 2026-12-27 — Tahap 2c-4b: halaman Kategori model daftar

Sesuai referensi Fillian (layar app lain) & jawabannya: ketuk kategori tidak langsung membuka form, tapi daftar
sub-kategorinya dulu; ✏️ baru membuka form; tiap baris punya tempat sampah (bukan ⛔) untuk hapus, ✏️, dan ≡ untuk
tahan & geser. Urutan disimpan lewat RPC baru `reorder_categories` (D-47). Pilihan Claude: jumlah sub tampil di bawah
nama kategori utama; ketuk baris sub tidak membuka apa-apa (ubah lewat ✏️); sub yang diarsipkan tetap di bagian
"Diarsipkan" halaman utama.

Lanjutan 2c-4b: `db push` lolos; analyze gagal (import tak terpakai) → diperbaiki; test gagal 10 dengan log > 400MB
(dibaca lewat `head` + `grep`): `PullToRefresh` membungkus anak dengan `SingleChildScrollView`, sedangkan daftar
baru sendiri bergulir → viewport tanpa batas tinggi. Daftar kini memakai `RefreshIndicator` langsung. Sekalian
masukan Fillian: animasi laci kurang halus → laci mengikuti jari & menempel; kategori di area input bersudut 6 dan
induk bersub jadi dropdown (sesuai lampiran, gaya app).

Hasil 2c-4b: lolos, deploy & push (`db0663d`).

## 2026-12-27 — Tahap 2d-1i: area input kecil bawaan + keypad operator

Fillian: laci bawaan "tertutup/kecil" (semua kolom isian terlihat), label pegangan "Perbesar"/"Perkecil"; keypad
baru sesuai lampiran (operator ÷ × + − di kolom 4, ⌫ = ✓ di kolom 5, tanpa tombol kalkulator); kolom Catatan
tertutup keyboard saat semua kolom terlihat. Pilihan Claude: saat Catatan difokuskan dalam mode semua kolom, area
input membesar sementara lalu kembali; ✓ keypad tetap "selesai isi nominal" (ke kolom berikutnya), simpan tetap dari
Catatan.

Revisi 2d-1i (screenshot HP Fillian): baris atas keypad terpotong ~13–19dp (keypad jatuh ke mode gulir), makin parah
saat pesan merah muncul di bawah kolom. Keputusan Fillian: pesan di dalam kolom bermasalah; ruang diambil dari tinggi
kolom isian (otomatis, hanya di layar sempit). Ditambah tes ukuran HP 360×800 (keypad utuh, pesan tidak menggeser).

Revisi 2d-1i (Fillian 27 Des): geser horizontal di kolom isian & area input mengganti tipe agar jari tidak perlu ke
atas. Pilihan Claude: tidak berputar di ujung; Catatan tetap memakai geseran untuk teks. Cek regresi: ganti tipe lewat
`_setType` yang sama (kategori direset bila jenis berbeda, kolom transfer → Nominal), geser vertikal baris & pegangan
laci tetap (arah berbeda di gesture arena), baris tanggal di luar area geser.

## 2026-12-27 — Tahap 2d-2a-1: tab Transaksi (daftar per tanggal + timeline)

Hasil 2d-1i: lolos, deploy & push (`d8d5dbe`). Fillian mengirim referensi Money Manager (per tanggal + total harian,
ringkasan bulan) dan daily planner (timeline berjam). Keputusan: daftar gabungan, ‹ bulan › + ringkasan, geser kiri
+ Urungkan, ketuk = form ubah. 2d-2a dipecah: 2d-2a-1 daftar (tahap ini), 2d-2a-2 ubah + hapus.

Pilihan Claude (disampaikan ke Fillian): biaya admin transfer ikut Pengeluaran; transfer & penyesuaian tidak masuk
ringkasan; nominal di baris tidak berwarna (STYLEGUIDE §2.3, ringkasan & header tanggal berwarna); baris tinggi tetap
68dp agar garis timeline menyambung dan daftar ringan. Data per bulan diambil bertahap 1000 baris (batas PostgREST
Supabase) — tanpa migrasi. Cek regresi: test lama "pindah ke Transaksi" diganti (bukan placeholder lagi); form catat
kini meng-invalidate daftar; `FakeCategoryRepository.deleteCategory` menyimpan yang dihapus; tidak ada perubahan
database.

Revisi 2d-2a-1 (screenshot HP Fillian + referensi Money Manager Bulanan/Kalender/Tutup buku): ikon transfer
transparan sehingga garis timeline tembus → lingkaran pekat + garis berhenti 18dp dari tengah penanda; header tanggal
jadi kartu kecil (hari di atas, tanggal di bawah) seperti baris tanggal form; nominal tanpa +/− hanya warna (STYLEGUIDE
§2.3 diberi pengecualian; pembaca layar tetap menyebut Pemasukan/Pengeluaran). Keputusan Fillian untuk tampilan baru:
Kalender + Bulanan (dengan minggu) di 2d-2c sesudah ubah/hapus (2d-2a-2); awal bulan bisa diatur (mis. tgl 28);
Tutup buku digabung ke Tahap 3a Anggaran.

## 2026-12-28 — Tahap 2d-2a-2: ubah + geser-hapus/Urungkan (+ revisi 2 daftar)

Revisi daftar (screenshot Fillian): total harian bertumpuk, "Des" di atas "2026". 2d-2a-2 dikerjakan dalam satu
putaran atas permintaan Fillian ("sekalian lanjutkan"). Pilihan Claude: 🗑 juga di form ubah dengan Urungkan (bukan
dialog); form ubah dibuka lewat id (rute `/transaction/:id`, cocok dengan pola `/pocket/:id`); kantong arsip yang
dipakai transaksi lama tetap muncul di form ubah; penyesuaian tidak bisa diubah dari form (menunggu 2d-2b). Urungkan
memakai `ProviderContainer` & `ScaffoldMessenger` yang diambil sebelum hapus agar tetap jalan sesudah form ditutup.
Cek regresi: catat baru tetap `createTransaction` (test lama), invalidasi daftar/saldo dipusatkan di
`refreshAfterTransactionChange`, `FakeTransactionRepository` kini menyimpan & menyembunyikan yang dihapus.

## 2026-12-28 — Tahap 2d-2a-3: tombol kembali HP di web (D-48)

Hasil 2d-2a-2: lolos, deploy & push (`ea72c13`). Fillian: tombol kembali HP menelusuri jejak, bukan naik ke menu
sebelumnya. Penyebab: di web Router Flutter memilih riwayat browser banyak entri dan melaporkan setiap push maupun pop
sebagai entri baru. Perbaikan: riwayat satu entri + pembungkus provider go_router yang tidak melapor ke browser (cek
sumber Flutter: hanya `PlatformRouteInformationProvider`/go_router yang memanggil `selectMultiEntryHistory`). Risiko
yang ditangani: provider go_router tidak tahu ada pop, jadi refresh saat status login berubah bisa membuka ulang
halaman lama → pembungkus menyimpan lokasi terakhir dari Router. Pilihan Claude: menu selain Beranda → Beranda dulu
(kebiasaan Android). Belum bisa diuji di browser sungguhan dari sisi Claude — perlu dicek Fillian di HP.

Percobaan 1 (`8f03e4e`) gagal di HP: Edit kantong → Kantong → keluar app. Dugaan kuat: mode satu entri menaruh ulang
entri "flutter" setiap kali kembali, dan Chrome (history manipulation intervention) melewati entri yang dibuat tanpa
ketukan user — kembali pertama berhasil, kembali kedua tanpa ketukan di antaranya langsung keluar. Revisi 2: tetap
mode banyak entri, tapi pembungkus provider menjaga riwayat = tumpukan halaman (tutup di app → `history.back()` lewat
`dart:js_interop`, stub untuk non-web; tombol kembali dideteksi dari nilai go_router berisi Map dari entri riwayat;
menu bawah selain Beranda & halaman masuk mengganti entri). Diuji unit dengan provider palsu yang meniru browser.

Hasil 2d-2a-3 revisi: tombol kembali HP benar di HP Fillian (`5314a48`).

## 2026-12-28 — Tahap 2d-2b-1: halaman per kantong

Keputusan Fillian: ketuk kantong → halaman kantong (✏️ untuk ubah); statistik ringkasan + grafik saldo + per
kategori; transfer berarah + warna; edit saldo dari ketuk saldo **dan** dari form ubah kantong. Dipecah 2d-2b-1
(halaman, ringkasan, riwayat, sesuaikan saldo) dan 2d-2b-2 (grafik + per kategori). Saldo awal bulan dari RPC
`wallet_balance_on` (diuji lokal bersama 8 uji SQL lain). Pilihan Claude: Transfer keluar dihitung nominal + biaya;
penyesuaian "hanya catatan" tidak masuk ringkasan tapi tampil di riwayat dengan keterangan; isi lembar Sesuaikan
saldo kosong (bukan saldo lama) agar angka tidak tertambah. Cek regresi: daftar tab Transaksi dipindah ke komponen
bersama (kunci test sama), test kantong lama kini lewat halaman kantong → ✏️.

Hasil 2d-2b-1: lolos, deploy & push (`761cc7d`). Komputer kantor Fillian disiapkan (Flutter 3.50.3 lewat git clone
tag, Vercel & Supabase CLI login/link; `env/prod.json` diisi sendiri oleh Fillian).

## 2026-12-28 — Tahap 2d-2b-2: grafik saldo + pengeluaran per kategori

Keputusan Fillian: grafik garis + area dengan sentuh/geser = info; donat + daftar; sub digabung ke induk dan bisa
dibuka. Pilihan Claude: warna donat menurut urutan (seri `chart`, 6 terbesar; sisanya abu-abu) agar tidak ada dua
irisan berwarna sama; label grafik di judul kartu (tidak menutupi garis); `CustomPainter` tanpa paket baru. Saldo
harian dihitung di app dari saldo awal bulan (RPC `wallet_balance_on`) + arus per hari — konsisten dengan saldo akhir
bulan di ringkasan. Cek regresi: hanya halaman kantong yang berubah; daftar riwayat & ringkasan tidak disentuh.

Hasil 2d-2b-2: lolos, deploy & push (`ca23897`).

Keputusan Fillian (28 Des): pilihan A — tetap lanjut Fase 1 sesuai roadmap, offline + APK tetap Tahap 8, tapi semua
fitur disiapkan agar nanti berjalan lokal tanpa internet (D-50). Dibuat daftar aturan server yang wajib disalin ke drift
(ARCHITECTURE §6). Hitungan baru ditulis sebagai fungsi domain Dart murni (seperti statistik halaman kantong).

Keputusan Fillian (28 Des): **dua versi** — web online tetap untuk iPhone sambil dicari cara lain, APK offline untuk
Android (D-51). Checklist APK yang sudah ketahuan dicatat di ROADMAP 8b.

## 2026-12-28 — Tahap 2d-2c-1: awal bulan bisa diatur

Keputusan Fillian: periode dinamai menurut bulan akhirnya ("Des" = 28 Nov–27 Des); tab di bawah judul bulan; ketuk
tanggal → daftar di bawah; minggu mulai Senin (dua yang terakhir untuk 2d-2c-2). Pilihan Claude (bisa diubah):
rentang 1–28 agar Februari aman; disimpan per akun di `user_settings` (sama di semua HP, bukan per HP seperti
bahasa); letaknya Lainnya › Pengaturan › Periode bulan dengan lembar angka 1–28; nama bulan tetap + rentang kecil di
bawahnya bila awal ≠ 1; layar mengingat "berapa periode mundur" sehingga tetap di periode berjalan saat awal diubah.
Hitungan periode di Dart (D-50); CHECK baru dicatat di daftar aturan server. Cek regresi: awal 1 = perilaku lama
persis (test lama tidak berubah); `TransactionMonth` kini membedakan awal periode sebagai kunci provider; semua 10
uji SQL lolos lokal.

Hasil 2d-2c-1: migrasi di-`db push --remote` dari komputer kantor; dua putaran perbaikan — (1) file bahasa belum
dibuat ulang (`flutter analyze` tidak menjalankan gen-l10n → kini `flutter gen-l10n` di awal blok), (2) tes "keluar
dari Pengaturan" gagal karena bagian Periode bulan mendorong tombol Keluar ke bawah menu (di HP aman karena bisa
digulir; tes kini menggulir dulu). Dilanjutkan di komputer rumah: file disalin ulang lewat Claude, analyze + test
lolos, deploy & push (`ebcad8d`).

## 2026-12-29 — Tahap 2d-2c-2: tab Harian | Kalender

Keputusan Fillian: kotak tanggal berisi masuk & keluar; angka disingkat; tab ada di tab Transaksi **dan** halaman
kantong. Pilihan Claude (bisa diubah): Bulanan menyusul di 2d-2c-3 (tab baru muncul saat itu); urutan di tab
Transaksi = judul periode → tab → ringkasan → isi; di halaman kantong tab di bawah ‹ periode ›, grafik & donat hanya
di Harian; tanggal 1 diberi nama bulan; tanggal terpilih bawaan hari ini (periode lampau: hari terakhirnya); tombol
"Catat di tanggal ini" tidak ada untuk tanggal depan; kolom kantong form terisi bila dibuka dari halaman kantong.
Daftar hari terpilih memakai komponen daftar yang sama (ketuk ubah, geser hapus + Urungkan). Cek regresi: tampilan
Harian tidak berubah (kunci & test lama sama); `formatRupiahCompact` bawaan tetap memakai "Rp"; form catat tanpa
parameter tetap hari ini & tanpa kantong.

Hasil 2d-2c-2: lolos, deploy & push (`739188e`). Fillian kini mengecek lewat `flutter run -d web-server --web-port 8080`
+ Chrome mode perangkat (Ctrl+Shift+M) atau Simple Browser VS Code, tidak perlu bolak-balik ke HP.

Revisi Fillian (29 Des): pemisah antar-tanggal di Harian & Kalender; kepala hari diberi pembeda (diserahkan ke
Claude); "Awal bulan" → "Tanggal mulai bulan", tanpa keterangan periode, angka tanggal di kanan berwarna aksen
seperti bahasa terpilih; garis pemisah antar-opsi dalam satu grup Pengaturan (seperti grup Aplikasi di Lainnya).
Pilihan Claude: **satu kartu per hari** (gaya app bank kekinian — kepala tanggal `surfaceAlt`, baris `surface`, jarak
12dp antar-hari, sudut membulat), kalender dalam kartu sendiri dengan judul tanggal terpilih di luar kartu. Dibangun
per baris (`_DayCardPart`) sehingga daftar tetap `ListView.builder`. Aturan kerja baru: sebelum fitur baru, tanyakan
dulu apakah Fillian punya screenshot referensi.

