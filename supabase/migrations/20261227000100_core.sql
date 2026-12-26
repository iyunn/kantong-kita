-- Kantong Kita — skema inti (Tahap 1c)
-- ARCHITECTURE: D-04 kolom siap-sinkron, D-05 uang bigint, D-06 grup dompet, D-16 waktu, D-33 user_id + RLS (file berikutnya)
-- Aturan: file migrasi yang sudah di-push TIDAK diedit; perubahan = file migrasi baru.

-- ---------------------------------------------------------------------------
-- Fungsi umum
-- ---------------------------------------------------------------------------

-- updated_at selalu diisi server saat baris diubah
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- Pengaturan per user (satu baris per user)
-- ---------------------------------------------------------------------------
create table public.user_settings (
  user_id        uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  locale         text not null default 'id' check (locale in ('id', 'en')),
  base_currency  text not null default 'IDR' check (base_currency ~ '^[A-Z]{3}$'),
  last_backup_at timestamptz,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create trigger user_settings_updated_at
  before update on public.user_settings
  for each row execute function public.set_updated_at();

-- Baris pengaturan dibuat otomatis saat akun baru terdaftar
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.user_settings (user_id) values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Grup dompet (D-06): "Pribadi", "Toko", ... bebas dibuat user
-- ---------------------------------------------------------------------------
create table public.wallet_groups (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name        text not null check (char_length(btrim(name)) between 1 and 40),
  icon        text check (char_length(icon) <= 40),
  color_token text check (char_length(color_token) <= 40),
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz,
  -- dipakai foreign key gabungan agar tabel lain hanya bisa merujuk grup milik user yang sama
  unique (id, user_id)
);

create index wallet_groups_user_idx on public.wallet_groups (user_id, sort_order) where deleted_at is null;

create trigger wallet_groups_updated_at
  before update on public.wallet_groups
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Dompet / rekening
-- ---------------------------------------------------------------------------
create table public.wallets (
  id              uuid primary key default gen_random_uuid(),
  user_id         uuid not null default auth.uid() references auth.users (id) on delete cascade,
  group_id        uuid,
  name            text not null check (char_length(btrim(name)) between 1 and 40),
  kind            text not null check (kind in ('cash', 'bank', 'ewallet', 'credit', 'other')),
  currency        text not null default 'IDR' check (currency ~ '^[A-Z]{3}$'),
  opening_balance bigint not null default 0,
  icon            text check (char_length(icon) <= 40),
  color_token     text check (char_length(color_token) <= 40),
  archived        boolean not null default false,
  sort_order      integer not null default 0,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  deleted_at      timestamptz,
  unique (id, user_id),
  -- foreign key gabungan: group_id harus grup milik user yang sama (FK tidak melewati RLS)
  foreign key (group_id, user_id) references public.wallet_groups (id, user_id)
);

create index wallets_user_idx on public.wallets (user_id, sort_order) where deleted_at is null;
create index wallets_group_idx on public.wallets (group_id, user_id) where group_id is not null;

create trigger wallets_updated_at
  before update on public.wallets
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Kategori (dipakai bersama semua grup, D-06)
-- ---------------------------------------------------------------------------
create table public.categories (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  kind        text not null check (kind in ('income', 'expense')),
  name        text not null check (char_length(btrim(name)) between 1 and 40),
  -- kategori bawaan: nama tampil diterjemahkan app (id/en) dari system_key; `name` = cadangan
  system_key  text check (system_key ~ '^[a-z0-9_]{1,40}$'),
  parent_id   uuid,
  icon        text check (char_length(icon) <= 40),
  color_token text check (char_length(color_token) <= 40),
  archived    boolean not null default false,
  sort_order  integer not null default 0,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  deleted_at  timestamptz,
  unique (id, user_id),
  foreign key (parent_id, user_id) references public.categories (id, user_id),
  check (parent_id is null or parent_id <> id)
);

create unique index categories_system_key_uidx on public.categories (user_id, system_key) where system_key is not null;
create index categories_user_idx on public.categories (user_id, kind, sort_order) where deleted_at is null;
create index categories_parent_idx on public.categories (parent_id, user_id) where parent_id is not null;

create trigger categories_updated_at
  before update on public.categories
  for each row execute function public.set_updated_at();

-- Sub-kategori hanya 1 tingkat, dan jenisnya sama dengan induk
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
      select 1 from public.categories c where c.parent_id = new.id and c.user_id = new.user_id
    ) then
      raise exception 'Ubah jenis sub-kategorinya dulu' using errcode = 'check_violation';
    end if;
    return new;
  end if;

  select c.kind, c.parent_id into parent
  from public.categories c
  where c.id = new.parent_id and c.user_id = new.user_id;

  if parent.parent_id is not null then
    raise exception 'Sub-kategori hanya boleh satu tingkat' using errcode = 'check_violation';
  end if;
  if parent.kind <> new.kind then
    raise exception 'Jenis sub-kategori harus sama dengan induknya' using errcode = 'check_violation';
  end if;
  if exists (select 1 from public.categories c where c.parent_id = new.id and c.user_id = new.user_id) then
    raise exception 'Kategori yang punya sub-kategori tidak bisa dijadikan sub-kategori' using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

