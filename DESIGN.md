# ORBIÉ Mobile: Panduan Desain

Acuan desain untuk aplikasi Flutter `orbie-mobile`.

## 1. Sumber dan prinsip

- Framer: <https://framer.com/projects/3d-Charms-UI-UX-Mobile--xPUWbyCkUMIYSUV2qKxa-2hIJ4>
- Gaya: Y2K imut. Latar kisi pastel, bintang empat sudut, orbit tipis, kartu bersudut potong atau lipat, dan kartu malam.
- Halaman desain **Gaya desain** berisi papan warna dan font. Halaman **Layar mobile** berisi semua layar.
- Lebar acuan 390 px (1 px di desain = 1 dp di Flutter). Isi halaman maksimal 480.
- Hanya tema terang.
- Komponen digambar sebagai ilustrasi 2D. Hiasan memakai gradient, `CustomPainter`, dan SVG, tanpa 3D dan tanpa `BackdropFilter`.
- Pink untuk aksi utama, biru untuk keadaan terpilih dan fokus, selebihnya netral.

## 2. Warna

### 2.1 Gaya warna di Framer

| Nama | Hex | Flutter | Kegunaan |
|---|---|---|---|
| bubblegum-pink | `#FF72B6` | `Color(0xFFFF72B6)` | Tombol utama dan tombol Racik |
| soft-pink | `#FFE4F1` | `Color(0xFFFFE4F1)` | Ujung gradient pastel |
| electric-blue | `#5263FF` | `Color(0xFF5263FF)` | Tanda terpilih, fokus, tombol biru |
| electric-blue-deep | `#4553E6` | `Color(0xFF4553E6)` | Tombol teks, biru saat ditekan |
| deep-ink | `#25243A` | `Color(0xFF25243A)` | Judul, teks utama, dasar kartu malam |
| ink-muted | `#5A5872` | `Color(0xFF5A5872)` | Teks pendamping |
| frost-white | `#F6F7FC` | `Color(0xFFF6F7FC)` | Latar halaman, alas gambar |
| paper-white | `#FFFFFF` | `Color(0xFFFFFFFF)` | Kartu, navigasi, input |
| mist | `#F4F6FC` | `Color(0xFFF4F6FC)` | Latar alternatif, kartu saat ditekan |
| card-line | `#D7DDEB` | `Color(0xFFD7DDEB)` | Garis kartu dan navigasi |
| chrome-silver | `#B8C3D5` | `Color(0xFFB8C3D5)` | Garis tombol dan chip |
| status-success | `#E4F7EF` | `Color(0xFFE4F7EF)` | Latar pesan berhasil |
| status-warning | `#FFF0CC` | `Color(0xFFFFF0CC)` | Latar peringatan |
| status-error | `#FFE1E6` | `Color(0xFFFFE1E6)` | Latar pesan gagal |
| status-error-text | `#8E3349` | `Color(0xFF8E3349)` | Teks pesan gagal |
| lilac | `#BDA9FF` | `Color(0xFFBDA9FF)` | Bintang, cahaya latar, gradient |
| ice-cyan | `#83E7F2` | `Color(0xFF83E7F2)` | Bintang, cahaya latar, label di kartu malam |
| night-panel | `#302F4D` | `Color(0xFF302F4D)` | Panel gelap |
| footer-bottom | `#141324` | `Color(0xFF141324)` | Latar paling gelap |

### 2.2 Warna keadaan (hanya ada di kode komponen)

| Hex | Kegunaan |
|---|---|
| `#FFF3F9` | Latar kartu terpilih dan FAQ terbuka |
| `#FF9CCB` | Garis FAQ terbuka, ujung gradient malam |
| `#F3DDA6` | Garis kartu peringatan |
| `#D5D3EA` | Teks pendamping di kartu malam |
| `#FFD6E8`, `#DDD2FF`, `#C9F3F8` | Ubin ikon menu, bergiliran |
| `#EEF1FF` | Tombol bergaris saat ditekan |
| `#E9ECF8` | Tombol ikon saat ditekan |
| `#7A87A1` | Garis input |
| `#6E6C86` | Placeholder input |
| `#FFF7F8` | Latar input yang salah |
| `#1C6B4B` | Teks syarat yang sudah terpenuhi |

