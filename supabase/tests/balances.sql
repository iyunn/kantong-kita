-- Kantong Kita — uji saldo, "ikut dijumlah", & RLS view saldo (Tahap 2b-2, ARCHITECTURE D-15, D-35, D-40)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK). Hasil benar: satu baris "SEMUA TES SALDO LULUS".
-- Nominal dalam satuan terkecil (D-05): 100000 = Rp1.000.

begin;

insert into auth.users (id, email) values
  ('aaaaaaaa-0000-0000-0000-000000000011', 'saldo-a@kantongkita.test'),
  ('bbbbbbbb-0000-0000-0000-000000000022', 'saldo-b@kantongkita.test');

-- 0. Semua view di public wajib security_invoker (RLS tabel asal berlaku)
do $$
begin
  if exists (
    select 1 from pg_class c
    where c.relkind = 'v' and c.relnamespace = 'public'::regnamespace
      and not coalesce(c.reloptions @> array['security_invoker=true'], false)
  ) then
    raise exception 'GAGAL 0: ada view public tanpa security_invoker';
  end if;
end $$;

-- ===== Masuk sebagai user A =====
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-0000-0000-000000000011","role":"authenticated"}', true);
set local role authenticated;

insert into public.wallet_groups (id, name) values
  ('a1000000-0000-0000-0000-000000000001', 'Pribadi'),
  ('a1000000-0000-0000-0000-000000000002', 'Toko'),
  ('a1000000-0000-0000-0000-000000000003', 'Kosong');

insert into public.wallets (id, group_id, name, kind, opening_balance) values
  ('a2000000-0000-0000-0000-000000000001', 'a1000000-0000-0000-0000-000000000001', 'Cash', 'cash', 100000),
  ('a2000000-0000-0000-0000-000000000002', 'a1000000-0000-0000-0000-000000000001', 'BCA', 'bank', 500000),
  ('a2000000-0000-0000-0000-000000000003', 'a1000000-0000-0000-0000-000000000002', 'Kas Toko', 'cash', 0),
  ('a2000000-0000-0000-0000-000000000004', null, 'GoPay', 'ewallet', 20000),
  ('a2000000-0000-0000-0000-000000000005', 'a1000000-0000-0000-0000-000000000002', 'Lama', 'cash', 999900);
update public.wallets set archived = true where id = 'a2000000-0000-0000-0000-000000000005';

insert into public.categories (id, kind, name) values
  ('a3000000-0000-0000-0000-000000000001', 'expense', 'Makan'),
  ('a3000000-0000-0000-0000-000000000002', 'income', 'Penjualan');

insert into public.transactions (id, type, amount, wallet_id, to_wallet_id, fee, category_id, occurred_on) values
  -- Cash: −25.000 makan
  ('a4000000-0000-0000-0000-000000000001', 'expense', 25000, 'a2000000-0000-0000-0000-000000000001', null, 0, 'a3000000-0000-0000-0000-000000000001', '2026-12-27'),
  -- Kas Toko: +300.000 penjualan
  ('a4000000-0000-0000-0000-000000000002', 'income', 300000, 'a2000000-0000-0000-0000-000000000003', null, 0, 'a3000000-0000-0000-0000-000000000002', '2026-12-27'),
  -- BCA → GoPay 50.000, biaya 1.000 (antar-grup: Pribadi → tanpa grup)
  ('a4000000-0000-0000-0000-000000000003', 'transfer', 50000, 'a2000000-0000-0000-0000-000000000002', 'a2000000-0000-0000-0000-000000000004', 1000, null, '2026-12-27'),
  -- Cash: penyesuaian −5.000
  ('a4000000-0000-0000-0000-000000000004', 'adjustment', -5000, 'a2000000-0000-0000-0000-000000000001', null, 0, null, '2026-12-27'),
  -- Cash: pengeluaran yang nanti dihapus (soft delete) → tidak boleh dihitung
  ('a4000000-0000-0000-0000-000000000005', 'expense', 70000, 'a2000000-0000-0000-0000-000000000001', null, 0, 'a3000000-0000-0000-0000-000000000001', '2026-12-27');
