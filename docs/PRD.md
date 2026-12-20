# PRD — Kantong Kita

> Product Requirements Document. Dibuat: 19 Desember 2026 · Pemilik: Fillian ·
> Status: **v1.0 — arah produk dikonfirmasi Fillian (19 Des 2026)**; pertanyaan sisa di §10.
>
> Dokumen terkait: [`ARCHITECTURE.md`](./ARCHITECTURE.md) (keputusan teknis & skema),
> [`ROADMAP.md`](./ROADMAP.md) (tahapan kerja), [`STYLEGUIDE.md`](./STYLEGUIDE.md) (tampilan & kustomisasi),
> [`STORE-COMPLIANCE.md`](./STORE-COMPLIANCE.md) (syarat store), [`chat-rule.md`](./chat-rule.md) (pola kerja),
> [`project_context.md`](./project_context.md) (state saat ini).

---

## 1. Latar Belakang

Uang pribadi dan uang usaha sering bercampur di rekening & e-wallet yang sama atau tersebar di
banyak sumber, sehingga saldo total, arus kas, dan "uangku ke mana" tidak pernah jelas. Aplikasi
pencatatan yang ada cenderung ramai teks, memisahkan pribadi/usaha jadi dua mode yang repot, atau
mewajibkan akun & internet.

**Kantong Kita** adalah satu aplikasi untuk pribadi **dan** usaha: semua sumber uang dicatat di satu
tempat, dikelompokkan bebas (mis. "Pribadi", "Toko"), dengan tampilan futuristik yang bersih, teks
minim, bisa dikustom sesuai selera, cepat, dan jalan tanpa internet maupun akun.

## 2. Tujuan

| # | Tujuan | Ukuran keberhasilan |
|---|---|---|
| G1 | **Mencatat secepat mungkin** | Transaksi tersimpan ≤ 3 ketukan setelah nominal diketik |
| G2 | **Semua sumber uang terlihat** | Saldo per dompet, per grup, dan total di Beranda |
| G3 | **Pribadi & usaha terpisah tanpa pindah mode** | Laporan & anggaran bisa per grup dompet atau gabungan |
| G4 | **Tampilan milik user** | Warna semua elemen, bentuk, dan font bisa diubah; tersimpan sebagai profil tema |
| G5 | **Cepat** | 60 fps di daftar 10.000 transaksi; cold start Android < 2 dtk (diukur, D-27) |
| G6 | **Data aman & tidak hilang** | DB Android terenkripsi; backup/restore file teruji round-trip |
| G7 | **Siap terbit kapan saja** | Semua butir STORE-COMPLIANCE §1–§3 terpenuhi saat build rilis |

## 3. Non-Goals (v1 tidak mengerjakan)

- **Akun, server, sinkron antar-perangkat** → PRD D1.
- **Asisten AI** dalam bentuk apa pun → PRD D2.
- **App iOS native / App Store** → iPhone memakai versi web dulu (ARCHITECTURE D-01, D-26).
- Sinkron otomatis dengan bank/e-wallet; membaca SMS/notifikasi bank.
- Investasi, trading, kripto, produk pinjaman, pembayaran.
- Konversi kurs otomatis.
- Efek visual berat (blur, glow) — keputusan desain flat (D-09).

## 4. Pengguna & Lingkungan

**Pengguna v1:** Fillian sendiri (Android + iPhone), mungkin keluarga. Dibangun agar siap dipakai
publik: individu yang punya beberapa sumber uang, termasuk pelaku usaha kecil yang mencampur
keuangan pribadi & usaha.

| Komponen | Nilai |
|---|---|
| Android | App native (APK pribadi; AAB saat ke Play) |
| iPhone | Versi web di Vercel, dipasang ke Home Screen |
| Koneksi | Tidak dibutuhkan setelah app terpasang/termuat |
| Bahasa | Indonesia + Inggris |
| Mata uang dasar | IDR (struktur siap mata uang lain — Q4) |
| Development | PC Windows, tanpa Mac |

## 5. Scope v1

### A. Pencatatan & Uang

| ID | Requirement |
|---|---|
| A1 | **Onboarding singkat**: bahasa, mata uang, buat dompet pertama (bisa dilewati) |
| A2 | **Grup dompet** buatan user (nama, ikon, warna, urutan); dompet boleh tanpa grup |
| A3 | **Dompet/rekening**: cash, bank, e-wallet, kartu kredit, lainnya; saldo awal; arsip; urutan |
| A4 | **Kategori** pemasukan/pengeluaran, 1 tingkat sub-kategori, ikon & warna; set bawaan id/en (Q3) |
| A5 | **Transaksi**: pemasukan, pengeluaran, transfer antar-dompet/antar-grup (+ biaya admin), penyesuaian saldo; catatan & tag; ubah; hapus dengan Urungkan |
| A6 | **Daftar transaksi** per tanggal + total harian; filter grup/dompet/kategori/tipe/rentang; cari teks |
| A7 | **Anggaran bulanan** per kategori atau total, bisa dibatasi ke satu grup; peringatan 80% & 100%; rollover opsional |
| A8 | **Transaksi berulang** (harian/mingguan/bulanan/tahunan): otomatis dicatat atau diingatkan dulu |
| A9 | **Utang-piutang** (catatan pribadi antar-orang): pihak, jumlah, jatuh tempo, pelunasan sebagian |
| A10 | **Target tabungan** terhubung ke dompet; progres & perkiraan tanggal tercapai |
| A11 | **Laporan**: arus kas bulanan, per kategori, tren 6–12 bulan, saldo bersih; semua bisa per grup atau gabungan |
| A12 | **Ekspor** CSV (transaksi) & PDF (laporan bulanan) |

