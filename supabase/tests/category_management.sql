-- Kantong Kita — uji kelola kategori (Tahap 2c-4, ARCHITECTURE D-45)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK). Hasil benar: satu baris "SEMUA TES KATEGORI LULUS".

begin;

insert into auth.users (id, email) values
  ('ffffffff-0000-0000-0000-000000000051', 'kat-f@kantongkita.test'),
  ('99999999-0000-0000-0000-000000000052', 'kat-x@kantongkita.test');

-- ===== User X: kategori milik orang lain =====
select set_config('request.jwt.claims', '{"sub":"99999999-0000-0000-0000-000000000052","role":"authenticated"}', true);
set local role authenticated;
insert into public.categories (id, kind, name) values
  ('99000000-0000-0000-0000-000000000001', 'expense', 'Milik X');
reset role;

-- ===== User F =====
select set_config('request.jwt.claims', '{"sub":"ffffffff-0000-0000-0000-000000000051","role":"authenticated"}', true);
set local role authenticated;

insert into public.categories (id, kind, name, parent_id) values
  ('f1000000-0000-0000-0000-000000000001', 'expense', 'Transportasi', null),
  ('f1000000-0000-0000-0000-000000000002', 'expense', 'Bensin', 'f1000000-0000-0000-0000-000000000001'),
  ('f1000000-0000-0000-0000-000000000003', 'expense', 'Parkir', 'f1000000-0000-0000-0000-000000000001'),
  ('f1000000-0000-0000-0000-000000000004', 'expense', 'Makan', null);

insert into public.wallets (id, name, kind) values
  ('f2000000-0000-0000-0000-000000000001', 'Kas', 'cash');
insert into public.transactions (id, type, amount, wallet_id, category_id, occurred_on) values
  ('f3000000-0000-0000-0000-000000000001', 'expense', 1000, 'f2000000-0000-0000-0000-000000000001', 'f1000000-0000-0000-0000-000000000002', '2026-12-27');

-- 1. Arsip induk → sub-kategorinya ikut; keluarkan sub → induknya ikut keluar
select public.set_category_archived('f1000000-0000-0000-0000-000000000001', true);
do $$
begin
  if exists (select 1 from public.categories where parent_id = 'f1000000-0000-0000-0000-000000000001' and not archived) then
    raise exception 'GAGAL 1a: sub-kategori tidak ikut diarsipkan';
  end if;
end $$;
select public.set_category_archived('f1000000-0000-0000-0000-000000000003', false);
do $$
begin
  if (select archived from public.categories where id = 'f1000000-0000-0000-0000-000000000001') then
    raise exception 'GAGAL 1b: induk tidak ikut keluar dari arsip';
  end if;
  if not (select archived from public.categories where id = 'f1000000-0000-0000-0000-000000000002') then
    raise exception 'GAGAL 1c: sub-kategori lain ikut keluar dari arsip';
  end if;
end $$;
select public.set_category_archived('f1000000-0000-0000-0000-000000000001', false);

-- 2. Hapus sub-kategori yang dipakai transaksi: boleh, transaksinya tetap merujuk
select public.delete_category('f1000000-0000-0000-0000-000000000002');
do $$
begin
  if (select deleted_at from public.categories where id = 'f1000000-0000-0000-0000-000000000002') is null then
    raise exception 'GAGAL 2a: sub-kategori tidak terhapus';
  end if;
  if (select category_id from public.transactions where id = 'f3000000-0000-0000-0000-000000000001')
     is distinct from 'f1000000-0000-0000-0000-000000000002'::uuid then
    raise exception 'GAGAL 2b: transaksi kehilangan kategorinya';
  end if;
end $$;

-- 3. Transportasi masih punya sub aktif (Parkir) → tetap tidak boleh dijadikan sub-kategori
do $$
begin
  begin
    update public.categories set parent_id = 'f1000000-0000-0000-0000-000000000004'
     where id = 'f1000000-0000-0000-0000-000000000001';
    raise exception 'GAGAL 3: induk yang masih punya sub dijadikan sub-kategori';
  exception when check_violation then
    null;
  end;
end $$;

-- 4. Hapus induk → sub-kategorinya naik jadi kategori utama
select public.delete_category('f1000000-0000-0000-0000-000000000001');
do $$
begin
  if (select parent_id from public.categories where id = 'f1000000-0000-0000-0000-000000000003') is not null then
    raise exception 'GAGAL 4: sub-kategori tidak naik jadi kategori utama';
  end if;
end $$;

-- 5. Induk yang sudah dihapus tidak bisa dipilih lagi
do $$
begin
  begin
    update public.categories set parent_id = 'f1000000-0000-0000-0000-000000000001'
     where id = 'f1000000-0000-0000-0000-000000000004';
    raise exception 'GAGAL 5: kategori dijadikan sub dari induk yang sudah dihapus';
  exception when foreign_key_violation then
    null;
  end;
end $$;

-- 6. Sekarang Parkir tanpa sub → boleh jadi sub dari Makan (sub yang dihapus tak lagi dihitung)
update public.categories set parent_id = 'f1000000-0000-0000-0000-000000000004'
 where id = 'f1000000-0000-0000-0000-000000000003';

-- 7. Kategori milik orang lain / yang sudah dihapus → no_data_found
do $$
declare
  target uuid;
begin
  foreach target in array array[
    '99000000-0000-0000-0000-000000000001'::uuid,
    'f1000000-0000-0000-0000-000000000001'::uuid
  ] loop
    begin
      perform public.delete_category(target);
      raise exception 'GAGAL 7: kategori % terhapus', target;
    exception when no_data_found then
      null;
    end;
    begin
      perform public.set_category_archived(target, true);
      raise exception 'GAGAL 7b: kategori % diarsipkan', target;
    exception when no_data_found then
      null;
    end;
  end loop;
end $$;
reset role;

-- 8. Anon tidak bisa memanggil keduanya
do $$
begin
  if has_function_privilege('anon', 'public.delete_category(uuid)', 'execute')
     or has_function_privilege('anon', 'public.set_category_archived(uuid, boolean)', 'execute') then
    raise exception 'GAGAL 8: anon bisa memanggil fungsi kategori';
  end if;
end $$;

rollback;

select 'SEMUA TES KATEGORI LULUS' as hasil;
