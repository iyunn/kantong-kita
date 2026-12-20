# ROADMAP — Kantong Kita

> Urutan kerja. **Setiap tahap berdiri sendiri dan diakhiri STOP** — Claude berhenti, Fillian apply +
> jalankan di Android & iPhone + push, lalu konfirmasi sebelum tahap berikutnya (`chat-rule.md` §3).
> Repo: `github.com/iyunn/kantong-kita` (publik)
> Status: ⬜ belum · 🚧 dikerjakan · ✅ selesai · ⏸ ditunda
> Terakhir diupdate: 20 Desember 2026

Setiap kali tahap selesai: update status di file ini + entry baru di `development-journal.md`.
Butir `P*`/`A*`/`X*`/`L*`/`O*` merujuk `STORE-COMPLIANCE.md`.

---

## Ringkasan

| Tahap | Nama | Status |
|---|---|---|
| 0 | Konfirmasi arah produk | ✅ 19 Des 2026 |
| 1a | Repo + dokumen perancangan | ✅ 20 Des 2026 |
| 1b | Lingkungan dev, proyek Flutter (Android + web), CI, deploy web ke Vercel | ⬜ |
| 2a | Sistem token tema + preset, l10n id/en, router, app shell | ⬜ |
| 2b | Database lokal (Android terenkripsi + web WASM), Money & waktu | ⬜ |
| 2c | Grup dompet, dompet, kategori | ⬜ |
| 2d | Transaksi: catat, daftar, cari, saldo | ⬜ |
| 3a | Anggaran | ⬜ |
| 3b | Transaksi berulang + notifikasi (Android) / pengingat (web) | ⬜ |
| 3c | Utang-piutang + target tabungan | ⬜ |
| 4a | Laporan & grafik | ⬜ |
| 4b | Ekspor CSV/PDF + backup/restore + ketahanan data web | ⬜ |
| 5 | Keamanan & privasi: kunci aplikasi, kebijakan privasi, halaman Tentang | ⬜ |
| 6a | Editor tema (warna, bentuk, font, profil) | ⬜ |
| 6b | Poles: audit performa, aksesibilitas, kontras | ⬜ |
| 7 | Build rilis: APK/AAB bertanda tangan + web produksi | ⬜ |
| 8 | Store (Play / App Store) | ⏸ keputusan Fillian |

**v1.0** = Tahap 1–7. Kandidat PRD §5.D (sinkron, AI, iOS native, dll.) baru dikerjakan setelahnya.

Branch kerja: `main`. Fitur besar boleh pakai branch sementara (`feat/...`) lalu merge.

---

## Tahap 0 — Konfirmasi arah produk ✅
Jawaban Fillian 19 Des 2026 tercatat di PRD §10 ("Keputusan yang sudah dijawab").

## Tahap 1a — Repo + dokumen ✅
- Repo publik `kantong-kita`, `.gitattributes` (LF), README
- `docs/`: chat-rule, PRD, ARCHITECTURE, ROADMAP, STYLEGUIDE, STORE-COMPLIANCE, project_context, development-journal
**Selesai bila:** dokumen ter-push dan bisa dibaca via raw GitHub.
**STOP**

## Tahap 1b — Lingkungan dev, proyek Flutter, CI, Vercel ⬜
- Prasyarat PC: Flutter SDK stabil terbaru, Android Studio (SDK), VS Code + ekstensi Flutter; `flutter doctor` bersih untuk Android & web
- `flutter create --platforms android,ios,web` dengan nama paket Dart `kantong_kita`, lalu ID aplikasi diset tepat `id.kantongkita.app` (D-21) di konfigurasi Android (`namespace`/`applicationId` + lokasi `MainActivity`) dan iOS (bundle ID) — perintah persis disiapkan di tahap ini, hasilnya diverifikasi dengan membaca kedua file konfigurasi
- `analysis_options.yaml` ketat; struktur folder ARCHITECTURE §3 (kosong)
- `compileSdk`/`targetSdk` = **37 (Android 17)** (D-29, P3); `minSdk` dari PRD Q5 — bila Flutter stabil/AGP saat itu belum mendukung 37, pakai tertinggi yang didukung dan catat di project_context
- `web/manifest.json` (nama, ikon sementara, `display: standalone`) agar bisa dipasang ke Home Screen
- `vercel.json` (rewrite SPA) + cara deploy `build/web` ke Vercel (D-23); ukur ukuran bundel & waktu muat pertama di iPhone
- `.github/workflows/ci.yml`: format, analyze, test, `flutter build web`
- Catat versi Flutter/Dart & dependency di project_context
**Selesai bila:** app "Kantong Kita" kosong jalan di HP Android (via `flutter run`) **dan** terbuka dari Home Screen iPhone lewat URL Vercel; CI hijau.
**STOP**

