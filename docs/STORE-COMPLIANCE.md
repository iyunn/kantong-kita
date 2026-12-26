# STORE-COMPLIANCE — Kantong Kita

> Syarat Google Play, App Store, dan hukum Indonesia, dipetakan ke fitur & tahap ROADMAP — agar app
> **siap terbit kapan saja** walau v1 dipakai sendiri dulu (PRD G7, ARCHITECTURE D-25).
> Dibuat: 19 Desember 2026 (dicek ke sumber resmi tanggal itu).
>
> **Aturan store berubah tiap tahun** (target API Android naik tiap Agustus, SDK iOS minimum naik tiap
> April). **Wajib dicek ulang sebelum setiap rilis.**
>
> Keyakinan: **T** = tinggi (halaman resmi) · **S** = sedang (sumber sekunder / perlu verifikasi) ·
> **R** = rendah (perkiraan pola, belum diumumkan).
> Status: ⬜ belum · 🚧 dikerjakan · ✅ terpenuhi · ➖ tidak berlaku di v1

Cek ulang terakhir: **20 Desember 2026** (target OS terbaru: Android 17, iOS 27) · revisi isi 26 Des 2026 (Fase 1 online)

> **Revisi 26 Des 2026 — Fase 1 online (ARCHITECTURE D-30):** ada **akun email** dan data disimpan di
> **Supabase**. Akibatnya syarat **hapus akun** dan deklarasi data di server **berlaku** saat terbit
> (§5, §7) — dikerjakan di Tahap 5. Tanpa login pihak ketiga & tanpa AI, Sign in with Apple dan
> persetujuan AI **belum** berlaku.

---

## 1. Google Play

| # | Syarat | Dampak ke desain | Tahap | Yakin | Status |
|---|---|---|---|---|---|
| P1 | Akun developer: US$25 sekali, verifikasi identitas (KTP & kartu atas nama legal), verifikasi akses perangkat Android asli (non-root, Android 10+) lewat aplikasi Play Console | Saat masuk store | 8 | T | ⬜ |
| P2 | Akun **personal** yang dibuat setelah 13 Nov 2023 wajib **closed test ≥ 12 tester ≥ 14 hari berturut-turut** sebelum boleh minta akses produksi | Siapkan > 12 tester (keluarga, teman); internal testing untuk iterasi | 8 | T | ⬜ |
| P3 | Aplikasi baru & update wajib **target Android 16 (API 36)** sejak 31 Agu 2026; pola: target dalam 1 tahun dari rilis Android mayor terbaru → perkiraan API 37 wajib mulai Agu 2027 | Kantong Kita **target API 37 (Android 17, terbaru)** sejak awal (D-29) — melampaui syarat | 8b | T (36) · R (tenggat 37) | ⬜ |
| P3b | Target API 37: di layar besar (sw ≥ 600dp) sistem **mengabaikan pembatasan orientasi & resize** | Tata letak adaptif: konten maks. 600dp di tengah, tidak bergantung kunci potret (STYLEGUIDE §8) | 2a | T | ⬜ |
| P4 | Target API 36: **edge-to-edge tidak bisa dimatikan**; animasi *predictive back* aktif | Semua layar hormati inset (STYLEGUIDE §8); back lewat API yang didukung | 2a | T | ⬜ |
| P5 | Aplikasi yang menargetkan Android 15+ wajib mendukung **halaman memori 16 KB** (sejak 1 Nov 2025) | Plugin native (SQLCipher, secure storage, local_auth, notifikasi) harus versi kompatibel; cek di emulator 16 KB & App bundle explorer | 8b | T | ⬜ |
| P6 | **Formulir Data safety** wajib diisi | Fase 1: email (akun) + data keuangan disimpan di server (Supabase sebagai pemroses), terenkripsi saat transit, user bisa minta hapus — §7 | 8 | T | ⬜ |
| P7 | **Deklarasi fitur finansial** wajib diisi semua aplikasi (termasuk di track pengujian), juga yang tanpa fitur finansial | Kantong Kita = pencatatan/anggaran, tanpa pinjaman/pembayaran; kategori yang tepat dipilih saat mengisi | 8 | T (wajib) · S (kategori) | ⬜ |
| P8 | Kebijakan **Financial Services**: aturan ketat untuk aplikasi pinjaman pribadi (termasuk alat bantu pinjaman di sejumlah negara) | Tidak ada fitur yang mempromosikan/menghitung pinjaman; utang-piutang disebut "catatan utang-piutang pribadi" | Semua | S | ✅ by design |
| P9 | **Kebijakan privasi** di Play Console & di dalam app | Halaman privasi id/en di Vercel (PRD Q8) + tautan di Pengaturan › Tentang | 5 | S (cakupan wajibnya) | ⬜ |
| P10 | Izin sensitif (SMS, Call Log, lokasi latar) dibatasi | v1 hanya notifikasi & biometrik (PRD C8) | Semua | T | ✅ by design |
| P11 | Notifikasi: Android 13+ butuh izin runtime `POST_NOTIFICATIONS`; alarm tepat waktu (`SCHEDULE_EXACT_ALARM`) dibatasi | Minta izin saat user menyalakan pengingat; pakai jadwal tidak-presisi kecuali benar-benar perlu | 8b | S | ⬜ |
| P12 | Format rilis Play = **AAB** + Play App Signing | `flutter build appbundle`; upload key terpisah (D-24) | 8b, 9 | T | ⬜ |

