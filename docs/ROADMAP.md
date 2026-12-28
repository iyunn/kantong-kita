# ROADMAP — Kantong Kita

> Urutan kerja. **Setiap tahap berdiri sendiri dan diakhiri STOP** — Claude berhenti, Fillian apply +
> tes di Android & iPhone + push, lalu konfirmasi sebelum tahap berikutnya (`chat-rule.md` §3).
> Langkah setup/instalasi di dalam satu tahap juga diberikan **satu per satu**, menunggu konfirmasi.
> Repo: `github.com/iyunn/kantong-kita` (publik)
> Status: ⬜ belum · 🚧 dikerjakan · ✅ selesai · ⏸ ditunda
> Terakhir diupdate: 27 Desember 2026 — 2a-1 ✅, 2a-2 ✅, logo ✅, 2a-3 ✅; 2a-1…2a-5 ✅ (tinggal review preset di iPhone bareng uji login 1d); 2b ✅; 2c-1 ✅, 2c-2 ✅; 2c-3a ✅ (daftar Kantong); 2c-3b-1 ✅ (palet, katalog, pemilih + perbaikan kilasan onboarding); 2c-3 ✅ (Kantong & grup lengkap); 2c-4 ✅ (Kategori) — 2c selesai di Android, tinggal dicek di iPhone; 2d-1 ✅; 2d-1b ✅ (keypad kalkulator); 2d-1c ✅; 2d-1d ✅; 2d-1e ✅; 2d-1f dibatalkan (revert); 2d-1g ✅; 2d-1h ✅; 2c-4b ✅; 2d-1i ✅; 2d-2a-1 ✅ (tab Transaksi); 2d-2a ✅ (termasuk tombol kembali HP, D-48); 2d-2b ✅ (halaman per kantong); 2d-2c-1 ✅ (awal bulan bisa diatur); 2d-2c-2 ✅ (Kalender); dua versi: web untuk iPhone + APK offline untuk Android (D-51); semua fitur disiapkan untuk offline (D-50); 1d tinggal uji iPhone

Setiap kali tahap selesai: update status di file ini + entry baru di `development-journal.md`.
Butir `P*`/`A*`/`X*`/`L*`/`O*` merujuk `STORE-COMPLIANCE.md`.

---

## Ringkasan

| Tahap | Nama | Status |
|---|---|---|
| 0 | Konfirmasi arah produk | ✅ 19 Des 2026 (revisi fase 26 Des) |
| 1a | Repo + dokumen perancangan | ✅ 20 Des 2026 |
| 1b-1 | Proyek Flutter + lint + CI | ✅ 26 Des 2026 |
| 1b-2 | Deploy web ke Vercel, buka di Android & iPhone | ✅ 27 Des 2026 |
| 1c | Supabase: project, CLI, skema inti + RLS + uji RLS | ✅ 27 Des 2026 |
| 1d | Login email, konfigurasi kunci, tutup pendaftaran publik | 🚧 tinggal uji iPhone |
| 2a-1 | Token tema + preset Midnight/Daylight, ikut tema HP | ✅ 27 Des 2026 |
| 2a-2 | Font & ikon dibundel | ✅ 27 Des 2026 |
| 2a-3 | l10n id/en + pilihan bahasa (disimpan per HP) | ✅ 27 Des 2026 |
| 2a-4a | go_router: menu bawah + guard login + halaman sementara | ✅ 27 Des 2026 |
| 2a-4b | Lainnya (kotak + daftar), Pengaturan › Bahasa & Keluar, Tentang › Lisensi | ✅ 27 Des 2026 |
| 2a-5 | Komponen awal (`AppButton`, `AmountText`, `StatTile`, `EmptyState`) + format rupiah | ✅ 27 Des 2026 (2a utuh: tinggal review preset di iPhone) |
| 2b-1 | `Money`, `Currency`, baca input nominal, `CalendarDate` / waktu transaksi | ✅ 27 Des 2026 |
| 2b-2 | Migrasi fungsi/view saldo (dompet, grup, total) + ikut dijumlah per dompet + uji RLS | ✅ 27 Des 2026 |
| 2b-3 | Lapisan repository (domain + Supabase) untuk grup, dompet, kategori | ✅ 27 Des 2026 |
| 2c-1 | Data bawaan: grup Pribadi + Usaha Sampingan, 22 kategori bawaan (RPC `seed_defaults`) | ✅ 27 Des 2026 |
| 2c-2 | Layar onboarding (kantong pertama, bisa dilewati) + titik ribuan saat mengetik | ✅ 27 Des 2026 |
| 2c-3a | Layar Kantong: daftar per grup, total, arsip terlipat | ✅ 27 Des 2026 |
| 2c-3b-1 | Palet 12 warna, katalog 63 ikon, pemilih penanda & warna; perbaikan kilasan onboarding | ✅ 27 Des 2026 |
| 2c-3b-2 | Form tambah/ubah kantong (halaman penuh) + tombol ＋, arsip/hapus | ✅ 27 Des 2026 |
| 2c-3b-3 | Revisi tampilan: kartu total bergaris tepi; penanda + nama sejajar 1:5; Jenis & grup jadi dropdown | ✅ 27 Des 2026 |
| 2c-3c | Kelola grup | ✅ 27 Des 2026 (+ perbaikan nominal grup rata kanan) |
| 2c-4 | Layar Kategori + pemilih emoji/ikon (Lainnya) | ✅ 27 Des 2026 |
| 2d | Transaksi: catat, daftar, cari, saldo | ⬜ |
| 3a | Anggaran | ⬜ |
| 3b | Transaksi berulang + pengingat di app | ⬜ |
| 3c | Utang-piutang + target tabungan | ⬜ |
| 4a | Laporan & grafik | ⬜ |
| 4b | Ekspor CSV/PDF + backup/restore | ⬜ |
| 5 | Keamanan & privasi: kunci PIN, hapus akun, kebijakan privasi | ⬜ |
| 6a | Editor tema (warna, bentuk, font, profil) | ⬜ |
| 6b | Poles: performa web, aksesibilitas, kontras | ⬜ |
| 7 | Rilis v1 (web produksi) — **akhir Fase 1** | ⬜ |
| 8a | Fase 2: database lokal + sinkron (offline) | ⬜ |
| 8b | Fase 2: APK Android native (target API 37) | ⬜ |
| 9 | Store (Play / App Store) | ⏸ keputusan Fillian |

**v1.0** = Tahap 1–7 (Fase 1). Fase 2 & kandidat PRD §5.D setelahnya.

Branch kerja: `main`. Fitur besar boleh pakai branch sementara (`feat/...`) lalu merge.

---

## Tahap 0 — Konfirmasi arah produk ✅
Jawaban Fillian tercatat di PRD §10. Revisi 25–26 Des: Fase 1 online (Flutter Web + Supabase).

## Tahap 1a — Repo + dokumen ✅
Repo publik `kantong-kita` + seluruh dokumen `docs/`.

## Tahap 1b-1 — Proyek Flutter + lint + CI ✅
- Flutter 3.50.3 terpasang di PC ✅; `flutter create --org id.kantongkita --project-name kantong_kita --platforms android,ios,web .` ✅
- Zip 1b-1: `analysis_options.yaml`, `main.dart` kerangka, `widget_test.dart`, `web/manifest.json`, `web/vercel.json`, `ci.yml`, folder struktur
- `material_ui` menggantikan `package:flutter/material.dart` (deprecated di Flutter 3.50) lewat `flutter pub add material_ui` + `dart fix --apply --code=migrate_design_widgets`
- `.gitignore` ditambah aturan rahasia (`env/`, keystore, `.vercel/`)
**Selesai bila:** `flutter analyze` "No issues found", `flutter test` lolos, app tampil di Chrome PC (`flutter run -d chrome`); di-push dan CI hijau.
**STOP**