## Tahap 2a — Sistem token tema & app shell ⬜
- Registri token (STYLEGUIDE §2–§4) → `ThemeData` + `ThemeExtension`; preset Midnight & Daylight; ikut tema sistem
- Pilih font (3–4) & set ikon; cek lisensi + angka tabular (D-10, X4); bundel sebagai aset
- l10n id/en + pemilih bahasa (D-17)
- go_router: navigasi bawah (Beranda, Transaksi, ＋, Laporan, Lainnya) + layar placeholder
- Edge-to-edge & predictive back (P4)
- Komponen awal: `AppButton`, `AmountText`, `StatTile`, `EmptyState`
- Unit test: serialisasi token ↔ JSON, preset lolos kontras AA (dihitung di test)
**Selesai bila:** Fillian mereview tampilan preset di Android & iPhone (PRD Q2); ganti bahasa & tema sistem langsung berlaku.
**STOP**

## Tahap 2b — Database lokal ⬜
- drift: koneksi native (SQLite + SQLCipher, kunci di secure storage) & web (WASM, OPFS/IndexedDB) lewat conditional import (D-03)
- Uji header COOP/COEP di Vercel bila drift butuh untuk OPFS (D-23)
- Tabel inti: `wallet_groups`, `wallets`, `categories`, `transactions`, `app_settings` + kolom [S] (D-04) + index
- `Money`, `Currency`, format/parse nominal id/en; `occurred_on` (D-05, D-16) + unit test
- Cek kompatibilitas 16 KB plugin native (P5)
- Rutin pembersihan soft delete > 30 hari
**Selesai bila:** data uji tersimpan & bertahan setelah app ditutup di Android dan di iPhone (Home Screen); file DB Android tidak terbaca sebagai SQLite polos; test lolos.
**STOP**

## Tahap 2c — Grup dompet, dompet, kategori ⬜
- CRUD grup dompet (nama, ikon, warna, urutan) (D-06)
- CRUD dompet (jenis, grup, saldo awal, arsip, urutan)
- Kategori bawaan id/en (draf → review Fillian, Q3) + CRUD kategori (1 tingkat sub, arsip bila terpakai)
- Onboarding singkat (PRD A1)
**Selesai bila:** semua bisa dikelola offline di kedua platform.
**STOP**

## Tahap 2d — Transaksi ⬜
- `AmountPad` + form 4 tipe (pemasukan, pengeluaran, transfer + biaya, penyesuaian)
- Daftar per tanggal + total harian, filter (grup/dompet/kategori/tipe/rentang), cari, geser-hapus + Urungkan
- Saldo per dompet, per grup, total (D-15); Beranda: saldo + chip grup + transaksi terbaru
- Unit test saldo (transfer antar-grup + biaya, hapus/urungkan, batas bulan)
**Selesai bila:** saldo benar; scroll 10.000 transaksi dummy mulus di Android (diukur profile mode) & dapat diterima di iPhone web.
**STOP**

## Tahap 3a — Anggaran ⬜
- Tabel `budgets` (migrasi drift + test); per kategori/total, filter grup, rollover
- `BudgetRing`/`BudgetBar` di Beranda & layar Anggaran; status 80/100%
**Selesai bila:** sisa anggaran benar saat transaksi ditambah/diubah/dihapus.
**STOP**