## 2. App Store (untuk app iOS native nanti — ARCHITECTURE D-26)

| # | Syarat | Dampak ke desain | Tahap | Yakin | Status |
|---|---|---|---|---|---|
| A1 | **Apple Developer Program** US$99 per tahun (harga lokal bisa berbeda); Apple Account dengan 2FA; nama legal jadi nama penjual | Saat masuk App Store | 8 | T | ➖ |
| A2 | Sejak 28 Apr 2026 build wajib **Xcode 26 + iOS 26 SDK**; Apple sudah mengumumkan **mulai April 2027 wajib iOS 27 SDK** (Xcode 27 rilis 14 Sep 2026) | Build dengan iOS 27 SDK terbaru di CI macOS (D-26, D-29) | 8 | T | ➖ |
| A3 | Sejak 9 Sep 2026 app iOS wajib target **iOS 13 atau lebih baru** | Tidak membatasi (deployment target ikut Flutter & plugin) | 8 | T | ➖ |
| A4 | **Privacy manifest** (`PrivacyInfo.xcprivacy`) + alasan resmi untuk *required reason API*, termasuk dari SDK pihak ketiga (sejak 29 Apr 2024) | Cek manifest tiap plugin saat build iOS | 8 | T | ➖ |
| A5 | **App Privacy** (label privasi) di App Store Connect | Selaras Data safety (§7) | 8 | T | ➖ |
| A6 | Pertanyaan **rating usia** versi baru wajib dijawab | Saat membuat listing | 8 | T | ➖ |
| A7 | **2.1**: catatan review + cara menguji fitur | Tanpa akun → cukup petunjuk singkat | 8 | T | ➖ |
| A8 | **4.2 Minimum functionality**: app tidak boleh sekadar situs web yang dibungkus | App native Flutter (bukan WebView) → aman | 8 | S | ➖ |
| A9 | **3.1.1**: fitur digital berbayar wajib lewat In-App Purchase | Hanya bila ada premium (PRD Q9) | 8 | T | ➖ |

## 3. Berlaku di Kedua Store & Web

