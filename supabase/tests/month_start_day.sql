-- Kantong Kita — uji tanggal mulai periode bulan (Tahap 2d-2c-1)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK). Hasil benar: satu baris "SEMUA TES AWAL BULAN LULUS".

begin;

insert into auth.users (id, email) values
  ('dededede-0000-0000-0000-000000000081', 'awal-bulan@kantongkita.test'),
  ('efefefef-0000-0000-0000-000000000082', 'awal-lain@kantongkita.test');

select set_config('request.jwt.claims', '{"sub":"dededede-0000-0000-0000-000000000081","role":"authenticated"}', true);
set local role authenticated;

do $$
declare
  v smallint;
  n int;
begin
  select count(*) into n from public.user_settings;
  if n <> 1 then raise exception 'RLS: terlihat % baris pengaturan', n; end if;

  select month_start_day into v from public.user_settings;
  if v <> 1 then raise exception 'bawaan harus 1, dapat %', v; end if;

  update public.user_settings set month_start_day = 28;
  select month_start_day into v from public.user_settings;
  if v <> 28 then raise exception 'gagal menyimpan 28'; end if;

  begin
    update public.user_settings set month_start_day = 29;
    raise exception 'tanggal 29 seharusnya ditolak';
  exception when check_violation then null;
  end;

  begin
    update public.user_settings set month_start_day = 0;
    raise exception 'tanggal 0 seharusnya ditolak';
  exception when check_violation then null;
  end;

  -- Coba ubah milik orang lain: tidak ada baris yang kena (RLS).
  update public.user_settings set month_start_day = 15
    where user_id = 'efefefef-0000-0000-0000-000000000082';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'RLS: bisa mengubah pengaturan orang lain'; end if;
end;
$$;

reset role;

do $$
begin
  if (select month_start_day from public.user_settings
      where user_id = 'efefefef-0000-0000-0000-000000000082') <> 1 then
    raise exception 'pengaturan akun lain ikut berubah';
  end if;
end;
$$;

select 'SEMUA TES AWAL BULAN LULUS' as hasil;

rollback;
