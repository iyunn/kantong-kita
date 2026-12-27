-- Kantong Kita — uji kelola grup (Tahap 2c-3c, ARCHITECTURE D-44)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK). Hasil benar: satu baris "SEMUA TES KELOLA GRUP LULUS".

begin;

insert into auth.users (id, email) values
  ('dddddddd-0000-0000-0000-000000000041', 'grup-d@kantongkita.test'),
  ('eeeeeeee-0000-0000-0000-000000000042', 'grup-e@kantongkita.test');

-- ===== User E: satu grup milik orang lain =====
select set_config('request.jwt.claims', '{"sub":"eeeeeeee-0000-0000-0000-000000000042","role":"authenticated"}', true);
set local role authenticated;
insert into public.wallet_groups (id, name, sort_order) values
  ('e1000000-0000-0000-0000-000000000001', 'Milik E', 0);
reset role;

-- ===== User D =====
select set_config('request.jwt.claims', '{"sub":"dddddddd-0000-0000-0000-000000000041","role":"authenticated"}', true);
set local role authenticated;

insert into public.wallet_groups (id, name, sort_order) values
  ('d1000000-0000-0000-0000-000000000001', 'Pribadi', 0),
  ('d1000000-0000-0000-0000-000000000002', 'Usaha', 1),
  ('d1000000-0000-0000-0000-000000000003', 'Tabungan', 2);

insert into public.wallets (id, name, kind, group_id, archived) values
  ('d2000000-0000-0000-0000-000000000001', 'Kas Toko', 'cash', 'd1000000-0000-0000-0000-000000000002', false),
  ('d2000000-0000-0000-0000-000000000002', 'Rek Toko', 'bank', 'd1000000-0000-0000-0000-000000000002', true),
  ('d2000000-0000-0000-0000-000000000003', 'Dompet', 'cash', 'd1000000-0000-0000-0000-000000000001', false);

-- 1. Urutan baru tersimpan dalam satu panggilan; id milik user lain diabaikan
select public.reorder_wallet_groups(array[
  'd1000000-0000-0000-0000-000000000003'::uuid,
  'e1000000-0000-0000-0000-000000000001'::uuid,
  'd1000000-0000-0000-0000-000000000001'::uuid,
  'd1000000-0000-0000-0000-000000000002'::uuid
]);
do $$
begin
  if (select array_agg(name order by sort_order) from public.wallet_groups where deleted_at is null)
     is distinct from array['Tabungan', 'Pribadi', 'Usaha'] then
    raise exception 'GAGAL 1: urutan grup salah';
  end if;
end $$;

-- 2. Hapus grup: kantong (termasuk yang diarsipkan) jadi tanpa grup, saldo tidak tersentuh
select public.delete_wallet_group('d1000000-0000-0000-0000-000000000002');
do $$
begin
  if exists (select 1 from public.wallet_groups where id = 'd1000000-0000-0000-0000-000000000002' and deleted_at is null) then
    raise exception 'GAGAL 2a: grup tidak terhapus';
  end if;
  if exists (select 1 from public.wallets where id in ('d2000000-0000-0000-0000-000000000001', 'd2000000-0000-0000-0000-000000000002') and group_id is not null) then
    raise exception 'GAGAL 2b: kantong masih menunjuk grup yang dihapus';
  end if;
  if (select group_id from public.wallets where id = 'd2000000-0000-0000-0000-000000000003') is distinct from 'd1000000-0000-0000-0000-000000000001'::uuid then
    raise exception 'GAGAL 2c: kantong grup lain ikut berubah';
  end if;
end $$;

-- 3. Grup yang sudah dihapus / milik user lain → no_data_found, tanpa mengubah apa pun
do $$
declare
  target uuid;
begin
  foreach target in array array[
    'd1000000-0000-0000-0000-000000000002'::uuid,
    'e1000000-0000-0000-0000-000000000001'::uuid
  ] loop
    begin
      perform public.delete_wallet_group(target);
      raise exception 'GAGAL 3: grup % terhapus', target;
    exception when no_data_found then
      null;
    end;
  end loop;
end $$;
reset role;
do $$
begin
  if (select deleted_at from public.wallet_groups where id = 'e1000000-0000-0000-0000-000000000001') is not null then
    raise exception 'GAGAL 3b: grup milik user lain terhapus';
  end if;
end $$;

-- 4. Anon tidak bisa memanggil keduanya
do $$
begin
  if has_function_privilege('anon', 'public.delete_wallet_group(uuid)', 'execute')
     or has_function_privilege('anon', 'public.reorder_wallet_groups(uuid[])', 'execute') then
    raise exception 'GAGAL 4: anon bisa memanggil fungsi kelola grup';
  end if;
end $$;

rollback;

select 'SEMUA TES KELOLA GRUP LULUS' as hasil;
