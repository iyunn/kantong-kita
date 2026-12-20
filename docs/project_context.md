# Project Context — Kantong Kita

> Snapshot state aplikasi **saat ini**. Bukan riwayat (riwayat: `development-journal.md`).
> Setiap update wajib mengecek SEMUA section agar tetap akurat & tidak kontradiktif bila dibaca
> tanpa konteks chat (`chat-rule.md` §8).
> Terakhir diupdate: 20 Desember 2026 — Tahap 1a selesai (dokumen ter-push)

---

## 1. Ringkasan

Pencatatan keuangan pribadi + usaha dalam satu aplikasi (pemisahan lewat grup dompet), offline,
tanpa akun, tampilan futuristik flat yang bisa dikustom penuh. Android (native) + web untuk iPhone.
ID: `id.kantongkita.app`. Status: **perancangan v1.0 selesai, belum ada kode.**

| Dokumen | Isi |
|---|---|
| `PRD.md` | Scope v1, keputusan Fillian 19 Des, pertanyaan terbuka Q1–Q9 |
| `ARCHITECTURE.md` | Keputusan D-01–D-29, skema lokal, rencana sinkron (bukan v1), konvensi |
| `ROADMAP.md` | Tahap 0–8, masing-masing diakhiri STOP |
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

Belum dibuat (Tahap 2b). Rancangan: `ARCHITECTURE.md` §4 — `wallet_groups`, `wallets`, `categories`,
`transactions`, `budgets`, `recurring_rules`, `debts`, `goals`, `theme_profiles`, `app_settings`.
Android: SQLite + SQLCipher; web: SQLite WASM (OPFS/IndexedDB).

## 5. File Structure

```
.gitattributes
README.md
docs/
├─ chat-rule.md
├─ PRD.md
├─ ARCHITECTURE.md
├─ ROADMAP.md
├─ STYLEGUIDE.md
├─ STORE-COMPLIANCE.md
├─ project_context.md
└─ development-journal.md
```
Struktur kode target: `ARCHITECTURE.md` §3 (dibuat Tahap 1b).

## 6. Environment

| Hal | Nilai |
|---|---|
| Flutter / Dart | Belum dipasang. Stabil terbaru saat perancangan: Flutter 3.50.x (Nov 2026) — versi pakai dicatat Tahap 1b |
| Android targetSdk / minSdk | target **37 (Android 17)** (D-29); minSdk menunggu PRD Q5 — dipasang Tahap 1b |
| iOS (native, nanti) | Build dengan iOS 27 SDK / Xcode 27 (D-29); deployment target menunggu Q5 |
| Web | Vercel (Tahap 1b) |
| Perangkat uji | Android + iPhone milik Fillian (model & versi OS: PRD Q5) |
| CI | Belum (Tahap 1b) |

## 7. Libraries

Belum ada. Rencana (versi dicek ke pub.dev saat dipasang): `flutter_riverpod` (+ generator),
`go_router`, `drift` (+ SQLCipher untuk native, WASM untuk web), `flutter_secure_storage`,
`local_auth`, `flutter_local_notifications`, `intl`, `uuid`, library grafik & PDF (Tahap 4).

## 8. Known Issues / Open Questions

- PRD Q1 (elemen desain terkunci) & Q2 (review preset) menunggu Fillian — Q2 di Tahap 2a.
- Perlu tidaknya header COOP/COEP di Vercel untuk drift/OPFS diuji Tahap 1b/2b (D-23).
- Ukuran bundel & waktu muat Flutter Web di Safari iPhone belum diukur (Tahap 1b).
