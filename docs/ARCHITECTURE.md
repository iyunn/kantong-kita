# ARCHITECTURE — Kantong Kita

> Keputusan teknis, skema data, dan konvensi kode. Setiap keputusan punya ID (`D-xx`) agar bisa
> dirujuk dari kode, commit, dan dokumen lain.
> Dibuat: 19 Desember 2026 (setelah konfirmasi arah produk dengan Fillian).
> Revisi 26 Desember 2026: **Fase 1 online — Flutter Web di Vercel + Supabase** (D-30–D-37).
> Keputusan yang diganti **tidak dihapus** — tandai `DIGANTI oleh D-yy`.
>
> Versi library **tidak** ditulis di sini; dipasang & dicatat di `project_context.md` saat Tahap 1b
> (dicek ke pub.dev saat itu, bukan dari ingatan).

---

## 1. Gambaran Sistem

### Fase 1 — online (sekarang, D-30)

```
 HP Android (Chrome)  ─┐                         ┌─ Supabase (1 project, D-31)
 iPhone (Safari,       ├─ Flutter Web di Vercel ─┤   ├─ Auth: email + password (D-32)
 dipasang ke Home      │  (satu kode, D-01)      │   ├─ PostgreSQL + RLS per user (D-33)
 Screen)              ─┘                         │   └─ View/fungsi SQL untuk saldo & laporan (D-35)
                                                 └─ HTTPS + JWT user
 Aplikasi: Riverpod · go_router · l10n id/en · token tema kustom (D-08)
 Akses data hanya lewat repository (D-34) → bisa diganti lokal+sinkron di Fase 2 tanpa mengubah UI
```
Butuh internet & login. Tidak ada AI.

### Fase 2 — offline + app Android (setelah v1)
Database lokal (drift, D-03) sebagai cache + sinkron ke Supabase yang sama (§6); APK Android
di-build (CI atau lokal); notifikasi & biometrik native (D-11).

### Fase 3 — store
Play Store (target API terbaru, D-29) dan App Store (iOS native via CI macOS, D-26).

## 2. Decision Log