## Tahap 1b-2 — Deploy web ke Vercel ✅
- Vercel CLI lewat `npx vercel` (Node sudah ada dari SmartWMS); **`npx vercel login` dulu** (CLI tidak login otomatis saat deploy); saat setup: *connect Git repository* = **N**, *customize settings* = **N**
- `flutter build web --release` → `npx vercel deploy build/web --prod` (D-23)
- Buka URL di **Chrome Android** dan **Safari iPhone**, pasang ke layar utama/Home Screen
- Ukur kasar waktu muat pertama & berikutnya di kedua HP (PRD §6), catat di project_context
**Selesai bila:** "Kantong Kita / Tahap 1b" terbuka dari ikon di kedua HP.
**STOP**

## Tahap 1c — Supabase ✅
- Project `kantong-kita` (region terdekat), cek kuota 2 project aktif (D-31)
- Supabase CLI (`npx supabase`) → `supabase init`, `supabase link`
- `20261227000100_core.sql`: `user_settings`, `wallet_groups`, `wallets`, `categories`, `transactions` + kolom [S] + trigger `updated_at` + index + constraint (ARCHITECTURE §4)
- `20261227000200_rls.sql`: RLS semua tabel, policy `user_id = (select auth.uid())`, tanpa delete (D-33)
- `supabase/tests/rls_core.sql`: 13 skenario (user A vs B, anon, aturan data) — dijalankan di SQL Editor, semua dibatalkan di akhir; sudah lulus di PostgreSQL uji workspace Claude
- `npx supabase db push --remote`
**Selesai bila:** migrasi masuk; uji RLS lolos; query cek memastikan tidak ada tabel tanpa RLS.
**STOP**

## Tahap 1d — Login 🚧 (Android & Chrome PC ✅ 27 Des; iPhone menyusul)
- `flutter pub add supabase_flutter flutter_riverpod` (saat ditulis: supabase_flutter 2.18.6, flutter_riverpod 3.5.0)
- Konfigurasi `env/prod.json` (URL + publishable key) via `--dart-define-from-file` (D-37); tanpa file → layar "Konfigurasi belum diatur"
- `features/auth`: `AppUser` + `AuthRepository` (domain) ← `SupabaseAuthRepository` (data); `authUserProvider`, `AuthController` (Riverpod); layar masuk + Beranda sementara dengan tombol Keluar
- Test: alur masuk/keluar dengan repository palsu + pemetaan kode error
- Akun Fillian dibuat di dashboard (auto confirm) → **matikan "Allow new users to sign up"** (D-32)
- Deploy ulang ke Vercel dengan env
**Selesai bila:** login di Android & iPhone; buka ulang app tetap masuk; pendaftaran baru ditolak.
**STOP**

## Tahap 2a — Sistem token tema & app shell
Dipecah jadi 5 sub-tahap kecil (27 Des), masing-masing STOP. Keputusan Fillian 27 Des: preset draf dipakai
sebagai titik awal, tema awal ikut HP, font Space Grotesk + Plus Jakarta Sans, navigasi bawah seperti STYLEGUIDE §8.

### 2a-1 — Token & preset ✅
- Registri token (STYLEGUIDE §2–§4) di `lib/app/theme/`: `ColorRole`, `AppColors`, `AppShape`, `AppTypography`, `AppTokens` (`ThemeExtension`, JSON toleran — D-38)
- Preset Midnight & Daylight; `buildThemeData` (flat, komponen dari token); ikut tema HP; token `textScale`
- Tampilan bertanda `TEMA(2a)` (layar masuk & Beranda sementara) kini membaca tema token
- Unit test: token ↔ JSON, nilai rusak/di luar rentang, preset lolos kontras AA, ThemeData memakai token
**Selesai bila:** `flutter analyze` + `flutter test` lolos; layar masuk tampil dengan warna Midnight/Daylight sesuai tema HP.
**STOP**

### 2a-2 — Font & ikon ✅
- Ikon app: **Phosphor** (MIT), font ikon dibundel sendiri (paket `phosphor_flutter` tidak kompatibel Flutter 3.50) lewat registri `AppIcon` + `TokenIcon`; token `iconWeight` (thin/light/regular/bold)
- Font: Space Grotesk 500/600/700 + Plus Jakarta Sans 400/500/600 sebagai aset (bobot statis dari google/fonts, OFL); hanya font yang dibundel boleh dipilih di token
- OFL.txt + LICENSE Phosphor dibundel & didaftarkan ke daftar lisensi app (X4); ikon Material di layar masuk diganti `AppIcon`
- Unit test: gaya ikon ↔ font Phosphor, `TokenIcon` membaca token, lisensi font ada & terdaftar
**Selesai bila:** analyze + test lolos; di HP judul & angka tampil Space Grotesk, teks isi Plus Jakarta Sans, ikon mata di kolom password Phosphor.
**STOP**

### Logo app ✅ (sisipan, permintaan Fillian 27 Des)
- Logo kantong (STYLEGUIDE §7.2): SVG sumber di `assets/brand/`, ikon web 192/512 + maskable + apple-touch-icon 180 + favicon
- `web/index.html`: judul & nama ikon iPhone "Kantong Kita" (sebelumnya `kantong_kita`), deskripsi
**Selesai bila:** ikon baru tampil setelah app dipasang ulang ke layar utama Android & iPhone.

### 2a-3 — Bahasa id/en ✅
Keputusan Fillian 27 Des: bahasa awal **ikut HP** (HP Inggris → Inggris, lainnya → Indonesia); pilihan bahasa
disimpan **per HP**; tombol ganti bahasa **hanya di Pengaturan** (2a-4), tidak di layar masuk.
- `flutter gen-l10n` (`l10n.yaml`): `lib/l10n/app_id.arb` (template) + `app_en.arb`; file Dart hasil generate ikut di-commit
- `AppLanguage` (system/id/en) + `resolveAppLocale`; `LanguageController` + `SharedPreferencesLanguageStore` (LocalStorage di web); dibaca di `main` sebelum layar pertama
- Teks bertanda `L10N(2a)` (layar masuk, Beranda sementara) dipindah ke ARB; delegasi lokal Material dari `material_ui`
- Test: aturan bahasa HP, ganti bahasa langsung berlaku & tersimpan, kunci ARB id = en
**Selesai bila:** analyze + test lolos; HP berbahasa Indonesia → layar masuk Indonesia; (opsional) Chrome PC berbahasa Inggris → Inggris.
**STOP**

### 2a-4 — Router & app shell
Keputusan Fillian 27 Des: label menu bawah **selalu tampil, gaya Bank Jago** (revisi dari "hanya menu aktif" setelah dicoba di HP); Lainnya = **kotak** untuk fitur keuangan + **daftar**
untuk Pengaturan & Tentang; tombol ＋ membuka sheet "Segera hadir" sampai form transaksi ada (2d). Dipecah dua.

