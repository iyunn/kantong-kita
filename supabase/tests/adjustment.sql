-- Kantong Kita — uji penyesuaian saldo "hanya catatan" (Tahap 2d-1, ARCHITECTURE D-46)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK). Hasil benar: satu baris "SEMUA TES PENYESUAIAN LULUS".

begin;

insert into auth.users (id, email) values
  ('abababab-0000-0000-0000-000000000061', 'adj@kantongkita.test');

select set_config('request.jwt.claims', '{"sub":"abababab-0000-0000-0000-000000000061","role":"authenticated"}', true);
set local role authenticated;

insert into public.wallets (id, name, kind, opening_balance) values
  ('ab200000-0000-0000-0000-000000000001', 'Kas', 'cash', 100000);
insert into public.categories (id, kind, name) values
  ('ab300000-0000-0000-0000-000000000001', 'expense', 'Makan');

-- 1. Penyesuaian dihitung (+5.000) & hanya catatan (−20.000): saldo = 100.000 + 5.000
insert into public.transactions (type, amount, wallet_id, occurred_on, affects_balance) values
  ('adjustment', 5000, 'ab200000-0000-0000-0000-000000000001', '2026-12-27', true),
  ('adjustment', -20000, 'ab200000-0000-0000-0000-000000000001', '2026-12-27', false);
do $$
begin
  if (select balance from public.wallet_balances where wallet_id = 'ab200000-0000-0000-0000-000000000001') <> 105000 then
    raise exception 'GAGAL 1: penyesuaian hanya-catatan ikut mengubah saldo';
  end if;
end $$;

-- 2. Bawaan affects_balance = true (transaksi lama & tipe lain tidak berubah perilaku)
insert into public.transactions (type, amount, wallet_id, category_id, occurred_on) values
  ('expense', 1000, 'ab200000-0000-0000-0000-000000000001', 'ab300000-0000-0000-0000-000000000001', '2026-12-27');
do $$
begin
  if (select balance from public.wallet_balances where wallet_id = 'ab200000-0000-0000-0000-000000000001') <> 104000 then
    raise exception 'GAGAL 2: pengeluaran tidak mengurangi saldo';
  end if;
end $$;

-- 3. Tipe selain penyesuaian tidak boleh "hanya catatan"
do $$
begin
  begin
    insert into public.transactions (type, amount, wallet_id, category_id, occurred_on, affects_balance) values
      ('expense', 1000, 'ab200000-0000-0000-0000-000000000001', 'ab300000-0000-0000-0000-000000000001', '2026-12-27', false);
    raise exception 'GAGAL 3: pengeluaran hanya-catatan diterima';
  exception when check_violation then
    null;
  end;
end $$;

reset role;
rollback;

select 'SEMUA TES PENYESUAIAN LULUS' as hasil;
