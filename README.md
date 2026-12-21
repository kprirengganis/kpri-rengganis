# KPRI RENGGANIS — Sistem Informasi Koperasi

Starter aplikasi web responsif berbasis Next.js 15 + Supabase. Sudah disiapkan modul login, role admin/anggota, dashboard, data anggota, transaksi simpanan, pinjaman, tagihan bulanan, laporan, ekspor CSV, dan cetak melalui browser.

## 1. Persiapan
- Akun GitHub: https://github.com
- Akun Supabase: https://supabase.com
- Akun Vercel: https://vercel.com
- Node.js 20.9 atau lebih baru: https://nodejs.org
- Git: https://git-scm.com

## 2. Buat database Supabase
1. Login ke Supabase, pilih **New project**.
2. Nama project: `kpri-rengganis`; buat password database yang kuat dan simpan.
3. Pilih region terdekat yang tersedia.
4. Setelah project aktif, buka **SQL Editor > New query**.
5. Buka file `supabase/schema.sql`, salin seluruh isinya, tempel ke SQL Editor, lalu klik **Run**.
6. Buka **Project Settings > API**. Salin `Project URL` dan `anon/public key`.

## 3. Jalankan di komputer
1. Ekstrak ZIP ini.
2. Buka folder proyek melalui VS Code.
3. Salin `.env.example` menjadi `.env.local`.
4. Isi:
   - `NEXT_PUBLIC_SUPABASE_URL` = Project URL Supabase.
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY` = anon/public key Supabase.
5. Buka terminal pada folder proyek, jalankan:
   ```bash
   npm install
   npm run dev
   ```
6. Buka `http://localhost:3000`.

## 4. Buat akun admin pertama
1. Di Supabase buka **Authentication > Users > Add user**.
2. Masukkan email dan password admin, lalu buat user.
3. Salin nilai **UID** user tersebut.
4. Di Supabase buka **Table Editor > profiles > Insert row**.
5. Isi `id` dengan UID tadi, `role` = `admin`, `full_name` = `Administrator KPRI`, `member_id` biarkan kosong.
6. Login melalui aplikasi menggunakan email dan password tadi.

## 5. Masukkan anggota dan akun anggota
1. Login sebagai admin dan masukkan data anggota melalui menu **Data Anggota**.
2. Untuk membuat akun portal anggota, buat user baru melalui **Authentication > Users > Add user**.
3. Salin UID user dan UUID anggota dari tabel `members`.
4. Tambahkan baris pada tabel `profiles`: `id` = UID, `role` = `anggota`, `member_id` = UUID anggota, `full_name` = nama anggota.
5. Anggota login memakai email/password yang dibuat admin. Anggota hanya dapat membaca data yang terhubung ke profilnya sesuai kebijakan RLS.

## 6. Publikasikan melalui GitHub dan Vercel
1. Buat repository baru di GitHub, misalnya `kpri-rengganis`.
2. Upload seluruh isi folder proyek ke repository (jangan upload `.env.local`).
3. Login ke Vercel, pilih **Add New > Project**, lalu import repository GitHub tadi.
4. Framework akan terdeteksi sebagai Next.js. Biarkan build command default (`npm run build`).
5. Pada **Environment Variables**, tambahkan:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
6. Klik **Deploy**. Setelah selesai, Vercel memberikan alamat domain `.vercel.app`.
7. Setiap push perubahan ke branch production GitHub akan memicu deployment baru.

## 7. Alur kerja bulanan
1. Pastikan data anggota aktif, simpanan bulanan, dan pinjaman aktif telah diperbarui.
2. Buka **Tagihan Bulanan**, pilih periode, lalu klik **Buat tagihan**.
3. Sistem membuat satu tagihan per anggota per periode. Tagihan yang sudah ada tidak diduplikasi.
4. Periksa rincian simpanan dan angsuran, lalu gunakan **Cetak** atau **Ekspor CSV**.
5. Setelah pembayaran diterima, admin klik **Catat bayar** dan masukkan nominal pembayaran. Status akan menjadi sebagian atau lunas.

## 8. Catatan penting sebelum operasional
- Field `monthly_saving` pada tabel `members` adalah nominal kewajiban simpanan bulanan yang digunakan generator tagihan. Atur nilainya melalui Supabase Table Editor. Nilai ini bukan saldo simpanan anggota.
- Saldo simpanan anggota dihitung dari akumulasi transaksi simpanan yang dicatat pada tabel `transactions`.
- Generator tagihan menjumlahkan nominal simpanan bulanan dan angsuran bulanan pinjaman aktif.
- Pembayaran tagihan pada versi awal memperbarui rekap tagihan. Integrasi otomatis pembayaran ke transaksi simpanan/angsuran dan rekonsiliasi kas perlu ditambahkan sebelum pembukuan resmi.
- Pembuatan akun anggota dan pengaitan profil saat ini dilakukan admin melalui Supabase.
- Jangan pernah memasukkan `service_role` key ke variabel `NEXT_PUBLIC_` atau ke kode browser.
- Aktifkan backup database berkala dan uji akses admin/anggota dengan akun berbeda sebelum dipakai untuk data keuangan nyata.

## 9. Pengembangan lanjutan yang direkomendasikan
1. Buku kas, jurnal umum, neraca, dan laporan SHU.
2. Rincian pembayaran tagihan per komponen serta kuitansi bernomor.
3. Kalkulasi otomatis sisa pokok pinjaman dan jadwal angsuran.
4. Impor anggota dan saldo awal dari Excel.
5. Audit log, pembatalan transaksi dengan otorisasi, dan periode akuntansi terkunci.
6. Cetak PDF dengan kop resmi, tanda tangan, dan QR verifikasi.


## Perbaikan akses administrator dan manajemen pengguna

Versi ini memeriksa profil login secara eksplisit. Jika akun Auth belum memiliki baris pada `public.profiles`, atau akun anggota belum terhubung ke `member_id`, aplikasi menampilkan pesan yang jelas dan tidak lagi diam-diam membuka tampilan anggota.

### Mengubah akun menjadi administrator
1. Buka Supabase → Authentication → Users, pilih akun admin dan salin **User UID**.
2. Buka SQL Editor, jalankan (ganti UID dan nama):

```sql
insert into public.profiles (id, role, member_id, full_name)
values ('GANTI-USER-UID', 'admin', null, 'Administrator KPRI')
on conflict (id) do update
set role = 'admin', member_id = null, full_name = excluded.full_name;
```

3. Keluar dari aplikasi lalu masuk kembali.

### Menu Pengguna
Administrator dapat membuka menu **Pengguna** untuk mengatur peran akun dan memasangkan akun anggota dengan data anggota. Menu ini mengatur profil yang sudah ada; pembuatan email/password tetap dilakukan di Supabase → Authentication → Add user. Untuk akun anggota, isi `member_id` dengan ID data anggota yang benar. Jangan pernah menaruh `service_role` key di aplikasi browser.

Jika database sudah terpasang sebelumnya, jalankan file `supabase/fix_admin_access.sql` satu kali di SQL Editor. File tersebut hanya menambahkan policy yang diperlukan tanpa membuat ulang tabel.
