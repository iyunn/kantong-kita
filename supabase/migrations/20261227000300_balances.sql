-- Kantong Kita — saldo dihitung di PostgreSQL (Tahap 2b-2, ARCHITECTURE D-15, D-35)
-- Prinsip:
--   * Saldo TIDAK disimpan: selalu dihitung dari saldo awal + transaksi yang belum dihapus.
--   * View memakai security_invoker = true → RLS tabel asal tetap berlaku untuk pemanggil
--     (user hanya melihat saldo miliknya). Tanpa ini view berjalan dengan hak pemiliknya.
--   * Nominal dalam satuan terkecil (D-05). Total dipisah per mata uang (tanpa kurs di v1).
--
-- Pengaruh transaksi ke saldo dompet:
--   income      +amount
--   expense     −amount
--   adjustment  +amount (boleh negatif)
--   transfer    dompet asal −(amount + fee), dompet tujuan +amount (biaya hanya di dompet asal)

-- ---------------------------------------------------------------------------
-- Saldo per dompet (termasuk yang diarsipkan; dompet terhapus tidak ikut)
-- ---------------------------------------------------------------------------
create view public.wallet_balances
with (security_invoker = true)
as
select
  w.id               as wallet_id,
  w.user_id,
  w.group_id,
  w.currency,
  w.archived,
  w.opening_balance,
  w.opening_balance + coalesce(m.movement, 0) as balance
from public.wallets w
left join lateral (
  select sum(
    case
      when t.type = 'transfer' and t.wallet_id = w.id    then -(t.amount + t.fee)
      when t.type = 'transfer' and t.to_wallet_id = w.id then t.amount
      when t.type = 'income'                             then t.amount
      when t.type = 'expense'                            then -t.amount
      when t.type = 'adjustment'                         then t.amount
      else 0
    end
  ) as movement
  from public.transactions t
  where t.user_id = w.user_id
    and t.deleted_at is null
    and (t.wallet_id = w.id or t.to_wallet_id = w.id)
) m on true
where w.deleted_at is null;

comment on view public.wallet_balances is
  'Saldo dompet = saldo awal + transaksi yang belum dihapus (D-15). RLS lewat security_invoker.';

-- ---------------------------------------------------------------------------
-- Saldo per grup dompet, per mata uang. Dompet diarsipkan tidak ikut dijumlah.
-- Grup tanpa dompet aktif tetap muncul (currency null, balance 0).
-- ---------------------------------------------------------------------------
create view public.wallet_group_balances
with (security_invoker = true)
as
select
  g.id                        as group_id,
  g.user_id,
  b.currency,
  coalesce(sum(b.balance), 0) as balance,
  count(b.wallet_id)          as wallet_count
from public.wallet_groups g
left join public.wallet_balances b
  on b.group_id = g.id and b.user_id = g.user_id and not b.archived
where g.deleted_at is null
group by g.id, g.user_id, b.currency;

comment on view public.wallet_group_balances is
  'Jumlah saldo dompet aktif (tidak diarsipkan) per grup & mata uang.';

-- ---------------------------------------------------------------------------
-- Total semua dompet aktif per mata uang (termasuk dompet tanpa grup)
-- ---------------------------------------------------------------------------
create view public.balance_totals
with (security_invoker = true)
as
select
  b.user_id,
  b.currency,
  sum(b.balance)     as balance,
  count(b.wallet_id) as wallet_count
from public.wallet_balances b
where not b.archived
group by b.user_id, b.currency;

comment on view public.balance_totals is
  'Total saldo dompet aktif per mata uang (Beranda).';

-- ---------------------------------------------------------------------------
-- Hak akses: hanya user yang login, hanya baca. anon tidak punya akses.
-- (Supabase memberi hak bawaan ke anon/authenticated untuk objek baru → dicabut dulu.)
-- ---------------------------------------------------------------------------
do $$
declare
  v text;
begin
  foreach v in array array['wallet_balances', 'wallet_group_balances', 'balance_totals']
  loop
    execute format('revoke all on table public.%I from anon, authenticated', v);
    execute format('grant select on table public.%I to authenticated', v);
  end loop;
end;
$$;
