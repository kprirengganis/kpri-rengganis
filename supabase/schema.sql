-- Jalankan seluruh SQL ini di Supabase > SQL Editor.
create extension if not exists pgcrypto;
create table if not exists public.members (
 id uuid primary key default gen_random_uuid(), member_no text unique not null, name text not null,
 nik text, phone text, address text, institution text, status text not null default 'aktif',
 monthly_saving numeric(15,2) not null default 0, created_at timestamptz default now()
);
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 role text not null default 'anggota' check(role in ('admin','anggota')),
 member_id uuid references public.members(id) on delete set null, full_name text
);
create table if not exists public.loans (
 id uuid primary key default gen_random_uuid(), member_id uuid not null references public.members(id),
 principal numeric(15,2) not null, interest_rate numeric(7,3) not null default 0,
 tenor integer not null, monthly_installment numeric(15,2) not null,
 start_date date not null, status text not null default 'aktif', created_at timestamptz default now()
);
create table if not exists public.transactions (
 id uuid primary key default gen_random_uuid(), member_id uuid not null references public.members(id),
 type text not null check(type in ('simpanan','angsuran')),
 category text not null, amount numeric(15,2) not null check(amount>0),
 transaction_date date not null default current_date, period text, note text,
 created_at timestamptz default now()
);
create table if not exists public.bills (
 id uuid primary key default gen_random_uuid(), member_id uuid not null references public.members(id),
 period text not null, savings_amount numeric(15,2) not null default 0,
 loan_amount numeric(15,2) not null default 0, other_amount numeric(15,2) not null default 0,
 total numeric(15,2) not null default 0, paid_amount numeric(15,2) not null default 0,
 status text not null default 'belum_lunas', created_at timestamptz default now(),
 unique(member_id,period)
);
alter table public.members enable row level security;
alter table public.profiles enable row level security;
alter table public.loans enable row level security;
alter table public.transactions enable row level security;
alter table public.bills enable row level security;

-- Helper: user admin berdasarkan tabel profiles.
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and role='admin') $$;
create or replace function public.my_member_id() returns uuid language sql stable security definer set search_path=public
as $$ select member_id from public.profiles where id=auth.uid() $$;

drop policy if exists "profile read own or admin" on public.profiles;
create policy "profile read own or admin" on public.profiles for select using (id=auth.uid() or public.is_admin());
drop policy if exists "admin update profiles" on public.profiles;
create policy "admin update profiles" on public.profiles for update using (public.is_admin()) with check (public.is_admin());
create policy "member read own or admin" on public.members for select using (public.is_admin() or id=public.my_member_id());
create policy "admin manage members" on public.members for all using (public.is_admin()) with check(public.is_admin());
create policy "loan read own or admin" on public.loans for select using (public.is_admin() or member_id=public.my_member_id());
create policy "admin manage loans" on public.loans for all using (public.is_admin()) with check(public.is_admin());
create policy "transaction read own or admin" on public.transactions for select using (public.is_admin() or member_id=public.my_member_id());
create policy "admin manage transactions" on public.transactions for all using (public.is_admin()) with check(public.is_admin());
create policy "bill read own or admin" on public.bills for select using (public.is_admin() or member_id=public.my_member_id());
create policy "admin manage bills" on public.bills for all using (public.is_admin()) with check(public.is_admin());

-- Setelah membuat user melalui Authentication > Users, buat profil admin.
-- Ganti UUID dengan User UID milik akun admin:
-- insert into public.profiles(id,role,full_name) values ('UUID-AUTH-USER','admin','Administrator KPRI');
-- Untuk anggota, isi member_id dengan UUID pada tabel members:
-- insert into public.profiles(id,role,member_id,full_name) values ('UUID-AUTH-USER','anggota','UUID-MEMBER','Nama Anggota');