### 2.3 Gradient

Semua ada di `OrbieGradients` (`lib/core/theme/orbie_gradients.dart`). Sudut mengikuti CSS lewat `CssAngle`.

| Nama | Nilai | Kegunaan |
|---|---|---|
| `title` | 95°, `#25243A` 8%, `#5263FF` 52%, `#9C76FF` 78%, `#F25AA6` | Judul halaman dan bagian |
| `nightTitle` | 95°, `#FFFFFF` 10%, `#83E7F2` 45%, `#BDA9FF` 75%, `#FF9CCB` | Judul di kartu malam |
| `nightDigit` | 180°, putih, cyan 40%, lilac 70%, `#FF9CCB` | Angka 404 |
| `pink` | 180°, `#FFA3D0`, `#FF7FBE` 46%, `#FF69B2` | Tombol utama |
| `blue` | 180°, `#6577FF`, `#4A5BFF` 60%, `#4553E6` | Tombol biru |
| `outline` | 180°, `#FFFFFF`, `#EEF1FB` | Tombol garis |
| `track`, `badge` | `#FFE4F1`, `#E7D9FF` 52%, `#D8F3F8` | Jalur tab, kotak total, lencana |
| `chipActive` | 180°, `#6577FF`, `#4553E6` | Chip filter aktif |
| `switchOn` | `#5263FF`, `#8B6BFF` | Sakelar aktif |
| `productArt` | 155°, `#FFE0EF`, `#F1EAFF` 52%, `#D6F4FA` | Alas gambar produk |
| `componentArt` | `#FFE4F1`, `#F6F7FC`, `#E4DBFF` | Alas gambar di Racik |
| `meter` | `#FF8AC6`, `#BDA9FF` | Bar slot Koleksi |
| `nightFrame` | 135°, `#83E7F2`, `#D4DEEE`, `#BDA9FF`, `#FF72B6` | Bingkai kartu malam |
| `chromeFrame` | 135°, tujuh henti perak | Bingkai ajakan Beranda |
| `folders` | lilac, cyan, pink | Lembar belakang folder, bergiliran |

### 2.4 Warna produk

Ini warna barang, bukan warna antarmuka. Jangan dipakai untuk tombol atau teks.

| Produk | Pilihan warna |
|---|---|
| Base Ring Bintang | hitam `#1E1F24`, putih `#F4F5F7`, merah `#D92B3A`, pink `#F48FB1`, kuning `#F7C948` |
| Base Ring Kait Bulat | lima warna di atas, hijau `#34A853`, emas `#D4AF37` |
| Base Carabiner Hati | tujuh warna di atas, ungu `#8E63CE`, birel `#1E56F0`, coklat `#7B4B2A` |
| Ring Sambung 8 mm (tidak bisa dipilih di katalog) | abu-abu `#7C828D`, emas `#D4AF37`, merah `#D92B3A`, biru `#2B7DE9`, pink `#F48FB1`, hijau `#34A853`, oren `#F27D26`, putih `#F4F5F7` |
| Rantai Besi 50 mm dan 70 mm | silver `#D8DDE6`, gold `#D4AF37`, rose-gold `#D99B8C` |
| Rantai Oval Plastik | hitam `#22242A`, putih `#F5F6FA`, merah `#E03140`, pink `#FF8EC7`, kuning `#FFD24C` |
| Ketiga charm | silver `#DCE1EA` |

## 3. Kontras

Teks biasa minimal 4,5:1. Garis atau ikon penanda minimal 3:1.

