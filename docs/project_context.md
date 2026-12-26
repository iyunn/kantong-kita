# Project Context — Kantong Kita

> Snapshot state aplikasi **saat ini**. Bukan riwayat (riwayat: `development-journal.md`).
> Setiap update wajib mengecek SEMUA section agar tetap akurat & tidak kontradiktif bila dibaca
> tanpa konteks chat (`chat-rule.md` §8).
> Terakhir diupdate: 27 Desember 2026 — Tahap 1c selesai (skema inti + RLS di Supabase, uji RLS lulus)

---

## 1. Ringkasan

Pencatatan keuangan pribadi + usaha dalam satu aplikasi (pemisahan lewat grup dompet), tampilan
futuristik flat yang bisa dikustom penuh. **Fase 1 (sekarang): Flutter Web di Vercel untuk Android &
iPhone + Supabase (login email)**; Fase 2: offline + APK; Fase 3: store. ID: `id.kantongkita.app`.
Status: **proyek Flutter kosong di repo, CI hijau (Tahap 1b-1); belum ada fitur.**

| Dokumen | Isi |
|---|---|
| `PRD.md` | Scope v1, keputusan Fillian 19 Des, pertanyaan terbuka Q1–Q9 |
| `ARCHITECTURE.md` | Keputusan D-01–D-37 (D-30 = Fase 1 online), skema, rencana Fase 2, konvensi |
| `ROADMAP.md` | Tahap 0–9, masing-masing diakhiri STOP |
| `STYLEGUIDE.md` | Registri token (warna/bentuk/font), preset draf Midnight & Daylight, aturan teks minim |
| `STORE-COMPLIANCE.md` | Syarat Play, App Store, regulasi + status; syarat yang aktif bila sinkron/AI ditambah |
| `chat-rule.md` | Pola kerja Fillian × Claude |

## 2. Features Completed

Belum ada.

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

Uji: `supabase/tests/rls_core.sql` (13 skenario) — **lulus** di Supabase (27 Des) dan di PostgreSQL uji workspace Claude.
Belum ada: `budgets`, `recurring_rules`, `debts`, `goals`, `theme_profiles`, fungsi saldo/laporan (tahap berikutnya).
Uang `bigint` satuan terkecil; `transactions.amount` > 0 kecuali `adjustment` (boleh negatif).

## 5. File Structure

```
.github/workflows/ci.yml     # format, analyze, test, build web
android/ ios/                # hasil flutter create (ios/ & android/ belum dipakai di Fase 1)
docs/                        # dokumen proyek
env/example.json             # contoh konfigurasi (env/* lain diabaikan git)
lib/main.dart                # layar kerangka "Kantong Kita / Tahap 1b"
lib/{app,core,features,l10n}/.gitkeep
test/widget_test.dart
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
| Web | Vercel project `kantong-kita` (akun Fillian), deploy manual: `flutter build web --release` → `npx vercel deploy build/web --prod`; repo **tidak** dihubungkan ke Vercel (D-23). Terbuka dari ikon di Android & iPhone; Fillian menilai muatnya cepat (27 Des) |
| Backend | Supabase Free, project `kantong-kita`; Supabase CLI **v3** via `npx supabase` (`config.jsonc`; perintah ke project wajib `--remote`) |
| Perangkat uji | Android (Chrome) + iPhone (Safari) milik Fillian |
| CI | GitHub Actions: format, analyze, test, build web — **hijau** (commit `e096464`) |

## 7. Libraries

Terpasang: `material_ui` ^1.14.0, `flutter_lints`, `cupertino_icons` (bawaan template). Dart SDK constraint `^3.14.3`. Rencana (versi
dicek ke pub.dev saat dipasang): `supabase_flutter` (1d), `flutter_riverpod` (+ generator), `go_router`,
`intl`, `uuid`, library grafik & PDF (Tahap 4); `drift` di Fase 2.

## 8. Known Issues / Open Questions

- PRD Q1 (elemen desain terkunci) & Q2 (review preset) menunggu Fillian — Q2 di Tahap 2a.
- PRD Q5 (versi minimum Android/iOS) baru relevan di Fase 2.
- Paket UI pihak ketiga yang masih memakai Material lama mungkin butuh *compatibility bridge* `material_ui` — dicek saat memasang paket (mis. grafik, Tahap 4a).
- Ukuran build web: `main.dart.js` ±1,8 MB + mesin render ±4–7 MB (wasm); waktu muat belum diukur dengan angka — ditinjau ulang di Tahap 6b.
- URL deployment unik (`…-fillians-projects.vercel.app`) berganti tiap deploy dan kemungkinan dilindungi login Vercel; pakai domain produksi project.
