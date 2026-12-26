# ORBIÉ Mobile

Aplikasi Flutter (Android-first) untuk meracik bag charm dalam 2D. Kebutuhan ada di `PRD.md`, desain di `DESIGN.md`.

## Menjalankan aplikasi

Katalog dibaca dari backend `GET {API_BASE_URL}/api/v1/catalog/active`. Nilai bawaan `API_BASE_URL` adalah `http://10.0.2.2:8000` dengan batas waktu 10 detik. Tidak ada data katalog dummy sebagai cadangan: bila koneksi, timeout, HTTP 503, atau respons rusak terjadi, aplikasi menampilkan layar Blocked dengan tombol coba lagi.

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

Tes tidak membutuhkan server atau database. Salinan fixture endpoint ada di `test/fixtures/real-assets-v1_manifest.json`; lapisan HTTP diuji dengan klien palsu `package:http/testing.dart`.

Teks UI ada di `lib/core/l10n/app_id.arb` dan `app_en.arb`. Jalankan `flutter gen-l10n` setelah mengubahnya.

## Data akun dan desain

Katalog sudah terhubung ke backend. Akun dan penyimpanan desain masih memakai `lib/data/mock/` di memori, jadi hilang saat aplikasi ditutup dan tidak memakai cloud. Menyimpan desain tidak butuh akun: desain milik perangkat, paling banyak 5. Akun bersifat opsional; contohnya `nara@contoh.id` dengan kata sandi apa saja, minimal 8 karakter.

Binding ada di `lib/core/di/repositories_provider.dart`: `RemoteCatalogRepository` untuk katalog, `MockDesignRepository` untuk desain, dan `MockAccountRepository` untuk akun.

## Aset pihak ketiga

- Space Grotesk dan Inter: SIL Open Font License, lisensinya di `assets/fonts/`.
- Delapan ikon Phosphor di `orbie_icons.dart`: MIT.
