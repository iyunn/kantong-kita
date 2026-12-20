# ARCHITECTURE — Kantong Kita

> Keputusan teknis, skema data, dan konvensi kode. Setiap keputusan punya ID (`D-xx`) agar bisa
> dirujuk dari kode, commit, dan dokumen lain.
> Dibuat: 19 Desember 2026 (setelah konfirmasi arah produk dengan Fillian).
> Keputusan yang diganti **tidak dihapus** — tandai `DIGANTI oleh D-yy`.
>
> Versi library **tidak** ditulis di sini; dipasang & dicatat di `project_context.md` saat Tahap 1b
> (dicek ke pub.dev saat itu, bukan dari ingatan).

---

## 1. Gambaran Sistem (v1)

```
┌───────────── Android (app native, APK) ─────────────┐   ┌──── iPhone (web di Vercel, Home Screen) ────┐
│ Flutter UI (Material 3 + token tema kustom, D-08)   │   │ Flutter Web (kode yang sama)                 │
│ Riverpod · go_router · l10n id/en                   │   │                                              │
│ drift → SQLite + SQLCipher (terenkripsi, D-03)      │   │ drift → SQLite WASM (OPFS / IndexedDB, D-03) │
│ Notifikasi lokal, biometrik (D-11)                  │   │ Tanpa notifikasi & biometrik (D-11)          │
└─────────────────────────────────────────────────────┘   └──────────────────────────────────────────────┘
        Tidak ada server, tidak ada akun, tidak ada AI di v1.
        Data hanya di perangkat masing-masing → backup/restore lewat file (D-12).

Nanti (bukan v1): sinkron + akun lewat backend (kandidat Supabase, §6) · app iOS native via App Store (D-26) · asisten AI (PRD D2)
```

## 2. Decision Log