update public.transactions set deleted_at = now() where id = 'a4000000-0000-0000-0000-000000000005';

-- 1. Saldo per dompet
do $$
declare
  expected jsonb := jsonb_build_object(
    'a2000000-0000-0000-0000-000000000001', 70000,   -- 100000 − 25000 − 5000 (yang dihapus tidak dihitung)
    'a2000000-0000-0000-0000-000000000002', 449000,  -- 500000 − (50000 + 1000)
    'a2000000-0000-0000-0000-000000000003', 300000,  -- 0 + 300000
    'a2000000-0000-0000-0000-000000000004', 70000,   -- 20000 + 50000
    'a2000000-0000-0000-0000-000000000005', 999900); -- diarsipkan: tetap punya saldo sendiri
  r record;
begin
  for r in select wallet_id::text as id, balance from public.wallet_balances loop
    if (expected ->> r.id)::bigint is distinct from r.balance then
      raise exception 'GAGAL 1: saldo % = %, seharusnya %', r.id, r.balance, expected ->> r.id;
    end if;
  end loop;
  if (select count(*) from public.wallet_balances) <> 5 then
    raise exception 'GAGAL 1: jumlah dompet di view salah';
  end if;
end $$;

-- 2. Dompet terhapus tidak muncul
update public.wallets set deleted_at = now() where id = 'a2000000-0000-0000-0000-000000000005';
do $$
begin
  if exists (select 1 from public.wallet_balances where wallet_id = 'a2000000-0000-0000-0000-000000000005') then
    raise exception 'GAGAL 2: dompet terhapus masih muncul';
  end if;
end $$;
update public.wallets set deleted_at = null where id = 'a2000000-0000-0000-0000-000000000005';

-- 2b. Diarsipkan → otomatis tidak ikut dijumlah
do $$
begin
  if (select include_in_total from public.wallets where id = 'a2000000-0000-0000-0000-000000000005') then
    raise exception 'GAGAL 2b: dompet diarsipkan masih ikut dijumlah';
  end if;
  if not (select include_in_total from public.wallets where id = 'a2000000-0000-0000-0000-000000000001') then
    raise exception 'GAGAL 2b: dompet baru harus ikut dijumlah';
  end if;
end $$;

-- 3. Saldo per grup (dompet yang tidak ikut dijumlah dilewati; grup kosong tetap muncul dengan 0)
do $$
begin
  if (select balance from public.wallet_group_balances where group_id = 'a1000000-0000-0000-0000-000000000001') <> 519000 then
    raise exception 'GAGAL 3: saldo grup Pribadi salah';  -- 70000 + 449000
  end if;
  if (select balance from public.wallet_group_balances where group_id = 'a1000000-0000-0000-0000-000000000002') <> 300000 then
    raise exception 'GAGAL 3: saldo grup Toko salah (dompet diarsipkan ikut terhitung?)';
  end if;
  if (select balance from public.wallet_group_balances where group_id = 'a1000000-0000-0000-0000-000000000003') <> 0 then
    raise exception 'GAGAL 3: grup kosong harus 0';
  end if;
end $$;

-- 4. Total (termasuk dompet tanpa grup, tanpa dompet diarsipkan); transfer antar-grup hanya mengurangi biaya
do $$
begin
  if (select balance from public.balance_totals where currency = 'IDR') <> 889000 then
    raise exception 'GAGAL 4: total salah';  -- 70000 + 449000 + 300000 + 70000
  end if;
  if (select wallet_count from public.balance_totals where currency = 'IDR') <> 4 then
    raise exception 'GAGAL 4: jumlah dompet aktif di total salah';
  end if;
end $$;