| # | Syarat | Dampak | Tahap | Yakin | Status |
|---|---|---|---|---|---|
| X1 | Listing jujur: tidak mengaku penasihat keuangan, tidak mengklaim "100% aman" | Teks listing ditinjau | 8 | T | ⬜ |
| X2 | Izin diminta saat dibutuhkan, dengan konteks singkat | Notifikasi saat pengingat dinyalakan; biometrik saat kunci diaktifkan | 3b, 5 | T | ⬜ |
| X3 | Konsisten antara app, Data safety, App Privacy, kebijakan privasi | §7 jadi sumber tunggal | 5, 8 | T | ⬜ |
| X4 | Konten pihak ketiga berlisensi: font & ikon dibundel harus berlisensi yang mengizinkan distribusi dalam app | Cek lisensi (OFL/Apache/MIT) saat memilih font & ikon; simpan file lisensi; tampilkan di Tentang (`showLicensePage`) | 2a | T | 🚧 27 Des: Space Grotesk & Plus Jakarta Sans OFL 1.1 (tanpa RFN), OFL.txt dibundel & didaftarkan ke `LicenseRegistry`; ikon Phosphor MIT, LICENSE.txt dibundel & didaftarkan juga. Tinggal tombol Tentang › Lisensi (Lainnya, Tahap 2a-4/6b) |
| X5 | **Email Auth Supabase**: server email bawaan hanya mengirim ke anggota tim project dan dibatasi 2 email/jam — tidak cukup untuk pengguna lain (daftar, reset password) | Pasang SMTP sendiri (mis. Brevo/Resend paket gratis) sebelum ada pengguna selain Fillian; batas naik ke 30/jam (bisa diatur). Diputuskan 27 Des: tetap Supabase Auth, bukan auth pihak ketiga (pindah belakangan = ubah skema `user_id` & RLS) | 9 | T | ⬜ |

## 4. Hukum & Regulasi Indonesia

| # | Hal | Dampak | Tahap | Yakin | Status |
|---|---|---|---|---|---|
| L1 | **UU PDP (UU No. 27 Tahun 2022)** mengatur pemrosesan data pribadi oleh pengendali/prosesor | Fase 1 memproses data di server (Supabase). Selama hanya Fillian pemakainya, data yang diproses adalah datanya sendiri. Sebelum dipakai orang lain/publik: persetujuan saat daftar, kebijakan privasi yang menyebut Supabase & lokasi server, hak akses/koreksi/hapus (ekspor + hapus akun), prosedur insiden — pasal dicek ke teks resmi saat itu | 5, 9 | S | ⬜ |
| L2 | Kewajiban pendaftaran **PSE Lingkup Privat** (Komdigi) untuk layanan digital bagi pengguna di Indonesia | Cek cakupan untuk aplikasi perorangan tanpa server sebelum rilis publik | 8 | S | ⬜ |
| L3 | Tidak menyediakan layanan keuangan berizin (pembayaran, pinjaman, investasi) | Tetap sebagai pencatatan | Semua | S | ✅ by design |

## 5. Syarat yang Aktif Saat Kandidat PRD D1/D2/D3 Dikerjakan

| Pemicu | Syarat yang jadi berlaku |
|---|---|
| **Akun (sudah ada sejak Fase 1)** | Hapus akun **di dalam app + tautan web** (Play) dan di dalam app (Apple 5.1.1(v)) → Tahap 5; Data safety & App Privacy menyebut email & data keuangan di server; UU PDP (L1). Bila ditambah login Google/pihak ketiga (PRD D11) → opsi setara seperti **Sign in with Apple** (Apple 4.8) |
| **D2 Asisten AI** | Apple **5.1.2(i)** (diperbarui Nov 2025): ungkapkan & minta izin eksplisit sebelum data pribadi dibagikan ke **AI pihak ketiga** — layar persetujuan di dalam app yang menyebut data apa & penyedianya, tidak cukup hanya kebijakan privasi; API key hanya di server; Data safety: data dibagikan ke penyedia AI |
| **D3 App iOS native** | Semua butir §2 |
| **D5 Scan struk** | Izin kamera saat dipakai + alasan di `Info.plist`/manifest |

## 6. Distribusi di Luar Store (cara v1 dipakai)

| # | Hal | Dampak | Yakin |
|---|---|---|---|
| O1 | **Android — verifikasi developer** berlaku di Indonesia sejak 30 Sep 2026 untuk instal dari toko peserta (Google Play, Galaxy Store, OPPO, Xiaomi GetApps, vivo, HONOR, Transsion); APK tak terdaftar masih bisa dipasang lewat adb (`flutter run`/`flutter install`) atau "alur lanjutan"; Google merencanakan perluasan global 2027 | Untuk HP sendiri: `flutter install` via USB aman. Bila APK dibagikan ke orang lain: daftarkan package `id.kantongkita.app` di Android Developer Console (akun distribusi terbatas tanpa verifikasi ID; batas perangkat di halaman Google tidak konsisten — 20 vs 50 — cek ulang) | T (jadwal) · S (batas) |
| O2 | APK pribadi & build Play memakai kunci berbeda → tidak bisa saling memperbarui | Satu kanal pada satu waktu; backup sebelum pindah kanal (D-24) | T |
| O3 | **Android & iPhone lewat web (PWA) di Vercel** (Fase 1) | Bukan app store, tidak ada review; batasan: tanpa notifikasi HP & biometrik, wajib internet (D-11, D-30) | T |
| O4 | **Vercel paket Hobby** ditujukan untuk pemakaian pribadi/non-komersial | Cukup untuk v1 (pakai sendiri); nilai ulang paket bila web dibuka untuk publik/komersial | S |

