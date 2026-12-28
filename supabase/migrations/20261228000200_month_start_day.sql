-- Tahap 2d-2c-1: tanggal mulai periode bulan (gaya Money Manager), per akun.
-- 1 = bulan kalender biasa. Dibatasi 1–28 agar setiap bulan punya tanggal itu
-- (Februari). Periode dinamai menurut bulan akhirnya — dihitung di aplikasi
-- (TransactionMonth), bukan di server.
alter table public.user_settings
  add column month_start_day smallint not null default 1
  check (month_start_day between 1 and 28);
