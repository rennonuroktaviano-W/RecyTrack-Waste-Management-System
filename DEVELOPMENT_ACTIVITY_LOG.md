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

### Project: RecyTrack
**Modul/Halaman:** Aplikasi Petugas (Flutter)

**Ringkasan:** Membangun semua layar Petugas dengan data contoh.

#### Fixed
- [x] Memperbaiki panel rute yang terpotong di layar HP kecil

#### Add
- [x] Menambahkan halaman masuk petugas
- [x] Menambahkan peta rute dan daftar 12 rumah
- [x] Menambahkan langkah foto bukti contoh dan lapor masalah
- [x] Menambahkan halaman notifikasi dan profil petugas
- [x] Menambahkan 6 tes Petugas, total 25 tes Flutter

#### UI Update
- [x] Menerapkan tampilan petugas dari prototype
- [x] Menambahkan tombol masuk petugas di halaman masuk Warga

#### Logic Update
- [x] Memilih rumah berikutnya otomatis setelah rumah ditangani
- [x] Mengizinkan rumah bermasalah diangkut ulang

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- Tidak ada perubahan pada bagian ini.

#### Integration Update
- [x] Menyiapkan `OfficerRepository` sebagai titik sambung API

**Commit terkait:**
- Menambahkan aplikasi Petugas di Flutter dengan data contoh

---

### Project: RecyTrack
**Modul/Halaman:** Web Admin (Next.js)

**Ringkasan:** Membangun semua halaman admin dengan data contoh.

#### Fixed
- [x] Memperbaiki halaman yang melebar ke samping di layar HP
- [x] Memperbaiki label petugas yang menutupi titik rumah di layar HP

#### Add
- [x] Menambahkan halaman masuk, tanpa autentikasi
- [x] Menambahkan halaman ringkasan, warga, jadwal, iuran, pesan, notifikasi, dan profil
- [x] Menambahkan 6 tes logika admin

#### UI Update
- [x] Menerapkan tampilan admin dari prototype untuk layar komputer dan HP

#### Logic Update
- [x] Menambahkan verifikasi warga, ubah jadwal, pengingat iuran, konfirmasi tunai, dan balas pesan

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- Tidak ada perubahan pada bagian ini.

#### Integration Update
- [x] Menyiapkan `.env.example` untuk alamat API; belum dipakai

**Commit terkait:**
- Menambahkan Web Admin di Next.js dengan data contoh

---

### Project: RecyTrack
**Modul/Halaman:** Rancangan database Supabase

**Ringkasan:** Merancang tabel dan hak akses. Belum ada project Supabase dan aplikasi belum disambungkan.

#### Fixed
- Tidak ada perubahan pada bagian ini.

#### Add
- [x] Menambahkan dokumen rancangan database dan hak akses

#### UI Update
- Tidak ada perubahan pada bagian ini.

#### Logic Update
- Tidak ada perubahan pada bagian ini.

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- [x] Merancang 10 tabel, aturan data, dan penyimpanan foto bukti dalam berkas SQL
- [x] Merancang hak akses warga, petugas, dan admin
- [x] Menguji 99 pengecekan hak akses di PostgreSQL sementara; belum diuji di Supabase

#### Integration Update
- Tidak ada perubahan pada bagian ini.

**Commit terkait:**
- Menambahkan rancangan database dan hak akses Supabase

---

### Project: RecyTrack
**Modul/Halaman:** Halaman masuk petugas (Flutter)

**Ringkasan:** Mengganti ID dan PIN petugas dengan nomor HP dan kode, sama seperti warga. Kode masih contoh dan belum dikirim.

#### Fixed
- Tidak ada perubahan pada bagian ini.

#### Add
- Tidak ada perubahan pada bagian ini.

#### UI Update
- [x] Mengubah halaman masuk petugas menjadi nomor HP dan kode

#### Logic Update
- [x] Menyatukan formulir masuk warga dan petugas

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- Tidak ada perubahan pada bagian ini.

#### Integration Update
- Tidak ada perubahan pada bagian ini.

**Commit terkait:**
- Mengubah halaman masuk petugas menjadi nomor HP dan kode

---

### Project: RecyTrack
**Modul/Halaman:** Panduan project Supabase

**Ringkasan:** Menetapkan lingkup admin untuk semua RT dan menulis panduan pemasangan. Project Supabase belum dibuat.

#### Fixed
- Tidak ada perubahan pada bagian ini.

#### Add
- [x] Menambahkan panduan membuat project Supabase

#### UI Update
- Tidak ada perubahan pada bagian ini.

#### Logic Update
- Tidak ada perubahan pada bagian ini.

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- [x] Menetapkan bahwa admin melihat semua wilayah; rancangan hak akses tidak berubah

#### Integration Update
- Tidak ada perubahan pada bagian ini.

**Commit terkait:**
- Menambahkan panduan membuat project Supabase

---

### Project: RecyTrack
**Modul/Halaman:** Pemasangan database Supabase

