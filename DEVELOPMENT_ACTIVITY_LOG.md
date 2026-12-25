# DEVELOPMENT ACTIVITY LOG

## 25 Desember 2026

### Project: RecyTrack
**Modul/Halaman:** Fondasi monorepo dan aplikasi Warga (Flutter)

**Ringkasan:** Menyiapkan repository dan membangun semua layar aplikasi Warga berdasarkan prototype, memakai data contoh.

#### Fixed
- [x] Memperbaiki baris total iuran yang terpotong saat ukuran huruf perangkat diperbesar
- [x] Memperbaiki gambar peta yang keluar ke belakang formulir pendaftaran
- [x] Mengatur build Android agar tidak ditolak karena karakter khusus pada nama folder proyek

#### Add
- [x] Menambahkan README utama, dokumentasi, dan `.gitignore`
- [x] Menambahkan halaman masuk dengan nomor WhatsApp dan kode
- [x] Menambahkan halaman daftar dan titik rumah
- [x] Menambahkan halaman beranda
- [x] Menambahkan halaman bayar iuran
- [x] Menambahkan halaman riwayat angkut
- [x] Menambahkan halaman pesan ke admin
- [x] Menambahkan halaman notifikasi
- [x] Menambahkan halaman profil dan pengingat
- [x] Menambahkan 19 tes untuk logika, alur, dan ukuran layar

#### UI Update
- [x] Menerapkan warna, font, dan ilustrasi truk serta tong sampah dari prototype
- [x] Menambahkan navigasi bawah dengan warna berbeda untuk tiap menu

#### Logic Update
- [x] Menghitung jadwal angkut berikutnya dan jatuh tempo iuran dari tanggal perangkat
- [x] Menambahkan validasi nomor, kode, nama, dan alamat
- [x] Membedakan pembayaran non-tunai yang langsung lunas dan tunai yang menunggu konfirmasi

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- Tidak ada perubahan pada bagian ini.

#### Integration Update
- [x] Menyiapkan `ResidentRepository` sebagai titik sambung API; saat ini masih memakai data contoh

**Commit terkait:**
- Menyiapkan struktur monorepo dan dokumentasi proyek
- Menambahkan aplikasi Warga di Flutter dengan data contoh
- Menambahkan tes aplikasi Warga dan catatan pengembangan

---
