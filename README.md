# Kantong Kita

Pencatatan keuangan pribadi **dan** usaha dalam satu aplikasi. Semua dompet, rekening, dan e-wallet
di satu tempat, dikelompokkan bebas ("Pribadi", "Toko", …). Anggaran, transaksi berulang,
utang-piutang, target tabungan, dan laporan per grup atau gabungan. Tampilan futuristik yang bisa kamu atur sendiri.

**Platform:** Fase 1 — web di Vercel untuk Android & iPhone (pasang ke layar utama) + Supabase · Fase 2 — offline & app Android
**Status:** perancangan v1.0 — belum ada kode. Lihat [`docs/ROADMAP.md`](docs/ROADMAP.md).

## Dokumen

| File | Isi |
|---|---|
| [`docs/chat-rule.md`](docs/chat-rule.md) | Pola kerja pengembangan (baca pertama) |
| [`docs/PRD.md`](docs/PRD.md) | Kebutuhan produk & scope |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Keputusan teknis & skema data |
| [`docs/ROADMAP.md`](docs/ROADMAP.md) | Tahapan kerja & status |
| [`docs/STYLEGUIDE.md`](docs/STYLEGUIDE.md) | Sistem token tema & panduan tampilan |
| [`docs/STORE-COMPLIANCE.md`](docs/STORE-COMPLIANCE.md) | Syarat Google Play, App Store, regulasi |
| [`docs/project_context.md`](docs/project_context.md) | Snapshot state saat ini |
| [`docs/development-journal.md`](docs/development-journal.md) | Riwayat pengembangan |

## Stack

Flutter · material_ui · Riverpod · go_router · Supabase (Auth, PostgreSQL + RLS) · gen-l10n (id, en) · drift (Fase 2)
