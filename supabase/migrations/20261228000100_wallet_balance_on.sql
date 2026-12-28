-- Kantong Kita — saldo kantong pada akhir suatu tanggal (Tahap 2d-2b, halaman per kantong)
-- Dipakai untuk "saldo awal bulan" (= saldo akhir tanggal sebelum tanggal 1) dan grafik saldo.
-- Aturan pergerakan sama persis dengan view wallet_balances (D-15, D-40, D-46): transfer keluar
-- = −(nominal + biaya), transfer masuk = +nominal, pemasukan +, pengeluaran −, penyesuaian hanya
-- bila affects_balance. Security invoker: RLS berlaku, kantong milik orang lain → null.

create or replace function public.wallet_balance_on(p_wallet_id uuid, p_day date)
returns bigint
language sql
stable
security invoker
set search_path = ''
as $$
  select w.opening_balance + coalesce((
    select sum(
      case
        when t.type = 'transfer' and t.wallet_id = w.id    then -(t.amount + t.fee)
        when t.type = 'transfer' and t.to_wallet_id = w.id then t.amount
        when t.type = 'income'                             then t.amount
        when t.type = 'expense'                            then -t.amount
        when t.type = 'adjustment' and t.affects_balance   then t.amount
        else 0
      end
    )
    from public.transactions t
    where t.user_id = w.user_id
      and t.deleted_at is null
      and (t.wallet_id = w.id or t.to_wallet_id = w.id)
      and t.occurred_on <= p_day
  ), 0)
  from public.wallets w
  where w.id = p_wallet_id
    and w.deleted_at is null;
$$;

revoke all on function public.wallet_balance_on(uuid, date) from public, anon;
grant execute on function public.wallet_balance_on(uuid, date) to authenticated;