## 7. Inventaris Data (sumber untuk Data safety, App Privacy, kebijakan privasi)

| Data | Disimpan di | Keluar dari perangkat? |
|---|---|---|
| Email & password (hash) | Supabase Auth | Ya — ke Supabase (pemroses) |
| Dompet, grup, kategori, transaksi, anggaran, berulang, utang, target, profil tema, pengaturan | Supabase PostgreSQL, terlindungi RLS per user (D-33) | Ya — ke Supabase (pemroses); tidak dibagikan ke pihak lain |
| File backup/CSV/PDF | Perangkat user (diunduh) | Hanya bila user membagikannya sendiri |
| PIN kunci app | Perangkat (hash) | Tidak |
| Pilihan bahasa | Perangkat (`shared_preferences` / LocalStorage browser) | Tidak |
| Log crash / analitik | — | **Tidak ada di v1** (PRD Q7) |
| Lokasi, kontak, kamera, SMS | — | Tidak dikumpulkan |

## 8. Sumber (dicek 19 Des 2026)

- Google Play — Target API level requirements: https://support.google.com/googleplay/android-developer/answer/11926878
- Google Play — Testing requirements for new personal developer accounts: https://support.google.com/googleplay/android-developer/answer/14151465
- Google Play — Register a developer account: https://support.google.com/googleplay/android-developer/answer/6112435
- Google Play — Device verification: https://support.google.com/googleplay/android-developer/answer/14316361
- Google Play — App account deletion requirements: https://support.google.com/googleplay/android-developer/answer/13327111
- Google Play — Financial features declaration: https://support.google.com/googleplay/android-developer/answer/13849271
- Google Play — Financial Services policy: https://support.google.com/googleplay/android-developer/answer/9876821
- Android Developers Blog — 16 KB page size: https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html
- Android 16 behavior changes: https://developer.android.com/about/versions/16/behavior-changes-16
- Android developer verification: https://developer.android.com/developer-verification
- Android 17 is here (16 Jun 2026): https://developer.android.com/blog/posts/android-17-is-here
- Apple — App Store menerima build iOS 27 SDK; syarat iOS 27 SDK mulai April 2027 (9to5Mac, 10 Sep 2026): https://9to5mac.com/2026/09/10/apple-now-accepting-app-store-submissions-built-for-ios-27-macos-27-more/
- Apple — Upcoming requirements: https://developer.apple.com/news/upcoming-requirements/
- Apple — Submitting: https://developer.apple.com/app-store/submitting
- Apple — Enroll: https://developer.apple.com/programs/enroll/
- Apple — App Review Guidelines: https://developer.apple.com/app-store/review/guidelines/
- Pembaruan 5.1.2(i) AI pihak ketiga (TechCrunch, 13 Nov 2025): https://techcrunch.com/2025/11/13/apples-new-app-review-guidelines-clamp-down-on-apps-sharing-personal-data-with-third-party-ai
- WebKit — 7-day cap & web app Home Screen: https://webkit.org/blog/10218/full-third-party-cookie-blocking-and-more/
- web.dev — Storage for the web: https://web.dev/articles/storage-for-the-web
- Supabase — Pricing (Free: 500 MB, 2 project aktif, pause setelah 1 minggu tidak aktif): https://supabase.com/pricing
- Supabase — Free project pausing: https://supabase.com/kb/faqs/platform/free-project-pausing
- Supabase — Custom SMTP (batas email bawaan): https://supabase.com/docs/guides/auth/auth-smtp
