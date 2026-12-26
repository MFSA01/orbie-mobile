# ORBIÉ Mobile

Aplikasi Flutter (Android-first) untuk meracik bag charm dalam 2D. Kebutuhan ada di `PRD.md`, desain di `DESIGN.md`.

## Menjalankan aplikasi

Katalog dibaca dari backend `GET {API_BASE_URL}/api/v1/catalog/active`. Nilai bawaan `API_BASE_URL` adalah `http://10.0.2.2:8000` dengan batas waktu 10 detik. Bila koneksi gagal, timeout, status bukan 200, atau respons rusak, aplikasi memakai salinan cadangan `assets/catalog/catalog_snapshot.json` lewat parser yang sama. Salinan itu diambil dari respons server aktif dan memuat ID, warna, `fixtureVersion`, serta `catalogVersion` yang sama dengan server.

Selama server bermasalah, aplikasi tetap bisa dipakai dengan data cadangan dan menampilkan spanduk kecil berisi pemberitahuan bahwa data yang tampil adalah data contoh serta tombol **Coba lagi**. Layar Blocked hanya muncul bila server dan salinan cadangan sama-sama gagal dibaca.

```bash
flutter pub get
flutter run
```

Perintah di atas dipakai untuk emulator Android, dengan backend berjalan di mesin host port 8000.

Untuk HP Android lewat USB, arahkan port backend ke perangkat lalu jalankan aplikasi dengan URL loopback:

```bash
adb reverse tcp:8000 tcp:8000
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Izin `INTERNET` ada di manifest utama. Cleartext HTTP hanya diaktifkan pada manifest debug, jadi build release tidak mengizinkan HTTP lokal.

## Memeriksa kode dan tes

```bash
flutter analyze
flutter test
```

Tes tidak membutuhkan server atau database. Salinan fixture endpoint ada di `test/fixtures/real-assets-v1_manifest.json`; salinan cadangan aplikasi diuji lewat `RemoteCatalogRepository` dan klien palsu `package:http/testing.dart`. Tes widget mencakup spanduk saat memakai cadangan, pemulihan lewat **Coba lagi** dan lifecycle `resumed`, guard `/up` untuk Masuk/Daftar/profil/hapus akun, serta aksi lokal yang tetap jalan offline.

Teks UI ada di `lib/core/l10n/app_id.arb` dan `app_en.arb`. Jalankan `flutter gen-l10n` setelah mengubahnya.

## Ketika server bermasalah

Aplikasi menyimpan satu status server global (`online` atau `bermasalah`). Saat aplikasi dibuka kembali (`resumed`), katalog dicoba dimuat ulang; bila server sudah pulih, katalog asli dipakai dan spanduk hilang tanpa melepas racikan aktif, riwayat undo, tab, pilihan, maupun slot tertaut.

Sebelum Masuk, Daftar, menyimpan perubahan Profil, atau menghapus akun, aplikasi selalu mengecek segar `GET {API_BASE_URL}/up` dengan batas waktu 5 detik lewat guard bersama di `lib/presentation/state/server_guard.dart`. Bila server bermasalah, aksi ditolak dengan notifikasi **"Server sedang ada masalah. Coba lagi nanti."** dan isian formulir tidak dikosongkan. Guard yang sama disiapkan untuk penyimpanan cloud berikutnya.

Keluar akun, meracik, melihat katalog, serta menyimpan, membuka, mengganti nama, dan menghapus desain tetap berjalan secara lokal tanpa server.

## Data akun dan desain

Katalog sudah terhubung ke backend. Akun dan penyimpanan desain masih memakai `lib/data/mock/` di memori, jadi hilang saat aplikasi ditutup dan tidak memakai cloud. Menyimpan desain tidak butuh akun: desain milik perangkat, paling banyak 5. Akun bersifat opsional; contohnya `nara@contoh.id` dengan kata sandi apa saja, minimal 8 karakter.

Binding ada di `lib/core/di/repositories_provider.dart`: `RemoteCatalogRepository` untuk katalog, `MockDesignRepository` untuk desain, dan `MockAccountRepository` untuk akun.

## Aset pihak ketiga

- Space Grotesk dan Inter: SIL Open Font License, lisensinya di `assets/fonts/`.
- Delapan ikon Phosphor di `orbie_icons.dart`: MIT.
