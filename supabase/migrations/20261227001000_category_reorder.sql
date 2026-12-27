-- Kantong Kita — urutan kategori (Tahap 2c-4b, ARCHITECTURE D-47)
--   * reorder_categories: simpan urutan hasil tahan & geser (halaman Kategori: kategori utama per jenis,
--     atau sub-kategori satu induk) dalam satu permintaan — sort_order = posisi di array, mulai 0.
--     Urutan dibandingkan antar-saudara saja (CategoryTree), jadi nomor induk & sub boleh sama.
--     Id yang bukan milik user / sudah dihapus diabaikan (RLS + filter user).
--   * security invoker: RLS & auth.uid() tetap berlaku; anon tidak bisa memanggil.

create or replace function public.reorder_categories(p_ids uuid[])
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
  if coalesce(array_length(p_ids, 1), 0) > 500 then
    raise exception 'Terlalu banyak kategori' using errcode = 'check_violation';
  end if;

  update public.categories c
     set sort_order = o.ord - 1
    from unnest(p_ids) with ordinality as o(id, ord)
   where c.id = o.id
     and c.user_id = v_user
     and c.deleted_at is null
     and c.sort_order is distinct from o.ord - 1;
end;
$$;

revoke execute on function public.reorder_categories(uuid[]) from public, anon;
grant execute on function public.reorder_categories(uuid[]) to authenticated;
