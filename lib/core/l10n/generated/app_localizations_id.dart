// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get navHome => 'Beranda';

  @override
  String get navCatalog => 'Katalog';

  @override
  String get navComposer => 'Racik';

  @override
  String get navCollection => 'Koleksi';

  @override
  String get navProfile => 'Profil';

  @override
  String get back => 'Kembali';

  @override
  String get close => 'Tutup';

  @override
  String get cancel => 'Batal';

  @override
  String get undo => 'Urungkan';

  @override
  String get remove => 'Hapus';

  @override
  String get logIn => 'Masuk';

  @override
  String get signUp => 'Buat akun';

  @override
  String get newDesign => 'Racikan baru';

  @override
  String get notSaved => 'Belum disimpan';

  @override
  String get color => 'Warna';

  @override
  String get designName => 'Nama desain';

  @override
  String slotName(int n) {
    return 'Desain Slot $n';
  }

  @override
  String slotLabel(int n) {
    return 'Slot $n';
  }

  @override
  String slotUsage(int used, int capacity) {
    return '$used/$capacity slot';
  }

  @override
  String get priceDisclaimer =>
      'Harga simulasi referensi — bukan checkout atau penawaran komersial final.';

  @override
  String get referenceNotice =>
      'Hanya referensi desain digital — bukan checkout, stok nyata, atau klaim kecocokan fisik.';

  @override
  String get changeFailed =>
      'Perubahan gagal disimpan. Coba lagi sebentar lagi.';

  @override
  String get loading => 'Menyiapkan katalog…';

  @override
  String get blockedTitle => 'Katalog belum bisa dibuka';

  @override
  String get blockedBody =>
      'Data katalog tidak lengkap, jadi racikan belum bisa dimulai. Coba muat ulang.';

  @override
  String get retry => 'Muat ulang';

  @override
  String get serverProblemBanner =>
      'Server sedang ada masalah. Data yang tampil adalah data contoh dan harga bisa berbeda.';

  @override
  String get serverProblemRetry => 'Coba lagi';

  @override
  String get serverUnavailableMessage =>
      'Server sedang ada masalah. Coba lagi nanti.';

  @override
  String get heroWindow => 'orbié bag charm';

  @override
  String get heroBadge => 'Base, rantai, charm';

  @override
  String get stickerMix => 'Mix sesukamu';

  @override
  String get stickerCute => 'Gemas banget';

  @override
  String get heroTitle => 'Racik charm tasmu sendiri';

  @override
  String get heroBody =>
      'Pilih base, rantai, dan charm, lalu ganti warnanya. Total harga simulasi langsung terhitung.';

  @override
  String get startCreating => 'Racik sekarang';

  @override
  String get viewCatalog => 'Lihat katalog';

  @override
  String get continueDesign => 'Lanjutkan racikanmu';

  @override
  String priceNotSaved(String price) {
    return '$price, belum disimpan';
  }

  @override
  String get ribbon1 => 'Racik sendiri';

  @override
  String get ribbon2 => 'Ganti warnanya';

  @override
  String get ribbon3 => 'Gantung di tasmu';

  @override
  String get howTitle => 'Cara meracik';

  @override
  String get how1Title => 'Pilih base';

  @override
  String get how1Body =>
      'Base mengait ke tasmu. Pilih bentuk dan warna yang cocok.';

  @override
  String get how2Title => 'Pasang rantai dan charm';

  @override
  String get how2Body =>
      'Satu rantai muat hingga 14 charm, tergantung panjangnya.';

  @override
  String get how3Title => 'Simpan desainmu';

  @override
  String get how3Body => 'Kamu bisa menyimpan 5 desain di perangkat ini.';

  @override
  String get pickedCharms => 'Charm pilihan';

  @override
  String get faqTitle => 'Pertanyaan umum';

  @override
  String get faq1Q => 'Apa saya harus daftar dulu?';

  @override
  String get faq1A =>
      'Tidak. Kamu bisa meracik, menyimpan desain, dan melihat katalog tanpa akun.';

  @override
  String get faq2Q => 'Di mana desainku disimpan?';

  @override
  String get faq2A =>
      'Di perangkat ini, paling banyak 5 desain. Desain tidak pindah ke ponsel lain, dan hilang kalau kamu menghapus data aplikasi.';

  @override
  String get faq3Q => 'Apa harganya harga asli?';

  @override
  String get faq3A =>
      'Bukan. Harga di sini adalah simulasi, dan kamu belum bisa memesan lewat aplikasi ini.';

  @override
  String get faq4Q => 'Apa gambarnya sama dengan barang asli?';

  @override
  String get faq4A =>
      'Tidak persis. Gambar adalah ilustrasi. Ukuran tiap komponen tertulis di katalog.';

  @override
  String get ctaTitle => 'Siap racik charm versimu?';

  @override
  String get ctaBody => 'Mulai dari satu base, lalu gantung charm favoritmu.';

  @override
  String catalogBody(int n) {
    return 'Ada $n komponen dan ring sambung otomatis. Ketuk satu komponen untuk melihat warna dan ukurannya.';
  }

  @override
  String get ringBody =>
      'Kartu ini ring 10 mm untuk sambungan base dan rantai. Ring charm 6 mm terpasang otomatis dan mengikuti warnanya; charm LICHÉRA memakai ring 10 mm.';

  @override
  String get filterAll => 'Semua';

  @override
  String get roleBase => 'Base';

  @override
  String get roleChain => 'Rantai';

  @override
  String get roleCharm => 'Charm';

  @override
  String get priceEach => 'Harga simulasi per buah';

  @override
  String get useInDesign => 'Pakai di racikan';

  @override
  String get addToDesign => 'Pasang di racikan';

  @override
  String get material => 'Bahan';

  @override
  String get size => 'Ukuran';

  @override
  String get holds => 'Muat';

  @override
  String holdsCharms(int n) {
    return '$n charm';
  }

  @override
  String get illustrationNote =>
      'Gambar adalah ilustrasi. Bentuk dan warna barang asli bisa berbeda.';

  @override
  String get notFoundTitle => 'Halaman tidak ditemukan';

  @override
  String get notFoundBody => 'Alamatnya salah atau halamannya sudah dipindah.';

  @override
  String get goHome => 'Ke Beranda';

  @override
  String get statusClean => 'Belum diubah';

  @override
  String get statusSaved => 'Tersimpan';

  @override
  String get startOver => 'Ulang dari awal';

  @override
  String get startedOver => 'Racikan kembali ke awal.';

  @override
  String get componentType => 'Jenis komponen';

  @override
  String get inUse => 'Terpasang';

  @override
  String inUseCount(int n) {
    return '$n terpasang';
  }

  @override
  String holdsCount(int n) {
    return 'Muat $n charm';
  }

  @override
  String cardSelected(String name) {
    return '$name dipilih. Belum ditambahkan.';
  }

  @override
  String get addCharm => '+ Tambah Charm';

  @override
  String get swapBase => 'Ganti Base';

  @override
  String get swapChain => 'Ganti Rantai';

  @override
  String charmFixed(int n, String color) {
    return 'Slot $n. Hanya ada warna $color.';
  }

  @override
  String get chainEmpty =>
      'Rantaimu masih kosong. Pilih charm favoritmu untuk mulai merakit!';

  @override
  String get pickCharm => 'Pilih charm untuk dipasang di rantai.';

  @override
  String get simulatedPrice => 'Harga simulasi';

  @override
  String get saveDesign => 'Simpan desain';

  @override
  String get viewDetails => 'Lihat rincian';

  @override
  String get activeComposition => 'Komposisi Aktif';

  @override
  String get total => 'Total simulasi';

  @override
  String get compositionArt => 'Ilustrasi rangkaian charm';

  @override
  String get rejectFull =>
      'Tidak ada slot digital kosong. Desain tidak berubah.';

  @override
  String rejectShort(int capacity, int used) {
    return 'Rantai target hanya memiliki $capacity slot digital; $used charm terpasang. Desain tidak berubah.';
  }

  @override
  String get rejectStructural =>
      'Bagian ini selalu terpasang. Kamu bisa mengganti jenis atau warnanya.';

  @override
  String get rejectInvalid => 'Pilihan ini tidak ada di katalog.';

  @override
  String get rejectRestore =>
      'Versi atau identitas desain tidak cocok. Desain saat ini tetap aman.';

  @override
  String get designNameHint => 'Contoh: Tas kuliah';

  @override
  String designNameTooLong(int n) {
    return 'Nama desain maksimal $n huruf.';
  }

  @override
  String get saveChanges => 'Simpan Perubahan';

  @override
  String get saveAsNew => 'Simpan sebagai Desain Baru';

  @override
  String get orSaveCopy => 'Atau simpan salinan dengan nama lain.';

  @override
  String get nothingToSave => 'Belum ada perubahan untuk disimpan.';

  @override
  String collectionFull(int n) {
    return 'Koleksimu sudah berisi $n desain. Pilih satu desain untuk diganti. Desain lama tidak bisa dikembalikan.';
  }

  @override
  String get replaceDesign => 'Ganti desain ini';

  @override
  String get pickReplace => 'Pilih desain yang mau diganti.';

  @override
  String overwriteTitle(int n) {
    return 'Ganti desain di Slot $n?';
  }

  @override
  String overwriteBody(String name) {
    return '\"$name\" akan diganti dengan racikanmu sekarang.';
  }

  @override
  String get replace => 'Ganti';

  @override
  String designSaved(int n) {
    return 'Desain tersimpan di Slot $n.';
  }

  @override
  String get view => 'Lihat';

  @override
  String get saving => 'Menyimpan…';

  @override
  String collectionCount(int n, int max) {
    return '$n dari $max desain tersimpan di perangkat ini';
  }

  @override
  String designOptions(String name) {
    return 'Pilihan untuk $name';
  }

  @override
  String openDesign(String name) {
    return 'Buka $name';
  }

  @override
  String get openInComposer => 'Buka di Racik';

  @override
  String get rename => 'Ubah nama';

  @override
  String get deleteDesign => 'Hapus desain';

  @override
  String get newTile => 'Racik baru';

  @override
  String get collectionEmptyTitle =>
      'Belum ada desain tersimpan di perangkat ini.';

  @override
  String collectionEmptyBody(int n) {
    return 'Racik charm pertamamu lalu ketuk Simpan desain. Koleksi muat $n desain.';
  }

  @override
  String get saveName => 'Simpan nama';

  @override
  String get renamed => 'Nama desain diubah.';

  @override
  String get deleteTitle => 'Hapus desain ini?';

  @override
  String deleteBody(int n, String name) {
    return 'Slot $n, \"$name\", akan dihapus dari perangkat ini.';
  }

  @override
  String get designDeleted => 'Desain dihapus.';

  @override
  String get cannotOpen => 'Tidak bisa dibuka';

  @override
  String get dirtyTitle => 'Racikanmu belum disimpan';

  @override
  String get dirtyBody =>
      'Kalau kamu lanjut, perubahan di layar Racik akan hilang.';

  @override
  String get continueWithoutSaving => 'Lanjut tanpa menyimpan';

  @override
  String get saveFirst => 'Simpan dahulu';

  @override
  String get loginBody => 'Opsional. Desainmu tersimpan tanpa akun.';

  @override
  String get signUpBody => 'Opsional, untuk nama dan gambar profil.';

  @override
  String get name => 'Nama';

  @override
  String get nameHint => 'Nama panggilanmu';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'nama@email.com';

  @override
  String get password => 'Kata sandi';

  @override
  String get passwordRule => 'Minimal 8 karakter';

  @override
  String get showPassword => 'Lihat kata sandi';

  @override
  String get hidePassword => 'Sembunyikan kata sandi';

  @override
  String get consent =>
      'Saya setuju nama dan email saya disimpan di perangkat ini.';

  @override
  String get demoTitle => 'Ini akun demo.';

  @override
  String get demoBody =>
      'Kata sandi tidak disimpan dan tidak diperiksa. Jangan pakai kata sandi aslimu.';

  @override
  String get continueAsGuest => 'Lanjut sebagai tamu';

  @override
  String get errName => 'Isi namamu dulu.';

  @override
  String get errNameLong => 'Nama maksimal 40 huruf.';

  @override
  String get errEmail => 'Tulis email yang lengkap, contoh nama@email.com.';

  @override
  String get errEmailTaken =>
      'Email ini sudah terdaftar. Masuk dengan email ini.';

  @override
  String get errEmailUnknown =>
      'Email ini belum terdaftar di perangkat ini. Buat akun dulu.';

  @override
  String get errPassword => 'Kata sandi minimal 8 karakter.';

  @override
  String get errConsent => 'Centang persetujuan untuk membuat akun.';

  @override
  String get alreadyIn => 'Kamu sudah masuk';

  @override
  String alreadyInBody(String name) {
    return 'Akun yang dipakai: $name. Keluar dulu dari Profil kalau mau memakai akun lain.';
  }

  @override
  String get openProfile => 'Buka profil';

  @override
  String profileCount(int n, int max) {
    return '$n dari $max desain tersimpan';
  }

  @override
  String get account => 'Akun';

  @override
  String get display => 'Tampilan';

  @override
  String get editProfile => 'Ubah profil';

  @override
  String get myCollection => 'Koleksi saya';

  @override
  String get language => 'Bahasa';

  @override
  String get reduceMotion => 'Kurangi animasi';

  @override
  String get reduceMotionBody => 'Matikan gerakan charm dan lembar';

  @override
  String get help => 'Bantuan';

  @override
  String get logOut => 'Keluar';

  @override
  String get deleteAccount => 'Hapus akun';

  @override
  String get passLabel => 'ORBIÉ PASS';

  @override
  String get guestTitle => 'Kamu belum masuk';

  @override
  String get guestBody =>
      'Akun tidak wajib. Desainmu tetap tersimpan di perangkat ini.';

  @override
  String get profilePicture => 'Gambar profil';

  @override
  String get saveProfile => 'Simpan profil';

  @override
  String get profileSaved => 'Profil disimpan.';

  @override
  String get loggedOut => 'Kamu sudah keluar.';

  @override
  String get logOutTitle => 'Keluar dari akun?';

  @override
  String get logOutBody =>
      'Desainmu tetap tersimpan di Koleksi pada perangkat ini.';

  @override
  String get deleteAccountTitle => 'Hapus akun?';

  @override
  String get deleteAccountBody =>
      'Nama, email, dan gambar profilmu akan dihapus dan tidak bisa dikembalikan. Desain di Koleksi tetap ada.';

  @override
  String get accountDeleted => 'Akun sudah dihapus.';

  @override
  String get help1Q => 'Di mana desain saya disimpan?';

  @override
  String get help1A =>
      'Di perangkat yang kamu pakai sekarang. Desain tidak muncul di ponsel lain, dan hilang kalau data aplikasi dihapus.';

  @override
  String get help2Q => 'Apakah harganya harga asli?';

  @override
  String get help2A =>
      'Bukan. Harga adalah simulasi untuk membandingkan desain. Kamu tidak bisa membeli charm di sini.';

  @override
  String get help3Q => 'Kenapa gambarnya berupa ilustrasi?';

  @override
  String get help3A =>
      'Versi ponsel memakai gambar 2D supaya ringan. Bentuk dan ukurannya bisa berbeda dari barang asli.';

  @override
  String get help4Q => 'Bagaimana kalau lupa kata sandi?';

  @override
  String get help4A =>
      'Ini akun demo, jadi kata sandi tidak diperiksa. Masuk dengan email yang sama dan kata sandi apa saja, minimal 8 karakter.';

  @override
  String get savedDesignsTitle => 'Desain Tersimpan';

  @override
  String get roleConnector => 'Ring Sambung';

  @override
  String get starter => 'Starter';

  @override
  String charmSlots(int n) {
    return '$n slot charm';
  }

  @override
  String cardColors(int n, String color) {
    return '$n warna, warna awal $color';
  }

  @override
  String get rolesTitle => 'Empat peran untuk racikanmu';

  @override
  String get roleBaseBody => 'Pengait utama, pusat orbit';

  @override
  String get roleConnectorBody =>
      'Penghubung base dan rantai; ring charm mengikuti warnanya otomatis';

  @override
  String roleChainBody(String slots) {
    return 'Jalur gantung dengan $slots slot';
  }

  @override
  String roleCharmBody(String color) {
    return 'Aksen personal berwarna $color';
  }

  @override
  String orLast(String items, String last) {
    return '$items, atau $last';
  }

  @override
  String get availableColors => 'Warna tersedia';

  @override
  String get viewInCatalog => 'Lihat di katalog';

  @override
  String get pricesTitle => 'Rincian harga referensi';

  @override
  String get starterDesign => 'Racikan Starter';

  @override
  String slotsFilled(int used, int capacity) {
    return '$used dari $capacity slot terisi';
  }

  @override
  String get priceNote =>
      'Harga simulasi referensi, bukan checkout atau penawaran komersial final.';

  @override
  String connectorColor(String color) {
    return 'Ring Sambung: $color';
  }

  @override
  String charmRingAggregate(String size, int count) {
    return 'Ring charm $size ×$count';
  }

  @override
  String get change => 'Ubah';

  @override
  String get slogan => 'Rancang orbitmu, wujudkan gayamu.';

  @override
  String get aboutTitle => 'Tentang ORBIÉ';

  @override
  String get aboutBody =>
      'ORBIÉ adalah merek aksesori bag charm modular. Kamu merakit sendiri base, rantai, dan charm. Harga dan gambar di aplikasi ini adalah referensi digital.';

  @override
  String brandInstagram(String handle) {
    return 'Instagram $handle';
  }

  @override
  String copyValue(String value) {
    return 'Salin $value';
  }

  @override
  String get copied => 'Disalin';

  @override
  String get copyright => '© 2026 ORBIÉ';
}