#### 2a-4a — Router & menu bawah ✅
- `go_router` 18 (sudah memakai `material_ui`): `routerProvider` dibuat sekali, dievaluasi ulang saat status login berubah
- Guard login `authRedirect`: memuat → splash; belum masuk → layar masuk; sudah masuk → Beranda
- `StatefulShellRoute.indexedStack` 4 cabang (Beranda, Transaksi, Laporan, Lainnya) + navigasi bawah sendiri `AppNavBar` dengan tombol ＋ di tengah
- Halaman sementara "Segera hadir"; sheet ＋; teks menu di ARB id/en
- Sisipan 27 Des: ＋ 60dp mengapung melewati garis menu; **tarik untuk muat ulang** (`PullToRefresh`, web = `location.reload()`)
- Test: guard login (4 kasus), pindah menu, tombol ＋ tidak berpindah halaman
**Selesai bila:** analyze + test lolos; di HP menu bawah jalan, label selalu tampil & tidak terpotong, ikon tidak mepet atas, ＋ membuka sheet.
**STOP**

#### 2a-4b — Lainnya, Pengaturan, Tentang ✅
- Layar Lainnya: kotak 2 kolom Anggaran · Berulang · Utang · Target (sub-halaman "Segera hadir" dengan tombol kembali) + daftar Pengaturan · Tentang
- Pengaturan › Bahasa (Ikuti bahasa HP / Bahasa Indonesia / English, tanda centang) + Akun (email, Keluar — pindah dari Beranda sementara)
- Tentang › nama app, versi (`package_info_plus`, dari `version.json` di web) + Lisensi (`showLicensePage`, X4)
- Tombol kembali/tutup bawaan memakai ikon Phosphor (`actionIconTheme`)
- Test: kotak fitur → Segera hadir → kembali, ganti bahasa dari Pengaturan, Tentang → versi & lisensi, keluar dari Pengaturan
**Selesai bila:** analyze + test lolos; di HP bahasa bisa diganti dari Pengaturan, Keluar jalan, daftar lisensi terbuka.
**STOP**

### 2a-5 — Komponen awal ✅
- Format rupiah (keputusan Fillian 27 Des: format Indonesia di kedua bahasa; ringkas `Rp25rb`/`Rp1,5jt`), masukan satuan terkecil (D-05)
- `AppButton` (primary/secondary/danger/ghost, ikon, loading), `AmountText` (tanda, ringkas, warna, label pembaca layar), `StatTile`, `EmptyState` — semua dari token
- Dipakai: tombol Masuk = `AppButton`; halaman "Segera hadir" = `EmptyState`
- Test: format rupiah (pemisah, tanda, ringkas, pembulatan, naik satuan), semua komponen
**Selesai bila (2a utuh):** Fillian mereview preset di kedua HP (PRD Q2); ganti bahasa & tema langsung berlaku.
**STOP**

## Tahap 2b — Repository, Money & waktu
Dipecah tiga (27 Des), masing-masing STOP.

### 2b-1 — Money & waktu ✅
- `Currency` (v1 hanya IDR, eksponen 2 — PRD Q4, D-05), `Money` (bulat, operasi beda mata uang ditolak, format)
- `parseRupiahInput`: `25000` · `25.000` · `Rp25.000` · `25rb` · `1,5jt` · `2 juta` · `12.500,50` → satuan terkecil; nol/negatif/> Rp10 triliun ditolak
- `CalendarDate` (`occurred_on`, D-16): validasi, ISO, tambah hari, awal/akhir bulan, kabisat; `occurredNow` (UTC + tanggal lokal)
**Selesai bila:** analyze + test lolos.
**STOP**

### 2b-2 — Saldo di database ✅
- migrasi `20261227000300_balances.sql`: view `wallet_balances`, `wallet_group_balances`, `balance_totals` (`security_invoker`, hanya baca, anon tanpa akses) — D-15, D-35, D-40
- migrasi `20261227000400_include_in_total.sql`: pilihan **ikut dijumlah** per dompet (permintaan Fillian), arsip → default tidak ikut
- `supabase/tests/balances.sql` (12 skenario, termasuk ikut dijumlah): saldo per jenis transaksi, transfer + biaya antar-grup, soft delete & restore, dompet terhapus/diarsipkan, grup kosong, total, isolasi user B, view hanya baca, anon ditolak
**Selesai bila:** lulus di PostgreSQL uji Claude ✅ dan di Supabase SQL Editor ✅; `rls_core.sql` tetap lulus.
**STOP**

### 2b-3 — Repository ✅
- `RepositoryException` + pemetaan kode PostgreSQL/PostgREST & jaringan (`guardRepository`) — UI hanya mengenal jenis kegagalan
- `Marker` (emoji satu grafem / ikon `ph:<nama>`, D-39)
- Domain: `WalletGroup`, `Wallet` (+ `WalletInput`, `WalletKind`), `Category` (+ `CategoryInput`, `CategoryKind`); antarmuka `WalletRepository`, `CategoryRepository`
- Supabase: pemetaan baris ↔ model, CRUD dengan soft delete, arsip & "ikut dijumlah" sebagai aksi terpisah (D-40), saldo dari view
- Test: pemetaan error, `Marker`, pemetaan baris dompet/grup/kategori/saldo (query Supabase sungguhan diuji di layar 2c)
**STOP**

## Tahap 2c — Grup dompet, dompet, kategori
Keputusan Fillian 27 Des: kategori bawaan sesuai draf (16 pengeluaran, 6 pemasukan — PRD Q3); Dompet & Kategori
sebagai kotak di **Lainnya**; login pertama → **onboarding singkat**; grup bawaan **Pribadi + Usaha Sampingan**.
Dipecah empat, masing-masing STOP.

### 2c-1 — Data bawaan ✅
- migrasi `20261227000500_onboarding.sql`: `user_settings.onboarded_at` + RPC `seed_defaults(grup, kategori)` — sekali jalan, atomik, `security invoker`, anon ditolak (D-41)
- `DefaultCategory` (22, `system_key` + emoji + nama id/en), `categoryDisplayName`, `OnboardingRepository`
- Test: `supabase/tests/onboarding.sql` (7 skenario) + katalog & parameter RPC di Dart
**Selesai bila:** analyze + test lolos; `db push`; `onboarding.sql` lulus di Supabase.
**STOP**

### 2c-2 — Onboarding ✅
- Guard router: sudah masuk tapi `onboarded_at` kosong → `/onboarding` (tanpa menu bawah); status gagal dibaca (offline) → tidak dipaksa
- Layar: "Selamat datang · Buat kantong pertamamu" — nama (terisi "Kantong Utama"), jenis Tunai/Bank/E-wallet, saldo awal (boleh kosong, format `parseRupiahInput`); **Mulai** = data bawaan + dompet di grup Pribadi; **Lewati** = data bawaan saja
- Gagal di tengah (mis. offline) → pesan + bisa diulang tanpa data dobel
- Test: guard (4 kasus baru), alur Mulai/Lewati/nominal salah/offline + ulang; repository palsu `test/support/fake_repositories.dart`
**STOP**

### 2c-3 — Kantong & grup
Keputusan Fillian 27 Des: daftar **per grup** (A); form **halaman penuh**; isian: nama, jenis, grup, saldo awal,
**penanda emoji/ikon, warna, ikut dijumlah**; kantong diarsipkan di bagian **"Diarsipkan" terlipat** di bawah. Dipecah tiga.