| Teks | Latar | Rasio | Boleh untuk teks |
|---|---|---|---|
| deep-ink | frost-white | 14,10:1 | Ya |
| ink-muted | frost-white | 6,39:1 | Ya |
| deep-ink | bubblegum-pink | 5,99:1 | Ya |
| status-error-text | status-error | 6,31:1 | Ya |
| putih | electric-blue | 4,58:1 | Ya |
| electric-blue-deep | pastel pink halaman | 4,56:1 | Ya |
| electric-blue | pastel pink halaman | 3,61:1 | **Tidak** |
| ink-muted | pastel pink halaman | 5,12:1 | Ya |
| deep-ink | ujung bawah tombol pink | 5,29:1 | Ya |
| ice-cyan | bagian paling terang kartu malam | 5,32:1 | Ya |
| putih | bubblegum-pink | 2,52:1 | **Tidak** |

- Harga electric-blue hanya di atas putih. Di atas pastel (Detail, kotak total) pakai electric-blue-deep.

- Tombol pink selalu memakai teks deep-ink.
- bubblegum-pink, chrome-silver, dan card-line tidak cukup gelap untuk menjadi satu-satunya penanda keadaan di latar putih. Tambahkan bentuk, ikon, atau garis biru.

## 4. Font

| Keluarga | Ketebalan | Dipakai untuk |
|---|---|---|
| Space Grotesk | 600, 700 | Judul, nama produk, harga |
| Inter | 400, 500, 600 | Isi, label, tombol, navigasi |

### 4.1 Gaya teks

| Gaya | Font | Ukuran / tinggi baris | Spasi huruf | Warna | Slot `TextTheme` |
|---|---|---|---|---|---|
| Judul Layar | Space Grotesk 700 | 32 / 38 | -0,02 em | gradient `title` | `orbiePageTitle` |
| Judul Panel Akun | Space Grotesk 700 | 30 / 36 | -0,02 em | gradient `title` | `orbiePanelTitle` |
| Judul Kartu Besar | Space Grotesk 700 | 22 / 28 | 0 | deep-ink | `orbieCardTitle` |
| Harga di Kartu | Inter 600 | 14 / 21 | 0 | electric-blue | `orbiePrice` |
| ORBIÉ PASS | Space Grotesk 700 | 12 / 18 | 0,14 em | ice-cyan | `orbiePassLabel` |
| Hero | Space Grotesk 700 | 36 / 38 | -0,02 em = -0,72 | deep-ink | `displaySmall` |
| Judul Halaman | Space Grotesk 700 | 28 / 34 | -0,02 em = -0,56 | deep-ink | `headlineMedium` |
| Judul Bagian | Space Grotesk 700 | 24 / 30 | -0,01 em = -0,24 | deep-ink | `headlineSmall` |
| Harga | Space Grotesk 700 | 18 / 24 | 0 | deep-ink | `titleLarge` |
| Judul Kartu | Space Grotesk 700 | 17 / 23 | -0,01 em = -0,17 | deep-ink | `titleMedium` |
| Judul Kecil | Space Grotesk 600 | 15 / 21 | 0 | deep-ink | `titleSmall` |
| Isi | Inter 400 | 15 / 24 | 0 | ink-muted | `bodyLarge` |
| Isi Kecil | Inter 400 | 14 / 21 | 0 | ink-muted | `bodyMedium` |
| Label Tombol | Inter 600 | 15 / 20 | 0 | deep-ink | `labelLarge` |
| Label | Inter 600 | 14 / 20 | 0 | deep-ink | `labelMedium` |
| Keterangan | Inter 500 | 12 / 18 | 0 | ink-muted | `bodySmall` |
| Label Navigasi | Inter 500 | 12 / 16 | 0 | deep-ink | `labelSmall` |

Konversi ke Flutter: `height` = tinggi baris ÷ ukuran (contoh `38 / 36`), dan `letterSpacing` dalam px = nilai em × ukuran. Angka harga memakai `FontFeature.tabularFigures()`. Input memakai ukuran 16 supaya nyaman dibaca saat mengetik.

## 5. Jarak, bentuk, dan bayangan

**Jarak** yang dipakai: 2, 4, 6, 8, 10, 12, 16, 20, 24, 40.

- Tepi kiri dan kanan halaman: 20
- Antarbagian di Beranda: 40
- Judul bagian ke isinya: 16
- Antarkartu: 12
- Antarpertanyaan FAQ: 8

**Radius**

