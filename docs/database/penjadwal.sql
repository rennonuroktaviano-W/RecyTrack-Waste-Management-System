-- Membuat daftar angkut dan iuran otomatis, setiap hari pukul 00.05 WIB (17.05 UTC).
-- Aman dijalankan berulang: data yang sudah ada tidak dibuat dua kali.
create extension if not exists pg_cron;

select cron.schedule('buat-daftar-angkut', '5 17 * * *',
  $$ select public.create_daily_pickups((now() at time zone 'Asia/Jakarta')::date) $$);
select cron.schedule('buat-iuran', '5 17 * * *',
  $$ select public.create_weekly_bills((now() at time zone 'Asia/Jakarta')::date) $$);
