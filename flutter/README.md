# RecyTrack Mobile

Aplikasi Flutter untuk Warga dan Petugas. Semua datanya masih contoh: login, pembayaran, peta, dan pesan belum terhubung ke layanan mana pun.

## Menjalankan

```bash
flutter pub get
flutter run
```

Untuk masuk, isi nomor yang diawali `08` lalu 6 angka apa saja sebagai kode. Petugas masuk lewat tombol "Masuk sebagai petugas", lalu mengisi nomor dan kode dengan cara yang sama.

## Struktur

```text
lib/app/        Tema, rute, dan navigasi bawah
lib/core/       Format tanggal dan rupiah, validasi, akses state
lib/features/   Satu folder per layar, layar petugas ada di officer/
lib/services/   Sumber data
lib/shared/     Model, controller, dan widget bersama
assets/         Ilustrasi SVG
```

State dikelola `ResidentController` (`ChangeNotifier`), terpisah dari tampilan. Untuk menyambungkan API, buat implementasi baru dari `ResidentRepository`, lalu ganti `SampleResidentRepository` di `lib/main.dart`. Untuk Petugas polanya sama: `OfficerController` dan `OfficerRepository`.

## Dependency

- `flutter_svg`: ilustrasi truk dan tong sampah.
- `google_fonts`: Baloo 2 dan Plus Jakarta Sans. Font diunduh saat aplikasi pertama kali dibuka, jadi perlu internet.

## Pemeriksaan

```bash
flutter test
flutter analyze
```

`flutter analyze` pada Flutter 3.47.9 crash jika path folder proyek berisi karakter non-ASCII seperti `—`. Jalankan dari salinan di folder dengan nama biasa.

Build Android di path seperti itu juga ditolak secara bawaan, sehingga `android.overridePathCheck=true` dipasang di `android/gradle.properties`. Cara paling aman tetap mengganti nama folder proyek tanpa karakter khusus.
