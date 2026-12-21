-- Jalankan sekali di Supabase SQL Editor untuk instalasi yang sudah berjalan.
-- Membolehkan administrator mengubah role dan member_id profil pengguna lain.
-- Fungsi is_admin() memeriksa role akun yang sedang login.
drop policy if exists "admin update profiles" on public.profiles;
create policy "admin update profiles"
on public.profiles
for update
using (public.is_admin())
with check (public.is_admin());

-- Ganti UID dengan User UID akun administrator dari Authentication > Users.
-- Jalankan blok ini bila profil admin belum ada; jika sudah ada, query ini aman diulang.
-- insert into public.profiles (id, role, member_id, full_name)
-- values ('GANTI-USER-UID', 'admin', null, 'Administrator KPRI')
-- on conflict (id) do update
-- set role='admin', member_id=null, full_name=excluded.full_name;
