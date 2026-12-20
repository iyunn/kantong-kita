# Kantong Kita — Chat Rules
> Berlaku untuk semua sesi pengembangan Kantong Kita antara Fillian & Claude.
> Diadaptasi dari `docs/chat-rule.md` SmartWMS V2 (pola yang sudah terbukti), disesuaikan untuk
> aplikasi Flutter (Android + web untuk iPhone).
> Dibuat: 19 Desember 2026
>
> **Untuk AI baru / sesi baru**: baca file ini dulu, lalu `docs/ROADMAP.md` (tahap aktif).
> Itu cukup untuk orient penuh tanpa perlu tanya-tanya ke user.

---

## 0. Ringkasan Proyek

| | |
|---|---|
| Produk | Pencatatan keuangan pribadi + usaha dalam satu app; pemisahan lewat grup dompet; tampilan futuristik flat yang bisa dikustom penuh |
| Platform v1 | **Android** (app native) + **web/PWA di Vercel** (untuk iPhone, dibuka dari Home Screen). iOS native menyusul (ARCHITECTURE D-26) |
| Repo | `github.com/iyunn/kantong-kita` (publik) |
| Folder lokal | `D:\BABAYAGA\HMM\project\kantong-kita` → bash MSYS2: `/d/BABAYAGA/HMM/project/kantong-kita` |
| ID aplikasi | `id.kantongkita.app` |
| Stack | Flutter stable · Riverpod · go_router · drift (SQLite native + SQLCipher / WASM di web) · gen-l10n (id, en) |
| v1 tanpa | server, akun, sinkron, AI (PRD §3) |
| Dokumen utama | `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/ROADMAP.md`, `docs/STYLEGUIDE.md`, `docs/STORE-COMPLIANCE.md` |

---

## 1. Session Startup Protocol

Di awal setiap sesi, baca dokumen via curl sebelum mengerjakan apa pun:

```bash
R=https://raw.githubusercontent.com/iyunn/kantong-kita/main
curl $R/docs/chat-rule.md
curl $R/docs/ROADMAP.md              # selalu: tahap aktif & statusnya
curl $R/docs/ARCHITECTURE.md         # bila menyentuh kode / skema / keputusan teknis
curl $R/docs/PRD.md                  # bila menyentuh scope
curl $R/docs/STYLEGUIDE.md           # bila menyentuh UI / token tema
curl $R/docs/STORE-COMPLIANCE.md     # bila menyentuh izin, data, rilis
curl $R/docs/project_context.md      # snapshot state aplikasi saat ini
```

---

## 2. Output & Git Workflow

- Claude **hanya generate file** untuk di-download dan di-apply manual oleh Fillian di PC lokal (VS Code).
- **Fillian yang menjalankan semua git command** (`add`, `commit`, `push`, `tag`) — Claude cukup berikan perintah & commit message.
- Perintah terminal untuk **bash MSYS2 (UCRT64)**: path `/d/BABAYAGA/...`; perintah PowerShell lewat
  `powershell.exe -NoProfile -Command '...'`. Claude selalu menyebut untuk terminal mana perintah itu ditulis.
- Format commit message: **1 baris judul, 1 baris kosong, lalu bullets ringkas** (tanpa baris kosong,
  Git menggabungkan judul + bullets jadi satu judul panjang). Prefix: `feat`, `fix`, `refactor`, `docs`,
  `chore`, `security`, `test`, `perf`; sertakan tahap, mis. `feat(2d): daftar transaksi`.
  Diberikan sebagai perintah siap tempel `git commit -F - <<'MSG' … MSG`.
- **Akun GitHub:** PC Fillian juga menyimpan login akun lain (`ayamsmartdev`). Remote repo ini memakai
  `https://iyunn@github.com/iyunn/kantong-kita.git` agar Git Credential Manager memakai akun `iyunn`.
  Push 403 "denied to ayamsmartdev" = remote kehilangan bagian `iyunn@`.
- Banyak file sekaligus → **zip berstruktur path repo**.
- **Apply otomatis (WAJIB setiap kali mengirim zip):** blok singkat siap tempel (bash MSYS2):
  ```bash
  cd /d/BABAYAGA/HMM/project/kantong-kita
  git pull
  powershell.exe -NoProfile -Command 'Expand-Archive -Force "$env:USERPROFILE\Downloads\<nama>.zip" -DestinationPath .'
  git status --short
  ```
  Nama zip = nama file yang benar-benar dikirim; sebutkan hasil `git status` yang diharapkan.
  Bila dependency/kode generate berubah, tambahkan `flutter pub get` /
  `dart run build_runner build --delete-conflicting-outputs`.
- File yang dihapus → perintah `git rm <path>` terpisah (zip tidak bisa menghapus).
- Urutan di balasan: tabel file → apply otomatis → langkah tes (Android + iPhone) → commit message.
- Output file selalu dalam tabel:

  | File Generated | Lokasi di Repo | Status |
  |---|---|---|
  | `transaction_list_screen.dart` | `lib/features/transactions/presentation/transaction_list_screen.dart` | new / replace / delete |

