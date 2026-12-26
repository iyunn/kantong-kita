-- Kantong Kita — pilihan "ikut dijumlah ke total" per dompet (permintaan Fillian 27 Des, ARCHITECTURE D-40)
--   * Dompet baru: ikut dijumlah (default true).
--   * Setiap kali status arsip berubah, include_in_total kembali ke bawaan:
--     diarsipkan → tidak ikut, dikeluarkan dari arsip → ikut. Sesudahnya user bebas mengubahnya.
--     (App mengirim perubahan arsip & "ikut dijumlah" sebagai aksi terpisah.)
--   * Total grup & total keseluruhan hanya menjumlah dompet dengan include_in_total = true.

alter table public.wallets
  add column include_in_total boolean not null default true;

update public.wallets set include_in_total = false where archived;

create or replace function public.wallet_archive_default()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.archived is distinct from old.archived then
    new.include_in_total := not new.archived;
  end if;
  return new;
end;
$$;

revoke execute on function public.wallet_archive_default() from public, anon, authenticated;

-- Hanya saat status arsip diubah (dompet baru selalu dimulai dengan "ikut dijumlah").
create trigger wallets_archive_default
  before update of archived on public.wallets
  for each row execute function public.wallet_archive_default();

-- View saldo: tambah kolom include_in_total (di akhir, syarat CREATE OR REPLACE) dan
-- total memakai pilihan ini, bukan lagi status arsip.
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

create or replace view public.wallet_group_balances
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
  on b.group_id = g.id and b.user_id = g.user_id and b.include_in_total
where g.deleted_at is null
group by g.id, g.user_id, b.currency;

comment on view public.wallet_group_balances is
  'Jumlah saldo dompet yang ikut dijumlah (include_in_total) per grup & mata uang.';

create or replace view public.balance_totals
with (security_invoker = true)
as
select
  b.user_id,
  b.currency,
  sum(b.balance)     as balance,
  count(b.wallet_id) as wallet_count
from public.wallet_balances b
where b.include_in_total
group by b.user_id, b.currency;

comment on view public.balance_totals is
  'Total saldo dompet yang ikut dijumlah (include_in_total) per mata uang (Beranda).';
