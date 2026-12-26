-- Kantong Kita — uji RLS & aturan data inti (Tahap 1c, ARCHITECTURE D-33)
-- Cara pakai: salin seluruh isi file ini ke Supabase Dashboard › SQL Editor › Run.
-- Semua perubahan dibatalkan di akhir (ROLLBACK) — tidak ada data yang tertinggal.
-- Hasil yang benar: satu baris "SEMUA TES LULUS". Bila ada yang gagal, muncul error berawalan "GAGAL".

begin;

-- Dua user uji (dihapus lagi oleh ROLLBACK)
insert into auth.users (id, email) values
  ('aaaaaaaa-0000-0000-0000-000000000001', 'uji-a@kantongkita.test'),
  ('bbbbbbbb-0000-0000-0000-000000000002', 'uji-b@kantongkita.test');

-- 0. Semua tabel public wajib RLS aktif
do $$
begin
  if exists (select 1 from pg_tables where schemaname = 'public' and not rowsecurity) then
    raise exception 'GAGAL 0: ada tabel public tanpa RLS: %',
      (select string_agg(tablename, ', ') from pg_tables where schemaname = 'public' and not rowsecurity);
  end if;
end $$;

-- 1. Trigger akun baru membuat user_settings
do $$
begin
  if (select count(*) from public.user_settings where user_id in (
        'aaaaaaaa-0000-0000-0000-000000000001', 'bbbbbbbb-0000-0000-0000-000000000002')) <> 2 then
    raise exception 'GAGAL 1: user_settings tidak dibuat otomatis';
  end if;
end $$;

-- ===== Masuk sebagai user A =====
select set_config('request.jwt.claims', '{"sub":"aaaaaaaa-0000-0000-0000-000000000001","role":"authenticated"}', true);
set local role authenticated;

-- 2. A bisa membuat data miliknya (user_id terisi otomatis)
insert into public.wallet_groups (id, name) values ('a0000000-0000-0000-0000-0000000000a1', 'Pribadi');
insert into public.wallets (id, group_id, name, kind, opening_balance)
  values ('a0000000-0000-0000-0000-0000000000a2', 'a0000000-0000-0000-0000-0000000000a1', 'Cash', 'cash', 100000);
insert into public.wallets (id, name, kind) values ('a0000000-0000-0000-0000-0000000000a3', 'BCA', 'bank');
insert into public.categories (id, kind, name) values ('a0000000-0000-0000-0000-0000000000a4', 'expense', 'Makan');
insert into public.categories (id, kind, name) values ('a0000000-0000-0000-0000-0000000000a5', 'income', 'Gaji');
insert into public.transactions (type, amount, wallet_id, category_id, occurred_on)
  values ('expense', 2500000, 'a0000000-0000-0000-0000-0000000000a2', 'a0000000-0000-0000-0000-0000000000a4', '2026-12-27');
insert into public.transactions (type, amount, fee, wallet_id, to_wallet_id, occurred_on)
  values ('transfer', 5000000, 250000, 'a0000000-0000-0000-0000-0000000000a3', 'a0000000-0000-0000-0000-0000000000a2', '2026-12-27');

do $$
begin
  if (select count(*) from public.transactions) <> 2 then
    raise exception 'GAGAL 2: A tidak melihat transaksinya sendiri';
  end if;
end $$;

-- 3. A tidak bisa menghapus baris (soft delete saja)
do $$
begin
  begin
    delete from public.wallets where id = 'a0000000-0000-0000-0000-0000000000a3';
    raise exception 'GAGAL 3: DELETE seharusnya ditolak';
  exception when insufficient_privilege then null;
  end;
end $$;

-- 4. Aturan data: transfer ke dompet yang sama ditolak
do $$
begin
  begin
    insert into public.transactions (type, amount, wallet_id, to_wallet_id, occurred_on)
      values ('transfer', 1000, 'a0000000-0000-0000-0000-0000000000a2', 'a0000000-0000-0000-0000-0000000000a2', '2026-12-27');
    raise exception 'GAGAL 4: transfer ke dompet yang sama seharusnya ditolak';
  exception when check_violation then null;
  end;
end $$;

