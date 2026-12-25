# Membuat project Supabase

Dicek dengan dokumentasi Supabase pada 25 Desember 2026. Nama tombol di dashboard bisa sedikit berbeda.

## 1. Buat project

1. Buka https://database.new, lalu masuk atau daftar.
2. Isi nama project `recytrack`.
3. Buat kata sandi database yang kuat dan simpan di pengelola kata sandi. Jangan dikirim lewat chat atau disimpan di repository.
4. Pilih region **Southeast Asia (Singapore)**. Region tidak bisa diganti setelah project dibuat.
5. Biarkan Data API aktif. Kalau ada pilihan **Automatically expose new tables**, matikan.
6. Buat project dan tunggu sampai siap.

Paket Free cukup untuk uji coba. Project Free dijeda setelah satu minggu tidak dipakai, dan penyimpanan fotonya 1 GB.

## 2. Pasang tabel dan hak akses

1. Buka **SQL Editor**, lalu buat query baru.
2. Salin seluruh isi [rancangan.sql](rancangan.sql), tempel, lalu tekan **Run**. Jalankan sekali saja, di project yang masih kosong.
3. Kalau muncul error, berhenti dan catat pesannya.

## 3. Periksa hasilnya

Jalankan query ini:

```sql
select count(*) as tabel, count(*) filter (where relrowsecurity) as terlindungi
from pg_class
where relnamespace = 'public'::regnamespace and relkind = 'r';
```

Hasil yang benar: `tabel` 10 dan `terlindungi` 10.

Lalu jalankan [uji-hak-akses.sql](uji-hak-akses.sql). Skrip itu sengaja berakhir dengan error supaya data ujinya dibatalkan. Hasil yang benar: `HASIL UJI: 38 lolos, 0 gagal`.

## 4. Ambil alamat dan kunci

Buka **Connect** di project, lalu salin:

- **Project URL**, seperti `https://xxxx.supabase.co`.
- **Publishable key**, diawali `sb_publishable_`. Kunci ini memang boleh ada di aplikasi.

Jangan bagikan **secret key** (`sb_secret_`), kunci lama `service_role`, atau kata sandi database. Secret key dan `service_role` melewati semua hak akses.

## 5. Pasang notifikasi dan penjadwal

Di SQL Editor, jalankan [notifikasi.sql](notifikasi.sql), [fitur-tambahan.sql](fitur-tambahan.sql), lalu [penjadwal.sql](penjadwal.sql). Masing-masing cukup sekali.

## 6. Buat akun admin

1. Buka **Authentication > Users**, lalu pilih **Add user > Create new user**.
2. Isi email dan kata sandi admin, lalu centang **Auto Confirm User**.
3. Di SQL Editor, ganti emailnya lalu jalankan:

```sql
update public.profiles
set role = 'admin', full_name = 'Nama Pengurus'
where id = (select id from auth.users where email = 'email-admin@contoh.id');
```

Untuk petugas, langkahnya sama dengan nomor HP dan `role = 'officer'`.
