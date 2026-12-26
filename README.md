# ORBIÉ Mobile

Aplikasi Flutter (Android-first) untuk meracik bag charm dalam 2D. Kebutuhan ada di `PRD.md`, desain di `DESIGN.md`.

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```

Teks UI ada di `lib/core/l10n/app_id.arb` dan `app_en.arb`. Jalankan `flutter gen-l10n` setelah mengubahnya.

## Mengganti data dummy dengan backend

Semua data dummy ada di `lib/data/mock/` dan disimpan di memori, jadi hilang saat aplikasi ditutup. Menyimpan desain tidak butuh akun: desain milik perangkat, paling banyak 5. Akun bersifat opsional; contohnya `nara@contoh.id` dengan kata sandi apa saja, minimal 8 karakter.

1. Buat implementasi kontrak di `lib/domain/repositories/`, misalnya di `lib/data/remote/`.
2. Ganti ketiga binding di `lib/core/di/repositories_provider.dart`.
3. Hapus `lib/data/mock/` dan `test/data/mock/`.
4. Sesuaikan `test/architecture_test.dart`, yang memeriksa bahwa hanya file DI yang mengimpor mock.

## Aset pihak ketiga

- Space Grotesk dan Inter: SIL Open Font License, lisensinya di `assets/fonts/`.
- Delapan ikon Phosphor di `orbie_icons.dart`: MIT.