#### 2c-3a — Daftar Kantong ✅
- Lainnya: kotak **Kantong** & **Kategori** di depan (Kategori "Segera hadir" sampai 2c-4); istilah UI Kantong (STYLEGUIDE §6.1)
- `walletOverviewProvider` (5 permintaan bersamaan) → `WalletOverview`: total, bagian per grup (termasuk grup kosong) + total grup dari database, "Tanpa grup", arsip
- Baris kantong: penanda (`MarkerView`, cadangan ikon jenis), nama, jenis · "Tidak dijumlah", saldo; tarik untuk muat ulang; gagal → "Gagal memuat · Coba lagi"
- Test: susunan per grup, total & total grup, tanpa grup, arsip terlipat lalu dibuka, tampilan kosong
**STOP**

#### 2c-3b — Form kantong
Keputusan Fillian 27 Des: katalog 63 ikon oke; warna **12 + "Tanpa warna"** (bawaan tanpa warna); tombol tambah
**＋ di pojok kanan atas**; hapus **hanya bila belum ada transaksi** (kalau ada → disarankan Arsipkan). Dipecah dua.

##### 2c-3b-1 — Palet, katalog, pemilih ✅
- Tema: `chart7`…`chart12` di kedua preset + cek kontras; `markerColors` & `color_token` (D-42)
- `CatalogIcon` 63 ikon + label id/en; `MarkerView` berwarna (latar tipis + ikon berwarna)
- Pemilih penanda (lembar bawah: emoji + grid ikon, hapus penanda) & pilihan warna (13 bulatan)
- Daftar Kantong memakai warna kantong/grup
- **Bug:** layar onboarding muncul sekilas saat app dibuka ulang (status onboarding dimuat ulang dengan nilai lama `false`) → router tetap di tempat selama dimuat ulang; test regresi
**STOP**

##### 2c-3b-2 — Form kantong ✅
Keputusan Fillian 27 Des: kartu kredit diisi **"Tagihan awal"** (tersimpan minus); grup **ditanya "Masuk grup
mana?"** tanpa pilihan otomatis, termasuk opsi **Tanpa grup**, wajib dijawab; Arsipkan & Hapus **di bawah form**,
terpisah dari Simpan.
- ＋ di pojok kanan atas layar Kantong (dan aksi tampilan kosong) → form halaman penuh di atas shell; ketuk kantong → ubah
- Isian: penanda (pemilih 2c-3b-1), nama (maks. 40), jenis, grup, saldo awal/tagihan awal, warna, ikut dijumlah
- Arsipkan / keluarkan dari arsip; hapus dengan konfirmasi, bila ada transaksi → tawarkan Arsipkan
- Database: migrasi `000600_wallet_delete_guard` + `supabase/tests/wallet_delete.sql` (lulus di PostgreSQL lokal)
- Test: wajib nama & grup, simpan baru (grup, warna, nominal), kartu kredit minus + tanpa grup + tidak dijumlah, ubah, hapus, hapus ditolak → arsip, arsip/keluar arsip
**STOP**

##### 2c-3b-3 — Revisi tampilan (dari uji HP Fillian) ✅
- Kartu Total memakai kartu yang sama dengan kartu kantong (bergaris tepi)
- Form: penanda & nama sejajar, lebar 1:5 (`MarkerNameRow`, dipakai juga di form grup); ketuk penanda = pilih penanda
- "Jenis" & "Masuk grup mana?" jadi dropdown (grup: belum terpilih, wajib, pesan hilang begitu dipilih)

#### 2c-3c — Kelola grup ✅
Keputusan Fillian 27 Des: pintu masuk **dua-duanya** (ketuk judul grup di layar Kantong + layar **Kelola grup** dari
ikon tumpukan di pojok kanan atas); urutan **tahan & geser** (pegangan ≡); hapus grup → kantong pindah ke **Tanpa
grup** (konfirmasi menyebut jumlahnya); isian **penanda + nama + warna**.
- Layar Kantong: ikon Kelola grup, judul grup bisa diketuk (›), "Tambah grup" di bawah daftar
- Form grup (halaman penuh): penanda + nama 1:5, warna; Hapus grup di bawah (konfirmasi + jumlah kantong, termasuk arsip)
- Kelola grup: daftar + jumlah kantong, tahan & geser / pegangan ≡, ketuk = ubah, ＋ = tambah; urutan tampil langsung, gagal → kembali + pesan
- Database: migrasi `000700_group_management` — `delete_wallet_group` (satu transaksi) & `reorder_wallet_groups` (satu permintaan) + `supabase/tests/group_management.sql` (lulus di PostgreSQL lokal)
- Grup baru masuk paling bawah (`sortOrder` = terakhir + 1)
- Perbaikan dari uji HP: total per grup kini selalu rata kanan (+ test posisi)
**STOP**

### 2c-4 — Kategori ✅ 27 Des 2026
Keputusan Fillian 27 Des: **tab Pengeluaran | Pemasukan**; sub-kategori **menjorok di bawah induknya**; isian
**penanda + nama + "Sub dari" + warna**; hapus **selalu boleh** (transaksi lama tetap memakai kategorinya). Bacaan
Claude (belum ditanyakan, bisa diubah): hapus induk → sub-kategorinya naik jadi kategori utama; arsip induk ikut
mengarsipkan sub-kategorinya.
- Lainnya › Kategori: per jenis, sub-kategori 1 tingkat, tambah/ubah (emoji dari keyboard / ikon dari katalog — D-39), arsip; ganti nama kategori bawaan = hapus `system_key` agar nama user yang tampil
- Form halaman penuh: penanda + nama (1:5), "Sub dari" (dropdown, dikunci bila punya sub-kategori), warna; Arsipkan & Hapus di bawah
- Database: migrasi `000800_category_management` — `delete_category`, `set_category_archived` (satu transaksi), `validate_category` mengabaikan baris terhapus + `supabase/tests/category_management.sql` (lulus di PostgreSQL lokal)
- Catatan untuk 2d: daftar transaksi harus tetap menampilkan nama kategori yang sudah dihapus
**Selesai bila (2c utuh):** semua bisa dikelola di kedua HP; data sama di keduanya setelah dimuat ulang.
**STOP**

## Tahap 2d — Transaksi 🚧
Dipecah 27 Des: 2d-1 form catat, 2d-2 daftar + hapus/Urungkan, 2d-3 Beranda + filter + cari, 2d-4 uji 10.000 transaksi.

### 2d-1 — Catat transaksi ✅ 27 Des 2026
Keputusan Fillian 27 Des: kategori = **grid di bawah nominal**; induk yang punya sub → **baris sub muncul**; kantong
**tidak terpilih otomatis, wajib dipilih** (berupa chip, sekali ketuk); tanggal **Hari ini / Kemarin / Pilih**;
penyesuaian = **isi saldo sebenarnya**, app menghitung selisih, lalu pilih **dihitung ke saldo** atau **hanya
catatan**; tag **nanti** (catatan dulu); sesudah Simpan **tutup** + pesan "Tersimpan".
- ＋ → halaman penuh Catat transaksi; tipe (tab): Pengeluaran (bawaan), Pemasukan, Transfer, Penyesuaian
- `AmountPad`: angka, `000`, `rb`/`jt` (id) · `K`/`M` (en), hapus (tahan = kosongkan), Simpan di keypad
- Transfer: dari & ke kantong (tidak bisa ke diri sendiri) + biaya admin opsional (dipotong dari kantong asal)
- Penyesuaian kartu kredit: "Tagihan sebenarnya" (disimpan minus, sama dengan saldo awal)
- Database: migrasi `000900_adjustment_note_only` (`affects_balance`, view saldo mengabaikan penyesuaian hanya-catatan) + `supabase/tests/adjustment.sql` (lulus di PostgreSQL lokal)
- Test: alur cepat pengeluaran, wajib isi, keypad, sub-kategori, pemasukan, transfer + biaya, penyesuaian (selisih, hanya catatan, kartu kredit), tanggal Kemarin, gagal simpan
- ✅ Diuji Fillian di HP 27 Des.

