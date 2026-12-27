-- Kantong Kita — uji guard hapus kantong (Tahap 2c-3b, ARCHITECTURE D-43)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK). Hasil benar: satu baris "SEMUA TES HAPUS KANTONG LULUS".

begin;

insert into auth.users (id, email) values
  ('cccccccc-0000-0000-0000-000000000033', 'hapus-c@kantongkita.test');

select set_config('request.jwt.claims', '{"sub":"cccccccc-0000-0000-0000-000000000033","role":"authenticated"}', true);
set local role authenticated;

insert into public.wallets (id, name, kind, opening_balance) values
  ('c2000000-0000-0000-0000-000000000001', 'Kosong', 'cash', 0),
  ('c2000000-0000-0000-0000-000000000002', 'Asal', 'bank', 100000),
  ('c2000000-0000-0000-0000-000000000003', 'Tujuan', 'ewallet', 0),
  ('c2000000-0000-0000-0000-000000000004', 'Bekas', 'cash', 0);

insert into public.categories (id, kind, name) values
  ('c3000000-0000-0000-0000-000000000001', 'expense', 'Makan');

insert into public.transactions (id, type, amount, wallet_id, to_wallet_id, fee, category_id, occurred_on) values
  ('c4000000-0000-0000-0000-000000000001', 'transfer', 5000, 'c2000000-0000-0000-0000-000000000002', 'c2000000-0000-0000-0000-000000000003', 0, null, '2026-12-27'),
  ('c4000000-0000-0000-0000-000000000002', 'expense', 1000, 'c2000000-0000-0000-0000-000000000004', null, 0, 'c3000000-0000-0000-0000-000000000001', '2026-12-27');

-- 1. Kantong tanpa transaksi boleh dihapus
update public.wallets set deleted_at = now() where id = 'c2000000-0000-0000-0000-000000000001';
do $$
begin
  if (select deleted_at from public.wallets where id = 'c2000000-0000-0000-0000-000000000001') is null then
    raise exception 'GAGAL 1: kantong tanpa transaksi tidak terhapus';
  end if;
end $$;

-- 2. Asal transaksi ditolak, 3. tujuan transfer ditolak (errcode 23503)
do $$
declare
  wallet_id uuid;
begin
  foreach wallet_id in array array[
    'c2000000-0000-0000-0000-000000000002'::uuid,
    'c2000000-0000-0000-0000-000000000003'::uuid
  ] loop
    begin
      update public.wallets set deleted_at = now() where id = wallet_id;
      raise exception 'GAGAL 2/3: kantong % yang punya transaksi terhapus', wallet_id;
    exception when foreign_key_violation then
      null;
    end;
  end loop;
end $$;

-- 4. Transaksinya dihapus dulu → kantong boleh dihapus
update public.transactions set deleted_at = now() where id = 'c4000000-0000-0000-0000-000000000002';
update public.wallets set deleted_at = now() where id = 'c2000000-0000-0000-0000-000000000004';
do $$
begin
  if (select deleted_at from public.wallets where id = 'c2000000-0000-0000-0000-000000000004') is null then
    raise exception 'GAGAL 4: kantong yang transaksinya sudah dihapus tidak terhapus';
  end if;
end $$;

-- 5. Arsip & ubah biasa tetap boleh walau punya transaksi
update public.wallets set archived = true, name = 'Asal Lama' where id = 'c2000000-0000-0000-0000-000000000002';
do $$
begin
  if not (select archived from public.wallets where id = 'c2000000-0000-0000-0000-000000000002') then
    raise exception 'GAGAL 5: arsip kantong bertransaksi ditolak';
  end if;
end $$;

-- 6. Fungsi guard tidak bisa dipanggil langsung oleh user
do $$
begin
  if has_function_privilege('authenticated', 'public.wallet_delete_guard()', 'execute') then
    raise exception 'GAGAL 6: wallet_delete_guard bisa dieksekusi authenticated';
  end if;
end $$;

reset role;
rollback;

select 'SEMUA TES HAPUS KANTONG LULUS' as hasil;