| ID | Keputusan | Alasan | Alternatif yang ditolak |
|---|---|---|---|
| **D-01** | **Flutter** (channel stable terbaru; saat dokumen ditulis 3.50.x, Nov 2026). Target v1: **Android** (app native) + **Web** (untuk iPhone, dibuka dari Home Screen). Folder `ios/` dibuat sejak awal tapi app iOS native baru dibangun saat masuk App Store (D-26) | Pilihan Fillian; satu kode untuk Android, web, dan iOS nanti. Fillian punya Android & iPhone dan ingin langsung mencoba di keduanya tanpa biaya Apple Developer | React Native/Expo (dibahas, Fillian memilih Flutter); native per platform |
| **D-02** | **v1 tanpa backend**: tanpa server, akun, atau AI. Semua data lokal di perangkat | Keputusan Fillian ("sinkron nanti saja", "tanpa AI dulu"). Lebih cepat dibangun, tanpa biaya server, privasi maksimal, syarat store jauh lebih ringan (STORE-COMPLIANCE) | Supabase sejak v1 (rancangan awal, ditunda) |
| **D-03** | Database lokal **drift** (SQLite, type-safe, migrasi terversi, query reaktif). Android: SQLite native + **SQLCipher** (kunci acak 32 byte di `flutter_secure_storage`). Web: SQLite **WASM** dengan penyimpanan OPFS, fallback IndexedDB (dipilih otomatis oleh drift sesuai dukungan browser) — **tidak terenkripsi** (dilindungi sandbox browser) | SQL penuh untuk laporan & agregasi; satu skema & satu kode query untuk native dan web. Enkripsi di Android melindungi data bila HP hilang/di-root; SQLCipher tidak tersedia untuk web | Hive/Isar (bukan relasional, agregasi manual); `sqflite` (tidak mendukung web); enkripsi buatan sendiri di web (kunci tetap harus disimpan di browser → tidak menambah keamanan berarti) |
| **D-04** | **Skema siap-sinkron sejak awal**: PK `id` = UUID yang dibuat aplikasi; setiap tabel data punya `created_at`, `updated_at`, `deleted_at` (hapus = soft delete; baris terhapus dibersihkan permanen setelah 30 hari oleh rutin pembersihan) | Saat sinkron ditambahkan (PRD D1), data lama tidak perlu dikonversi: ID tidak bentrok antar-perangkat, perubahan & penghapusan bisa dilacak. Biaya sekarang kecil (tiga kolom) | ID auto-increment (bentrok saat sinkron); hapus permanen langsung (perangkat lain tidak tahu baris sudah dihapus) |
| **D-05** | **Uang = bilangan bulat** di satuan terkecil mata uang (Dart `int`, kolom `INTEGER`); eksponen per mata uang (IDR = 2 menurut ISO 4217, ditampilkan tanpa desimal). Tidak pernah `double` | `double` tidak bisa menyimpan 0,1 persis → selisih menumpuk di laporan | `double`; desimal sebagai teks |
| **D-06** | **Satu aplikasi tanpa mode.** Pemisahan pribadi/usaha lewat **grup dompet** yang dibuat user bebas (mis. "Pribadi", "Toko", "Keluarga"). Laporan & anggaran bisa difilter per grup atau gabungan. Kategori dipakai bersama semua grup | Keputusan Fillian: pribadi + usaha dalam satu app, terpisah di sumber uangnya, tanpa pindah mode | Dua mode terpisah (ditolak Fillian); label tetap Pribadi/Usaha (kurang fleksibel) |
| **D-07** | **Riverpod** (state & DI) + **go_router** + struktur **feature-first** berlapis `presentation / application / domain / data` (§3) | Riverpod tanpa `BuildContext`, mudah dites, cocok dengan stream drift; feature-first menjaga fitur terisolasi | Bloc (boilerplate lebih banyak untuk developer tunggal); GetX (sulit dites) |
| **D-08** | **Sistem desain berbasis token, hampir semua bisa dikustom user** (STYLEGUIDE §2–§5): **warna** semua peran (latar, permukaan, teks, aksen, pemasukan, pengeluaran, transfer, peringatan, garis, grafik), **bentuk** (radius, ketebalan garis, bayangan), **tipografi** (keluarga font dari set yang dibundel + skala ukuran). Disimpan sebagai **profil tema** JSON lokal; ada preset bawaan; profil bisa diekspor/impor. Elemen yang dikunci Fillian ditandai `locked` di registri token (daftar menyusul, PRD Q4) | Permintaan Fillian: semua elemen desain bisa dikustom (lebih luas dari SmartWMS V2 yang hanya warna). Satu registri token = setiap widget membaca token, tidak ada nilai hardcoded | Warna saja (kurang dari permintaan); stylesheet bebas (sulit dijaga konsisten & lambat) |
| **D-09** | **Visual flat**: tanpa blur/kaca, tanpa glow, bayangan default 0. Kesan futuristik dari warna, tipografi, bentuk, dan komposisi | Pilihan Fillian ("flat tanpa efek"); performa jadi prioritas — blur (`BackdropFilter`) mahal di HP kelas menengah dan di Flutter Web | Efek kaca/glow (ditolak) |
| **D-10** | **Font dibundel sebagai aset**, set terbatas (3–4 keluarga variable berlisensi terbuka, dipilih & dicek lisensinya di Tahap 2a). Tidak ada unduhan font saat runtime | Jalan offline; tidak ada permintaan ke pihak ketiga; ukuran app terkendali | `google_fonts` dengan unduhan runtime; font sistem saja (kustomisasi font terbatas) |
| **D-11** | **Matriks kemampuan platform** lewat antarmuka + implementasi per platform (conditional import): notifikasi lokal & biometrik hanya native; di web fitur itu diganti alternatif (pengingat di dalam app, kunci PIN). UI menyembunyikan fitur yang tidak didukung, bukan menampilkan error | Satu kode, perilaku jujur per platform; web di iPhone tidak bisa notifikasi tanpa server push | `if (kIsWeb)` tersebar di widget (sulit dirawat) |
| **D-12** | **Backup = file JSON berversi** (`kantongkita-backup-YYYYMMDD.json`, isi: versi format, versi skema, semua tabel termasuk profil tema). Restore: validasi versi → pratinjau jumlah data → **ganti semua** (v1). Ekspor CSV transaksi terpisah untuk Excel/Sheets. Android: share sheet / simpan ke folder; web: unduh file | Satu-satunya cara memindah data antar-HP & mengamankan data sebelum sinkron ada. Format terbuka & bisa diperiksa user | Backup biner SQLite (beda native/web, tidak terbaca); hanya CSV (tidak memuat dompet, anggaran, tema) |
| **D-13** | **Ketahanan data di web (iPhone)**: wajib dipasang ke Home Screen (panduan pemasangan muncul bila dibuka dari tab Safari); minta penyimpanan persisten (`navigator.storage.persist()`); pengingat backup bila backup terakhir > 7 hari | Safari menghapus penyimpanan situs yang tidak dipakai beberapa hari; web app di Home Screen punya penghitung sendiri dan wadah penyimpanan terpisah dari tab Safari | Mengandalkan browser saja (risiko data hilang) |
| **D-14** | **Transaksi berulang dibuat saat app dibuka/kembali aktif** (mengejar jadwal yang terlewat, idempoten per tanggal jadwal); di Android ditambah notifikasi terjadwal untuk mode "ingatkan". Aturan akhir bulan: tanggal 29–31 di bulan yang lebih pendek → tanggal terakhir bulan itu | Bekerja sama di native & web tanpa server/background job; idempoten mencegah transaksi ganda | Background task (tidak andal di Android modern & tidak ada di web) |
| **D-15** | **Nilai turunan dihitung, tidak disimpan**: saldo dompet = saldo awal + jumlah transaksi; sisa anggaran, sisa utang, progres target juga dihitung saat dibaca (query SQL) | Nilai tersimpan bisa basi saat transaksi diubah/dihapus/di-restore (pola SmartWMS D-39). SQLite menjumlah puluhan ribu baris dalam milidetik | Kolom `balance` yang di-update tiap transaksi |
| **D-16** | **Waktu**: `occurred_at` (UTC) + `occurred_on` (tanggal lokal user saat transaksi). Laporan & anggaran bulanan memakai `occurred_on` | Transaksi 23.30 WIB tetap masuk tanggal yang benar; aman saat user pindah zona waktu atau saat sinkron nanti (pelajaran SmartWMS D-22) | Hanya timestamp |
| **D-17** | **Dua bahasa sejak v1**: `flutter gen-l10n` (ARB) `id` (default) + `en`; ikut bahasa sistem, bisa diganti di Pengaturan; format angka/tanggal ikut locale, simbol mata uang ikut mata uang dompet | Keputusan Fillian (Indonesia + Inggris) | Teks hardcoded |
| **D-18** | **Kunci aplikasi**: PIN di semua platform (hash PBKDF2/Argon2 + salt di secure storage / storage web); biometrik di Android; pratinjau app switcher disamarkan (Android) | Data keuangan; HP sering dipinjam orang lain | Tanpa kunci |
| **D-19** | **Uji**: unit test wajib untuk logika murni (Money, parse/format nominal, saldo, anggaran, jadwal berulang, sisa utang, backup/restore round-trip, token tema); widget test untuk alur kunci; uji di HP Android fisik + iPhone (Home Screen) di setiap tahap UI | Bug paling mahal ada di uang, jadwal, dan backup | E2E penuh (terlalu mahal); tanpa test |
| **D-20** | Kode generate (drift, Riverpod generator, json) dibuat `build_runner` dan **di-commit** | Proyek langsung bisa di-build setelah apply zip; Claude bisa membaca hasil generate dari repo | Generate di setiap mesin |
| **D-21** | **ID aplikasi `id.kantongkita.app`** (Android `applicationId` = iOS bundle ID). Permanen setelah terbit; keunikannya dicek di Play Console sebelum upload pertama | Keputusan Fillian | `com.fillian.kantongkita` (opsi lain) |
| **D-22** | Versi `MAJOR.MINOR.PATCH+BUILD` di `pubspec.yaml`; `BUILD` selalu naik | Store menolak build number yang tidak naik; web menampilkan versi yang sama | Versi manual per platform |
| **D-23** | **Web di-hosting di Vercel** (build `flutter build web` → folder `build/web`, `vercel.json` untuk rewrite SPA + header). Header *cross-origin isolation* (COOP/COEP) dipasang bila diperlukan drift untuk OPFS — diuji di Safari iPhone pada Tahap 1b/2b | Fillian sudah memakai Vercel; gratis untuk pemakaian pribadi (paket Hobby untuk non-komersial — dinilai ulang bila rilis publik) | GitHub Pages (header kustom terbatas); Firebase Hosting |
| **D-24** | **Satu kanal distribusi Android pada satu waktu.** APK pribadi ditandatangani kunci rilis sendiri; build Play nanti memakai Play App Signing. Keystore disimpan di 2 tempat aman di luar repo | APK bertanda tangan berbeda tidak bisa saling memperbarui → harus uninstall (data lokal hilang bila belum di-backup) | Mencampur kanal tanpa rencana |
| **D-25** | **Patuh store sejak desain**: setiap butir `STORE-COMPLIANCE.md` dipetakan ke tahap ROADMAP dan dicek di checklist present | Siap terbit kapan saja (permintaan Fillian) tanpa membongkar fitur | Urus syarat store di akhir |
| **D-26** | **App iOS native ditunda** sampai masuk App Store: build & tanda tangan di CI macOS cloud (Codemagic / GitHub Actions macOS), dependency iOS lewat Swift Package Manager bila didukung plugin | Fillian tidak punya Mac; App Store mewajibkan build dengan Xcode 26 / iOS 26 SDK (STORE-COMPLIANCE A2); butuh Apple Developer US$99/tahun | Membangun iOS native di v1 |
| **D-27** | **Anggaran performa & praktik wajib** (§7): agregasi di SQL bukan loop Dart; daftar panjang `ListView.builder` + query berhalaman; widget `const`; provider sempit agar rebuild minimal; kerja berat (ekspor PDF/CSV besar, restore) di isolate (native) / web worker bila tersedia; token tema dibaca dari `ThemeExtension` (satu kali per build), bukan dicari ulang per widget | Performa = prioritas Fillian; Flutter Web di iPhone lebih sensitif terhadap kerja berlebih | Optimasi belakangan |
| **D-28** | **Warna kustom tanpa paksaan kontras**, tapi preset bawaan wajib lolos AA; editor menampilkan indikator keterbacaan; jalan keluar "Kembalikan tema bawaan" (juga lewat tahan logo 5 detik di layar kunci/awal bila tema membuat teks tak terbaca) | Kebebasan user (pola SmartWMS D-37) tanpa risiko user terkunci oleh tema yang tidak terbaca | Memblokir kombinasi warna tertentu |
| **D-29** | **Target selalu versi OS terbaru**: Android `compileSdk`/`targetSdk` = **API 37 (Android 17**, rilis 16 Jun 2026); app iOS native nanti di-build dengan **iOS 27 SDK / Xcode 27** (rilis 14 Sep 2026). **Versi minimum** (`minSdk`, iOS deployment target) diputuskan terpisah (PRD Q5) — target terbaru tidak berarti hanya jalan di OS terbaru. Konsekuensi API 37: di layar besar (≥ 600dp) sistem mengabaikan kunci orientasi & resize → tata letak wajib adaptif (STYLEGUIDE §8) | Permintaan Fillian (20 Des 2026). Target terbaru = perilaku & keamanan terbaru, di atas syarat minimum Play (API 36) dan Apple (iOS 27 SDK mulai Apr 2027) | Target minimum yang disyaratkan saja (perlu dinaikkan lagi tiap tahun) |