| Nilai | Dipakai untuk |
|---|---|
| 12 | Alas gambar di dalam kartu |
| 16 | Input, pesan singkat, kartu komponen, kotak total |
| 20 | Kartu |
| 24 | Panggung dan kartu malam |
| 28 | Sudut atas lembar bawah |
| Penuh | Tombol, chip, tab, lingkaran Racik |

**Garis** 1 px. Kartu memakai card-line, tombol dan chip memakai chrome-silver. Tombol Racik bergaris putih 4 px.

**Bayangan** ada di `OrbieShadows`, bernada biru untuk panggung, kartu, dan panel; pink untuk tombol utama; ink untuk kartu malam dan stiker. Angkanya angka blur CSS yang diubah ke sigma Flutter. Kilap di dalam tombol digambar `GlossPainter` karena `BoxShadow` tidak punya inset. Pesan singkat: `0 0 0 1px rgba(37,36,58,.08)` dan `0 8px 24px rgba(37,36,58,.14)`.

**Area sentuh** minimal 44 × 44. Tombol 52, lingkaran Racik 56.

## 6. Komponen

| Komponen | Spesifikasi |
|---|---|
| Tombol | Tinggi 52, pil, padding datar 20 sampai 24, gaya Label Tombol. Varian **Pink** (gradient, teks deep-ink, bintang putih di kanan), **Biru** (teks putih), **Garis**, **Bahaya** (latar status-error), **Teks** (electric-blue-deep, cyan di kartu malam). Saat ditekan mengecil ke 0,98. |
| Header | Tinggi 60, transparan di atas latar halaman, padding datar 20. Logo ORBIÉ 92 × 32 dan dua bintang di kanan. Varian kembali: panah 24, nama tujuan, dan logo di kanan. Di Racik: tombol bulat putih 44 bergaris chrome-silver dan berbayang. |
| Navigasi bawah | Isi 64 ditambah safe area, garis atas 2 px pink ke lilac ke cyan. Menu aktif berlatar pil gradient 56 × 32. Racik selalu lingkaran pink 56 bergaris putih 4, menonjol ke atas, dengan bintang kecil. |
| Kartu produk | Kartu sudut lipat kanan atas, padding 8 (bawah 12). Alas `productArt` tinggi 132 radius 12, gambar 104. Nama bergaya Judul Kecil, harga `orbiePrice`. Katalog dua kolom berjarak 12, lebar 156 di Beranda. |
| Chip filter | Tinggi 44, pil, padding datar 14. Normal: gradient putih, garis chrome-silver. Aktif: `chipActive`, teks putih, ikon centang 16, berbayang biru. |
| Item FAQ | Kartu sudut potong, baris pertanyaan minimal 56, panah dalam lingkaran 32. Terbuka: latar `#FFF3F9`, garis `#FF9CCB`, lingkaran pink. |
| Input | Tinggi 52, radius 16, garis `#7A87A1`, padding datar 16. Fokus: garis electric-blue 2 px. Salah: garis status-error-text, latar `#FFF7F8`, dan pesan dengan ikon. Label di atas input. |
| Tab | Jalur pil `track` dengan padding 3. Tiap tab minimal 44. Tab aktif putih bergaris electric-blue 1,5 px dan berbayang. |
| Lembar bawah | Radius atas 28, padding 20 ditambah safe area, tinggi maksimal 88%, cahaya pink dan cyan di bagian atas, latar gelap `rgba(37,36,58,.48)`. Judul 20 / 26 didahului bintang pink, dengan tombol tutup. |
| Pesan singkat | Di atas navigasi bawah, minimal 52, radius 16, latar status-success atau status-error, ikon 20, tombol tutup. |
| Latar halaman | `Backdrop.page`: frost-white, cahaya pink, cyan, dan lilac, kisi 24. Diam di belakang isi yang digulir. `Backdrop.composer` untuk Racik. |
| Panggung | `StagePanel`: alas gambar dengan kisi, tiga cahaya, bingkai putih 3, garis card-line, dan taburan bintang (`StarPatterns`). |
| Kartu malam | `NightPanel`: deep-ink dengan cahaya pink, cyan, biru, kisi tipis, bintang, bingkai `nightFrame`. Dipakai untuk Ring Sambung, ORBIÉ PASS, ajakan Beranda, dan 404. |
| Kartu berbentuk | `ShapedCard`: sudut kanan bawah terpotong (`cut`) atau kanan atas terlipat (`fold`). |
| Teks bergradasi, lencana | `GradientText` dan `OrbieBadge` (tinggi 28, pil pastel, bintang pink). |
| Pita berjalan | `MarqueeRibbon`: satu putaran teks 12 detik. Pembaca layar mendapat satu label. |
| Kartu komponen | Lebar 112, radius 16, alas `componentArt`. Terpilih: garis pink 2 dan latar `#FFF3F9`. Tanda 24: centang biru untuk yang terpasang, tambah pink bercincin putih untuk charm. |
| Kartu folder | Tab putih "Slot n", lembar belakang bergiliran, panggung 150, harga biru. "Racik baru": garis putus-putus, putih 55%, tombol plus 44. |
| Meter slot | Lima bar tinggi 10, jarak 6. |
| Baris menu | Dalam kartu sudut potong, ikon di ubin 36 radius 12. |
| Ikon | Garis 24 × 24, tebal 1,8, ujung bulat. |

