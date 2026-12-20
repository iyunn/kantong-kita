# Development Journal — Kantong Kita

> **Append-only.** Entry baru ditambahkan di akhir; entry lama tidak diedit (`chat-rule.md` §8).

---

## 2026-12-19 — Tahap 0 & 1a: arah produk + dokumen perancangan

**Kronologi.**
1. Diskusi awal: Expo/React Native vs Flutter → Fillian memilih **Flutter**. Rilis di dua store dinilai
   ribet → **"bikin sistem dulu, publish belakangan"**, tapi app disiapkan memenuhi syarat store.
   Distribusi APK langsung & versi web dibahas.
2. Claude sempat menulis paket dokumen lengkap (nama kerja "Kantong") **dari asumsinya sendiri**:
   Supabase + sinkron, asisten AI sebagai pembeda, mode tanpa akun, gaya hangat ala SmartWMS.
   Fillian mengoreksi: arah produk, desain, dan arsitektur belum dikonfirmasi. Paket itu **tidak
   di-push**; dijadikan pelajaran di `chat-rule.md` §3 (keputusan produk & desain ditanyakan dulu).
3. Konfirmasi lewat 4 putaran pertanyaan (jawaban lengkap di PRD §10). Inti:
   - Satu app untuk pribadi + usaha tanpa mode; pemisahan lewat **grup dompet bebas**
   - **Tanpa AI** dulu; **tanpa sinkron/akun** dulu (lokal per HP + backup file)
   - Fitur v1: catat, laporan, anggaran, berulang, utang-piutang, target tabungan
   - Android native + **iPhone lewat web di Vercel**
   - Tampilan **futuristik, clean, premium, Gen Z, teks minim, flat tanpa efek**; kustom **warna semua
     elemen + bentuk + font**; performa diutamakan
   - Pakai sendiri dulu, siap terbit kapan saja; nama **Kantong Kita**, ID `id.kantongkita.app`;
     repo publik; bahasa id + en
4. Dokumen ditulis ulang dari jawaban tersebut.

**Keputusan teknis utama (ARCHITECTURE).** v1 tanpa backend (D-02); drift dengan SQLCipher di Android
dan WASM di web (D-03); skema siap-sinkron sejak awal (D-04); uang integer (D-05); grup dompet (D-06);
registri token tema yang bisa dikustom penuh (D-08); flat (D-09); adapter kemampuan platform (D-11);
backup JSON berversi (D-12); ketahanan data web di iPhone (D-13); nilai turunan dihitung (D-15).

**Fakta yang dicek ke sumber (19 Des 2026).** Play: target API 36 sejak 31 Agu 2026, closed test
12 tester × 14 hari untuk akun personal baru, 16 KB page size, edge-to-edge wajib di API 36,
verifikasi developer Android di Indonesia sejak 30 Sep 2026. Apple: Xcode 26 / iOS 26 SDK sejak
28 Apr 2026, 5.1.2(i) AI pihak ketiga (untuk nanti), US$99/tahun. Safari: penyimpanan situs bisa
dihapus setelah 7 hari pemakaian Safari tanpa interaksi; web app di Home Screen punya penghitung &
wadah penyimpanan sendiri.

**Rancangan awal yang disimpan sebagai referensi kandidat** (tidak berlaku v1): sinkron
local-first LWW ke Supabase dengan RLS per buku; asisten dengan parser lokal + AI lewat Edge
Function yang hanya memanggil tool SQL (AI tidak menghitung angka) + layar persetujuan AI.
Ringkasannya di ARCHITECTURE §6 (sinkron) dan PRD D1/D2.

**Menunggu.** Push dokumen (Tahap 1a). Berikutnya Tahap 1b. Pertanyaan terbuka: PRD Q1, Q2 (Tahap 2a), Q5.

---

## 2026-12-20 — Target OS terbaru

Fillian meminta target Android & iOS versi terbaru. Dicek ke sumber resmi: versi terbaru adalah
**Android 17 (API 37, rilis 16 Jun 2026)** — bukan Android 16 — dan **iOS 27 / Xcode 27 (rilis 14 Sep 2026)**;
Apple mewajibkan iOS 27 SDK mulai April 2027. Dicatat sebagai **D-29**: target/SDK selalu terbaru,
sedangkan versi minimum (`minSdk`, iOS deployment target) diputuskan terpisah (PRD Q5).
Konsekuensi target API 37: tata letak wajib adaptif di layar besar (STORE-COMPLIANCE P3b).
Dokumen belum di-push (Fillian sedang di HP).

---

## 2026-12-20 — Tahap 1a selesai

Repo `github.com/iyunn/kantong-kita` dibuat di `D:\BABAYAGA\HMM\project\kantong-kita`; dokumen ter-push
(commit `d7f0a41`). Catatan setup Git di MSYS2:
- Identitas Git belum ada di MSYS2 (home terpisah dari Git for Windows) → `git config --global user.name/email`.
- Push pertama 403 "denied to ayamsmartdev": Git Credential Manager memakai login akun lain yang tersimpan.
  Solusi: remote `https://iyunn@github.com/iyunn/kantong-kita.git` (dicatat di chat-rule §2).
- Judul commit menyatu dengan bullets karena template tanpa baris kosong → di-amend; template chat-rule diperbaiki.
- Push pertama ternyata memuat dokumen sebelum update D-29 → disusulkan lewat commit update ini.