### B. Tampilan & Personalisasi

| ID | Requirement |
|---|---|
| B1 | **Tema kustom**: warna semua peran token, bentuk (radius, garis, bayangan), font & skala teks (STYLEGUIDE §2–§5) |
| B2 | **Preset bawaan** minimal 2 (gelap & terang) yang lolos kontras AA; ikut tema sistem atau dipilih manual |
| B3 | **Profil tema**: simpan beberapa, ganti cepat, ekspor/impor sebagai file |
| B4 | Indikator keterbacaan di editor + "Kembalikan tema bawaan" yang selalu bisa dijangkau (D-28) |
| B5 | Elemen tertentu dikunci sesuai keputusan Fillian (Q1) |
| B6 | Teks seminim mungkin: ikon + angka + label pendek; tanpa paragraf penjelasan di layar utama |

### C. Data, Keamanan & Platform

| ID | Requirement |
|---|---|
| C1 | **Offline penuh**, tanpa akun |
| C2 | **Backup & restore** file JSON berversi; pengingat backup bila > 7 hari (D-12, D-13) |
| C3 | **Kunci aplikasi** PIN (semua) + biometrik (Android) (D-18) |
| C4 | DB Android terenkripsi (D-03) |
| C5 | **Web/PWA untuk iPhone**: bisa dipasang ke Home Screen, jalan offline setelah termuat, panduan pemasangan, minta penyimpanan persisten (D-13) |
| C6 | Notifikasi lokal di Android (berulang, jatuh tempo, anggaran); di web diganti pengingat dalam app (D-11) |
| C7 | Dua bahasa id/en, bisa diganti di Pengaturan (D-17) |
| C8 | Izin minimum: notifikasi & biometrik (Android). **Tanpa** kamera, lokasi, kontak, SMS di v1 |

### D. Kandidat Pengembangan (BELUM DIKONFIRMASI)

Tidak dikerjakan sebelum Fillian memilih. Item baru ditambahkan di sini.

| ID | Kandidat | Catatan |
|---|---|---|
| D1 | **Akun + sinkron antar-perangkat** (Android ↔ iPhone) | Rencana di ARCHITECTURE §6; memunculkan syarat store akun |
| D2 | **Asisten AI**: input bahasa alami, kategori otomatis, tanya-jawab data, insight | Rancangan awal (sebelum konfirmasi) disimpan di journal 19 Des; memunculkan syarat persetujuan AI App Store |
| D3 | **App iOS native** di App Store | ARCHITECTURE D-26 |
| D4 | Input cepat berbasis aturan tanpa AI ("makan 25rb gopay") | Bisa offline & gratis |
| D5 | Scan struk (OCR di HP) | Butuh izin kamera |
| D6 | Buku bersama keluarga/tim | Butuh D1 |
| D7 | Widget Home Screen Android | Saldo / tambah cepat |
| D8 | Impor CSV dari aplikasi lain / e-statement bank | Format tiap sumber berbeda |
| D9 | Tata letak Beranda bisa diatur user | Tidak dipilih di konfirmasi 19 Des; kandidat |

## 6. Kebutuhan Non-Fungsional

Target diukur saat uji, bukan hasil yang sudah terbukti.

| Aspek | Target |
|---|---|
| Kinerja | 60 fps scroll 10.000 transaksi; simpan transaksi < 100 ms; cold start Android < 2 dtk; web termuat < 4 dtk pertama kali di 4G, < 1,5 dtk berikutnya (cache) |
| Ukuran | APK per ABI < 25 MB; bundel web seringan mungkin (renderer & aset diukur Tahap 1b) |
| Offline | Semua fitur v1 jalan tanpa internet |
| Keamanan | DB Android terenkripsi; PIN di-hash; tidak ada data keluar perangkat |
| Aksesibilitas | Preset bawaan kontras AA; target sentuh ≥ 48dp; ikut ukuran teks sistem; label aksesibilitas walau teks di layar minim |
| Maintainability | Lint ketat; unit test logika uang/jadwal/backup; migrasi drift teruji; dokumentasi sesuai `chat-rule.md` |

## 7. Definition of Done — v1.0