## 3. Struktur Folder (target)

```
lib/
├─ main.dart                       # bootstrap: ProviderScope, DB, tema aktif, router
├─ app/
│  ├─ app.dart                     # MaterialApp.router + tema + l10n
│  ├─ router.dart                  # go_router: shell navigasi bawah + route fitur
│  └─ theme/                       # registri token, preset, ThemeExtension, editor model (D-08)
├─ core/                           # tanpa ketergantungan ke fitur
│  ├─ money/                       # Money, Currency, format & parse nominal (D-05)
│  ├─ time/                        # occurred_on, rentang bulan, jadwal berulang (D-14, D-16)
│  ├─ db/                          # drift: database.dart, tables/, connection/{native,web}.dart, *.g.dart
│  ├─ platform/                    # antarmuka kemampuan + implementasi native/web (D-11)
│  ├─ backup/                      # format JSON berversi, ekspor/restore (D-12)
│  ├─ security/                    # kunci DB (native), PIN/biometrik (D-18)
│  └─ widgets/                     # komponen STYLEGUIDE §7
├─ features/
│  ├─ onboarding/                  # pilih bahasa, mata uang, dompet pertama
│  ├─ wallets/                     # dompet + grup dompet (D-06)
│  ├─ categories/
│  ├─ transactions/
│  ├─ budgets/
│  ├─ recurring/
│  ├─ debts/
│  ├─ goals/
│  ├─ reports/
│  └─ settings/                    # tampilan (editor tema), bahasa, kunci, backup, tentang
│     └─ (setiap fitur) presentation/ · application/ · domain/ · data/
└─ l10n/                           # app_id.arb, app_en.arb
test/                              # cermin struktur lib/
web/                               # index.html, manifest (PWA), ikon
vercel.json                        # rewrite SPA + header (D-23)
.github/workflows/ci.yml           # format + analyze + test (+ build web)
```