**Ringkasan:** Memasang tabel dan hak akses di project Supabase `recytrack`. Aplikasi belum disambungkan.

#### Fixed
- Tidak ada perubahan pada bagian ini.

#### Add
- [x] Menambahkan skrip uji hak akses yang membatalkan data ujinya sendiri

#### UI Update
- Tidak ada perubahan pada bagian ini.

#### Logic Update
- Tidak ada perubahan pada bagian ini.

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- [x] Memasang 10 tabel dengan perlindungan per baris dan bucket privat untuk foto bukti
- [x] Menguji 38 pengecekan hak akses di Supabase, semuanya lolos

#### Integration Update
- Tidak ada perubahan pada bagian ini.

**Commit terkait:**
- Menambahkan skrip uji hak akses database
- Mencatat pemasangan database di Supabase

---

### Project: RecyTrack
**Modul/Halaman:** Web Admin tersambung ke Supabase

**Ringkasan:** Mengganti data contoh Web Admin dengan login dan data dari Supabase. Diuji dengan tiruan Supabase lokal; belum diuji dengan akun admin asli.

#### Fixed
- [x] Memperbaiki halaman masuk yang macet dan menyimpan isian setelah keluar

#### Add
- [x] Menambahkan login admin dengan email dan kata sandi
- [x] Menambahkan formulir wilayah dan pilihan petugas
- [x] Menambahkan peta OpenStreetMap dengan titik rumah

#### UI Update
- [x] Menampilkan iuran delapan minggu terakhir beserta jumlahnya
- [x] Menambahkan tampilan saat data kosong, sedang dimuat, dan gagal dimuat

#### Logic Update
- [x] Menolak akun yang bukan admin dan pengunjung tanpa login

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- [x] Menulis dan menguji notifikasi otomatis di database sementara
- [x] Menulis penjadwal harian; belum dipasang

#### Integration Update
- [x] Menyambungkan warga, jadwal, iuran, pesan, notifikasi, dan profil ke Supabase

**Commit terkait:**
- Menyambungkan Web Admin ke Supabase

---

### Project: RecyTrack
**Modul/Halaman:** Aplikasi Warga tersambung ke Supabase

**Ringkasan:** Mengganti data contoh Warga dengan login kode WhatsApp dan data Supabase. Diuji dengan tiruan Supabase lokal di browser; belum diuji di HP atau dengan kode WhatsApp asli.

#### Fixed
- Tidak ada perubahan pada bagian ini.

#### Add
- [x] Menambahkan peta OpenStreetMap dan tombol lokasi saat mendaftarkan rumah
- [x] Menambahkan layar pembuka yang memilih tampilan sesuai peran akun

#### UI Update
- [x] Menyembunyikan QRIS dan transfer sampai ada penyedia pembayaran
- [x] Menampilkan keterangan saat rumah belum diverifikasi atau belum ada jadwal

#### Logic Update
- [x] Menghitung tagihan terlama lebih dulu
- [x] Mempertahankan isi pesan jika gagal terkirim
- [x] Memuat ulang data setiap 20 detik

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- Tidak ada perubahan pada bagian ini.

#### Integration Update
- [x] Menyambungkan login, rumah, jadwal, iuran, riwayat, pesan, dan notifikasi Warga

**Commit terkait:**
- Menyambungkan aplikasi Warga ke Supabase

---

### Project: RecyTrack
**Modul/Halaman:** Aplikasi Petugas tersambung ke Supabase

**Ringkasan:** Mengganti data contoh Petugas dengan rute dan foto bukti dari Supabase. Diuji dengan tiruan Supabase lokal; kamera dan lokasi belum diuji di HP asli.

#### Fixed
- Tidak ada perubahan pada bagian ini.

#### Add
- [x] Menambahkan kamera untuk foto bukti
- [x] Menambahkan petunjuk jalan ke aplikasi peta
- [x] Menambahkan tombol posisi petugas di peta

#### UI Update
- [x] Mengganti peta gambar dengan OpenStreetMap
- [x] Menampilkan keterangan saat tidak ada rute
- [x] Menghapus pengaturan suara dan getar yang belum berfungsi

#### Logic Update
- [x] Mengurutkan rute menurut urutan admin lalu nomor rumah
- [x] Tetap di rumah yang sama jika pengiriman gagal

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- Tidak ada perubahan pada bagian ini.

#### Integration Update
- [x] Menyambungkan rute, laporan masalah, foto bukti, dan profil petugas

**Commit terkait:**
- Menyambungkan aplikasi Petugas ke Supabase

---

### Project: RecyTrack
**Modul/Halaman:** Laporan bulanan, angkut ulang, dan pemeriksaan otomatis

**Ringkasan:** Menambah fitur yang menutup celah antar aplikasi. Diuji dengan tiruan Supabase lokal; SQL fitur tambahan belum dipasang di Supabase saat commit ini dibuat.

