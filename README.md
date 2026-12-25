# RecyTrack

Layanan angkut sampah rumah tangga. Warga mendaftarkan titik rumah dan membayar iuran mingguan, petugas melihat titik angkut di peta, dan admin mengelola jadwal, iuran, serta pesan.

## Status

| Bagian | Teknologi | Status |
|---|---|---|
| Aplikasi Warga | Flutter | Semua layar sudah ada, memakai data contoh |
| Aplikasi Petugas | Flutter | Semua layar sudah ada, memakai data contoh |
| Web Admin | Next.js | Semua halaman sudah ada, memakai data contoh |
| Backend dan database | Supabase | [Tabel dan hak akses](docs/database/README.md) sudah terpasang, aplikasi belum disambungkan |

## Struktur

```text
web/       Web Admin
flutter/   Aplikasi Warga dan Petugas
docs/      Dokumentasi
```

Ketiga aplikasi belum saling terhubung. Perubahan di satu aplikasi tidak muncul di aplikasi lain sampai ada backend.

## Menjalankan Web Admin

Butuh Node.js 22.18 atau lebih baru.

```bash
cd web
npm install
npm run dev
```

Buka `http://localhost:3000`. Panduan lebih lengkap ada di [web/README.md](web/README.md).

## Menjalankan aplikasi mobile

Butuh Flutter 3.47 atau lebih baru dan Android SDK.

```bash
cd flutter
flutter pub get
flutter run
```

Panduan lebih lengkap ada di [flutter/README.md](flutter/README.md). Riwayat pekerjaan ada di [DEVELOPMENT_ACTIVITY_LOG.md](DEVELOPMENT_ACTIVITY_LOG.md).