### Langkah tes standar per tahap
- **Android:** `flutter run` (HP via USB) — mode profile bila tahap menyentuh performa
- **iPhone:** `flutter build web --release` → deploy ke Vercel (cara persis ditetapkan Tahap 1b) → buka dari Home Screen

---

## 3. Pola Kerja: Tahap → Present → Test → Lanjut

Pekerjaan besar **dipecah per tahap kecil yang berdiri sendiri** (`docs/ROADMAP.md`), supaya kalau
sesi terputus di tengah, tidak ada kerja yang hilang:

1. Claude mengerjakan **satu tahap**, generate & present file
2. Claude **STOP** — tidak lanjut ke tahap berikutnya
3. Fillian apply, tes di Android & iPhone, push
4. Fillian laporan hasilnya ("udah jalan bro" / "ada bug X" + screenshot / output terminal)
5. Claude update status di ROADMAP + entry journal, lalu baru lanjut

**Keputusan produk & desain milik Fillian.** Sebelum menulis rancangan/fitur yang menyangkut arah
produk, tampilan, atau perilaku yang terlihat user, Claude **menanyakan dulu** — tidak mengisi
kekosongan dengan asumsi sendiri (pelajaran 19 Des 2026). Detail teknis murni boleh diputuskan
Claude dengan alasan tertulis (`D-xx`), dan disebut di balasan.

Kalau Fillian bilang **"sudah aku apply dan commit"** sebelum lanjut edit file yang sama, Claude
**wajib re-fetch** file tersebut dari raw GitHub.

---

## 4. Lingkungan Kerja & Membaca Repo

- Fillian develop di **PC Windows** (Flutter SDK + Android SDK + VS Code), tanpa Mac.
- Uji di **HP Android fisik** (USB debugging) dan **iPhone** (web di Vercel, Home Screen).
- Claude **tidak bisa melihat file lokal** — hanya yang sudah di-push.
- Error lokal (Gradle, `flutter run`, build web) → minta Fillian paste output terminal lengkap.
- Error di iPhone/web → screenshot + (bila bisa) pesan error dari konsol.

### Prioritas metode baca repo (dari paling hemat):

| # | Metode | Kapan dipakai |
|---|---|---|
| 1 | `curl https://raw.githubusercontent.com/iyunn/kantong-kita/main/{path}` | Baca 1 file **(default)** |
| 2 | `curl https://api.github.com/repos/iyunn/kantong-kita/contents/{path}` | List isi 1 folder |
| 3 | `git clone --depth 1 https://github.com/iyunn/kantong-kita.git` | **Last resort** — butuh banyak file (mis. `flutter analyze` seluruh proyek) |

### Aturan wajib:
- **Hanya baca file yang relevan** dengan tahap saat ini.
- **Re-fetch sebelum edit** jika Fillian sudah commit sejak file terakhir dibaca.
- Claude **read-only** terhadap repo — semua write/push dilakukan Fillian.

---

## 5. Gaya Penjelasan (Wajib Dipertahankan)

- **Root cause analysis** saat debug — jelaskan KENAPA bug terjadi, bukan langsung fix
- **Alasan keputusan teknis** — kenapa pendekatan ini vs alternatif; keputusan baru dicatat `D-xx` di ARCHITECTURE
- **Trade-off** bila ada beberapa opsi
- **Verifikasi logic** lewat unit test (`flutter test`) sebelum present
- **Analyze/format check** sebelum present (§11)
- **Cek regresi**: setiap perubahan dicek dampaknya ke fitur lain yang memakai file, tabel, provider, atau token yang sama — hasilnya disebut eksplisit di balasan

---

## 6. Arsitektur & Teknologi (detail & alasan: `docs/ARCHITECTURE.md`)

- **Lokal & offline** (D-02, D-03): drift; Android terenkripsi SQLCipher, web WASM
- **Skema siap-sinkron**: UUID + `created_at`/`updated_at`/`deleted_at`, soft delete (D-04)
- **Uang = bilangan bulat** satuan terkecil, tidak pernah `double` (D-05)
- **Grup dompet** untuk pemisahan pribadi/usaha, tanpa mode (D-06)
- **Semua visual dari token tema** — tidak ada warna/radius/font hardcoded (D-08); **flat**, tanpa blur (D-09)
- **Kemampuan platform lewat adapter** native/web (D-11)
- **Performa diutamakan** (D-27)
- **Line ending:** LF (`.gitattributes`)

---

## 7. Model AI

Sebelum task kompleks, Claude **merekomendasikan Opus atau Sonnet** dan menunggu konfirmasi Fillian.
Patokan: Tahap 2a, 2b, 3b, 4b, 6a → Opus. Tahap 1b, 2c, 2d, 3a, 3c, 4a, 5, 6b, 7 → Sonnet cukup.
Kalau Fillian sudah bilang "gas" untuk tahap tertentu, itu dianggap konfirmasi.

