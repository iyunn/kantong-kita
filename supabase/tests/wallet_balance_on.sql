-- Kantong Kita — uji saldo kantong per tanggal (Tahap 2d-2b)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK). Hasil benar: satu baris "SEMUA TES SALDO PER TANGGAL LULUS".

begin;

insert into auth.users (id, email) values
  ('bcbcbcbc-0000-0000-0000-000000000071', 'saldo-tgl@kantongkita.test'),
  ('cdcdcdcd-0000-0000-0000-000000000072', 'saldo-lain@kantongkita.test');

-- ===== User lain: satu kantong =====
select set_config('request.jwt.claims', '{"sub":"cdcdcdcd-0000-0000-0000-000000000072","role":"authenticated"}', true);
set local role authenticated;
insert into public.wallets (id, name, kind, opening_balance) values
  ('cd200000-0000-0000-0000-000000000001', 'Milik orang', 'cash', 999);
reset role;

-- ===== User utama =====
select set_config('request.jwt.claims', '{"sub":"bcbcbcbc-0000-0000-0000-000000000071","role":"authenticated"}', true);
set local role authenticated;

insert into public.wallets (id, name, kind, opening_balance) values
  ('bc200000-0000-0000-0000-000000000001', 'Kas', 'cash', 100000),
  ('bc200000-0000-0000-0000-000000000002', 'BCA', 'bank', 0);
insert into public.categories (id, kind, name) values
  ('bc300000-0000-0000-0000-000000000001', 'expense', 'Makan'),
  ('bc300000-0000-0000-0000-000000000002', 'income', 'Gaji');

insert into public.transactions (type, amount, fee, wallet_id, to_wallet_id, category_id, occurred_on, affects_balance) values
  -- 30 Nov: gaji +50.000
  ('income',   50000, 0, 'bc200000-0000-0000-0000-000000000001', null, 'bc300000-0000-0000-0000-000000000002', '2026-11-30', true),
  -- 1 Des: makan −10.000
  ('expense',  10000, 0, 'bc200000-0000-0000-0000-000000000001', null, 'bc300000-0000-0000-0000-000000000001', '2026-12-01', true),
  -- 2 Des: transfer Kas → BCA 20.000 + biaya 2.500
  ('transfer', 20000, 2500, 'bc200000-0000-0000-0000-000000000001', 'bc200000-0000-0000-0000-000000000002', null, '2026-12-02', true),
  -- 3 Des: penyesuaian dihitung +1.000 & hanya catatan −7.000
  ('adjustment', 1000, 0, 'bc200000-0000-0000-0000-000000000001', null, null, '2026-12-03', true),
  ('adjustment', -7000, 0, 'bc200000-0000-0000-0000-000000000001', null, null, '2026-12-03', false);
-- Dihapus: tidak dihitung
insert into public.transactions (type, amount, wallet_id, category_id, occurred_on, deleted_at) values
  ('expense', 40000, 'bc200000-0000-0000-0000-000000000001', 'bc300000-0000-0000-0000-000000000001', '2026-12-01', now());

do $$
declare
  kas constant uuid := 'bc200000-0000-0000-0000-000000000001';
  bca constant uuid := 'bc200000-0000-0000-0000-000000000002';
begin
  -- 1. Sebelum transaksi pertama = saldo awal kantong
  if public.wallet_balance_on(kas, '2026-11-29') <> 100000 then
    raise exception 'GAGAL 1: saldo sebelum transaksi pertama salah';
  end if;
  -- 2. Akhir 30 Nov (= saldo awal bulan Desember): + gaji
  if public.wallet_balance_on(kas, '2026-11-30') <> 150000 then
    raise exception 'GAGAL 2: saldo akhir 30 Nov salah';
  end if;
  -- 3. Akhir 1 Des: − makan (yang dihapus tidak dihitung)
  if public.wallet_balance_on(kas, '2026-12-01') <> 140000 then
    raise exception 'GAGAL 3: saldo 1 Des salah (hapus ikut terhitung?)';
  end if;
  -- 4. Akhir 2 Des: transfer keluar = nominal + biaya; kantong tujuan +nominal saja
  if public.wallet_balance_on(kas, '2026-12-02') <> 117500 then
    raise exception 'GAGAL 4: transfer keluar + biaya salah';
  end if;
  if public.wallet_balance_on(bca, '2026-12-02') <> 20000 then
    raise exception 'GAGAL 5: transfer masuk salah';
  end if;
  -- 6. Akhir 3 Des: penyesuaian hanya-catatan diabaikan; sama dengan view wallet_balances
  if public.wallet_balance_on(kas, '2026-12-03') <> 118500 then
    raise exception 'GAGAL 6: penyesuaian salah dihitung';
  end if;
  if public.wallet_balance_on(kas, '2099-01-01')
     <> (select balance from public.wallet_balances where wallet_id = kas) then
    raise exception 'GAGAL 7: tidak sama dengan wallet_balances';
  end if;
  -- 8. Kantong milik orang lain tidak terlihat (RLS)
  if public.wallet_balance_on('cd200000-0000-0000-0000-000000000001', '2099-01-01') is not null then
    raise exception 'GAGAL 8: saldo kantong orang lain terbaca';
  end if;
end $$;

reset role;

-- 9. Anon tidak boleh memanggil
do $$
begin
  if has_function_privilege('anon', 'public.wallet_balance_on(uuid, date)', 'execute') then
    raise exception 'GAGAL 9: anon bisa memanggil wallet_balance_on';
  end if;
end $$;

rollback;

select 'SEMUA TES SALDO PER TANGGAL LULUS' as hasil;
