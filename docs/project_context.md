# Project Context — Kantong Kita

> Snapshot state aplikasi **saat ini**. Bukan riwayat (riwayat: `development-journal.md`).
> Setiap update wajib mengecek SEMUA section agar tetap akurat & tidak kontradiktif bila dibaca
> tanpa konteks chat (`chat-rule.md` §8).
> Terakhir diupdate: 29 Desember 2026 — Tahap 2d-2c-2 tab Harian | Kalender di tab Transaksi & halaman kantong (D-53); 2d-2c-1 ✅ awal bulan bisa diatur (Pengaturan › Periode bulan, D-52); dua versi web (iPhone) + APK offline (Android) (D-51); Tahap 2d-2b ✅ halaman per kantong (ringkasan, riwayat, Sesuaikan saldo, grafik saldo, per kategori); keputusan D-50: semua fitur disiapkan untuk offline (APK tanpa internet di Tahap 8); 2d-2b-1 halaman per kantong ✅; 2d-2a tab Transaksi + ubah/hapus + tombol kembali HP ✅; berikutnya 2d-2c Kalender/Bulanan; tinggal uji iPhone (login 1d + review preset 2a)

---

## 1. Ringkasan

Pencatatan keuangan pribadi + usaha dalam satu aplikasi (pemisahan lewat grup dompet), tampilan
futuristik flat yang bisa dikustom penuh. **Fase 1 (sekarang): Flutter Web di Vercel untuk Android &
iPhone + Supabase (login email)**; Fase 2: offline + APK; Fase 3: store. ID: `id.kantongkita.app`.
Status: **login email jalan (Tahap 1d); sistem token tema dasar (2a-1); belum ada fitur keuangan.**

| Dokumen | Isi |
|---|---|
| `PRD.md` | Scope v1, keputusan Fillian 19 Des, pertanyaan terbuka Q1–Q9 |
| `ARCHITECTURE.md` | Keputusan D-01–D-41 (D-30 = Fase 1 online, D-38 = model token, D-39 = ikon & penanda emoji), skema, rencana Fase 2, konvensi |
| `ROADMAP.md` | Tahap 0–9, masing-masing diakhiri STOP |
| `STYLEGUIDE.md` | Registri token (warna/bentuk/font), preset Midnight & Daylight (titik awal disetujui 27 Des), aturan teks minim |
| `STORE-COMPLIANCE.md` | Syarat Play, App Store, regulasi + status; syarat yang aktif bila sinkron/AI ditambah |
| `chat-rule.md` | Pola kerja Fillian × Claude |

## 2. Features Completed