## Tahap 3b — Transaksi berulang ⬜
- Tabel `recurring_rules`; generator saat app dibuka/aktif, idempoten (`recurring_id` + `recurring_on`), aturan akhir bulan (D-14)
- Android: notifikasi lokal terjadwal untuk mode "ingatkan", jatuh tempo, anggaran 80/100% — izin saat dinyalakan (P11, X2)
- Web: daftar "perlu dicatat" & pengingat di Beranda (D-11)
**Selesai bila:** test jadwal (harian–tahunan, tanggal 31, app tidak dibuka beberapa hari) lolos; tidak ada transaksi ganda.
**STOP**

## Tahap 3c — Utang-piutang & target ⬜
- Tabel `debts`, `goals`; pelunasan sebagian = transaksi dengan `debt_id`; progres target dari saldo dompet
- Teks UI "catatan utang-piutang" (P8)
**Selesai bila:** sisa utang & progres target benar setelah transaksi terkait diubah/dihapus.
**STOP**

## Tahap 4a — Laporan & grafik ⬜
- Arus kas bulanan, per kategori (donat + daftar), tren 6–12 bulan, saldo bersih; semua per grup/gabungan
- Pilih library grafik (STYLEGUIDE §9); agregasi di SQL (D-27)
**Selesai bila:** angka laporan = hasil query pembanding di test; layar laporan lancar.
**STOP**

## Tahap 4b — Ekspor & backup ⬜
- Ekspor CSV transaksi & PDF laporan bulanan (Android: share sheet; web: unduh)
- Backup JSON berversi + restore (validasi, pratinjau, satu transaksi) (D-12)
- Web: `navigator.storage.persist()`, banner pasang ke Home Screen, pengingat backup > 7 hari (D-13)
**Selesai bila:** backup Android → restore iPhone (dan sebaliknya) identik; test round-trip lolos.
**STOP**

## Tahap 5 — Keamanan & privasi ⬜
- Kunci aplikasi: PIN (semua), biometrik (Android), samarkan pratinjau app switcher (D-18)
- Kebijakan privasi id/en di Vercel (P9, L1, X3) + Pengaturan › Tentang (versi, lisensi X4, tautan privasi)
**Selesai bila:** kunci aktif setelah app dibuka ulang/kembali dari latar; halaman privasi bisa diakses publik.
**STOP**

## Tahap 6a — Editor tema ⬜
- Pengaturan › Tampilan: warna per grup token, bentuk, font & skala (STYLEGUIDE §11)
- Pratinjau langsung, profil (simpan/ganti/ekspor/impor), indikator keterbacaan, reset darurat (D-28)
- Token terkunci sesuai Q1 (bila sudah ditetapkan)
**Selesai bila:** semua token di registri bisa diubah & langsung berlaku tanpa jank; profil ikut backup.
**STOP**

## Tahap 6b — Poles ⬜
- Profiling performa (DevTools) di HP Android kelas menengah & iPhone; perbaiki regresi (PRD §6)
- Audit aksesibilitas (skala teks 200%, pembaca layar) & kontras preset
**Selesai bila:** target PRD §6 tercapai atau selisihnya tercatat dengan alasan.
**STOP**

## Tahap 7 — Build rilis ⬜
- Android: keystore rilis di luar repo (D-24), APK rilis (pakai sendiri) + AAB (siap Play, P12), R8, `--split-debug-info`; cek 16 KB (P5)
- Web produksi di Vercel; ikon app & splash; versi (D-22)
- Perbarui STORE-COMPLIANCE (status semua butir §1, §3, §4)
**Selesai bila:** APK rilis terpasang di HP Fillian; web produksi jalan dari Home Screen iPhone; checklist store §1/§3/§4 ✅ atau dicatat alasannya.
**STOP**

## Tahap 8 — Store ⏸
Diurus terpisah sesuai keputusan Fillian. Checklist: P1, P2, P6, P7, X1, L2 (+ §2 bila iOS native).