## 7. Layar, gerak, dan teks

**Layar:** Beranda, Katalog, Detail produk, Racik, Koleksi, Profil, Masuk, Daftar, 404.

**Gerak**

| Gerak | Durasi |
|---|---|
| Perubahan warna dan tekan tombol | 150 ms |
| Latar gelap muncul | 160 ms |
| Lembar dan pesan naik | 220 ms, `Cubic(0.2, 0.8, 0.2, 1)` |
| Bintang hero berkelip | Terus-menerus, halus |
| Pita Beranda | Terus-menerus, 12 detik per putaran teks |
| Rangkaian berayun setelah diubah | 900 ms, ease-in-out |

Gerak terus-menerus lewat `MotionClock`, dibungkus `RepaintBoundary`. Semua gerak dimatikan bila `MediaQuery.of(context).disableAnimations` bernilai benar atau pengguna menyalakan "Kurangi animasi" di Profil.

**Teks**

- Bahasa awal Indonesia, ada pilihan English.
- Harga selalu disebut **harga simulasi**. Aplikasi tidak menerima pesanan.
- Gambar adalah ilustrasi. Jangan mengklaim ketepatan ukuran, kekuatan, daya angkut, atau kelayakan rakit.
- Akun opsional dan hanya simulasi di perangkat. Desain milik perangkat, paling banyak 5, dan tetap ada setelah keluar atau hapus akun.

## 8. Penerapan di Flutter

### 8.1 Font

Unduh Space Grotesk dan Inter dari Google Fonts, taruh berkas statisnya di `assets/fonts/`, lalu daftarkan di `pubspec.yaml`:

```yaml
flutter:
  uses-material-design: true
  fonts:
    - family: Space Grotesk
      fonts:
        - asset: assets/fonts/SpaceGrotesk-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/SpaceGrotesk-Bold.ttf
          weight: 700
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
          weight: 400
        - asset: assets/fonts/Inter-Medium.ttf
          weight: 500
        - asset: assets/fonts/Inter-SemiBold.ttf
          weight: 600
```

Nama berkas Inter dari Google Fonts bisa berakhiran ukuran optik, misalnya `Inter_18pt-Regular.ttf`. Sesuaikan path-nya.

### 8.2 Tema

| Berkas | Isi |
|---|---|
| `lib/core/theme/orbie_colors.dart` | Warna |
| `lib/core/theme/orbie_gradients.dart` | Gradient dan bayangan |
| `lib/core/theme/orbie_theme.dart` | Gaya teks dan `ThemeData` |
| `lib/presentation/illustration/orbie_star.dart` | Bintang, pola taburan, orbit |
| `lib/presentation/widgets/` | Komponen di bagian 6 |

Komposisi hiasan (Masuk, Daftar, ajakan Beranda, koleksi kosong) berasal dari `showcases` di repository katalog, bukan ditulis di widget.