#### 2d-1b — Revisi tampilan (mockup Fillian 27 Des) ✅ 27 Des (`2077288`; tampilan diganti lagi di 2d-1c)
- Halaman tidak bergulir: nominal → kotak **Kantong** (1 baris, 5 terlihat, geser ke samping tanpa scroll bar) →
  panel **Kategori | Sub Kategori** berdampingan (mengisi sisa ruang, bergulir sendiri, ✏️ = Lainnya › Kategori) →
  Catatan + chip tanggal "Hari ini ▾" (Hari ini / Kemarin / Pilih tanggal) → keypad
- Transfer: panel kategori diganti kotak "Ke kantong" + biaya admin; Penyesuaian: saklar "Hitung ke saldo"
- Keypad baru: `1 2 3 ⌫ · 4 5 6 🧮 · 7 8 9 ＋ · 000 0 ＋` — ＋ tinggi = selesai/Simpan; `rb`/`jt` dibuang (sudah ada
  `000`); 🧮 membuka baris `+ − × ÷ =` (kali/bagi dulu, bagi dibulatkan ke rupiah, hitungan tampil di bawah nominal,
  hasil minus/terlalu besar ditolak)
- Perbaikan: ✏️ membuka rute tingkat atas `/categories` (mendorong `/more/categories` dari halaman tingkat atas
  membuat shell dibangun dua kali → kunci halaman ganda di go_router)

#### 2d-1c — Kolom isian atas + area input bawah (mockup Fillian 27 Des, 3 layar) ✅ 27 Des (`fdce6c6`)
Masukan Fillian: 2d-1b terlalu sempit. Keputusan 27 Des: penyesuaian saldo **keluar dari form** → nanti di halaman
per kantong (statistik per kantong + edit saldo, otomatis berkategori "Penyesuaian saldo"); Tag **tampil tapi
nonaktif** (Segera hadir); memilih kategori/kantong **langsung pindah kolom**; transfer **Dari | Ke berdampingan**.
- Atas: KELUAR | MASUK | TRANSFER → tanggal "Senin, 15 Des 2026" + tombol kalender → Nominal → Kategori | Tag →
  Kantong → Catatan (transfer: Nominal → Dari | Ke → Biaya admin → Catatan)
- Bawah (abu-abu) mengikuti kolom aktif: keypad kalkulator **hanya** untuk Nominal / Biaya admin; panel
  Kategori | Sub Kategori; grid kantong 4 kolom (gulir ke bawah, tanpa scroll bar); Catatan = keyboard HP
- Tombol ">" (melayang; di keypad = tombol tinggi) seperti Tab: ke kolom berikutnya yang belum diisi; bila tidak
  ada lagi di depan → kembali ke kolom pertama yang belum beres + pesannya; semua kolom wajib beres → **✓ Simpan**
- Kategori tanpa sub / sub dipilih / kantong dipilih → langsung ke kolom berikutnya; induk bersub menunggu sub
  (atau ">" untuk memakai induknya saja)

#### 2d-1d — Poles form catat (masukan Fillian 27 Des) ✅ 27 Des (`02061a0`)
- Area input tidak lagi berwarna beda; keypad **membesar mengisi ruang** sampai tepat di bawah Catatan (tombol
  44–80dp; layar sangat pendek → baris operator bisa digulir keluar)
- Tombol ">" melayang **dihapus**: Kategori & Kantong cukup diketuk (langsung pindah kolom); Catatan = tombol
  **Simpan** lebar di bawah + tombol kirim keyboard = Simpan; pindah otomatis ke Catatan tidak memunculkan keyboard
- Kategori jadi **kartu** seperti kantong; induk bersub → kumpulan kartu sub + tombol kembali; **sub wajib**
  dipilih (induk bersub tidak bisa dipakai langsung)
- Tanggal pindah ke paling atas: judul bulan + ikon kalender, baris **SEN SEL RAB KAM JUM SAB MIN** (Sabtu & Minggu
  merah, hari ini bergaris, terpilih penuh aksen); geser ke kanan = pekan sebelumnya tanpa batas & tanpa scroll bar;
  **tanggal depan tidak bisa dipilih** (juga di kalender)
- Tampilan dipoles: segmen tipe berbentuk pil dengan penanda bergeser, kolom isian kotak lembut (label kecil di
  dalam, aktif = garis aksen), kartu membulat, transisi area input memudar 160ms

#### 2d-1e — Satu baris kolom isian + area input besar (masukan Fillian 27 Des) ✅ 27 Des (`2d1824d`)
- Tetap di atas: tanggal & Keluar/Masuk/Transfer. Kolom isian (Nominal · Kategori+Tag · Kantong · Catatan; transfer:
  Nominal · Dari|Ke · Biaya admin · Catatan) jadi **satu baris yang tampil = kolom aktif**; geser naik/turun atau
  ketuk titik penanda di kanan untuk pindah kolom; pindah otomatis menggulir barisnya → area input mendapat sisa
  layar (baris operator kalkulator tidak terpotong lagi; Catatan tidak tertutup keyboard)
- Tanggal bergaya referensi: judul "Pekan 21 Des" di tengah + ikon kalender, kartu hari berpita nama hari di atas
  (hari biasa aksen lembut, terpilih aksen penuh, Sabtu/Minggu merah, tanggal depan abu-abu), hari ini bergaris aksen
- Keypad: tombol bergaris tepi, tinggi 44–88dp
- Kartu kategori/sub/kantong: garis tepi, isi benar-benar di tengah, tanda › dihapus, teks kecil (satu kata panjang
  dikecilkan, tidak dipotong)
- Perbaikan: kolom Catatan tidak lagi memakai garis/latar tema (kotak lonjong di dalam kolom)

#### 2d-1f — Tata letak ala referensi app lain ❌ dibatalkan 27 Des
Dicoba (`17da766`: kartu kategori 3 kolom, keypad + − ⚡ ✓, kolom kanan Tanggal/Kantong/Tag), Fillian: "gajadi" →
di-revert (`1a817a4`), kembali ke 2d-1e.

#### 2d-1g — Jam transaksi + judul bulan di kiri (Fillian 27 Des) ✅ 27 Des (`345b290`)
- Judul baris tanggal kembali ke kiri: "Desember 2026" (pekan lintas bulan: "Nov – Des 2026"); "Pekan 21 Des" dibuang
- **Jam transaksi**: di kanan judul (🕘 21:42, sebelum ikon kalender); bawaan = jam saat form dibuka; ketuk → pemilih
  jam 24 jam. Disimpan ke `occurred_at` (tanggal + jam, waktu HP) → urutan transaksi dalam sehari di daftar 2d-2.
  Menggantikan aturan lama "tanggal lain = pukul 12.00"