#### Fixed
- [x] Memperbaiki peta petugas yang kosong saat pertama dibuka (ikut di commit aplikasi Petugas)
- [x] Memperbaiki build Android yang gagal di Windows (ikut di commit aplikasi Petugas)

#### Add
- [x] Menambahkan halaman laporan bulanan dengan unduhan untuk Excel
- [x] Menambahkan tombol sudah bisa diangkut untuk warga
- [x] Menambahkan formulir ubah wilayah
- [x] Menambahkan pemeriksaan otomatis di GitHub

#### UI Update
- [x] Menampilkan alasan sampah belum terangkut di beranda warga

#### Logic Update
- [x] Memuat data admin per halaman agar tidak terpotong saat warga banyak

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- [x] Menambahkan rancangan fungsi request_repickup dan monthly_report

#### Integration Update
- [x] Menghubungkan permintaan warga ke notifikasi petugas

**Commit terkait:**
- Menambahkan laporan bulanan dan permintaan angkut ulang

---

### Project: RecyTrack
**Modul/Halaman:** Pemasangan fitur tambahan di Supabase

**Ringkasan:** Memasang fungsi angkut ulang dan laporan bulanan di project Supabase, lalu memeriksa hak aksesnya. Penjadwal harian belum dipasang.

#### Fixed
- Tidak ada perubahan pada bagian ini.

#### Add
- Tidak ada perubahan pada bagian ini.

#### UI Update
- Tidak ada perubahan pada bagian ini.

#### Logic Update
- Tidak ada perubahan pada bagian ini.

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- [x] Memasang fitur-tambahan.sql di Supabase
- [x] Memastikan pengunjung tanpa login tidak bisa menjalankan kedua fungsi

#### Integration Update
- [x] Menguji Warga, Petugas, dan Web Admin bersama dengan tiruan Supabase lokal
- [x] Memastikan pemeriksaan otomatis di GitHub lolos untuk web dan Flutter

**Commit terkait:**
- Mencatat pemasangan fitur tambahan di Supabase

---

### Project: RecyTrack
**Modul/Halaman:** Deploy Web Admin

**Ringkasan:** Web Admin sudah online di Vercel dan tersambung ke Supabase. Login dengan akun asli belum diuji.

#### Fixed
- [x] Memperbaiki halaman 404 di Vercel dengan menetapkan Next.js sebagai framework

#### Add
- [x] Menambahkan vercel.json dan panduan deploy

#### UI Update
- Tidak ada perubahan pada bagian ini.

#### Logic Update
- Tidak ada perubahan pada bagian ini.

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- Tidak ada perubahan pada bagian ini.

#### Integration Update
- [x] Memasang Web Admin di Vercel dengan alamat dan publishable key Supabase
- [x] Memeriksa semua halaman, pengalihan ke login, dan penolakan data tanpa login

**Commit terkait:**
- Menyiapkan deploy Web Admin di Vercel

---

### Project: RecyTrack
**Modul/Halaman:** Animasi Web Admin

**Ringkasan:** Menambahkan animasi di semua halaman Web Admin.

#### Fixed
- Tidak ada perubahan pada bagian ini.

#### Add
- Tidak ada perubahan pada bagian ini.

#### UI Update
- [x] Isi halaman, baris tabel, notifikasi, dan pesan muncul berurutan
- [x] Truk melaju masuk, sorotan menu meluncur, dan titik peta muncul satu per satu
- [x] Tombol, sakelar, dan hari jadwal bergerak saat dipakai
- [x] Angka laporan dan ringkasan bergerak ke nilainya
- [x] Garis proses tampil saat menyimpan, dan pesan salah masuk bergetar

#### Logic Update
- [x] Animasi tidak berulang saat data disegarkan dan mati jika pengguna memilih kurangi gerakan

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- Tidak ada perubahan pada bagian ini.

#### Integration Update
- Tidak ada perubahan pada bagian ini.

**Commit terkait:**
- Menambahkan animasi di Web Admin

---

### Project: RecyTrack
**Modul/Halaman:** Animasi aplikasi Warga dan Petugas

**Ringkasan:** Menambahkan animasi di semua layar aplikasi mobile. Belum dicoba di HP.

#### Fixed
- Tidak ada perubahan pada bagian ini.

#### Add
- [x] Menambahkan komponen animasi bersama di shared/widgets/motion.dart

#### UI Update
- [x] Isi setiap layar muncul berurutan dan perpindahan tab lebih halus
- [x] Truk melaju masuk dan pin rumah jatuh ke peta
- [x] Titik rute, garis kemajuan, dan panel rumah bergerak saat status berubah
- [x] Balon pesan baru, pilihan iuran, dan jumlah bayar ikut bergerak

#### Logic Update
- [x] Animasi mati jika pengguna memilih kurangi gerakan

#### Backend Update
- Tidak ada perubahan pada bagian ini.

#### Database Update
- Tidak ada perubahan pada bagian ini.

#### Integration Update
- Tidak ada perubahan pada bagian ini.

**Commit terkait:**
- Menambahkan animasi di aplikasi Warga dan Petugas

---
