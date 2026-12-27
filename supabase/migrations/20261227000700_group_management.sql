-- Kantong Kita — kelola grup (Tahap 2c-3c, ARCHITECTURE D-44)
--   * delete_wallet_group: kantong di grup → "Tanpa grup", lalu grup di-soft-delete, dalam SATU
--     transaksi (menggantikan dua permintaan terpisah dari app). Grup tidak ada / milik user lain →
--     errcode no_data_found (P0002) → RepositoryFailure.notFound.
--   * reorder_wallet_groups: simpan urutan hasil tahan & geser dalam satu permintaan
--     (sort_order = posisi di array, mulai 0). Id yang bukan milik user diabaikan (RLS + filter user).
--   * Keduanya security invoker: RLS & auth.uid() tetap berlaku; anon tidak bisa memanggil.

create or replace function public.delete_wallet_group(p_group_id uuid)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
begin
  if v_user is null then
    raise exception 'Belum masuk' using errcode = 'insufficient_privilege';
  end if;

  update public.wallet_groups
     set deleted_at = now()
   where id = p_group_id
     and user_id = v_user
     and deleted_at is null;
  if not found then
    raise exception 'Grup tidak ditemukan' using errcode = 'no_data_found';
  end if;

  update public.wallets
     set group_id = null
   where group_id = p_group_id
     and user_id = v_user;
end;
$$;

create or replace function public.reorder_wallet_groups(p_ids uuid[])
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
begin
  if v_user is null then
    raise exception 'Belum masuk' using errcode = 'insufficient_privilege';
  end if;
  if coalesce(array_length(p_ids, 1), 0) > 100 then
    raise exception 'Terlalu banyak grup' using errcode = 'check_violation';
  end if;

  update public.wallet_groups g
     set sort_order = o.ord - 1
    from unnest(p_ids) with ordinality as o(id, ord)
   where g.id = o.id
     and g.user_id = v_user
     and g.deleted_at is null
     and g.sort_order is distinct from o.ord - 1;
end;
$$;

revoke execute on function public.delete_wallet_group(uuid) from public, anon;
revoke execute on function public.reorder_wallet_groups(uuid[]) from public, anon;
grant execute on function public.delete_wallet_group(uuid) to authenticated;
grant execute on function public.reorder_wallet_groups(uuid[]) to authenticated;
