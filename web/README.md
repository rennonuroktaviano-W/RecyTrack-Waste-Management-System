# RecyTrack Web Admin

Web Next.js untuk pengurus. Semua datanya masih contoh dan kembali ke awal saat halaman dimuat ulang.

Belum ada autentikasi: halaman masuk hanya tampilan dan semua halaman bisa dibuka langsung. Jangan dipasang di internet dengan data warga asli.

## Menjalankan

```bash
npm install
npm run dev
```

Buka `http://localhost:3000`. Halaman masuk ada di `/masuk`.

## Struktur

```text
src/app/         Rute, layout, dan metadata
src/components/  Komponen halaman dan komponen bersama
src/hooks/       Akses state admin
src/lib/         Aturan perubahan state dan tesnya
src/services/    Data contoh
src/types/       Tipe data
src/utils/       Format rupiah
```

Untuk menyambungkan API, ganti isi `src/services/sample-data.ts` dan pemakaiannya di `src/hooks/use-admin.tsx`. Variabel `NEXT_PUBLIC_API_URL` di `.env.example` disiapkan untuk itu dan belum dipakai.

## Pemeriksaan

```bash
npm run lint
npm run typecheck
npm test
npm run build
```
