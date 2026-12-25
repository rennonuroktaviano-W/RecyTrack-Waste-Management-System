# RecyTrack

Layanan angkut sampah rumah tangga. Warga mendaftarkan titik rumah dan membayar iuran mingguan, petugas melihat titik angkut di peta, dan admin mengelola jadwal, iuran, serta pesan.

## Status

| Bagian | Teknologi | Status |
|---|---|---|
| Aplikasi Warga | Flutter | Semua layar sudah ada, memakai data contoh |
| Aplikasi Petugas | Flutter | Baru desain |
| Web Admin | Next.js | Baru desain |
| Backend dan database | Belum ditentukan | Belum dikerjakan |

## Struktur

```text
flutter/   Aplikasi mobile
docs/      Dokumentasi
```

Folder `web/` untuk Next.js ditambahkan saat Web Admin mulai dikerjakan.

## Menjalankan aplikasi mobile

Butuh Flutter 3.47 atau lebih baru dan Android SDK.

```bash
cd flutter
flutter pub get
flutter run
```

Panduan lebih lengkap ada di [flutter/README.md](flutter/README.md). Riwayat pekerjaan ada di [DEVELOPMENT_ACTIVITY_LOG.md](DEVELOPMENT_ACTIVITY_LOG.md).