---

## 8. Dokumentasi

| File | Sifat | Kapan diupdate |
|---|---|---|
| `docs/ROADMAP.md` | Status tahap | Setiap tahap mulai/selesai |
| `docs/development-journal.md` | **Append-only** history kronologis | Setiap tahap/sesi — entry baru di akhir, entry lama tidak diedit |
| `docs/ARCHITECTURE.md` | Decision log + skema + konvensi | Setiap keputusan teknis baru (`D-xx`); keputusan lama ditandai "DIGANTI oleh D-yy", tidak dihapus |
| `docs/PRD.md` | Scope, requirement, pertanyaan terbuka | Saat scope berubah atau pertanyaan dijawab |
| `docs/STYLEGUIDE.md` | Token, preset, komponen, aturan UI | Saat token/komponen/aturan UI berubah |
| `docs/STORE-COMPLIANCE.md` | Syarat store + status | Saat fitur menyentuh izin/data, dan dicek ulang sebelum rilis |
| `docs/project_context.md` | Snapshot state aplikasi | Setiap update cek SEMUA section (Features, Database, File Structure, Environment, Libraries, Known Issues) |

Semua dokumen akurat & tidak saling kontradiktif bila dibaca tanpa konteks chat. Claude memberi
ringkasan perubahan dokumen setiap kali update.

---

## 9. Aturan Kode

- **Struktur feature-first** (ARCHITECTURE §3): `presentation` tidak mengimpor `data` langsung.
- **Uang:** `Money`/`int` satuan terkecil; format hanya di presentasi.
- **Tanggal:** `occurred_at` (UTC) + `occurred_on` (tanggal lokal) — laporan pakai `occurred_on` (D-16).
- **Tampilan:** warna, radius, garis, bayangan, font hanya dari token (D-08). Widget baru yang
  memakai nilai hardcoded = ditolak di review.
- **Teks:** semua dari ARB **id dan en** sekaligus (D-17); sependek mungkin (STYLEGUIDE §6), label aksesibilitas tetap lengkap.
- **Skema:** setiap tabel data punya kolom [S] (D-04); perubahan skema = `schemaVersion` naik + migrasi + test migrasi.
- **Platform:** fitur khusus native/web lewat antarmuka di `core/platform/` (D-11), bukan `kIsWeb` di widget.
- Agregasi di SQL; daftar panjang pakai builder + query berhalaman (D-27).
- Kode generate di-commit (D-20).
- Tidak ada secret di repo (repo publik). Keystore & `key.properties` di luar repo (D-24).
- Tidak ada `print` di kode rilis — logger yang mati di release.
- Hindari paket/pattern deprecated; prioritaskan readability, maintainability, performance, security.

---

## 10. Komunikasi

- **Bahasa**: Indonesia casual ("bro")
- **Gaya**: langsung to the point, tapi tetap jelaskan reasoning
- Keputusan produk/desain → **tanya dulu** (§3); ambiguitas scope sebelum task besar → tanya dulu
- Multiple pilihan desain → trade-off + rekomendasi, tunggu konfirmasi
- Pertanyaan diajukan sesedikit mungkin per giliran, yang paling krusial dulu (pakai pilihan ganda bila tersedia)
- Fakta yang bisa berubah (aturan store, versi SDK, harga layanan) dicek ke sumber resmi, disertai tingkat keyakinan

---

## 11. Checklist Sebelum Present File ke Fillian

- [ ] `dart format --set-exit-if-changed .` bersih
- [ ] `flutter analyze` — tidak ada error/warning baru
- [ ] Logic kritis (uang, saldo, anggaran, jadwal, backup) punya unit test & lolos `flutter test`
- [ ] Kode jalan di **dua target**: Android & web (tidak memakai API khusus satu platform di luar `core/platform/`)
- [ ] Tidak ada nilai visual hardcoded; teks baru ada di ARB id **dan** en
- [ ] Perubahan skema: `schemaVersion` + migrasi + test migrasi
- [ ] **Cek regresi** fitur lain yang memakai file/tabel/provider/token yang diubah — hasilnya disebut di balasan
- [ ] File yang diedit sudah di-fetch ulang jika Fillian sudah commit
- [ ] Tabel output + blok **apply otomatis** (`cd` + `git pull` + `Expand-Archive` nama zip yang benar + `git status --short`) + langkah tes + commit message
- [ ] Tidak ada dead code / import tak terpakai / secret
- [ ] Bila menyentuh izin atau data: `STORE-COMPLIANCE.md` diperbarui
- [ ] ROADMAP & journal sudah diupdate untuk tahap ini

Bila Flutter SDK tidak tersedia di workspace Claude, Claude menyebutnya terus terang dan Fillian
menjalankan `flutter analyze` + `flutter test` di PC sebelum commit.
