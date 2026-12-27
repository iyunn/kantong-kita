-- Kantong Kita — kelola kategori (Tahap 2c-4, ARCHITECTURE D-45)
--   * validate_category: abaikan baris yang sudah di-soft-delete (sub-kategori yang dihapus tidak lagi
--     mengunci induknya; induk yang dihapus tidak bisa dipilih lagi).
--   * delete_category: hapus kategori kapan pun (keputusan Fillian 27 Des) — transaksi lama tetap
--     merujuknya (soft delete). Sub-kategori dari induk yang dihapus naik jadi kategori utama.
--     Satu transaksi. Tidak ada / milik user lain → no_data_found (P0002).
--   * set_category_archived: arsip induk ikut mengarsipkan sub-kategorinya (dan sebaliknya);
--     mengeluarkan sub-kategori dari arsip ikut mengeluarkan induknya agar tampil di tempatnya.
--   * security invoker (RLS berlaku), anon dicabut.

create or replace function public.validate_category()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  parent record;
begin
  if new.parent_id is null then
    -- kategori induk: jenisnya tidak boleh diubah bila sub-kategorinya berjenis lain
    if tg_op = 'UPDATE' and new.kind <> old.kind and exists (
      select 1 from public.categories c
      where c.parent_id = new.id and c.user_id = new.user_id and c.deleted_at is null
    ) then
      raise exception 'Ubah jenis sub-kategorinya dulu' using errcode = 'check_violation';
    end if;
    return new;
  end if;

  select c.kind, c.parent_id into parent
  from public.categories c
  where c.id = new.parent_id and c.user_id = new.user_id and c.deleted_at is null;

  if not found then
    raise exception 'Kategori induk tidak ditemukan' using errcode = 'foreign_key_violation';
  end if;
  if parent.parent_id is not null then
    raise exception 'Sub-kategori hanya boleh satu tingkat' using errcode = 'check_violation';
  end if;
  if parent.kind <> new.kind then
    raise exception 'Jenis sub-kategori harus sama dengan induknya' using errcode = 'check_violation';
  end if;
  if exists (
    select 1 from public.categories c
    where c.parent_id = new.id and c.user_id = new.user_id and c.deleted_at is null
  ) then
    raise exception 'Kategori yang punya sub-kategori tidak bisa dijadikan sub-kategori' using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

create or replace function public.delete_category(p_category_id uuid)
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

  update public.categories
     set deleted_at = now()
   where id = p_category_id
     and user_id = v_user
     and deleted_at is null;
  if not found then
    raise exception 'Kategori tidak ditemukan' using errcode = 'no_data_found';
  end if;

  update public.categories
     set parent_id = null
   where parent_id = p_category_id
     and user_id = v_user
     and deleted_at is null;
end;
$$;

create or replace function public.set_category_archived(p_category_id uuid, p_archived boolean)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_parent uuid;
begin
  if v_user is null then
    raise exception 'Belum masuk' using errcode = 'insufficient_privilege';
  end if;

  update public.categories
     set archived = p_archived
   where id = p_category_id
     and user_id = v_user
     and deleted_at is null
  returning parent_id into v_parent;
  if not found then
    raise exception 'Kategori tidak ditemukan' using errcode = 'no_data_found';
  end if;

  if v_parent is null then
    -- induk: sub-kategorinya ikut
    update public.categories
       set archived = p_archived
     where parent_id = p_category_id
       and user_id = v_user
       and deleted_at is null
       and archived is distinct from p_archived;
  elsif not p_archived then
    -- sub-kategori dikeluarkan dari arsip: induknya ikut keluar
    update public.categories
       set archived = false
     where id = v_parent
       and user_id = v_user
       and archived;
  end if;
end;
$$;

revoke execute on function public.delete_category(uuid) from public, anon;
revoke execute on function public.set_category_archived(uuid, boolean) from public, anon;
grant execute on function public.delete_category(uuid) to authenticated;
grant execute on function public.set_category_archived(uuid, boolean) to authenticated;