- **Login** (Tahap 1d): email + password Supabase Auth, sesi tersimpan, keluar; pesan error (password salah, belum konfirmasi, terlalu banyak percobaan, tanpa koneksi). Akun hanya dibuat lewat dashboard; **pendaftaran publik dimatikan** (dicek: API signup ditolak). Teks dari ARB id/en (2a-3); tampilan dari token tema (2a-1).
- **Menu bawah** (Tahap 2a-4a): Beranda · Transaksi · ＋ · Laporan · Lainnya lewat go_router + guard login; label selalu tampil (gaya Bank Jago), menu aktif ungu tanpa latar pil; ＋ 60dp mengapung melewati garis atas menu. **Tarik ke bawah** di halaman menu = muat ulang app (versi terbaru dari Vercel), sesi & bahasa tetap. Laporan masih "Segera hadir"; ＋ membuka halaman penuh **Catat transaksi** (2d-1e: baris tanggal mingguan SEN…MIN bergaya kartu berpita, Keluar/Masuk/Transfer, lalu satu baris kolom isian yang menampilkan kolom aktif saja — Nominal, Kategori | Tag nonaktif, Kantong, Catatan — digeser/titik penanda untuk pindah; area input bawah mengikuti kolom aktif — keypad kalkulator yang mengisi ruang, kartu kategori → kartu sub, kartu kantong, tombol Simpan untuk Catatan). Penyesuaian saldo belum punya pintu masuk (nanti di halaman per kantong).
- **Tab Transaksi** (2d-2a, 2d-2c): ‹ periode › (rentang kecil bila awal bulan ≠ 1), tab **Harian | Kalender**, ringkasan Pemasukan | Pengeluaran | Selisih. Harian = **satu kartu per hari** (kepala tanggal berlatar beda, jarak antar-hari), baris berjam dengan garis timeline (ketuk = ubah, geser kiri = hapus + Urungkan). Kalender = kartu grid Senin–Minggu, masuk/keluar per tanggal disingkat (`125rb`), ketuk tanggal → daftar hari itu di bawah + "Catat di tanggal ini". **Halaman kantong** (2d-2b, ketuk kantong di Lainnya › Kantong): kartu saldo (ketuk = Sesuaikan saldo), ‹ periode ›, tab Harian | Kalender, ringkasan arus; Harian juga grafik saldo harian + donat pengeluaran per kategori.
- **Lainnya** (Tahap 2a-4b): kotak Anggaran/Berulang/Utang/Target ("Segera hadir") + Pengaturan (bahasa per HP; **tanggal mulai bulan** 1–28 per akun, angka tampil di kanan; opsi dalam satu grup dipisah garis — periode dinamai bulan akhirnya, mis. awal 28 → "Des" = 28 Nov–27 Des, berlaku di tab Transaksi & halaman kantong; email, Keluar) + Tentang (versi, Lisensi).
- Layar sementara "Beranda" (nama app + email) — Beranda asli di Tahap 2d.
- **Tema token** (Tahap 2a-1): registri peran warna + bentuk + tipografi, preset Midnight (gelap) & Daylight (terang), tema awal ikut HP, semua komponen Material dasar dibangun dari token (flat). JSON profil tema siap untuk editor 6a. Font Space Grotesk (judul & angka) + Plus Jakarta Sans (isi) dibundel; ikon app Phosphor (font dibundel sendiri) lewat `AppIcon`, ketebalan dari token (2a-2).
- **Bahasa** (Tahap 2a-3): Indonesia + Inggris lewat ARB; bahasa awal ikut HP (HP Inggris → Inggris, lainnya → Indonesia); pilihan disimpan per HP. Pemilih bahasa menyusul di Pengaturan (2a-4).
- **Logo** kantong (uang berantakan masuk kantong rapi) — ikon web, maskable, iPhone, favicon; nama ikon "Kantong Kita".
- **Onboarding** (Tahap 2c-2): login pertama → "Selamat datang · Buat kantong pertamamu" (nama, jenis, saldo awal dengan titik ribuan otomatis) → grup Pribadi + Usaha Sampingan, 22 kategori bawaan, kantong pertama; bisa dilewati. Data tersimpan di Supabase.
- **Lainnya › Kantong** (Tahap 2c-3a): total, kantong per grup + total grup, Tanpa grup, Diarsipkan (terlipat). Tambah/ubah kantong & kelola grup menyusul (2c-3b, 2c-3c).

## 3. Features Planned

v1: PRD §5.A (pencatatan & uang), §5.B (tampilan & personalisasi), §5.C (data, keamanan, platform).
Urutan: `ROADMAP.md`. Kandidat setelah v1: PRD §5.D (sinkron, AI, iOS native, input cepat, scan
struk, buku bersama, widget, impor, tata letak Beranda kustom).

## 4. Database Architecture

Supabase project **`kantong-kita`** (ref `zqexkyivrtoeabivsikw`, region Singapore, PostgreSQL 17, Free).
Migrasi yang sudah di-push (`npx supabase db push --remote`):

| File | Isi |
|---|---|
| `20261227000100_core.sql` | Tabel `user_settings` (dibuat otomatis lewat trigger `on_auth_user_created`), `wallet_groups`, `wallets`, `categories`, `transactions`; trigger `updated_at`; validasi kategori (sub 1 tingkat, jenis sama induk) & transaksi (jenis kategori cocok, transfer mata uang sama); foreign key gabungan `(id, user_id)` agar baris hanya merujuk data milik user yang sama |
| `20261227000200_rls.sql` | RLS semua tabel; policy select/insert/update `user_id = (select auth.uid())`; hak DELETE dicabut (soft delete); anon tanpa akses |
| `20261227000300_balances.sql` | Di-push 27 Des (2b-2). View saldo `wallet_balances`, `wallet_group_balances`, `balance_totals` (`security_invoker`, hanya baca, D-40) |
| `20261227000400_include_in_total.sql` | Di-push 27 Des. Kolom `wallets.include_in_total` + trigger arsip → default tidak ikut; total grup & total memakai pilihan ini |
| `20261227000500_onboarding.sql` | Di-push 27 Des (2c-1). `user_settings.onboarded_at` + RPC `seed_defaults` (grup & kategori bawaan, sekali jalan, D-41) |
| `20261228000200_month_start_day.sql` | 2d-2c-1. `user_settings.month_start_day` smallint 1–28 bawaan 1 (D-52); uji `supabase/tests/month_start_day.sql` |