-- 5. Aturan data: pemasukan dengan kategori pengeluaran ditolak
do $$
begin
  begin
    insert into public.transactions (type, amount, wallet_id, category_id, occurred_on)
      values ('income', 1000, 'a0000000-0000-0000-0000-0000000000a2', 'a0000000-0000-0000-0000-0000000000a4', '2026-12-27');
    raise exception 'GAGAL 5: jenis kategori tidak cocok seharusnya ditolak';
  exception when check_violation then null;
  end;
end $$;

-- 6. Aturan data: nominal nol/negatif ditolak (kecuali penyesuaian)
do $$
begin
  begin
    insert into public.transactions (type, amount, wallet_id, category_id, occurred_on)
      values ('expense', -500, 'a0000000-0000-0000-0000-0000000000a2', 'a0000000-0000-0000-0000-0000000000a4', '2026-12-27');
    raise exception 'GAGAL 6: nominal negatif seharusnya ditolak';
  exception when check_violation then null;
  end;
  insert into public.transactions (type, amount, wallet_id, occurred_on)
    values ('adjustment', -10000, 'a0000000-0000-0000-0000-0000000000a2', '2026-12-27');
end $$;

-- ===== Pindah menjadi user B =====
reset role;
select set_config('request.jwt.claims', '{"sub":"bbbbbbbb-0000-0000-0000-000000000002","role":"authenticated"}', true);
set local role authenticated;

-- 7. B tidak melihat data A sama sekali
do $$
begin
  if (select count(*) from public.wallets) <> 0
     or (select count(*) from public.transactions) <> 0
     or (select count(*) from public.categories) <> 0
     or (select count(*) from public.wallet_groups) <> 0
     or (select count(*) from public.user_settings) <> 1 then
    raise exception 'GAGAL 7: B bisa melihat data milik A';
  end if;
end $$;

-- 8. B tidak bisa mengubah data A
do $$
declare
  n integer;
begin
  update public.wallets set name = 'diretas' where id = 'a0000000-0000-0000-0000-0000000000a2';
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'GAGAL 8: B berhasil mengubah dompet A';
  end if;
end $$;

-- 9. B tidak bisa membuat baris atas nama A
do $$
begin
  begin
    insert into public.wallets (user_id, name, kind) values ('aaaaaaaa-0000-0000-0000-000000000001', 'Titipan', 'cash');
    raise exception 'GAGAL 9: B berhasil membuat dompet atas nama A';
  exception when insufficient_privilege then null;
  end;
end $$;

-- 10a. B tidak bisa memasukkan dompetnya ke grup milik A (foreign key gabungan)
do $$
begin
  begin
    insert into public.wallets (name, kind, group_id) values ('Dompet B', 'cash', 'a0000000-0000-0000-0000-0000000000a1');
    raise exception 'GAGAL 10a: B berhasil memakai grup milik A';
  exception when foreign_key_violation then null;
  end;
end $$;

-- 10b. B tidak bisa mentransfer ke dompet A (ditolak validasi/foreign key)
insert into public.wallets (id, name, kind) values ('b0000000-0000-0000-0000-0000000000b1', 'Dompet B', 'cash');
do $$
begin
  begin
    insert into public.transactions (type, amount, wallet_id, to_wallet_id, occurred_on)
      values ('transfer', 1000, 'b0000000-0000-0000-0000-0000000000b1', 'a0000000-0000-0000-0000-0000000000a2', '2026-12-27');
    raise exception 'GAGAL 10b: B berhasil mentransfer ke dompet A';
  exception when foreign_key_violation or check_violation then null;
  end;
end $$;

-- 10c. B tidak bisa memakai kategori A
do $$
begin
  begin
    insert into public.transactions (type, amount, wallet_id, category_id, occurred_on)
      values ('expense', 1000, 'b0000000-0000-0000-0000-0000000000b1', 'a0000000-0000-0000-0000-0000000000a4', '2026-12-27');
    raise exception 'GAGAL 10c: B berhasil memakai kategori milik A';
  exception when foreign_key_violation or check_violation then null;
  end;
end $$;

-- ===== Belum login (anon) =====
reset role;
select set_config('request.jwt.claims', '{"role":"anon"}', true);
set local role anon;

-- 11. Pengunjung tanpa login tidak bisa membaca tabel
do $$
begin
  begin
    perform 1 from public.wallets limit 1;
    raise exception 'GAGAL 11: anon bisa membaca tabel wallets';
  exception when insufficient_privilege then null;
  end;
end $$;

reset role;
rollback;

select 'SEMUA TES LULUS' as hasil;
