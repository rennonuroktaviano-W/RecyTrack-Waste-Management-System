# RecyTrack Web Admin

Web Next.js untuk pengurus, tersambung ke Supabase.

Login memakai email dan kata sandi. Hanya akun dengan peran `admin` yang bisa membuka datanya, dan aturan itu dijaga di database. Data disegarkan setiap 30 detik.

## Menjalankan

1. Salin `.env.example` menjadi `.env.local`, lalu isi alamat dan publishable key dari Supabase.
2. Jalankan:

```bash
npm install
npm run dev
```

Buka `http://localhost:3000`. Cara membuat akun admin ada di [panduan Supabase](../docs/database/panduan-project.md).

## Deploy

Web Admin online di https://recytrack-seven.vercel.app. Deploy dijalankan manual dari folder `web`:

```bash
vercel deploy --prod
```

Kedua nilai dari `.env.example` diisi di pengaturan project Vercel, bagian Production.

## Struktur

```text
src/app/         Rute, layout, dan metadata
src/components/  Komponen halaman dan komponen bersama
src/hooks/       Akses state admin
src/lib/         Pengolahan data dan tesnya
src/services/    Supabase: login, baca, dan ubah data
src/types/       Tipe data
src/utils/       Format rupiah dan tanggal
```

Peta memakai Leaflet dan OpenStreetMap, tanpa kunci API.

## Pemeriksaan

```bash
npm run lint
npm run typecheck
npm test
npm run build
```
