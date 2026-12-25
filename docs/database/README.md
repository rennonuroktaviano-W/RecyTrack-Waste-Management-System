# Database

Database yang dipilih: **Supabase** (PostgreSQL). Tabel dan hak akses sudah terpasang di project `recytrack` (Singapore) sejak 25 Desember 2026. Ketiga aplikasi sudah tersambung.

SQL lengkapnya ada di [rancangan.sql](rancangan.sql). Cara memasangnya ada di [panduan-project.md](panduan-project.md).

## Tabel

```mermaid
erDiagram
  profiles ||--o| houses : "warga punya"
  areas ||--o{ houses : berisi
  areas ||--o{ schedules : dijadwalkan
  profiles ||--o{ schedules : "petugas bertugas"
  houses ||--o{ pickups : diangkut
  houses ||--o{ bills : ditagih
  payments |o--o{ bills : melunasi
  profiles ||--o{ messages : "percakapan warga"
  profiles ||--o{ notifications : menerima
  profiles ||--o{ notification_settings : mengatur
```

| Tabel | Isi |
|---|---|
| `profiles` | Nama dan peran: warga, petugas, atau admin |
| `areas` | Wilayah, jam angkut, dan iuran per minggu |
| `houses` | Alamat, patokan, titik peta, dan status verifikasi |
| `schedules` | Hari angkut dan petugas tiap wilayah |
| `pickups` | Satu baris per rumah per hari angkut, beserta hasil dan foto |
| `bills` | Satu iuran per rumah per minggu |
| `payments` | Satu pembayaran, bisa melunasi beberapa minggu |
| `messages` | Chat, satu percakapan per warga |
| `notifications`, `notification_settings` | Notifikasi dan pilihan pengingat |

## Hak akses

| Data | Warga | Petugas | Admin |
|---|---|---|---|
| Rumah | Miliknya, boleh diubah | Hanya rute hari ini | Semua, bisa verifikasi |
| Pengangkutan | Lihat miliknya | Lihat miliknya, isi hasil hari ini | Lihat semua |
| Foto bukti | Lihat miliknya | Unggah untuk rute hari ini, lihat miliknya | Lihat semua |
| Iuran dan pembayaran | Lihat miliknya, ajukan tunai | Tidak ada | Lihat semua, ingatkan, konfirmasi tunai |
| Pesan | Percakapannya | Tidak ada | Semua percakapan |
| Wilayah dan jadwal | Lihat | Lihat | Ubah |

Tanpa login, tidak ada data yang bisa dibaca.

## Cara masuk

- Warga dan petugas: kode ke nomor HP. Admin: email dan kata sandi.
- Pengurus mendaftarkan nomor petugas dan memberi perannya lewat dashboard Supabase.
- Saat disambungkan, layar petugas memakai `shouldCreateUser: false` agar nomor asing tidak membuat akun, lalu memeriksa peran `officer` sebelum membuka rute.

## Aturan penting

- Satu pengurus memegang semua RT, jadi setiap admin melihat semua wilayah.
- Akun baru selalu menjadi warga. Peran petugas dan admin hanya diberikan lewat dashboard Supabase.
- Mengubah alamat atau titik rumah membatalkan verifikasi.
- Status "selesai" wajib punya foto, dan "bermasalah" wajib punya alasan.
- Nominal dihitung di database. QRIS dan transfer hanya bisa dilunaskan oleh server, bukan aplikasi atau admin.
- Kunci rahasia Supabase melewati semua aturan ini, jadi hanya boleh ada di server.

## Pengujian

99 pengecekan boleh dan ditolak untuk warga, petugas, admin, server, dan pengunjung tanpa login sudah lolos di PostgreSQL sementara (PGlite), dengan bagian Auth dan Storage ditiru. Setelah itu 38 pengecekan inti lolos di project Supabase lewat [uji-hak-akses.sql](uji-hak-akses.sql). Fungsi di `fitur-tambahan.sql` lolos 13 pengecekan di PGlite. Jalankan lagi setiap kali tabel atau hak akses berubah.

## Berkas tambahan

- [notifikasi.sql](notifikasi.sql): notifikasi otomatis untuk admin dan warga.
- [fitur-tambahan.sql](fitur-tambahan.sql): permintaan angkut ulang dari warga dan laporan bulanan untuk admin.
- [penjadwal.sql](penjadwal.sql): membuat daftar angkut dan iuran setiap hari pukul 00.05 WIB. Tanpa ini, daftar angkut tidak pernah terisi.

## Yang belum termasuk

- Penyedia pembayaran.
- Penghapusan akun dan lama penyimpanan foto serta data warga.

## Keputusan yang masih terbuka

1. **Pengirim kode.** WhatsApp di Supabase hanya didukung lewat Twilio dan Twilio Verify. Pengirim lain perlu dihubungkan sendiri lewat Send SMS Hook.
