-- Kantong Kita — kantong yang sudah punya transaksi tidak bisa dihapus (keputusan Fillian 27 Des,
-- Tahap 2c-3b, ARCHITECTURE D-43). App menawarkan "Arsipkan" sebagai gantinya; guard ini menjaga
-- aturan yang sama bila app lama / dua HP berbeda sempat lolos dari pemeriksaan di app.
--   * Berlaku saat deleted_at diisi (soft delete D-33) dan masih ada transaksi aktif yang memakai
--     dompet ini sebagai asal (wallet_id) atau tujuan transfer (to_wallet_id).
--   * errcode foreign_key_violation (23503) → app memetakan ke RepositoryFailure.invalid.

create or replace function public.wallet_delete_guard()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if old.deleted_at is null and new.deleted_at is not null and exists (
    select 1
    from public.transactions t
    where t.deleted_at is null
      and t.user_id = new.user_id
      and (t.wallet_id = new.id or t.to_wallet_id = new.id)
  ) then
    raise exception 'Kantong masih dipakai transaksi; arsipkan saja'
      using errcode = 'foreign_key_violation';
  end if;
  return new;
end;
$$;

revoke execute on function public.wallet_delete_guard() from public, anon, authenticated;

create trigger wallets_delete_guard
  before update of deleted_at on public.wallets
  for each row execute function public.wallet_delete_guard();

-- Indeks pencarian sudah ada di core: transactions_wallet_idx & transactions_to_wallet_idx.
