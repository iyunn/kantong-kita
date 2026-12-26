-- Kantong Kita — onboarding & data bawaan (Tahap 2c-1, keputusan Fillian 27 Des)
--   * user_settings.onboarded_at: null = belum onboarding → app menampilkan layar onboarding.
--   * seed_defaults(): sekali jalan & atomik — membuat grup bawaan ("Pribadi", "Usaha Sampingan")
--     dan kategori bawaan (dengan system_key), lalu mengisi onboarded_at. Dipanggil lagi = tidak
--     melakukan apa-apa, jadi data yang sudah dihapus/diubah user tidak muncul kembali.
--   * Nama dikirim app dalam bahasa aktif; kategori bawaan tetap ditampilkan sesuai bahasa app
--     lewat system_key (D-17).
--   * security invoker: RLS & default user_id = auth.uid() tetap berlaku.

alter table public.user_settings
  add column onboarded_at timestamptz;

create or replace function public.seed_defaults(p_group_names text[], p_categories jsonb)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  done timestamptz;
begin
  if uid is null then
    raise exception 'Belum masuk' using errcode = 'insufficient_privilege';
  end if;
  if coalesce(array_length(p_group_names, 1), 0) > 5
     or jsonb_typeof(p_categories) is distinct from 'array'
     or jsonb_array_length(p_categories) > 60 then
    raise exception 'Data bawaan tidak valid' using errcode = 'check_violation';
  end if;

  select s.onboarded_at into done
  from public.user_settings s
  where s.user_id = uid
  for update;

  if not found then
    raise exception 'Pengaturan user tidak ditemukan' using errcode = 'no_data_found';
  end if;
  if done is not null then
    return;
  end if;

  insert into public.wallet_groups (name, sort_order)
  select btrim(g.name), (g.ord - 1)::integer
  from unnest(coalesce(p_group_names, '{}')) with ordinality as g(name, ord);

  insert into public.categories (system_key, kind, name, icon, sort_order)
  select c ->> 'system_key', c ->> 'kind', c ->> 'name', c ->> 'icon', coalesce((c ->> 'sort_order')::integer, 0)
  from jsonb_array_elements(p_categories) as c
  on conflict (user_id, system_key) where system_key is not null do nothing;

  update public.user_settings set onboarded_at = now() where user_id = uid;
end;
$$;

revoke execute on function public.seed_defaults(text[], jsonb) from public, anon;
grant execute on function public.seed_defaults(text[], jsonb) to authenticated;