Aturan lapisan: `presentation` → `application` (provider) → `domain` (model murni) ← `data`
(repository drift). `presentation` tidak mengimpor `data`.

## 4. Skema Data (v1, lokal)

Kolom wajib setiap tabel data (disingkat **[S]**, D-04): `id TEXT PK` (UUID) · `created_at` ·
`updated_at` · `deleted_at` (null = aktif).

| Tabel | Kolom utama | Catatan |
|---|---|---|
| `wallet_groups` [S] | `name`, `icon`, `color_token`, `sort_order` | Grup bebas (D-06); boleh kosong (dompet tanpa grup) |
| `wallets` [S] | `group_id` (nullable), `name`, `kind` (`cash`/`bank`/`ewallet`/`credit`/`other`), `currency`, `opening_balance INTEGER`, `archived`, `sort_order` | Saldo dihitung (D-15) |
| `categories` [S] | `name_id`, `name_en` (kategori bawaan) / `name` (buatan user), `kind` (`income`/`expense`), `parent_id` (1 tingkat), `icon`, `color_token`, `archived`, `system_key` | Kategori terpakai tidak bisa dihapus → arsip |
| `transactions` [S] | `type` (`income`/`expense`/`transfer`/`adjustment`), `amount INTEGER > 0`, `wallet_id`, `to_wallet_id` (transfer), `fee INTEGER` (transfer), `category_id`, `occurred_at`, `occurred_on`, `note`, `tags`, `source` (`manual`/`recurring`/`import`), `recurring_id`, `recurring_on` (tanggal jadwal, untuk idempoten D-14), `debt_id` | Constraint: transfer → `to_wallet_id ≠ wallet_id`; income/expense → `category_id` wajib. Unique `(recurring_id, recurring_on)` |
| `budgets` [S] | `category_id` (null = total), `group_id` (null = semua grup), `amount`, `start_month`, `rollover` | Sisa dihitung |
| `recurring_rules` [S] | templat transaksi, `freq` (`daily`/`weekly`/`monthly`/`yearly`), `interval`, `day_of_month` / `weekday`, `start_on`, `end_on`, `last_generated_on`, `mode` (`auto`/`remind`) | D-14 |
| `debts` [S] | `direction` (`payable`/`receivable`), `counterparty`, `principal`, `due_on`, `note`, `settled_at` | Pembayaran = transaksi dengan `debt_id`; sisa dihitung |
| `goals` [S] | `name`, `target_amount`, `target_on`, `wallet_id` | Progres = saldo dompet terkait |
| `theme_profiles` [S] | `name`, `tokens` (JSON: nilai yang berbeda dari preset dasar), `base_preset`, `is_active` | D-08; ikut backup |
| `app_settings` | kunci–nilai: bahasa, mata uang dasar, tanggal backup terakhir, kunci app aktif, dsb. | Tidak disinkron nanti (per perangkat) |