Uji: `supabase/tests/onboarding.sql` (7 skenario, lulus di PostgreSQL uji & Supabase) · `supabase/tests/balances.sql` (12 skenario saldo & ikut dijumlah, lulus di PostgreSQL uji Claude & Supabase 27 Des) · `supabase/tests/rls_core.sql` (13 skenario) — **lulus** di Supabase (27 Des) dan di PostgreSQL uji workspace Claude.
Belum ada: `budgets`, `recurring_rules`, `debts`, `goals`, `theme_profiles`, fungsi laporan (tahap berikutnya).
Uang `bigint` satuan terkecil; `transactions.amount` > 0 kecuali `adjustment` (boleh negatif).

## 5. File Structure

```
.github/workflows/ci.yml     # format, analyze, test, build web
supabase/                    # config.jsonc, migrations/ (2 file), tests/rls_core.sql
android/ ios/                # hasil flutter create (ios/ & android/ belum dipakai di Fase 1)
docs/                        # dokumen proyek
env/example.json             # contoh konfigurasi; env/prod.json (URL + publishable key) ada di PC, diabaikan git
lib/main.dart                # baca AppConfig → Supabase.initialize → ProviderScope
lib/app/                     # app.dart (MaterialApp.router; tema, bahasa), home_placeholder_screen.dart, splash_screen.dart
lib/app/router/              # app_routes (alamat), app_router (routerProvider + authRedirect)
lib/app/shell/               # app_shell (AppShell + AppNavBar), shell_tab, placeholder_screen, add_sheet
lib/app/theme/               # color_role, app_colors, app_shape, app_typography, app_tokens (ThemeExtension), presets, contrast, app_theme (buildThemeData), token_text_scale, theme_providers, icon_weight, app_icons (AppIcon + TokenIcon)
lib/app/licenses.dart        # lisensi OFL font & MIT ikon → LicenseRegistry
lib/app/l10n/                # app_language (AppLanguage, resolveAppLocale), l10n (context.l10n), language_store, language_providers
lib/l10n/                    # app_id.arb (template), app_en.arb, app_localizations*.dart (hasil generate, di-commit)
l10n.yaml                    # konfigurasi gen-l10n
assets/brand/                # logo SVG sumber
assets/fonts/                # space_grotesk/, plus_jakarta_sans/ (ttf statis + OFL.txt), phosphor/ (5 font ikon + LICENSE.txt)
lib/features/more/            # more_screen (Lainnya), more_feature, coming_soon_screen
lib/features/wallets/         # domain (WalletGroup, Wallet, WalletOverview, WalletRepository) · data (wallet_rows, SupabaseWalletRepository) · application (walletRepositoryProvider, walletOverviewProvider) · presentation (WalletsScreen, WalletFormScreen, GroupFormScreen, ManageGroupsScreen, wallet_kind_view)
lib/features/categories/      # domain (Category, CategoryRepository) · data (category_rows, SupabaseCategoryRepository) · application · presentation (CategoriesScreen, CategoryFormScreen) · domain category_tree
lib/features/transactions/    # domain (Transaction, TransactionInput, TransactionRepository) · data (transaction_rows, SupabaseTransactionRepository) · application · presentation (TransactionFormScreen)
lib/features/onboarding/      # domain (DefaultCategory 22 bawaan, categoryDisplayName, OnboardingRepository) · data (RPC seed_defaults) · application (onboardingStatusProvider, OnboardingController) · presentation (OnboardingScreen)
lib/core/data/repository_exception.dart   # RepositoryFailure, guardRepository
lib/core/marker/                         # marker (emoji / ikon ph:<nama>, D-39), marker_view, marker_color (D-42), marker_picker, marker_color_picker, marker_name_row, marker_labels
lib/features/settings/        # settings_screen, month_start_sheet, about_screen, app_version; domain/data/application: SettingsRepository (awal bulan, user_settings)
lib/core/config/app_config.dart
lib/core/platform/reload_app*.dart   # muat ulang app (web: location.reload, lainnya: kosong)
lib/core/money/                      # currency, money, money_format (formatRupiah…), money_parse (parseRupiahInput), rupiah_input_formatter (titik ribuan saat mengetik)
lib/core/time/calendar_date.dart     # CalendarDate, monthRange, occurredNow (D-16)
lib/core/widgets/                    # pull_to_refresh, app_button, amount_text, stat_tile, empty_state
lib/features/auth/           # domain (AppUser, AuthRepository) · data (SupabaseAuthRepository) · application (providers, AuthController) · presentation (SignInScreen)
test/widget_test.dart        # alur masuk/keluar dengan repository palsu
test/features/auth/map_auth_error_code_test.dart
test/app/theme/                # tokens_json, presets_contrast (AA), app_theme, app_icons
test/app/licenses_test.dart
test/app/l10n/app_language_test.dart   # aturan bahasa HP, kunci ARB id = en
test/app/router/auth_redirect_test.dart # guard login & onboarding
test/support/fake_repositories.dart     # FakeOnboardingRepository, FakeWalletRepository (memori)
web/                         # index.html, manifest.json (Kantong Kita), vercel.json, ikon
analysis_options.yaml  pubspec.yaml  .gitignore  .gitattributes  README.md
```
Struktur kode target: `ARCHITECTURE.md` §3.

