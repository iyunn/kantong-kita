-- Kantong Kita — Row Level Security (Tahap 1c, ARCHITECTURE D-33)
-- Prinsip:
--   * RLS aktif di SEMUA tabel public, tanpa pengecualian.
--   * User hanya bisa membaca/menambah/mengubah baris miliknya: user_id = auth.uid().
--   * Tidak ada DELETE dari aplikasi: hapus = soft delete (isi deleted_at). Hak DELETE dicabut.
--     Penghapusan permanen hanya lewat cascade saat akun dihapus (Tahap 5).
--   * Role anon (belum login) tidak punya akses apa pun ke tabel.
-- `(select auth.uid())` dipakai (bukan auth.uid() langsung) agar dievaluasi sekali per query.

do $$
declare
  t text;
begin
  foreach t in array array['user_settings', 'wallet_groups', 'wallets', 'categories', 'transactions']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on table public.%I from anon, authenticated', t);
    execute format('grant select, insert, update on table public.%I to authenticated', t);

    execute format(
      'create policy %I on public.%I for select to authenticated using (user_id = (select auth.uid()))',
      t || '_select_own', t);
    execute format(
      'create policy %I on public.%I for insert to authenticated with check (user_id = (select auth.uid()))',
      t || '_insert_own', t);
    execute format(
      'create policy %I on public.%I for update to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()))',
      t || '_update_own', t);
  end loop;
end;
$$;

-- Fungsi trigger tidak untuk dipanggil langsung lewat API
revoke execute on function public.set_updated_at() from public, anon, authenticated;
revoke execute on function public.validate_category() from public, anon, authenticated;
revoke execute on function public.validate_transaction() from public, anon, authenticated;