Index minimal: `transactions (occurred_on)`, `transactions (wallet_id, occurred_on)`,
`transactions (category_id, occurred_on)`; partial index untuk baris aktif (`deleted_at IS NULL`).

## 5. Alur Penting

**Simpan transaksi**: validasi di `domain` → satu transaksi drift (insert + update `updated_at`)
→ stream drift memperbarui Beranda/daftar/laporan otomatis.

**Transfer + biaya**: satu baris `transfer` (`amount`, `fee`); saldo asal berkurang `amount + fee`,
tujuan bertambah `amount`; biaya ditampilkan sebagai pengeluaran kategori "Biaya admin" di laporan.

**Restore backup** (D-12): baca file → cek `format_version` & `schema_version` (lebih baru dari app →
tolak dengan pesan "perbarui aplikasi") → pratinjau jumlah per tabel → konfirmasi → dalam satu
transaksi: kosongkan tabel, isi dari file → selesai. Gagal di tengah = rollback, data lama utuh.

## 6. Rencana Sinkron (bukan v1 — PRD D1)

Disimpan agar keputusan v1 tetap mengarah ke sini:
- Backend kandidat **Supabase** (PostgreSQL + Auth + RLS), dua project dev/prod, migrasi SQL terversi.
- Tambah tabel `ledgers` + `ledger_members` dan kolom `ledger_id` (migrasi lokal mengisi satu buku
  default) → RLS berbasis keanggotaan buku.