-- 4b. Pilihan per dompet: GoPay (aktif) tidak ikut dijumlah; dompet diarsipkan dinyalakan lagi
update public.wallets set include_in_total = false where id = 'a2000000-0000-0000-0000-000000000004';
update public.wallets set include_in_total = true where id = 'a2000000-0000-0000-0000-000000000005';
do $$
begin
  if (select balance from public.balance_totals where currency = 'IDR') <> 1818900 then
    raise exception 'GAGAL 4b: total dengan pilihan per dompet salah';  -- 889000 − 70000 + 999900
  end if;
  if not (select archived from public.wallets where id = 'a2000000-0000-0000-0000-000000000005') then
    raise exception 'GAGAL 4b: menyalakan "ikut dijumlah" tidak boleh mengubah status arsip';
  end if;
end $$;

-- 4c. Status arsip berubah → "ikut dijumlah" kembali ke bawaan
update public.wallets set include_in_total = false where id = 'a2000000-0000-0000-0000-000000000003';
update public.wallets set archived = true where id = 'a2000000-0000-0000-0000-000000000003';
update public.wallets set archived = false where id = 'a2000000-0000-0000-0000-000000000003';
do $$
begin
  if not (select include_in_total from public.wallets where id = 'a2000000-0000-0000-0000-000000000003') then
    raise exception 'GAGAL 4c: dikeluarkan dari arsip tapi tetap tidak ikut dijumlah';
  end if;
end $$;
-- Ubah kolom lain tanpa mengubah arsip → pilihan "ikut dijumlah" tidak tersentuh
update public.wallets set name = 'GoPay Baru', archived = false where id = 'a2000000-0000-0000-0000-000000000004';
do $$
begin
  if (select include_in_total from public.wallets where id = 'a2000000-0000-0000-0000-000000000004') then
    raise exception 'GAGAL 4c: mengubah nama mereset pilihan "ikut dijumlah"';
  end if;
end $$;
update public.wallets set include_in_total = true where id = 'a2000000-0000-0000-0000-000000000004';
update public.wallets set include_in_total = false where id = 'a2000000-0000-0000-0000-000000000005';

-- 5. Restore transaksi yang dihapus → saldo ikut berubah (dihitung, bukan disimpan — D-15)
update public.transactions set deleted_at = null where id = 'a4000000-0000-0000-0000-000000000005';
do $$
begin
  if (select balance from public.wallet_balances where wallet_id = 'a2000000-0000-0000-0000-000000000001') <> 0 then
    raise exception 'GAGAL 5: saldo setelah restore salah';  -- 70000 − 70000
  end if;
end $$;

-- ===== Masuk sebagai user B =====
reset role;
select set_config('request.jwt.claims', '{"sub":"bbbbbbbb-0000-0000-0000-000000000022","role":"authenticated"}', true);
set local role authenticated;

-- 6. B tidak melihat saldo A sama sekali
do $$
begin
  if (select count(*) from public.wallet_balances) <> 0
     or (select count(*) from public.wallet_group_balances) <> 0
     or (select count(*) from public.balance_totals) <> 0 then
    raise exception 'GAGAL 6: user B bisa melihat saldo user A';
  end if;
end $$;

-- 7. View hanya baca
do $$
begin
  begin
    update public.wallet_balances set balance = 1;
    raise exception 'GAGAL 7: view saldo bisa diubah';
  exception when insufficient_privilege or object_not_in_prerequisite_state or feature_not_supported then
    null;
  end;
end $$;

-- ===== Belum login (anon) =====
reset role;
set local role anon;

-- 8. anon tidak punya akses ke view saldo
do $$
begin
  begin
    perform 1 from public.balance_totals;
    raise exception 'GAGAL 8: anon bisa membaca saldo';
  exception when insufficient_privilege then
    null;
  end;
end $$;

reset role;
rollback;

select 'SEMUA TES SALDO LULUS' as hasil;
