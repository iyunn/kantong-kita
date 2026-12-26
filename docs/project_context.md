# Project Context — Kantong Kita

> Snapshot state aplikasi **saat ini**. Bukan riwayat (riwayat: `development-journal.md`).
> Setiap update wajib mengecek SEMUA section agar tetap akurat & tidak kontradiktif bila dibaca
> tanpa konteks chat (`chat-rule.md` §8).
> Terakhir diupdate: 26 Desember 2026 — revisi Fase 1 online; Tahap 1b-1 dibuat di PC (belum di-push)

---

## 1. Ringkasan

Pencatatan keuangan pribadi + usaha dalam satu aplikasi (pemisahan lewat grup dompet), tampilan
futuristik flat yang bisa dikustom penuh. **Fase 1 (sekarang): Flutter Web di Vercel untuk Android &
iPhone + Supabase (login email)**; Fase 2: offline + APK; Fase 3: store. ID: `id.kantongkita.app`.
Status: **proyek Flutter kosong sudah dibuat di PC (Tahap 1b-1), belum ada fitur.**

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

Belum dibuat (Tahap 1c). Rancangan: `ARCHITECTURE.md` §4 — PostgreSQL di Supabase (satu project
`kantong-kita`), tabel `user_settings`, `wallet_groups`, `wallets`, `categories`, `transactions`,
`budgets`, `recurring_rules`, `debts`, `goals`, `theme_profiles`; RLS per `user_id` (D-33).
Database lokal (drift) baru di Fase 2.

## 5. File Structure

Di PC Fillian (belum di-push): hasil `flutter create` (android/, ios/, web/, lib/, test/, pubspec.yaml)
+ zip 1b-1. Di repo saat ini: `.gitattributes`, `README.md`, `docs/`. Struktur kode target:
`ARCHITECTURE.md` §3.

## 6. Environment

| Hal | Nilai |
|---|---|
| Flutter / Dart | Flutter **3.50.3** stable (di `C:\dev\flutter`); Dart ikut Flutter |
| UI library | `material_ui` (pengganti `package:flutter/material.dart` yang deprecated di 3.50) |
| Android Studio | **Tidak dipakai di Fase 1**; dibutuhkan (atau CI) di Fase 2 untuk APK |
| Android targetSdk / minSdk | Untuk Fase 2: target **37** (D-29); minSdk menunggu PRD Q5 |
| Web | Vercel via CLI (Tahap 1b-2) |
| Backend | Supabase Free, satu project (Tahap 1c) |
| Perangkat uji | Android (Chrome) + iPhone (Safari) milik Fillian |
| CI | GitHub Actions: format, analyze, test, build web (aktif setelah 1b-1 di-push) |

## 7. Libraries

Terpasang di PC: `material_ui`, `flutter_lints`, `cupertino_icons` (bawaan template). Rencana (versi
dicek ke pub.dev saat dipasang): `supabase_flutter` (1d), `flutter_riverpod` (+ generator), `go_router`,
`intl`, `uuid`, library grafik & PDF (Tahap 4); `drift` di Fase 2.

## 8. Known Issues / Open Questions

- Tahap 1b-1 belum di-push: perlu `flutter analyze` bersih (migrasi `material_ui`) lalu commit.
- PRD Q1 (elemen desain terkunci) & Q2 (review preset) menunggu Fillian — Q2 di Tahap 2a.
- PRD Q5 (versi minimum Android/iOS) baru relevan di Fase 2.
- Paket UI pihak ketiga yang masih memakai Material lama mungkin butuh *compatibility bridge* `material_ui` — dicek saat memasang paket (mis. grafik, Tahap 4a).
- Waktu muat Flutter Web di Safari iPhone belum diukur (Tahap 1b-2).
