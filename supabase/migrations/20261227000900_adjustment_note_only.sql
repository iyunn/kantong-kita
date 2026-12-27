-- Kantong Kita — penyesuaian saldo "hanya catatan" (Tahap 2d-1, ARCHITECTURE D-46)
-- Keputusan Fillian 27 Des: user mengisi saldo sebenarnya, app menghitung selisihnya, lalu user
-- memilih: dihitung ke saldo berjalan, atau hanya dicatat tanpa mengubah saldo.
--   * affects_balance: hanya boleh false untuk penyesuaian; tipe lain selalu true.
--   * wallet_balances: penyesuaian yang tidak dihitung diabaikan (view turunan ikut otomatis).

alter table public.transactions
  add column affects_balance boolean not null default true;

alter table public.transactions
  add constraint transactions_affects_balance_check
  check (type = 'adjustment' or affects_balance);

create or replace view public.wallet_balances
with (security_invoker = true)
as
select
  w.id               as wallet_id,
  w.user_id,
  w.group_id,
  w.currency,
  w.archived,
  w.opening_balance,
  w.opening_balance + coalesce(m.movement, 0) as balance,
  w.include_in_total
from public.wallets w
left join lateral (
  select sum(
    case
      when t.type = 'transfer' and t.wallet_id = w.id    then -(t.amount + t.fee)
      when t.type = 'transfer' and t.to_wallet_id = w.id then t.amount
      when t.type = 'income'                             then t.amount
      when t.type = 'expense'                            then -t.amount
      when t.type = 'adjustment' and t.affects_balance   then t.amount
      else 0
    end
  ) as movement
  from public.transactions t
  where t.user_id = w.user_id
    and t.deleted_at is null
    and (t.wallet_id = w.id or t.to_wallet_id = w.id)
) m on true
where w.deleted_at is null;