- Last-write-wins per baris memakai `updated_at` (D-04) + `server_updated_at` sebagai kursor pull.
- Saat sinkron hadir, syarat store akun berlaku: login, Sign in with Apple bila ada login pihak
  ketiga, hapus akun di app + web (STORE-COMPLIANCE §5).

## 7. Konvensi Kode

### Dart / Flutter
- Lint: `flutter_lints` + aturan tambahan di `analysis_options.yaml` (Tahap 1b); `dart format` standar.
- Model domain immutable; nominal selalu `Money`, tidak ada `double`.
- Widget **tidak pernah** memakai warna/radius/font hardcoded — selalu dari token tema (D-08).
- Teks UI hanya dari ARB (D-17); teks dibuat sependek mungkin (STYLEGUIDE §6).
- Provider di `application/`; widget hanya membaca provider.

```dart
// Pola standar: repository (data) → provider (application) → widget (presentation)
@riverpod
Stream<List<TransactionView>> transactionsOfDay(Ref ref, DateTime day) {
  return ref.watch(transactionRepositoryProvider).watchByDay(day); // stream drift → UI auto-update
}
```

### Database
- Nama tabel & kolom `snake_case`, tabel jamak.
- Migrasi drift: `schemaVersion` naik + langkah migrasi + test migrasi (drift schema dump).
- Operasi multi-baris (pelunasan utang, restore, generate berulang) dalam **satu transaksi**.
- Agregasi (saldo, laporan, anggaran) di SQL, bukan loop Dart (D-27).

### Performa (D-27)
- Target: 60 fps scroll daftar 10.000 transaksi di HP kelas menengah; cold start Android < 2 dtk.
- Ukur dengan Flutter DevTools (profile mode) di setiap tahap UI; regresi performa = bug.