| ID | Keputusan | Alasan | Alternatif yang ditolak |
|---|---|---|---|
| **D-01** | **Flutter** (channel stable terbaru; saat dokumen ditulis 3.50.x, Nov 2026). *(Revisi 26 Des: Fase 1 **web saja** untuk Android & iPhone; app Android native di Fase 2 — D-30.)* Target awal: **Android** (app native) + **Web** (untuk iPhone, dibuka dari Home Screen). Folder `ios/` dibuat sejak awal tapi app iOS native baru dibangun saat masuk App Store (D-26) | Pilihan Fillian; satu kode untuk Android, web, dan iOS nanti. Fillian punya Android & iPhone dan ingin langsung mencoba di keduanya tanpa biaya Apple Developer | React Native/Expo (dibahas, Fillian memilih Flutter); native per platform |
| **D-02** | **DIGANTI oleh D-30 (26 Des 2026).** ~~v1 tanpa backend~~: tanpa server, akun, atau AI. Semua data lokal di perangkat | Keputusan Fillian ("sinkron nanti saja", "tanpa AI dulu"). Lebih cepat dibangun, tanpa biaya server, privasi maksimal, syarat store jauh lebih ringan (STORE-COMPLIANCE) | Supabase sejak v1 (rancangan awal, ditunda) |
| **D-03** | **DITUNDA ke Fase 2 (D-30)** — database lokal **drift** (SQLite, type-safe, migrasi terversi, query reaktif). Android: SQLite native + **SQLCipher** (kunci acak 32 byte di `flutter_secure_storage`). Web: SQLite **WASM** dengan penyimpanan OPFS, fallback IndexedDB (dipilih otomatis oleh drift sesuai dukungan browser) — **tidak terenkripsi** (dilindungi sandbox browser) | SQL penuh untuk laporan & agregasi; satu skema & satu kode query untuk native dan web. Enkripsi di Android melindungi data bila HP hilang/di-root; SQLCipher tidak tersedia untuk web | Hive/Isar (bukan relasional, agregasi manual); `sqflite` (tidak mendukung web); enkripsi buatan sendiri di web (kunci tetap harus disimpan di browser → tidak menambah keamanan berarti) |
| **D-04** | **Skema siap-sinkron sejak awal**: PK `id` = UUID yang dibuat aplikasi; setiap tabel data punya `created_at`, `updated_at`, `deleted_at` (hapus = soft delete; baris terhapus dibersihkan permanen setelah 30 hari oleh rutin pembersihan) | Saat sinkron ditambahkan (PRD D1), data lama tidak perlu dikonversi: ID tidak bentrok antar-perangkat, perubahan & penghapusan bisa dilacak. Biaya sekarang kecil (tiga kolom) | ID auto-increment (bentrok saat sinkron); hapus permanen langsung (perangkat lain tidak tahu baris sudah dihapus) |
| **D-05** | **Uang = bilangan bulat** di satuan terkecil mata uang (Dart `int`, kolom `INTEGER`); eksponen per mata uang (IDR = 2 menurut ISO 4217, ditampilkan tanpa desimal). Tidak pernah `double` | `double` tidak bisa menyimpan 0,1 persis → selisih menumpuk di laporan | `double`; desimal sebagai teks |
| **D-06** | **Satu aplikasi tanpa mode.** Pemisahan pribadi/usaha lewat **grup dompet** yang dibuat user bebas (mis. "Pribadi", "Toko", "Keluarga"). Laporan & anggaran bisa difilter per grup atau gabungan. Kategori dipakai bersama semua grup | Keputusan Fillian: pribadi + usaha dalam satu app, terpisah di sumber uangnya, tanpa pindah mode | Dua mode terpisah (ditolak Fillian); label tetap Pribadi/Usaha (kurang fleksibel) |
| **D-07** | **Riverpod** (state & DI) + **go_router** + struktur **feature-first** berlapis `presentation / application / domain / data` (§3) | Riverpod tanpa `BuildContext`, mudah dites, cocok dengan stream drift; feature-first menjaga fitur terisolasi | Bloc (boilerplate lebih banyak untuk developer tunggal); GetX (sulit dites) |
| **D-08** | **Sistem desain berbasis token, hampir semua bisa dikustom user** (STYLEGUIDE §2–§5): **warna** semua peran (latar, permukaan, teks, aksen, pemasukan, pengeluaran, transfer, peringatan, garis, grafik), **bentuk** (radius, ketebalan garis, bayangan), **tipografi** (keluarga font dari set yang dibundel + skala ukuran). Disimpan sebagai **profil tema** JSON lokal; ada preset bawaan; profil bisa diekspor/impor. Elemen yang dikunci Fillian ditandai `locked` di registri token (daftar menyusul, PRD Q4) | Permintaan Fillian: semua elemen desain bisa dikustom (lebih luas dari SmartWMS V2 yang hanya warna). Satu registri token = setiap widget membaca token, tidak ada nilai hardcoded | Warna saja (kurang dari permintaan); stylesheet bebas (sulit dijaga konsisten & lambat) |
| **D-09** | **Visual flat**: tanpa blur/kaca, tanpa glow, bayangan default 0. Kesan futuristik dari warna, tipografi, bentuk, dan komposisi | Pilihan Fillian ("flat tanpa efek"); performa jadi prioritas — blur (`BackdropFilter`) mahal di HP kelas menengah dan di Flutter Web | Efek kaca/glow (ditolak) |
| **D-10** | **Font dibundel sebagai aset**, set terbatas (3–4 keluarga variable berlisensi terbuka, dipilih & dicek lisensinya di Tahap 2a). Tidak ada unduhan font saat runtime | Jalan offline; tidak ada permintaan ke pihak ketiga; ukuran app terkendali | `google_fonts` dengan unduhan runtime; font sistem saja (kustomisasi font terbatas) |
| **D-11** | *(Fase 1 semua di web → notifikasi lokal & biometrik belum ada; pengingat di dalam app + kunci PIN.)* **Matriks kemampuan platform** lewat antarmuka + implementasi per platform (conditional import): notifikasi lokal & biometrik hanya native; di web fitur itu diganti alternatif (pengingat di dalam app, kunci PIN). UI menyembunyikan fitur yang tidak didukung, bukan menampilkan error | Satu kode, perilaku jujur per platform; web di iPhone tidak bisa notifikasi tanpa server push | `if (kIsWeb)` tersebar di widget (sulit dirawat) |
| **D-12** | **Backup = file JSON berversi** (`kantongkita-backup-YYYYMMDD.json`, isi: versi format, versi skema, semua tabel termasuk profil tema). Restore: validasi versi → pratinjau jumlah data → **ganti semua** (v1). Ekspor CSV transaksi terpisah untuk Excel/Sheets. Android: share sheet / simpan ke folder; web: unduh file | Satu-satunya cara memindah data antar-HP & mengamankan data sebelum sinkron ada. Format terbuka & bisa diperiksa user | Backup biner SQLite (beda native/web, tidak terbaca); hanya CSV (tidak memuat dompet, anggaran, tema) |
| **D-13** | *(Fase 1: data utama di Supabase, jadi risiko ini kecil; berlaku penuh saat cache lokal Fase 2.)* **Ketahanan data di web (iPhone)**: wajib dipasang ke Home Screen (panduan pemasangan muncul bila dibuka dari tab Safari); minta penyimpanan persisten (`navigator.storage.persist()`); pengingat backup bila backup terakhir > 7 hari | Safari menghapus penyimpanan situs yang tidak dipakai beberapa hari; web app di Home Screen punya penghitung sendiri dan wadah penyimpanan terpisah dari tab Safari | Mengandalkan browser saja (risiko data hilang) |
| **D-14** | **Transaksi berulang dibuat saat app dibuka/kembali aktif** (mengejar jadwal yang terlewat, idempoten per tanggal jadwal); di Android ditambah notifikasi terjadwal untuk mode "ingatkan". Aturan akhir bulan: tanggal 29–31 di bulan yang lebih pendek → tanggal terakhir bulan itu | Bekerja sama di native & web tanpa server/background job; idempoten mencegah transaksi ganda | Background task (tidak andal di Android modern & tidak ada di web) |
| **D-15** | *(Fase 1: dihitung di PostgreSQL lewat view/fungsi — D-35.)* **Nilai turunan dihitung, tidak disimpan**: saldo dompet = saldo awal + jumlah transaksi; sisa anggaran, sisa utang, progres target juga dihitung saat dibaca (query SQL) | Nilai tersimpan bisa basi saat transaksi diubah/dihapus/di-restore (pola SmartWMS D-39). SQLite menjumlah puluhan ribu baris dalam milidetik | Kolom `balance` yang di-update tiap transaksi |
| **D-16** | **Waktu**: `occurred_at` (UTC) + `occurred_on` (tanggal lokal user saat transaksi). Laporan & anggaran bulanan memakai `occurred_on` | Transaksi 23.30 WIB tetap masuk tanggal yang benar; aman saat user pindah zona waktu atau saat sinkron nanti (pelajaran SmartWMS D-22) | Hanya timestamp |
| **D-17** | **Dua bahasa sejak v1**: `flutter gen-l10n` (ARB) `id` (template) + `en`. Bahasa awal **ikut HP**: bahasa utama HP Inggris → Inggris, selain itu Indonesia; bisa diganti di Pengaturan. Pilihan disimpan **per HP** (`shared_preferences`, LocalStorage di web), bukan per akun — kolom `user_settings.locale` belum dipakai app. Delegasi lokal Material/Cupertino dari `material_ui`. Format angka/tanggal ikut locale, simbol mata uang ikut mata uang dompet | Keputusan Fillian (Indonesia + Inggris; 27 Des: ikut HP, simpan per HP, pemilih hanya di Pengaturan) | Teks hardcoded; simpan per akun (butuh migrasi, ditolak Fillian) |
| **D-18** | **Kunci aplikasi**: PIN di semua platform (hash PBKDF2/Argon2 + salt di secure storage / storage web); biometrik di Android; pratinjau app switcher disamarkan (Android) | Data keuangan; HP sering dipinjam orang lain | Tanpa kunci |
| **D-19** | **Uji**: unit test wajib untuk logika murni (Money, parse/format nominal, saldo, anggaran, jadwal berulang, sisa utang, backup/restore round-trip, token tema); widget test untuk alur kunci; uji di HP Android fisik + iPhone (Home Screen) di setiap tahap UI | Bug paling mahal ada di uang, jadwal, dan backup | E2E penuh (terlalu mahal); tanpa test |
| **D-20** | Kode generate (drift, Riverpod generator, json) dibuat `build_runner` dan **di-commit** | Proyek langsung bisa di-build setelah apply zip; Claude bisa membaca hasil generate dari repo | Generate di setiap mesin |
| **D-21** | **ID aplikasi `id.kantongkita.app`** (Android `applicationId` = iOS bundle ID). Permanen setelah terbit; keunikannya dicek di Play Console sebelum upload pertama | Keputusan Fillian | `com.fillian.kantongkita` (opsi lain) |
| **D-22** | Versi `MAJOR.MINOR.PATCH+BUILD` di `pubspec.yaml`; `BUILD` selalu naik | Store menolak build number yang tidak naik; web menampilkan versi yang sama | Versi manual per platform |
| **D-23** | **Web di-hosting di Vercel**: build **di PC** (`flutter build web --release`) lalu folder `build/web` diunggah dengan Vercel CLI (server build Vercel tidak punya Flutter); `web/vercel.json` ikut tersalin ke `build/web` (rewrite SPA + header cache). Header *cross-origin isolation* (COOP/COEP) dipasang bila diperlukan drift untuk OPFS — diuji di Safari iPhone pada Tahap 1b/2b | Fillian sudah memakai Vercel; gratis untuk pemakaian pribadi (paket Hobby untuk non-komersial — dinilai ulang bila rilis publik) | GitHub Pages (header kustom terbatas); Firebase Hosting |
| **D-24** | **Satu kanal distribusi Android pada satu waktu.** APK pribadi ditandatangani kunci rilis sendiri; build Play nanti memakai Play App Signing. Keystore disimpan di 2 tempat aman di luar repo | APK bertanda tangan berbeda tidak bisa saling memperbarui → harus uninstall (data lokal hilang bila belum di-backup) | Mencampur kanal tanpa rencana |
| **D-25** | **Patuh store sejak desain**: setiap butir `STORE-COMPLIANCE.md` dipetakan ke tahap ROADMAP dan dicek di checklist present | Siap terbit kapan saja (permintaan Fillian) tanpa membongkar fitur | Urus syarat store di akhir |
| **D-26** | **App iOS native ditunda** sampai masuk App Store: build & tanda tangan di CI macOS cloud (Codemagic / GitHub Actions macOS), dependency iOS lewat Swift Package Manager bila didukung plugin | Fillian tidak punya Mac; App Store mewajibkan build dengan Xcode 26 / iOS 26 SDK (STORE-COMPLIANCE A2); butuh Apple Developer US$99/tahun | Membangun iOS native di v1 |
| **D-27** | **Anggaran performa & praktik wajib** (§7): agregasi di SQL bukan loop Dart; daftar panjang `ListView.builder` + query berhalaman; widget `const`; provider sempit agar rebuild minimal; kerja berat (ekspor PDF/CSV besar, restore) di isolate (native) / web worker bila tersedia; token tema dibaca dari `ThemeExtension` (satu kali per build), bukan dicari ulang per widget | Performa = prioritas Fillian; Flutter Web di iPhone lebih sensitif terhadap kerja berlebih | Optimasi belakangan |
| **D-28** | **Warna kustom tanpa paksaan kontras**, tapi preset bawaan wajib lolos AA; editor menampilkan indikator keterbacaan; jalan keluar "Kembalikan tema bawaan" (juga lewat tahan logo 5 detik di layar kunci/awal bila tema membuat teks tak terbaca) | Kebebasan user (pola SmartWMS D-37) tanpa risiko user terkunci oleh tema yang tidak terbaca | Memblokir kombinasi warna tertentu |
| **D-29** | **Target selalu versi OS terbaru**: Android `compileSdk`/`targetSdk` = **API 37 (Android 17**, rilis 16 Jun 2026); app iOS native nanti di-build dengan **iOS 27 SDK / Xcode 27** (rilis 14 Sep 2026). **Versi minimum** (`minSdk`, iOS deployment target) diputuskan terpisah (PRD Q5) — target terbaru tidak berarti hanya jalan di OS terbaru. Konsekuensi API 37: di layar besar (≥ 600dp) sistem mengabaikan kunci orientasi & resize → tata letak wajib adaptif (STYLEGUIDE §8) | Permintaan Fillian (20 Des 2026). Target terbaru = perilaku & keamanan terbaru, di atas syarat minimum Play (API 36) dan Apple (iOS 27 SDK mulai Apr 2027) | Target minimum yang disyaratkan saja (perlu dinaikkan lagi tiap tahun) |
| **D-30** | **Fase 1 online (menggantikan D-02):** Flutter Web di Vercel dipakai di Android (Chrome) & iPhone (Safari, Home Screen); **Supabase = sumber data utama**. Fase 2: database lokal + sinkron (offline) + APK Android. Fase 3: store | Keputusan Fillian 25–26 Des: setup Android Studio memberatkan; data langsung sama di dua HP & aman di cloud; Supabase sudah dikenal (SmartWMS V1) dan **dipakai lagi sebagai server sinkron Fase 2** — tidak terbuang | v1 lokal tanpa backend (D-02); Firebase/Firestore (offline otomatis, tapi NoSQL menyulitkan laporan keuangan); Next.js PWA (ringan di web, tapi app store nanti harus ditulis ulang/dibungkus) |
| **D-31** | **Satu project Supabase** `kantong-kita`. Skema & policy sebagai migrasi SQL terversi di `supabase/migrations/`, diterapkan dengan Supabase CLI (`supabase link` + `supabase db push --remote`, tanpa Docker). Tidak ada perubahan skema lewat dashboard | Free plan: 2 project aktif per organisasi — project dev terpisah ditunda sampai ada pengguna lain. Migrasi terversi = bisa diulang & diaudit | Dua project dev/prod sekarang (memakan kuota); edit di dashboard (tidak terlacak) |
| **D-32** | **Auth email + password** (Supabase Auth). Fase pribadi: akun Fillian **dibuat lewat dashboard** (Authentication › Users › Add user, *auto confirm*) — aplikasi **tidak punya layar daftar**; lalu **pendaftaran publik dimatikan**. Lupa password = reset lewat dashboard. Layar daftar + reset password di app + SMTP sendiri baru saat ada pengguna lain (STORE-COMPLIANCE X5). Login Google/Apple ditunda | Paling sederhana untuk pemakaian sendiri, tanpa bergantung pada email bawaan Supabase (2 email/jam, hanya ke anggota tim); mematikan pendaftaran = orang lain tidak bisa membuat akun di project-mu. Tanpa login pihak ketiga, Sign in with Apple belum wajib | Magic link (tautan email terbuka di Safari, bukan di app Home Screen); Google login (memicu Apple 4.8); auth pihak ketiga/Clerk (ID teks → ubah skema & RLS, biaya ganda — dibahas 27 Des) |
| **D-33** | **Kepemilikan & RLS**: setiap tabel data punya `user_id uuid not null default auth.uid()` (FK `auth.users`, `on delete cascade`). RLS aktif di **semua** tabel; policy `select`/`insert`/`update` dengan `user_id = (select auth.uid())`; **tanpa policy delete** (hapus = soft delete `deleted_at`). Diuji skrip SQL user A vs B | Data keuangan per orang terisolasi di level database, walau anon key publik (pelajaran SmartWMS V1). Buku bersama (PRD D6) nanti → tabel `ledgers` (§6) | Filter `user_id` di aplikasi saja (bisa dilewati siapa pun yang memegang anon key) |
| **D-34** | **Lapisan repository**: UI → provider → antarmuka repository (domain) ← implementasi Supabase sekarang; implementasi lokal + sinkron di Fase 2 **tanpa mengubah UI**. Tanpa Realtime: data dimuat saat app dibuka, kembali aktif, dan tarik-untuk-segarkan; disimpan di memori (Riverpod) | Jalur migrasi ke perangkat (permintaan Fillian) jadi penggantian implementasi, bukan penulisan ulang. Tanpa Realtime = lebih ringan & hemat kuota | Memanggil Supabase langsung dari widget (migrasi Fase 2 = bongkar semua layar); Realtime (koneksi terus-menerus, belum perlu untuk satu user) |
| **D-35** | *(Fitur baru sejak 28 Des: lihat D-50 — hitungan sebagai fungsi Dart/SQL yang juga jalan di SQLite.)* **Agregasi di PostgreSQL**: saldo dompet/grup, ringkasan laporan, status anggaran dihitung oleh view/fungsi SQL (`security invoker`, RLS tetap berlaku) dan dipanggil lewat RPC — HP hanya menerima hasil ringkas. Daftar transaksi diambil berhalaman | Performa: tidak menarik ribuan baris ke HP untuk dijumlah; tetap D-15 (dihitung, tidak disimpan) | Menarik semua transaksi lalu menjumlah di Dart |
| **D-36** | **Ketahanan free plan**: project Free di-pause bila aktivitas database terlalu sedikit selama seminggu, dan Free tidak menyertakan backup otomatis → (1) pemakaian harian menjaga project aktif; (2) ekspor backup JSON/CSV dari app (D-12) + pengingat mingguan; (3) opsional `supabase db dump` berkala oleh Fillian. Keepalive otomatis hanya dibuat bila project pernah ter-pause | Mencegah data tidak bisa diakses/hilang tanpa biaya Pro (US$25/bulan) | Langsung Pro (biaya belum perlu untuk satu user) |
| **D-37** | **Kunci & konfigurasi**: Supabase URL + **publishable key** (`sb_publishable_…`; `supabase_flutter` 2.18 menandai `anonKey` deprecated) masuk build lewat `--dart-define-from-file=env/prod.json` (folder `env/` tidak di-commit; `env/example.json` di-commit tanpa nilai). Kunci ini memang publik dan **aman hanya karena RLS** (D-33). Service role / secret key **tidak pernah** ada di app, repo, atau CI | Repo publik; kunci rahasia bocor = seluruh data terbuka | Kunci di kode sumber (SmartWMS V1 pernah hardcode key) |
| **D-38** | **Model token**: peran warna = `enum ColorRole` (nama = kunci JSON), `AppColors` wajib lengkap; `AppTokens` = `ThemeExtension` berisi warna, bentuk, tipografi + kecerahan. **JSON profil toleran**: boleh sebagian (hanya beda dari preset dasar), nilai rusak memakai nilai preset, angka dipotong ke rentang editor — tidak pernah melempar error. `ThemeData` dibangun sekali per tema lewat provider | Editor (6a) cukup mengulang `ColorRole.values`; profil lama/rusak tidak bisa membuat app gagal dibuka (D-28); test kontras mengulang daftar pasangan yang sama dengan indikator editor | Satu field per warna tanpa enum (editor & JSON harus ditulis ulang per field); `fromJson` ketat (profil rusak = crash) |
| **D-39** | **Ikon app & penanda data user**: tampilan app memakai Phosphor (MIT) — **font ikon dibundel sendiri** (`assets/fonts/phosphor/`, thin/light/regular/bold/fill) dengan `IconData` `const` di registri `AppIcon` (font ikon di-tree-shake saat build). Paket `phosphor_flutter` 2.1.0 ditolak karena gagal dikompilasi di Flutter 3.50 (`IconData` jadi `final class`). Data user (kategori, grup dompet, dompet, target, utang) memakai kolom `icon` teks: **emoji** disimpan apa adanya (satu grafem, diketik dari keyboard HP), **ikon** disimpan `ph:<nama AppIcon/katalog>`; nilai tak dikenal tampil sebagai ikon cadangan, tidak error. Font dibundel sebagai bobot statis (bukan variable) karena `FontWeight` tidak menggerakkan sumbu `wght` | Permintaan Fillian ("[emot mobil] Maintenance Mobil", semua data boleh emoji, pilih lewat keyboard); satu kolom cukup untuk dua jenis penanda tanpa migrasi; set ikon bisa diganti di satu file | Ikon Material bawaan (kesan Google); pemilih emoji di app (menambah ukuran); kolom terpisah emoji/ikon |
| **D-40** | **View saldo** (Tahap 2b-2): `wallet_balances` (per dompet, termasuk yang diarsipkan), `wallet_group_balances` (per grup & mata uang), `balance_totals` (per mata uang). Rumus: saldo awal + income − expense + adjustment; transfer: asal −(amount + fee), tujuan +amount. Transaksi/dompet ber-`deleted_at` tidak dihitung. **Ikut dijumlah per dompet** (permintaan Fillian 27 Des, migrasi `…000400`): kolom `wallets.include_in_total` (default true); total grup & total hanya menjumlah dompet yang ikut; setiap kali status arsip berubah, nilainya kembali ke bawaan (diarsipkan → tidak ikut, dikeluarkan → ikut) lewat trigger, sesudahnya bebas diubah user (app mengirim arsip & pilihan ini sebagai aksi terpisah). Semua `security_invoker = true`, hanya `select` untuk `authenticated`, anon tanpa akses | D-15 & D-35; `security_invoker` wajib agar RLS tabel asal berlaku (tanpa itu view berjalan dengan hak pemilik dan bocor antar-user); biaya transfer dihitung sekali di dompet asal | Fungsi RPC per angka (lebih banyak panggilan); kolom saldo tersimpan (bisa basi) |
| **D-41** | **Data bawaan lewat RPC sekali jalan** `seed_defaults(p_group_names, p_categories)` (Tahap 2c-1): `security invoker` (RLS & `user_id` bawaan berlaku), satu transaksi, kunci baris `user_settings`, berhenti bila `onboarded_at` sudah terisi, kategori `on conflict (user_id, system_key) do nothing`, batas 5 grup / 60 kategori, hanya `authenticated`. Nama dikirim app dalam bahasa aktif; kategori bawaan ditampilkan dari `system_key` | Atomik (tidak ada setengah-jadi bila koneksi putus); dipanggil dua kali dari dua HP tetap aman; data bawaan yang dihapus/diubah user tidak muncul lagi | Insert satu per satu dari app (tidak atomik); trigger saat akun dibuat (nama tidak bisa ikut bahasa app) |
| **D-42** | **Warna penanda kantong/grup** (Tahap 2c-3b): kolom `color_token` menyimpan **nama peran warna** `chart1`…`chart12` (bukan hex), `null` = tanpa warna. Tema menambah `chart7`…`chart12`; warna asli diambil dari tema aktif. **Katalog ikon** penanda = enum `CatalogIcon` (63 ikon, 4 ketebalan, `const` agar tree-shake), terpisah dari `AppIcon` (ikon tampilan app); nilai tersimpan `ph:<nama enum>` | Warna ikut berganti di Midnight/Daylight dan editor tema, tanpa migrasi data; nilai tak dikenal tampil tanpa warna. Katalog terpisah supaya ikon app bisa diganti tanpa mengubah penanda milik user | Hex tersimpan (tidak ikut tema, kontras tidak terjamin); memakai `AppIcon` untuk penanda (nama terkunci ke kebutuhan tampilan app) |
| **D-43** | **Kantong bertransaksi tidak bisa dihapus** (Tahap 2c-3b-2, keputusan Fillian): app memeriksa dulu (`hasTransactions`, satu baris) lalu menawarkan **Arsipkan**; database menjaga aturan yang sama dengan trigger `wallets_delete_guard` (soft delete ditolak bila masih ada transaksi aktif sebagai asal/tujuan, errcode 23503 → `RepositoryFailure.invalid`). Saldo awal kartu kredit diisi sebagai **tagihan** dan disimpan minus (`openingBalanceFromInput`) | Riwayat & laporan tidak berubah diam-diam; dua HP / app lama tetap terjaga oleh database | Hapus beserta transaksi (laporan lama berubah); hanya cek di app (bisa lolos saat dua HP) |
| **D-44** | **Kelola grup lewat RPC** (Tahap 2c-3c): hapus grup = `delete_wallet_group(id)` — kantong (termasuk diarsipkan) jadi tanpa grup + grup di-soft-delete dalam **satu transaksi**; urutan = `reorder_wallet_groups(ids[])` — satu permintaan untuk semua grup. Keduanya `security invoker` (RLS berlaku), anon dicabut; grup tak ada → `P0002` → `notFound`. Urutan baru tampil langsung (optimistis), gagal → kembali | Atomik (tidak ada keadaan setengah jadi) & hemat permintaan — sesuai prinsip performance first | Dua update dari app (bisa setengah jadi); satu `update` per grup saat menggeser (N permintaan) |
| **D-45** | **Kelola kategori lewat RPC** (Tahap 2c-4): `delete_category(id)` — soft delete kapan pun (keputusan Fillian), sub-kategori naik jadi kategori utama; `set_category_archived(id, archived)` — arsip induk ikut sub-kategorinya, sub yang keluar arsip ikut mengeluarkan induknya. Satu transaksi, `security invoker`, anon dicabut. `validate_category` kini mengabaikan baris terhapus. Kategori bawaan yang namanya tidak diubah tetap memakai `system_key` (nama ikut bahasa app); begitu diganti, `system_key` dikosongkan | Transaksi lama tetap merujuk kategorinya; tidak ada sub-kategori yatim / tersembunyi; hemat permintaan | Larang hapus kategori terpakai (ditolak Fillian); hapus induk ikut menghapus sub (data hilang diam-diam) |
| **D-46** | **Penyesuaian saldo** (Tahap 2d-1, keputusan Fillian): user mengisi **saldo sebenarnya**, app menyimpan **selisihnya** (`amount` = sebenarnya − saldo app; kartu kredit = tagihan, minus). Kolom `affects_balance` (hanya boleh `false` untuk penyesuaian): `false` = hanya catatan, diabaikan `wallet_balances` | User tidak perlu menghitung; catatan rekonsiliasi bisa disimpan tanpa mengubah saldo | Isi selisih manual (rawan salah hitung); penyesuaian selalu mengubah saldo (ditolak Fillian) |
| **D-47** | **Urutan kategori** (Tahap 2c-4b): RPC `reorder_categories(p_ids)` menyimpan `sort_order` = posisi di array, untuk satu kelompok saudara saja (kategori utama satu jenis, atau sub satu induk); urutan dibandingkan antar-saudara (`CategoryTree`), jadi nomor induk & sub boleh sama | Tahan & geser = satu permintaan, atomik; pola sama dengan `reorder_wallet_groups` (D-44) | Update per baris dari app (banyak permintaan, bisa setengah jalan); urutan global satu deret (menggeser satu kategori mengubah semua) |
| **D-48** | **Tombol kembali di web** (Fillian 28 Des, revisi 2): `InAppBackRouteInformationProvider` membungkus provider go_router dan menjaga riwayat browser **sama dengan tumpukan halaman**: buka halaman = entri baru; tutup halaman di app (← / Simpan) = `history.back()`; tombol kembali HP = browser mundur, go_router memulihkan halaman dari isi entri; pindah antar-menu bawah selain Beranda & halaman masuk (splash/login/onboarding) = **ganti** entri | Kembali = naik satu tingkat, dari menu mana pun → Beranda → keluar app; alamat di browser tetap benar | Bawaan Router (pop pun menambah entri → tombol kembali menelusuri jejak); riwayat *satu entri* (`selectSingleEntryHistory`, percobaan 1 — gagal di Chrome: entri yang dibuat ulang tanpa ketukan user dilewati, kembali kedua langsung keluar app); `routerNeglect` (tidak ada riwayat → langsung keluar). Native Android/iOS tidak memakai pembungkus ini; `PopScope` di `AppShell` (menu lain → Beranda) untuk native |
| **D-49** | **Saldo kantong per tanggal** (Tahap 2d-2b): RPC `wallet_balance_on(p_wallet_id, p_day)` = saldo awal kantong + pergerakan s.d. akhir `p_day` dengan aturan **sama persis** view `wallet_balances` (transfer keluar −(nominal+biaya), masuk +nominal, penyesuaian hanya bila dihitung); security invoker | Saldo awal bulan di halaman kantong (dan dasar grafik saldo) dihitung database dalam satu permintaan, konsisten dengan saldo di layar Kantong | Hitung di app dari semua transaksi sesudah bulan itu (banyak data); simpan saldo harian (tabel turunan yang harus dijaga) |
| **D-50** | **Tetap Fase 1 dulu, tapi setiap fitur baru disiapkan untuk offline** (keputusan Fillian 28 Des, pilihan A — offline + APK tetap Tahap 8): (1) hitungan baru (ringkasan, statistik, laporan, status anggaran) ditulis sebagai **fungsi domain Dart murni** yang diberi data per periode (pola `WalletFlow`, `dailyBalances`, `expenseByCategory`) atau SQL yang juga jalan di SQLite — bukan logika yang hanya ada di PostgreSQL; (2) RPC/trigger/view baru hanya bila perlu (keamanan/konsistensi) dan **wajib dicatat** di §6 "Aturan server yang disalin ke drift"; (3) layar tetap hanya lewat repository & provider (D-34). Target Fase 2: APK berjalan penuh **tanpa internet** (database lokal drift jadi sumber UI, sinkron saat online) | Fillian ingin app nanti offline & lokal tanpa mengulang dari awal; menunda offline tetap boleh asal tidak menumpuk logika khusus server | Majukan offline ke sesudah 2d (pilihan B, ditolak Fillian); terus menambah agregasi di PostgreSQL (D-35) tanpa catatan → porting besar di Tahap 8a |
| **D-51** | **Dua versi selama Fase 2 belum ke iOS** (keputusan Fillian 28 Des): **web (online, Vercel)** tetap dirilis & dipelihara untuk iPhone; **APK (offline, drift)** untuk Android. Satu kode Flutter, beda implementasi repository (D-34). Cara iOS offline dicari kemudian | iPhone belum bisa dipasang APK; web sudah jalan di kedua HP | Hanya APK (iPhone tidak bisa pakai); hanya web (tidak bisa offline) |
| **D-52** | **Awal bulan bisa diatur** (Tahap 2d-2c-1, keputusan Fillian 28 Des): `user_settings.month_start_day` 1–28 (bawaan 1), per akun di server. Periode **dinamai menurut bulan akhirnya** — awal 28 → "Desember" = 28 Nov–27 Des. Hitungan periode di Dart (`TransactionMonth`, D-50); berlaku di tab Transaksi & halaman kantong; layar ingat posisi relatif (0 = periode berjalan) saat awal diubah | Gaya Money Manager / periode gajian; ≤28 agar setiap bulan (Februari) punya tanggal itu | Dinamai menurut bulan awalnya; disimpan per HP (beda di tiap HP); tanggal 29–31 (perlu aturan "akhir bulan") |
| **D-53** | **Tab Harian \| Kalender** (Tahap 2d-2c-2, keputusan Fillian 28–29 Des) di bawah judul periode, di tab Transaksi & halaman kantong; pilihan tab hanya di layar (tidak disimpan), tetap saat ganti periode. Kalender: minggu Senin–Minggu menutup periode (`calendarWeeks`, Dart murni — D-50), kotak di luar periode pudar & tidak bisa diketuk; masuk/keluar per tanggal ringkas tanpa "Rp" (`formatRupiahCompact(withSymbol: false)`); tanggal terpilih bawaan = hari ini (atau hari terakhir periode lampau). "Catat di tanggal ini" → `/transaction/new?date=…&wallet=…` (tanggal depan/rusak diabaikan, kantong arsip diabaikan) | Satu tempat melihat pola harian sebulan; angka penuh tidak muat di kotak ±50dp | Hanya titik penanda; angka penuh mengecil; kalender hanya di tab Transaksi |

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
│  ├─ supabase/                    # klien, sesi, pemetaan error (Fase 1, D-30)
│  ├─ db/                          # drift: database lokal (Fase 2, D-03)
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
web/                               # index.html, manifest (PWA), ikon, vercel.json (D-23)
supabase/
├─ config.jsonc                  # konfigurasi CLI lokal (Supabase CLI v3)
├─ migrations/                     # YYYYMMDDHHMMSS_nama.sql (format wajib CLI, D-31)
└─ tests/                          # rls_*.sql (D-33)
assets/fonts/                      # font dibundel (ttf statis) + OFL.txt per font (D-10, D-39)
env/example.json                   # contoh konfigurasi tanpa nilai (D-37); env/*.json lain tidak di-commit
.github/workflows/ci.yml           # format + analyze + test (+ build web)
```

Aturan lapisan: `presentation` → `application` (provider) → `domain` (model murni) ← `data`
(repository: Supabase di Fase 1, lokal + sinkron di Fase 2 — D-34). `presentation` tidak mengimpor `data`.

## 4. Skema Data

Fase 1 di PostgreSQL (Supabase); struktur yang sama dipakai drift di Fase 2. Uang `bigint` (D-05).
Kolom wajib setiap tabel data (disingkat **[S]**, D-04, D-33): `id uuid PK` (dibuat app, default
`gen_random_uuid()`) · `user_id` (default `auth.uid()`) · `created_at` · `updated_at` (trigger) ·
`deleted_at` (null = aktif).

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
| `user_settings` [S] | bahasa, mata uang dasar, tanggal backup terakhir | Satu baris per user (Fase 1, di server) |
| `app_settings` (lokal) | kunci app aktif, perangkat ini | Per perangkat; di web disimpan di penyimpanan browser |

Index minimal (semua diawali `user_id`): `transactions (user_id, occurred_on)`, `transactions (wallet_id, occurred_on)`,
`transactions (category_id, occurred_on)`; partial index untuk baris aktif (`deleted_at IS NULL`).

## 5. Alur Penting

**Simpan transaksi** (Fase 1): validasi di `domain` → insert lewat repository Supabase → provider
terkait di-invalidate → Beranda/daftar/laporan memuat ulang ringkasan (D-34, D-35). Operasi
multi-baris (pelunasan utang, generate berulang) lewat satu fungsi SQL agar atomik.

**Transfer + biaya**: satu baris `transfer` (`amount`, `fee`); saldo asal berkurang `amount + fee`,
tujuan bertambah `amount`; biaya ditampilkan sebagai pengeluaran kategori "Biaya admin" di laporan.

**Restore backup** (D-12): baca file → cek `format_version` & `schema_version` (lebih baru dari app →
tolak dengan pesan "perbarui aplikasi") → pratinjau jumlah per tabel → konfirmasi → dalam satu
transaksi: kosongkan tabel, isi dari file → selesai. Gagal di tengah = rollback, data lama utuh.

## 6. Rencana Fase 2: Offline + Sinkron

- Server tetap **Supabase project yang sama** (D-30, D-31); data Fase 1 langsung jadi sumber sinkron.
- drift di perangkat (D-03) jadi sumber data UI; implementasi repository diganti (D-34).
- Tambah tabel `ledgers` + `ledger_members` dan kolom `ledger_id` (migrasi lokal mengisi satu buku
  default) → RLS berbasis keanggotaan buku.
- Last-write-wins per baris memakai `updated_at` (D-04) + `server_updated_at` sebagai kursor pull.
- Syarat store akun (hapus akun di app + web) **sudah berlaku sejak Fase 1** karena ada login (STORE-COMPLIANCE §5).
- **APK tanpa internet** (D-50): drift jadi sumber UI; operasi tulis dicatat lokal lalu dikirim saat online; versi web
  tetap butuh internet untuk dibuka (Vercel).
- **Dua versi** (D-51): web online tetap untuk iPhone, APK offline untuk Android — dari kode yang sama.

### Aturan server yang disalin ke drift (D-50)
Semua aturan ini sekarang dijaga PostgreSQL; di Tahap 8a harus ada padanannya di database lokal (trigger/CHECK
SQLite atau validasi di repository lokal), dengan test yang sama. **Tambahkan baris setiap kali membuat
RPC/trigger/view baru.**

| Aturan server (migrasi) | Isi | Padanan lokal (8a) |
|---|---|---|
| `set_updated_at` (…0100) | `updated_at` diisi tiap baris berubah | diisi repository lokal; `server_updated_at` untuk kursor pull |
| `validate_transaction` + CHECK (…0100, …0900) | tipe ↔ kategori sejenis, transfer beda kantong & tanpa kategori, biaya ≥ 0, penyesuaian tanpa kategori | trigger SQLite / validasi repository |
| `validate_category` (…0100) | sub hanya satu tingkat, jenis sama dengan induk | sama |
| `wallet_balances`, `wallet_group_balances`, `balance_totals` (…0300, …0400, …0900) | saldo = awal + arus (transfer asal −(nominal+biaya), tujuan +nominal, penyesuaian hanya bila dihitung); ikut dijumlah | view SQLite (rumus sama) atau `WalletFlow` |
| `wallet_balance_on` (…20261228000100) | saldo akhir suatu tanggal | query SQLite / `WalletFlow` + saldo awal |
| `wallet_archive_default` (…0400) | arsip → tidak ikut dijumlah, keluar arsip → ikut | repository lokal |
| `wallet_delete_guard` (…0600) | kantong bertransaksi tidak bisa dihapus | repository lokal |
| `delete_wallet_group`, `reorder_wallet_groups` (…0700) | hapus grup → kantong ke Tanpa grup; urutan grup | transaksi SQLite |
| `delete_category`, `set_category_archived` (…0800), `reorder_categories` (…1000) | hapus induk → sub naik jadi induk; arsip; urutan | transaksi SQLite |
| CHECK `month_start_day` 1–28 (…20261228000200) | awal periode bulan per akun, bawaan 1 | CHECK SQLite + nilai dari server saat sinkron |
| `handle_new_user`, `seed_defaults` (…0500) | data awal user baru (kategori & kantong bawaan) | tetap di server (saat daftar, butuh online) |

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
  return ref.watch(transactionRepositoryProvider).watchByDay(day); // Fase 1: Supabase; Fase 2: drift
}
```

### Database
- Nama tabel & kolom `snake_case`, tabel jamak.
- Fase 1: migrasi = file `supabase/migrations/YYYYMMDDHHMMSS_nama.sql` baru (tidak mengedit file lama) + skrip uji RLS bila menambah tabel.
- Fase 2: migrasi drift `schemaVersion` naik + test migrasi; skema lokal & server berubah bersamaan.
- Operasi multi-baris (pelunasan utang, restore, generate berulang) dalam **satu transaksi**.
- Agregasi (saldo, laporan, anggaran) di SQL, bukan loop Dart (D-27).

### Performa (D-27)
- Target: 60 fps scroll daftar 10.000 transaksi di HP kelas menengah. Fase 1 (web): muat pertama & muat berikutnya diukur di Chrome Android dan Safari iPhone (PRD §6).
- Ukur dengan Flutter DevTools (profile mode) di setiap tahap UI; regresi performa = bug.
