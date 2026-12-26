# ROADMAP — Kantong Kita

> Urutan kerja. **Setiap tahap berdiri sendiri dan diakhiri STOP** — Claude berhenti, Fillian apply +
> tes di Android & iPhone + push, lalu konfirmasi sebelum tahap berikutnya (`chat-rule.md` §3).
> Langkah setup/instalasi di dalam satu tahap juga diberikan **satu per satu**, menunggu konfirmasi.
> Repo: `github.com/iyunn/kantong-kita` (publik)
> Status: ⬜ belum · 🚧 dikerjakan · ✅ selesai · ⏸ ditunda
> Terakhir diupdate: 27 Desember 2026 — 1d hampir selesai (tinggal uji iPhone); **revisi Fase 1 online** (ARCHITECTURE D-30)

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
| 2a | Sistem token tema + preset, l10n id/en, router, app shell | ⬜ |
| 2b | Lapisan repository, Money & waktu, fungsi SQL saldo | ⬜ |
| 2c | Grup dompet, dompet, kategori | ⬜ |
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

## Tahap 2a — Sistem token tema & app shell ⬜
- Registri token (STYLEGUIDE §2–§4) → `ThemeData` + `ThemeExtension` (dari `material_ui`); preset Midnight & Daylight; ikut tema sistem
- Pilih font (3–4) & set ikon; cek lisensi + angka tabular (D-10, X4); bundel sebagai aset
- l10n id/en + pemilih bahasa (D-17); pindahkan teks bertanda `L10N(2a)` (layar masuk & Beranda sementara) ke ARB, dan tampilan bertanda `TEMA(2a)` ke token
- go_router: navigasi bawah (Beranda, Transaksi, ＋, Laporan, Lainnya) + placeholder; guard login
- Komponen awal: `AppButton`, `AmountText`, `StatTile`, `EmptyState`
- Unit test: token ↔ JSON, preset lolos kontras AA
**Selesai bila:** Fillian mereview preset di kedua HP (PRD Q2); ganti bahasa & tema langsung berlaku.
**STOP**

## Tahap 2b — Repository, Money & waktu ⬜
- Antarmuka repository (domain) + implementasi Supabase (D-34)
- `Money`, `Currency`, format/parse nominal id/en; `occurred_on` (D-05, D-16) + unit test
- migrasi `…_balances.sql`: view/fungsi saldo dompet, grup, total (D-35) + uji RLS
**Selesai bila:** test Money/waktu lolos; fungsi saldo mengembalikan angka benar untuk data uji.
**STOP**

## Tahap 2c — Grup dompet, dompet, kategori ⬜
- CRUD grup dompet (D-06), dompet (jenis, grup, saldo awal, arsip, urutan)
- Kategori bawaan id/en (draf → review Fillian, Q3) + CRUD kategori
- Onboarding singkat (PRD A1)
**Selesai bila:** semua bisa dikelola di kedua HP; data sama di keduanya setelah dimuat ulang.
**STOP**

## Tahap 2d — Transaksi ⬜
- `AmountPad` + form 4 tipe (pemasukan, pengeluaran, transfer + biaya, penyesuaian)
- Daftar per tanggal + total harian (berhalaman), filter, cari, geser-hapus + Urungkan
- Beranda: saldo total + chip grup + transaksi terbaru
- Unit test saldo (transfer antar-grup + biaya, hapus/urungkan, batas bulan)
**Selesai bila:** saldo benar; daftar 10.000 transaksi dummy tetap lancar.
**STOP**

## Tahap 3a — Anggaran ⬜
- `budgets` (migrasi + RLS + uji); fungsi status anggaran (D-35); `BudgetRing`/`BudgetBar`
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

## Tahap 8b — Fase 2: APK Android ⬜
Android SDK (lokal atau CI), target API 37 (D-29), `applicationId` `id.kantongkita.app` (D-21), keystore (D-24), notifikasi & biometrik (D-11).

## Tahap 9 — Store ⏸
Keputusan Fillian. Checklist: STORE-COMPLIANCE §1–§3, §5. Sebelum ada pengguna lain: **SMTP sendiri** untuk email Auth (STORE-COMPLIANCE X5).
