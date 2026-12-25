# Dokumentasi RecyTrack

## Pengguna

| Peran | Perangkat | Tugas |
|---|---|---|
| Warga | HP | Daftar titik rumah, lihat jadwal, bayar iuran, chat admin |
| Petugas | HP | Lihat titik angkut di peta, kirim foto bukti, lapor masalah |
| Admin | Web | Verifikasi warga, atur jadwal, pantau petugas, cek iuran |

## Alur utama

1. Warga mendaftar dan memasang titik rumah.
2. Admin memverifikasi titik rumah dan memasukkannya ke jadwal wilayah.
3. Warga membayar iuran mingguan.
4. Petugas mengangkut sampah, lalu mengirim foto bukti.
5. Jika terlewat, warga melapor ke admin lewat pesan.

## Asumsi yang masih bisa berubah

- Versi pertama dikelola RT/RW atau perumahan.
- Iuran Rp10.000 per minggu, jatuh tempo setiap hari Minggu.

## Database

Supabase. Tabel dan hak akses dijelaskan di [database/README.md](database/README.md).

## Peta

OpenStreetMap. Gratis dan tanpa kunci, cocok untuk pemakaian kecil. Jika pengguna sudah banyak, perlu penyedia peta berbayar.

## Belum ditentukan

- Penyedia pembayaran dan pengiriman kode WhatsApp.
