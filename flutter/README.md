# RecyTrack Mobile

Aplikasi Flutter untuk Warga dan Petugas. Datanya dari Supabase.

## Menjalankan

1. Salin `config.example.json` menjadi `config.json`, lalu isi alamat dan publishable key dari Supabase.
2. Jalankan:

```bash
flutter pub get
flutter run --dart-define-from-file=config.json
```

Login memakai kode WhatsApp, jadi penyedia SMS harus aktif di Supabase. Untuk percobaan, isi nomor dan kode tetap di **Authentication > Sign In / Providers > Phone > Test phone numbers**. Setelah masuk, aplikasi membuka layar Warga atau Petugas sesuai peran akunnya.

## Struktur

```text
lib/app/        Tema, rute, dan navigasi bawah
lib/core/       Format tanggal dan rupiah, validasi, akses state
lib/features/   Satu folder per layar, layar petugas ada di officer/
lib/services/   Sumber data
lib/shared/     Model, controller, dan widget bersama
assets/         Ilustrasi SVG
```

State dikelola `ResidentController` dan `OfficerController` (`ChangeNotifier`), terpisah dari tampilan. Datanya diambil lewat repository di `lib/services/`; tes memakai tiruannya di `test/support/`. Data dimuat ulang setiap 20 detik dan saat aplikasi dibuka lagi.

## Dependency

- `flutter_svg`: ilustrasi truk dan tong sampah.
- `google_fonts`: Baloo 2 dan Plus Jakarta Sans. Font diunduh saat aplikasi pertama kali dibuka, jadi perlu internet.
- `supabase_flutter`: login dan data.
- `flutter_map` dan `latlong2`: peta OpenStreetMap.
- `geolocator`: lokasi warga saat mendaftar dan posisi petugas.
- `image_picker`: foto bukti dari kamera.
- `url_launcher`: petunjuk jalan di aplikasi peta.

## Pemeriksaan

```bash
flutter test
flutter analyze
```

`flutter analyze` pada Flutter 3.47.9 crash jika path folder proyek berisi karakter non-ASCII seperti `—`. Jalankan dari salinan di folder dengan nama biasa.

Build Android di path seperti itu juga ditolak secara bawaan, sehingga `android.overridePathCheck=true` dipasang di `android/gradle.properties`. Cara paling aman tetap mengganti nama folder proyek tanpa karakter khusus.