- [ ] Semua fitur §5.A–C jalan di HP Android fisik **dan** iPhone (web, Home Screen)
- [ ] Backup dari Android → restore di iPhone (dan sebaliknya) menghasilkan data identik
- [ ] Unit test uang, saldo, anggaran, jadwal berulang, utang, backup lolos
- [ ] Target performa §6 terukur di HP Android kelas menengah
- [ ] Preset bawaan lolos audit kontras di kedua tema
- [ ] Semua butir STORE-COMPLIANCE §1–§3 berstatus ✅ (siap terbit walau belum diunggah)

## 8. Risiko & Mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Data di web (iPhone) terhapus browser | Data hilang | Pasang ke Home Screen, penyimpanan persisten, pengingat backup (D-13) |
| Data di Android hilang (HP rusak/uninstall) | Data hilang | Pengingat backup; sinkron = kandidat D1 |
| Flutter Web lebih berat/lambat di Safari | Pengalaman iPhone kurang mulus | Flat tanpa blur (D-09); ukur renderer & ukuran bundel di Tahap 1b; app native iOS = D3 |
| Kustomisasi penuh membuat UI tidak terbaca | User bingung/terkunci | Preset AA, indikator keterbacaan, reset darurat (D-28) |
| Kustomisasi penuh menurunkan performa | Lambat | Token dibaca dari `ThemeExtension`, tema baru diterapkan sekali (D-27) |
| Aturan store berubah sebelum rilis | Build ditolak | STORE-COMPLIANCE dicek ulang sebelum rilis; Flutter di-upgrade berkala |
| Scope creep | v1 tidak selesai | Kandidat §5.D baru setelah DoD §7 |

## 9. Milestone

Rincian & status: [`ROADMAP.md`](./ROADMAP.md).

| Milestone | Isi |
|---|---|
| M0 | Keputusan arah produk ✅ + repo & dokumen |
| M1 | Fondasi: proyek Flutter (Android + web), CI, deploy web ke Vercel, sistem token tema, DB lokal |
| M2 | Pencatatan: grup dompet, dompet, kategori, transaksi |
| M3 | Fitur keuangan: anggaran, berulang, utang-piutang, target |
| M4 | Laporan & ekspor, backup/restore |
| M5 | Editor tema, kunci aplikasi, kebijakan privasi, poles performa |
| M6 | Build rilis Android + web produksi (siap terbit) |
| M7 | Store (terpisah, keputusan Fillian) |

## 10. Asumsi & Pertanyaan Terbuka

| # | Hal | Status / default |
|---|---|---|
| Q1 | **Elemen desain yang dikunci** (tidak bisa dikustom user) | Menunggu Fillian — "desain tertentu yang akan saya tetapkan nanti" |
| Q2 | **Arah visual & preset bawaan** (draf "Midnight" gelap & "Daylight" terang di STYLEGUIDE §2) | Draf — direview Fillian di Tahap 2a (boleh kirim referensi app/desain) |
| Q3 | Daftar kategori bawaan | Draf dibuat Tahap 2c, direview Fillian |
| Q4 | Mata uang selain IDR di v1 | Default: IDR saja; skema siap multi-mata uang |
| Q5 | **Versi minimum** yang didukung (Android `minSdk`, iOS deployment target) + model & versi OS HP uji | Target sudah dipastikan terbaru: Android 17 (API 37), iOS 27 SDK (D-29, 20 Des 2026). Minimum menunggu Fillian |
| Q6 | Kapan masuk store (akun Play US$25 sekali, Apple US$99/tahun) | Ditunda — "publish belakangan" |
| Q7 | Laporan crash (mis. Sentry/Crashlytics) | Default v1: **tanpa** (tidak ada data keluar perangkat) |
| Q8 | Hosting kebijakan privasi | Default: halaman statis di project Vercel yang sama |
| Q9 | Model bisnis bila publik | Ditunda; tidak memengaruhi v1 |

### Keputusan yang sudah dijawab (19 Des 2026)

| Topik | Jawaban Fillian |
|---|---|
| Pengguna | Pribadi + usaha dalam satu app, tanpa mode; terpisah lewat sumber uang (grup dompet bebas) |
| AI | Tanpa AI dulu |
| Data & akun | Offline + sync opsional dipilih, tapi sinkron **nanti**; v1 lokal per HP |
| Fitur v1 | Anggaran, berulang, utang-piutang, target tabungan (+ catat & laporan) |
| Perangkat | Android + iPhone; iPhone lewat web di Vercel |
| Tampilan | Futuristik, clean, premium, gaya Gen Z, teks minim; kustom warna semua elemen + bentuk + font; flat tanpa efek; performa diutamakan |
| Tujuan | Pakai sendiri dulu, tapi siap terbit kapan saja |
| Nama / ID | Kantong Kita · `id.kantongkita.app` |
| Target OS (20 Des) | Terbaru: Android 17 (API 37); iOS 27 SDK untuk app iOS native nanti |
| Repo | Publik |
| Bahasa | Indonesia + Inggris |
