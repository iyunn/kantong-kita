-- Kantong Kita — uji onboarding & data bawaan (Tahap 2c-1)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK). Hasil benar: satu baris "SEMUA TES ONBOARDING LULUS".

begin;

insert into auth.users (id, email) values
  ('aaaaaaaa-0000-0000-0000-000000000031', 'onb-a@kantongkita.test'),
  ('bbbbbbbb-0000-0000-0000-000000000032', 'onb-b@kantongkita.test');

-- ===== User A =====
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-0000-0000-000000000031","role":"authenticated"}', true);
set local role authenticated;

-- 1. Awalnya belum onboarding
do $$
begin
  if (select onboarded_at from public.user_settings) is not null then
    raise exception 'GAGAL 1: user baru sudah tercatat onboarding';
  end if;
end $$;

-- 2. seed_defaults membuat grup & kategori bawaan lalu mencatat onboarding
select public.seed_defaults(
  array['Pribadi', 'Usaha Sampingan'],
  '[{"system_key":"food","kind":"expense","name":"Makan & Minum","icon":"🍜","sort_order":0},
    {"system_key":"salary","kind":"income","name":"Gaji","icon":"💰","sort_order":0}]'::jsonb
);
do $$
begin
  if (select count(*) from public.wallet_groups) <> 2 then
    raise exception 'GAGAL 2: jumlah grup bawaan salah';
  end if;
  if (select string_agg(name, ',' order by sort_order) from public.wallet_groups) <> 'Pribadi,Usaha Sampingan' then
    raise exception 'GAGAL 2: urutan/nama grup salah';
  end if;
  if (select count(*) from public.categories where system_key in ('food', 'salary')) <> 2 then
    raise exception 'GAGAL 2: kategori bawaan tidak dibuat';
  end if;
  if (select onboarded_at from public.user_settings) is null then
    raise exception 'GAGAL 2: onboarding tidak tercatat';
  end if;
end $$;

-- 3. Dipanggil lagi = tidak melakukan apa-apa (grup yang dihapus user tidak kembali)
update public.wallet_groups set deleted_at = now() where name = 'Usaha Sampingan';
select public.seed_defaults(array['Pribadi', 'Usaha Sampingan'], '[{"system_key":"food","kind":"expense","name":"Makan","icon":"🍜"}]'::jsonb);
do $$
begin
  if (select count(*) from public.wallet_groups) <> 2
     or (select count(*) from public.wallet_groups where deleted_at is null) <> 1 then
    raise exception 'GAGAL 3: seed kedua menambah/mengembalikan grup';
  end if;
  if (select count(*) from public.categories) <> 2 then
    raise exception 'GAGAL 3: seed kedua menambah kategori';
  end if;
end $$;

-- ===== User B =====
reset role;
select set_config('request.jwt.claims', '{"sub":"bbbbbbbb-0000-0000-0000-000000000032","role":"authenticated"}', true);
set local role authenticated;

-- 4. Data A tidak terlihat oleh B; B belum onboarding
do $$
begin
  if (select count(*) from public.wallet_groups) <> 0 or (select count(*) from public.categories) <> 0 then
    raise exception 'GAGAL 4: B melihat data A';
  end if;
  if (select onboarded_at from public.user_settings) is not null then
    raise exception 'GAGAL 4: onboarding A tercatat di B';
  end if;
end $$;

-- 5. Atomik: satu kategori tidak valid → tidak ada yang tersimpan & onboarding tetap belum
do $$
begin
  begin
    perform public.seed_defaults(
      array['Pribadi'],
      '[{"system_key":"food","kind":"expense","name":"Makan","icon":"🍜"},
        {"system_key":"bad","kind":"lainnya","name":"Salah","icon":"❌"}]'::jsonb);
    raise exception 'GAGAL 5: data tidak valid diterima';
  exception when check_violation then
    null;
  end;
  if (select count(*) from public.wallet_groups) <> 0 or (select count(*) from public.categories) <> 0 then
    raise exception 'GAGAL 5: sebagian data tersimpan';
  end if;
  if (select onboarded_at from public.user_settings) is not null then
    raise exception 'GAGAL 5: onboarding tercatat walau gagal';
  end if;
end $$;

-- 6. Batas ukuran data
do $$
begin
  begin
    perform public.seed_defaults(array['a','b','c','d','e','f'], '[]'::jsonb);
    raise exception 'GAGAL 6: lebih dari 5 grup diterima';
  exception when check_violation then
    null;
  end;
end $$;

-- ===== anon =====
reset role;
set local role anon;

-- 7. anon tidak bisa memanggil seed_defaults
do $$
begin
  begin
    perform public.seed_defaults(array['x'], '[]'::jsonb);
    raise exception 'GAGAL 7: anon bisa memanggil seed_defaults';
  exception when insufficient_privilege then
    null;
  end;
end $$;

reset role;
rollback;

select 'SEMUA TES ONBOARDING LULUS' as hasil;
