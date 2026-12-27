-- Kantong Kita — uji urutan kategori (Tahap 2c-4b, ARCHITECTURE D-47)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK). Hasil benar: satu baris "SEMUA TES URUTAN KATEGORI LULUS".

begin;

insert into auth.users (id, email) values
  ('dddddddd-0000-0000-0000-000000000051', 'urut-d@kantongkita.test'),
  ('eeeeeeee-0000-0000-0000-000000000052', 'urut-e@kantongkita.test');

-- ===== User E: satu kategori milik orang lain =====
select set_config('request.jwt.claims', '{"sub":"eeeeeeee-0000-0000-0000-000000000052","role":"authenticated"}', true);
set local role authenticated;
insert into public.categories (id, kind, name, sort_order) values
  ('e3000000-0000-0000-0000-000000000001', 'expense', 'Milik E', 7);
reset role;

-- ===== User D =====
select set_config('request.jwt.claims', '{"sub":"dddddddd-0000-0000-0000-000000000051","role":"authenticated"}', true);
set local role authenticated;

insert into public.categories (id, kind, name, parent_id, sort_order) values
  ('d3000000-0000-0000-0000-000000000001', 'expense', 'Makan', null, 0),
  ('d3000000-0000-0000-0000-000000000002', 'expense', 'Mobil', null, 1),
  ('d3000000-0000-0000-0000-000000000003', 'expense', 'Hiburan', null, 2);
insert into public.categories (id, kind, name, parent_id, sort_order) values
  ('d3000000-0000-0000-0000-000000000011', 'expense', 'Bensin', 'd3000000-0000-0000-0000-000000000002', 3),
  ('d3000000-0000-0000-0000-000000000012', 'expense', 'Servis', 'd3000000-0000-0000-0000-000000000002', 4);

-- 1. Kategori utama: urutan baru tersimpan; id milik user lain diabaikan
select public.reorder_categories(array[
  'd3000000-0000-0000-0000-000000000003'::uuid,
  'e3000000-0000-0000-0000-000000000001'::uuid,
  'd3000000-0000-0000-0000-000000000001'::uuid,
  'd3000000-0000-0000-0000-000000000002'::uuid
]);
do $$
begin
  if (select array_agg(name order by sort_order) from public.categories
      where parent_id is null and deleted_at is null)
     is distinct from array['Hiburan', 'Makan', 'Mobil'] then
    raise exception 'GAGAL 1: urutan kategori utama salah';
  end if;
end $$;

-- 2. Sub-kategori satu induk: urutan sendiri, kategori utama tidak berubah
select public.reorder_categories(array[
  'd3000000-0000-0000-0000-000000000012'::uuid,
  'd3000000-0000-0000-0000-000000000011'::uuid
]);
do $$
begin
  if (select array_agg(name order by sort_order) from public.categories
      where parent_id = 'd3000000-0000-0000-0000-000000000002')
     is distinct from array['Servis', 'Bensin'] then
    raise exception 'GAGAL 2a: urutan sub-kategori salah';
  end if;
  if (select sort_order from public.categories where id = 'd3000000-0000-0000-0000-000000000003') <> 0 then
    raise exception 'GAGAL 2b: kategori utama ikut berubah';
  end if;
end $$;

-- 3. Kategori yang sudah dihapus tidak diubah (Makan = 2 dari langkah 1: id E ikut terhitung posisinya)
update public.categories set deleted_at = now() where id = 'd3000000-0000-0000-0000-000000000001';
select public.reorder_categories(array['d3000000-0000-0000-0000-000000000001'::uuid]);
do $$
begin
  if (select sort_order from public.categories where id = 'd3000000-0000-0000-0000-000000000001') <> 2 then
    raise exception 'GAGAL 3: kategori terhapus ikut diurutkan';
  end if;
end $$;
reset role;

-- 4. Kategori milik user lain tidak tersentuh
do $$
begin
  if (select sort_order from public.categories where id = 'e3000000-0000-0000-0000-000000000001') <> 7 then
    raise exception 'GAGAL 4: kategori milik user lain berubah';
  end if;
end $$;

-- 5. Anon tidak bisa memanggil
set local role anon;
do $$
begin
  begin
    perform public.reorder_categories(array[]::uuid[]);
    raise exception 'GAGAL 5: anon bisa memanggil reorder_categories';
  exception when insufficient_privilege then
    null;
  end;
end $$;
reset role;

select 'SEMUA TES URUTAN KATEGORI LULUS' as hasil;
rollback;