create trigger categories_validate
  before insert or update of parent_id, kind on public.categories
  for each row execute function public.validate_category();

-- ---------------------------------------------------------------------------
-- Transaksi
-- amount selalu > 0, kecuali adjustment (penyesuaian saldo) yang boleh negatif.
-- recurring_id / debt_id disiapkan; foreign key-nya ditambah saat tabelnya dibuat (Tahap 3b, 3c).
-- ---------------------------------------------------------------------------
create table public.transactions (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null default auth.uid() references auth.users (id) on delete cascade,
  type          text not null check (type in ('income', 'expense', 'transfer', 'adjustment')),
  amount        bigint not null,
  wallet_id     uuid not null,
  to_wallet_id  uuid,
  fee           bigint not null default 0 check (fee >= 0),
  category_id   uuid,
  occurred_at   timestamptz not null default now(),
  occurred_on   date not null,
  note          text check (char_length(note) <= 500),
  tags          text[] not null default '{}',
  source        text not null default 'manual' check (source in ('manual', 'recurring', 'import')),
  recurring_id  uuid,
  recurring_on  date,
  debt_id       uuid,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  deleted_at    timestamptz,
  foreign key (wallet_id, user_id) references public.wallets (id, user_id),
  foreign key (to_wallet_id, user_id) references public.wallets (id, user_id),
  foreign key (category_id, user_id) references public.categories (id, user_id),
  check ((type = 'adjustment' and amount <> 0) or (type <> 'adjustment' and amount > 0)),
  check (
    case type
      when 'transfer'   then to_wallet_id is not null and to_wallet_id <> wallet_id and category_id is null
      when 'adjustment' then to_wallet_id is null and category_id is null and fee = 0
      else                   to_wallet_id is null and category_id is not null and fee = 0
    end
  ),
  check ((recurring_id is null) = (recurring_on is null)),
  check (cardinality(tags) <= 10)
);

create index transactions_user_day_idx on public.transactions (user_id, occurred_on desc, created_at desc) where deleted_at is null;
create index transactions_wallet_idx on public.transactions (wallet_id, user_id, occurred_on) where deleted_at is null;
create index transactions_to_wallet_idx on public.transactions (to_wallet_id, user_id) where to_wallet_id is not null;
create index transactions_category_idx on public.transactions (category_id, user_id, occurred_on) where category_id is not null;
-- satu transaksi per jadwal berulang per tanggal (D-14, mencegah dobel walau dibuka di dua HP)
create unique index transactions_recurring_uidx on public.transactions (user_id, recurring_id, recurring_on) where recurring_id is not null;

create trigger transactions_updated_at
  before update on public.transactions
  for each row execute function public.set_updated_at();

-- Jenis kategori harus cocok dengan jenis transaksi; transfer hanya antar dompet bermata uang sama
create or replace function public.validate_transaction()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  cat_kind text;
  from_currency text;
  to_currency text;
begin
  if new.category_id is not null then
    select c.kind into cat_kind
    from public.categories c
    where c.id = new.category_id and c.user_id = new.user_id;

    if cat_kind is distinct from new.type then
      raise exception 'Jenis kategori tidak cocok dengan jenis transaksi' using errcode = 'check_violation';
    end if;
  end if;

  if new.type = 'transfer' then
    select w.currency into from_currency from public.wallets w where w.id = new.wallet_id and w.user_id = new.user_id;
    select w.currency into to_currency from public.wallets w where w.id = new.to_wallet_id and w.user_id = new.user_id;
    if from_currency is distinct from to_currency then
      raise exception 'Transfer hanya antar dompet dengan mata uang yang sama' using errcode = 'check_violation';
    end if;
  end if;

  return new;
end;
$$;

create trigger transactions_validate
  before insert or update of type, category_id, wallet_id, to_wallet_id on public.transactions
  for each row execute function public.validate_transaction();