## 6. Environment

| Hal | Nilai |
|---|---|
| Flutter / Dart | Flutter **3.50.3** stable (di `C:\dev\flutter`); Dart ikut Flutter |
| UI library | `material_ui` (pengganti `package:flutter/material.dart` yang deprecated di 3.50) |
| Android Studio | **Tidak dipakai di Fase 1**; dibutuhkan (atau CI) di Fase 2 untuk APK |
| Android targetSdk / minSdk | Untuk Fase 2: target **37** (D-29); minSdk menunggu PRD Q5 |
| Web | Vercel project `kantong-kita` (akun Fillian), deploy manual: `flutter build web --release --dart-define-from-file=env/prod.json` → `npx vercel deploy build/web --prod` (bila ditanya, *link to existing project* → kantong-kita); repo **tidak** dihubungkan ke Vercel (D-23). Terbuka dari ikon di Android & iPhone; Fillian menilai muatnya cepat (27 Des) |
| Backend | Supabase Free, project `kantong-kita`; Supabase CLI **v3** via `npx supabase` (`config.jsonc`; perintah ke project wajib `--remote`) |
| Perangkat uji | Android (Chrome) + iPhone (Safari) milik Fillian |
| CI | GitHub Actions: format, analyze, test, build web — **hijau** (commit `e096464`) |

## 7. Libraries

Terpasang: `material_ui` ^1.14.0, `supabase_flutter` ^2.18.6, `flutter_riverpod` ^3.5.0, `shared_preferences` ^2.5.6, `go_router` ^18.1.1, `package_info_plus` ^10.2.2, `http` ^1.6.0 (jenis error jaringan), `intl` (versi dari SDK), `flutter_localizations` (SDK), `flutter_lints`, `cupertino_icons` (bawaan template). Dart SDK constraint `^3.14.3`. Rencana (versi
dicek saat dipasang): `riverpod_generator` (opsional), `go_router`,
`intl`, `uuid`, library grafik & PDF (Tahap 4); `drift` di Fase 2.

## 8. Known Issues / Open Questions

- PRD Q1 (elemen desain terkunci) menunggu Fillian. Q2: preset disetujui sebagai titik awal (27 Des); review akhir di kedua HP setelah font dibundel (2a-2).
- PRD Q5 (versi minimum Android/iOS) baru relevan di Fase 2.
- Paket UI pihak ketiga yang masih memakai Material lama mungkin butuh *compatibility bridge* `material_ui` — dicek saat memasang paket (mis. grafik, Tahap 4a).
- Ukuran build web: `main.dart.js` ±1,8 MB + mesin render ±4–7 MB (wasm); waktu muat belum diukur dengan angka — ditinjau ulang di Tahap 6b.
- URL deployment unik (`…-fillians-projects.vercel.app`) berganti tiap deploy dan kemungkinan dilindungi login Vercel; pakai domain produksi project.