#### 2d-1h — Laci kolom isian, daftar kategori, urutan Tab (Fillian 27 Des) ✅ 27 Des (`af110eb`)
- Area input = **laci**: pegangan "Lihat semua kolom ▾" di atasnya; ketuk / tarik ke bawah → semua kolom isian tampil
  bertumpuk (untuk user baru), ketuk / tarik ke atas atau pilih kolom → kembali ringkas (satu kolom aktif)
- Kategori di area input = **daftar seperti halaman Kategori** (kartu per induk, sub menjorok, bergulir); induk
  bersub hanya judul (sub wajib); terpilih = latar aksen lembut + ✓
- Operator kalkulator diurutkan **÷ × − + =**
- Label "**Catatan (opsional)**"
- Tombol ">" tidak melompati Catatan: bila kolom wajib di depan sudah beres → ke Catatan; simpan hanya dari Catatan
  (dulu transfer tanpa biaya admin langsung tersimpan dari keypad)
**STOP**

### 2c-4b — Halaman Kategori bergaya daftar (referensi Fillian 27 Des) ✅ 27 Des (`db0663d`)
- Ketuk kategori **tidak langsung ubah**: induk → halaman daftar sub-nya (judul = penanda + nama induk, ✏️ ubah induk
  & ＋ sub baru di bilah atas)
- Tiap baris: 🗑 hapus (pakai konfirmasi), ✏️ ubah, ≡ tahan & geser urutan → perlu migrasi `reorder_categories`
  (`db push`)
- Dibuat: daftar kategori utama per tab (🗑 · penanda + nama + "2 sub-kategori" · ✏️ · ≡), ketuk → halaman
  sub-kategori (`/categories/:id`, judul penanda + nama induk, ✏️ ubah induk, ＋ sub baru dengan "Sub dari" terisi);
  sub: 🗑 · ✏️ · ≡ (ketuk tidak membuka apa-apa); "Diarsipkan" tetap terlipat di bawah daftar utama
- Database: migrasi `001000_category_reorder` (D-47) + `supabase/tests/category_reorder.sql` (lulus di PostgreSQL
  lokal bersama semua tes lama); sudah di-`db push` 27 Des
- Perbaikan: daftar yang bisa digeser dibungkus `RefreshIndicator` sendiri, bukan `PullToRefresh` (gulir di dalam
  gulir → "viewport tanpa batas tinggi", error berulang sampai log test > 400MB)
- Ikut di tahap ini (masukan Fillian 27 Des, form catat): laci area input **mengikuti jari** saat ditarik lalu
  menempel buka/tutup (kolom-kolom meluncur keluar dari kolom aktif); daftar kategori di area input bersudut **6**,
  induk bersub = **dropdown** tertutup dengan ⌄ di kanan (terbuka → sub menjorok; induk dari sub terpilih terbuka)

#### 2d-1i — Area input kecil bawaan + keypad operator (Fillian 27 Des) ✅ 27 Des (`d8d5dbe`)
- Bawaan **semua kolom isian terlihat** (area input kecil); pegangan "**Perbesar**" (tarik ke atas / ketuk → satu
  kolom aktif, area input besar) ⇄ "**Perkecil**"; laci tetap mengikuti jari
- Keypad mockup: `1 2 3 ÷ ⌫` · `4 5 6 × =` · `7 8 9 + ✓` · `[000] 0 − ✓` — tombol kalkulator dibuang (operator
  selalu ada); `=` & ✓ berlatar aksen lembut + garis aksen; ✓ = selesai isi nominal (ke kolom berikutnya)
- Mengetik **Catatan** saat semua kolom terlihat: area input otomatis membesar sementara (Catatan di paling atas,
  tidak tertutup keyboard), kembali setelah selesai
- Teknis: semua kolom selalu dibangun bertumpuk lalu dipotong (bukan `PageView`) agar kolom Catatan tidak dibangun
  ulang saat berpindah mode (fokus & keyboard tetap)
- Revisi (Fillian 27 Des, HP 360×800): pesan masalah tampil **di dalam kolom bermasalah** (garis merah + "Nominal ·
  Isi nominal dulu"; gagal menyimpan → kolom Catatan) — tidak lagi mendorong keypad; baris kolom isian otomatis
  memendek (64 → min 52dp) di layar sempit agar keypad selalu utuh tanpa digulir; tinggi pegangan laci tetap 32dp
- Geser kanan/kiri di kolom isian & area input = ganti tipe (kiri: Keluar → Masuk → Transfer, kanan: sebaliknya;
  berhenti di ujung, getar ringan; isian lain tetap). Di dalam kolom Catatan geseran tetap untuk teks (kursor)
**STOP**

### 2d-2 — Daftar, ubah & hapus transaksi; halaman per kantong 🚧
Keputusan Fillian 27 Des (referensi Money Manager + daily planner): daftar **gabungan** — per tanggal dengan total
harian, tiap baris berjam + garis timeline; atas = **‹ bulan ›** + ringkasan Pemasukan | Pengeluaran | Selisih;
hapus = **geser kiri** → 🗑 + "Urungkan" 5 detik (tanpa dialog); ketuk baris = **form ubah langsung**. Dipecah:
2d-2a-1 daftar, 2d-2a-2 ubah + geser-hapus/Urungkan, 2d-2b halaman per kantong.

#### 2d-2a-1 — Tab Transaksi: daftar per tanggal + timeline 🚧 menunggu analyze/test Fillian
- Tab Transaksi (dulu "Segera hadir"): ‹ Desember 2026 › (bulan depan nonaktif) + ringkasan bulan
- Ringkasan: Pemasukan = pemasukan; Pengeluaran = pengeluaran + **biaya admin transfer**; Selisih = keduanya;
  nominal transfer & penyesuaian tidak dihitung (pilihan Claude, bisa diubah)
- Header tanggal: tanggal besar · hari (Sab/Min merah) · bulan.tahun · +pemasukan −pengeluaran hari itu
- Baris (tinggi tetap 68dp): jam · titik timeline = penanda kategori (garis putus menyambung dalam sehari) ·
  "Induk › Sub" + "catatan · kantong" · nominal bertanda (warna netral di daftar — STYLEGUIDE §2.3); transfer
  "BCA → Dompet" + "biaya Rp…"; penyesuaian; kategori yang sudah dihapus tetap tampil namanya (dimuat hanya bila
  perlu); kantong arsip tetap bernama
- Data: `transactionsBetween(dari, sampai)` diambil bertahap per 1000 baris (batas PostgREST), urut tanggal → jam
  → id; `monthTransactionsProvider` per bulan (bulan yang sudah dibuka tidak dimuat ulang), di-invalidate sesudah
  mencatat; tarik ke bawah = muat ulang; tanpa migrasi (indeks `transactions_user_day_idx` sudah ada)
- Test: unit `transaction_list_test` (total, urutan, bulan) + widget (urutan & ringkasan, transfer/biaya,
  kategori dihapus, catat dari ＋ langsung muncul, gagal memuat → Coba lagi)
- ✅ Dicek Fillian di HP 27 Des (`66efe1e`). Revisi (Fillian 27 Des): ikon transfer tidak lagi ditembus garis
  timeline (lingkaran pekat + garis berhenti sebelum penanda); header tanggal = kartu kecil gaya baris tanggal form
  (nama hari di atas, tanggal di bawah; Sab/Min merah, hari ini aksen); "12.2026" tidak lagi mepet nominal;
  nominal ringkasan, header & baris **tanpa +/−, hanya hijau/merah** (STYLEGUIDE §2.3 pengecualian)
- Revisi 1 tersimpan di `816a59b`. Revisi 2 (Fillian 28 Des): total harian **bertumpuk** (masuk di atas, keluar di bawah, rata kanan);
  "12.2026" → **"Des" di atas "2026"** agar tidak terpotong
**STOP**

#### 2d-2a-2 — Ubah + geser-hapus/Urungkan (Fillian 27–28 Des) ✅ 28 Des (`ea72c13`)
- **Ketuk baris** → form "Ubah transaksi" (`/transaction/:id`, dimuat lewat id agar bisa dibuka ulang di web) terisi:
  tipe, nominal, kategori, kantong (kantong arsip tetap bisa dipakai), Dari | Ke + biaya, tanggal, jam, catatan;
  Simpan = `updateTransaction` (bukan catat baru); baris penyesuaian tidak membuka form (diubah di halaman kantong 2d-2b)
- **Geser kiri** → tombol 🗑 merah (geser sedikit lalu lepas = tertutup lagi; ketuk baris saat terbuka = tutup) →
  hapus tanpa dialog + "Transaksi dihapus · **Urungkan**" 5 detik; 🗑 juga di bilah atas form ubah (hasil sama)
- Data: hapus = isi `deleted_at` (soft delete D-33), Urungkan = kosongkan lagi; RLS update sudah ada → **tanpa
  migrasi**; sesudah ubah/hapus/urungkan saldo kantong & semua bulan daftar dimuat ulang
- Test: geser → hapus → Urungkan, geser sedikit = batal, ubah terisi & tersimpan sebagai ubah (tanggal/jam tetap),
  hapus dari form, gagal hapus → pesan, baris penyesuaian; unit `CalcExpression.ofUnits`
**STOP**

#### 2d-2a-3 — Tombol kembali HP = kembali di dalam app (web, D-48) ✅ 28 Des (`5314a48`, dicek Fillian di HP)
- Masalah (Fillian 28 Des): sesudah mengubah beberapa sub-kategori, tombol kembali HP menelusuri jejak (form yang
  sudah ditutup muncul lagi), bukan ke daftar kategori — Router Flutter di web menambah entri riwayat browser untuk
  setiap push **dan** pop
- Percobaan 1 (`8f03e4e`, riwayat browser satu entri) gagal di HP Fillian: Edit kantong → Kantong → **keluar app**
  (Chrome melewati entri yang dibuat ulang tanpa ketukan user)
- Revisi 2: riwayat browser dijaga **sama dengan tumpukan halaman** (D-48) — tutup halaman di app = `history.back()`,
  pindah menu bawah selain Beranda = ganti entri. Hasil: Edit kantong → Kantong → Lainnya → Beranda → keluar app;
  alamat di bilah browser tetap ikut berubah
- Test: unit `in_app_back_history_test` (kasus Fillian, Simpan = mundur bukan entri baru, pindah menu, ketuk
  Beranda, refresh login) + widget native (form → menu semula → Beranda; ubah sub-kategori lalu kembali → daftar)
**STOP**

#### 2d-2b — Halaman per kantong (keputusan Fillian 28 Des)
Ketuk kantong di layar Kantong → **halaman kantong** (ubah kantong lewat ✏️); statistik per bulan: ringkasan,
**grafik saldo**, **pengeluaran per kategori**; transfer **berarah** ("Ke Cash" merah / "Dari BCA" hijau); **edit
saldo** (penyesuaian selisih rekening asli, D-46) dari ketuk saldo, tombol "Sesuaikan saldo", dan form ubah kantong.
Dipecah: 2d-2b-1 halaman + ringkasan + riwayat + sesuaikan saldo; 2d-2b-2 grafik saldo + per kategori.

##### 2d-2b-1 — Halaman kantong, ringkasan, riwayat, sesuaikan saldo ✅ 28 Des (`761cc7d`)
- Rute `/pocket/:id/view`; kartu saldo (ketuk = Sesuaikan saldo) + jenis kantong; ‹ bulan ›; ringkasan Masuk,
  Keluar, Transfer masuk, Transfer keluar (nominal + biaya), Penyesuaian (yang dihitung), Saldo awal → akhir bulan
- Migrasi `wallet_balance_on(p_wallet_id, p_day)` (aturan sama dengan view `wallet_balances`, security invoker) →
  saldo awal bulan; saldo akhir = awal + arus bulan itu; uji `supabase/tests/wallet_balance_on.sql`
- Riwayat = daftar tab Transaksi (komponen bersama `TransactionDayList`, dipisah dari `transactions_screen`):
  transaksi kantong ini sebagai asal **atau** tujuan; nama kantong tidak diulang; transfer "Ke …"/"Dari …"; biaya
  hanya di kantong asal; penyesuaian "hanya catatan" diberi keterangan; total harian dari sisi kantong
- Sesuaikan saldo (lembar bawah + keypad): isi saldo sebenarnya (kartu kredit: tagihan sebenarnya) → info selisih;
  saklar "Hitung ke saldo"; sama = ditolak; tersimpan sebagai penyesuaian hari ini, jam sekarang
- Kantong dihapus dari form ubah → halaman kantong menutup sendiri
**STOP**

##### 2d-2b-2 — Grafik saldo + pengeluaran per kategori (Fillian 28 Des) ✅ 28 Des (`ca23897`)
- **Grafik saldo harian**: garis + area tipis, saldo akhir tiap tanggal (saldo awal bulan + arus kantong per hari;
  bulan berjalan berhenti di hari ini); sumbu saldo tertinggi/terendah ringkas (Rp2,5jt), tanggal 1·8·15·22·29;
  **sentuh/geser jari** = tanggal & saldo hari itu di judul kartu (lepas = kembali ke hari terakhir)
- **Pengeluaran per kategori**: donat (6 terbesar berwarna seri grafik, sisanya abu-abu; total di tengah) + daftar
  terbesar dulu (titik warna · penanda · nama · nominal · %); **sub digabung ke induk**, ketuk induk = rincian sub;
  hanya pengeluaran kantong ini (biaya admin transfer tidak berkategori); kategori dihapus tetap terhitung
- Digambar sendiri dengan `CustomPainter` (tanpa paket grafik) — ringan; tanpa migrasi
- Test: unit `wallet_stats_test` (saldo harian, berhenti di hari ini, per kategori + sub, kategori dihapus) + widget
  (label grafik & sentuh, persen, urutan, buka rincian)
**STOP**

#### 2d-2c — Tampilan Kalender & Bulanan (keputusan Fillian 27 & 28 Des) 🔄
Keputusan 28 Des: periode dinamai menurut **bulan akhirnya** (awal 28 → "Des" = 28 Nov–27 Des); tab **di bawah
judul bulan**; ketuk tanggal di Kalender → **daftar hari itu di bawah**; minggu mulai **Senin**.
- **2d-2c-1** ✅ (`ebcad8d`) — awal bulan bisa diatur: kolom `user_settings.month_start_day` (1–28, D-52), Lainnya › Pengaturan ›
  Periode bulan (lembar pilih 1–28 + penjelasan), `TransactionMonth` dengan awal periode, rentang tampil di bawah
  nama bulan bila awal ≠ 1; tab Transaksi & halaman kantong ikut. Test: unit periode (pergantian tahun, Februari,
  sebelum/sesudah tanggal awal), widget (pilih & simpan, gagal simpan, daftar mengikuti periode), SQL
  `month_start_day.sql` (bawaan, batas, RLS). **STOP**
- **2d-2c-2** ✅ (`739188e`, revisi tampilan 29 Des: kartu per hari, kalender dalam kartu, Pengaturan "Tanggal mulai bulan" + garis pemisah) — tab **Harian | Kalender** di tab Transaksi **dan** halaman kantong (keputusan Fillian 29 Des);
  grid mulai Senin, tiap tanggal **masuk (hijau) & keluar (merah)** disingkat tanpa Rp (`125rb`, `1,2jt`); tanggal 1
  diberi nama bulan; ketuk tanggal → daftar hari itu di bawah (geser-hapus tetap) + "Catat di tanggal ini" (form
  terisi tanggal itu; dari halaman kantong juga kantongnya). Grafik & donat kantong hanya di Harian. Fungsi murni
  `calendarWeeks` (D-50). Test: unit kalender (batas minggu, periode awal 28, total, sudut kantong), format ringkas
  tanpa simbol, widget (angka per tanggal, ketuk, catat, ganti periode, halaman kantong). **STOP**
- **2d-2c-3** ⬜ — Bulanan: ‹ tahun ›, periode-periode setahun, periode berjalan dirinci per minggu. **STOP**

Rencana awal (27 Des):
- Tab di bawah judul bulan: **Harian** (daftar sekarang) · **Kalender** (grid sebulan, total masuk/keluar per
  tanggal, ketuk tanggal → transaksinya) · **Bulanan** (bulan-bulan dalam setahun, bulan berjalan dirinci per minggu)
- **Awal bulan bisa diatur** (mis. tanggal 28, seperti periode gajian) — pengaturan di Lainnya; ringkasan, daftar,
  kalender & bulanan mengikuti periode itu
- "Tutup buku" (laporan akhir bulan: progres anggaran, pengeluaran per jenis kantong, banding bulan lalu) →
  **digabung ke Tahap 3a Anggaran**

### 2d-2 … 2d-4 (sisa) ⬜
- Halaman per kantong: statistik kantong + **edit saldo** (transaksi penyesuaian, kategori otomatis "Penyesuaian
  saldo", tetap dengan pilihan dihitung ke saldo / hanya catatan — D-46) — keputusan Fillian 27 Des
- Daftar per tanggal + total harian (berhalaman), filter, cari, geser-hapus + Urungkan; ubah transaksi; nama kategori yang sudah dihapus tetap tampil
- Beranda: saldo total + chip grup + transaksi terbaru
- Unit test saldo (transfer antar-grup + biaya, hapus/urungkan, batas bulan)
**Selesai bila:** saldo benar; daftar 10.000 transaksi dummy tetap lancar.
**STOP**

## Tahap 3a — Anggaran ⬜
- `budgets` (migrasi + RLS + uji); fungsi status anggaran (D-35); `BudgetRing`/`BudgetBar`
- **Tutup buku** di tab Transaksi (referensi Money Manager, keputusan Fillian 27 Des): progres anggaran per kategori,
  pengeluaran per jenis kantong, perbandingan dengan bulan lalu
**Selesai bila:** sisa anggaran benar saat transaksi ditambah/diubah/dihapus.
**STOP**

## Tahap 3b — Transaksi berulang ⬜
- `recurring_rules`; generator saat app dibuka/aktif lewat fungsi SQL idempoten (`recurring_id` + `recurring_on` unik), aturan akhir bulan (D-14)
- Pengingat di Beranda ("perlu dicatat", jatuh tempo) (D-11)
**Selesai bila:** test jadwal (harian–tahunan, tanggal 31, app lama tidak dibuka) lolos; tidak ada transaksi ganda walau dibuka di dua HP bersamaan.
**STOP**

## Tahap 3c — Utang-piutang & target ⬜
- `debts`, `goals`; pelunasan sebagian = transaksi dengan `debt_id`; teks "catatan utang-piutang" (P8)
**Selesai bila:** sisa utang & progres target benar setelah transaksi terkait diubah/dihapus.
**STOP**

## Tahap 4a — Laporan & grafik ⬜
- Fungsi SQL laporan (arus kas, per kategori, tren, saldo bersih) per grup/gabungan (D-35); library grafik (STYLEGUIDE §9)
**Selesai bila:** angka laporan = query pembanding di test.
**STOP**

## Tahap 4b — Ekspor & backup ⬜
- Ekspor CSV & PDF (unduh di web); backup JSON berversi + restore (D-12); pengingat backup mingguan (D-36)
**Selesai bila:** backup → restore ke akun uji menghasilkan data identik.
**STOP**

## Tahap 5 — Keamanan & privasi ⬜
- Kunci PIN di app (D-18)
- **Hapus akun & semua data** dari app (fungsi server dengan hak terbatas; cascade `user_id`) (PRD C9)
- Kebijakan privasi id/en di Vercel (menyebut Supabase sebagai tempat data) + Pengaturan › Tentang (versi, lisensi)
**Selesai bila:** hapus akun uji → 0 baris tersisa milik user itu; halaman privasi publik.
**STOP**

## Tahap 6a — Editor tema ⬜
- Warna per grup token, bentuk, font & skala; pratinjau; profil; indikator keterbacaan; reset darurat (D-28); token terkunci (Q1)
**Selesai bila:** semua token bisa diubah & langsung berlaku tanpa jank; profil tersimpan di akun.
**STOP**

## Tahap 6b — Poles ⬜
- Profiling web di kedua HP (muat pertama, scroll); audit aksesibilitas & kontras
**Selesai bila:** target PRD §6 tercapai atau selisihnya tercatat.
**STOP**

## Tahap 7 — Rilis v1 (web produksi) ⬜
- Ikon app & splash, versi (D-22), STORE-COMPLIANCE diperbarui
**Selesai bila:** v1 dipakai harian di kedua HP.
**STOP**

## Tahap 8a — Fase 2: offline + sinkron ⬜
drift (D-03) sebagai sumber data UI + sinkron ke Supabase yang sama (ARCHITECTURE §6); repository diganti (D-34).
Target (Fillian 28 Des, D-50): APK berjalan penuh tanpa internet; semua aturan di ARCHITECTURE §6 "Aturan server yang
disalin ke drift" punya padanan lokal + test yang sama.

## Tahap 8b — Fase 2: APK Android ⬜
Android SDK (lokal atau CI), target API 37 (D-29), `applicationId` `id.kantongkita.app` (D-21), keystore (D-24), notifikasi & biometrik (D-11).
Checklist yang sudah ketahuan (cek 28 Des): izin `INTERNET` di `AndroidManifest.xml` utama (sekarang hanya di debug);
`applicationId` masih `id.kantongkita.kantong_kita` → ganti ke `id.kantongkita.app` **sebelum** pemasangan pertama;
nama app masih `kantong_kita`; ikon masih bawaan Flutter; signing masih debug → keystore; Android SDK + JDK belum
terpasang di laptop & komputer kantor. Versi web (Tahap 7) tetap jalan untuk iPhone (D-51).

## Tahap 9 — Store ⏸
Keputusan Fillian. Checklist: STORE-COMPLIANCE §1–§3, §5. Sebelum ada pengguna lain: **SMTP sendiri** untuk email Auth (STORE-COMPLIANCE X5).
