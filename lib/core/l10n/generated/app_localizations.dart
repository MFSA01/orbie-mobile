import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @navHome.
  ///
  /// In id, this message translates to:
  /// **'Beranda'**
  String get navHome;

  /// No description provided for @navCatalog.
  ///
  /// In id, this message translates to:
  /// **'Katalog'**
  String get navCatalog;

  /// No description provided for @navComposer.
  ///
  /// In id, this message translates to:
  /// **'Racik'**
  String get navComposer;

  /// No description provided for @navCollection.
  ///
  /// In id, this message translates to:
  /// **'Koleksi'**
  String get navCollection;

  /// No description provided for @navProfile.
  ///
  /// In id, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @back.
  ///
  /// In id, this message translates to:
  /// **'Kembali'**
  String get back;

  /// No description provided for @close.
  ///
  /// In id, this message translates to:
  /// **'Tutup'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @undo.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get undo;

  /// No description provided for @remove.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get remove;

  /// No description provided for @logIn.
  ///
  /// In id, this message translates to:
  /// **'Masuk'**
  String get logIn;

  /// No description provided for @signUp.
  ///
  /// In id, this message translates to:
  /// **'Buat akun'**
  String get signUp;

  /// No description provided for @newDesign.
  ///
  /// In id, this message translates to:
  /// **'Racikan baru'**
  String get newDesign;

  /// No description provided for @notSaved.
  ///
  /// In id, this message translates to:
  /// **'Belum disimpan'**
  String get notSaved;

  /// No description provided for @color.
  ///
  /// In id, this message translates to:
  /// **'Warna'**
  String get color;

  /// No description provided for @designName.
  ///
  /// In id, this message translates to:
  /// **'Nama desain'**
  String get designName;

  /// No description provided for @slotName.
  ///
  /// In id, this message translates to:
  /// **'Desain Slot {n}'**
  String slotName(int n);

  /// No description provided for @slotLabel.
  ///
  /// In id, this message translates to:
  /// **'Slot {n}'**
  String slotLabel(int n);

  /// No description provided for @slotUsage.
  ///
  /// In id, this message translates to:
  /// **'{used}/{capacity} slot'**
  String slotUsage(int used, int capacity);

  /// No description provided for @priceDisclaimer.
  ///
  /// In id, this message translates to:
  /// **'Harga simulasi referensi — bukan checkout atau penawaran komersial final.'**
  String get priceDisclaimer;

  /// No description provided for @referenceNotice.
  ///
  /// In id, this message translates to:
  /// **'Hanya referensi desain digital — bukan checkout, stok nyata, atau klaim kecocokan fisik.'**
  String get referenceNotice;

  /// No description provided for @changeFailed.
  ///
  /// In id, this message translates to:
  /// **'Perubahan gagal disimpan. Coba lagi sebentar lagi.'**
  String get changeFailed;

  /// No description provided for @loading.
  ///
  /// In id, this message translates to:
  /// **'Menyiapkan katalog…'**
  String get loading;

  /// No description provided for @blockedTitle.
  ///
  /// In id, this message translates to:
  /// **'Katalog belum bisa dibuka'**
  String get blockedTitle;

  /// No description provided for @blockedBody.
  ///
  /// In id, this message translates to:
  /// **'Data katalog tidak lengkap, jadi racikan belum bisa dimulai. Coba muat ulang.'**
  String get blockedBody;

  /// No description provided for @retry.
  ///
  /// In id, this message translates to:
  /// **'Muat ulang'**
  String get retry;

  /// No description provided for @serverProblemBanner.
  ///
  /// In id, this message translates to:
  /// **'Server sedang ada masalah. Data yang tampil adalah data contoh dan harga bisa berbeda.'**
  String get serverProblemBanner;

  /// No description provided for @serverProblemRetry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get serverProblemRetry;

  /// No description provided for @serverUnavailableMessage.
  ///
  /// In id, this message translates to:
  /// **'Server sedang ada masalah. Coba lagi nanti.'**
  String get serverUnavailableMessage;

  /// No description provided for @heroWindow.
  ///
  /// In id, this message translates to:
  /// **'orbié bag charm'**
  String get heroWindow;

  /// No description provided for @heroBadge.
  ///
  /// In id, this message translates to:
  /// **'Base, rantai, charm'**
  String get heroBadge;

  /// No description provided for @stickerMix.
  ///
  /// In id, this message translates to:
  /// **'Mix sesukamu'**
  String get stickerMix;

  /// No description provided for @stickerCute.
  ///
  /// In id, this message translates to:
  /// **'Gemas banget'**
  String get stickerCute;

  /// No description provided for @heroTitle.
  ///
  /// In id, this message translates to:
  /// **'Racik charm tasmu sendiri'**
  String get heroTitle;

  /// No description provided for @heroBody.
  ///
  /// In id, this message translates to:
  /// **'Pilih base, rantai, dan charm, lalu ganti warnanya. Total harga simulasi langsung terhitung.'**
  String get heroBody;

  /// No description provided for @startCreating.
  ///
  /// In id, this message translates to:
  /// **'Racik sekarang'**
  String get startCreating;

  /// No description provided for @viewCatalog.
  ///
  /// In id, this message translates to:
  /// **'Lihat katalog'**
  String get viewCatalog;

  /// No description provided for @continueDesign.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan racikanmu'**
  String get continueDesign;

  /// No description provided for @priceNotSaved.
  ///
  /// In id, this message translates to:
  /// **'{price}, belum disimpan'**
  String priceNotSaved(String price);

  /// No description provided for @ribbon1.
  ///
  /// In id, this message translates to:
  /// **'Racik sendiri'**
  String get ribbon1;

  /// No description provided for @ribbon2.
  ///
  /// In id, this message translates to:
  /// **'Ganti warnanya'**
  String get ribbon2;

  /// No description provided for @ribbon3.
  ///
  /// In id, this message translates to:
  /// **'Gantung di tasmu'**
  String get ribbon3;

  /// No description provided for @howTitle.
  ///
  /// In id, this message translates to:
  /// **'Cara meracik'**
  String get howTitle;

  /// No description provided for @how1Title.
  ///
  /// In id, this message translates to:
  /// **'Pilih base'**
  String get how1Title;

  /// No description provided for @how1Body.
  ///
  /// In id, this message translates to:
  /// **'Base mengait ke tasmu. Pilih bentuk dan warna yang cocok.'**
  String get how1Body;

  /// No description provided for @how2Title.
  ///
  /// In id, this message translates to:
  /// **'Pasang rantai dan charm'**
  String get how2Title;

  /// No description provided for @how2Body.
  ///
  /// In id, this message translates to:
  /// **'Satu rantai muat hingga 14 charm, tergantung panjangnya.'**
  String get how2Body;

  /// No description provided for @how3Title.
  ///
  /// In id, this message translates to:
  /// **'Simpan desainmu'**
  String get how3Title;

  /// No description provided for @how3Body.
  ///
  /// In id, this message translates to:
  /// **'Kamu bisa menyimpan 5 desain di perangkat ini.'**
  String get how3Body;

  /// No description provided for @pickedCharms.
  ///
  /// In id, this message translates to:
  /// **'Charm pilihan'**
  String get pickedCharms;

  /// No description provided for @faqTitle.
  ///
  /// In id, this message translates to:
  /// **'Pertanyaan umum'**
  String get faqTitle;

  /// No description provided for @faq1Q.
  ///
  /// In id, this message translates to:
  /// **'Apa saya harus daftar dulu?'**
  String get faq1Q;

  /// No description provided for @faq1A.
  ///
  /// In id, this message translates to:
  /// **'Tidak. Kamu bisa meracik, menyimpan desain, dan melihat katalog tanpa akun.'**
  String get faq1A;

  /// No description provided for @faq2Q.
  ///
  /// In id, this message translates to:
  /// **'Di mana desainku disimpan?'**
  String get faq2Q;

  /// No description provided for @faq2A.
  ///
  /// In id, this message translates to:
  /// **'Di perangkat ini, paling banyak 5 desain. Desain tidak pindah ke ponsel lain, dan hilang kalau kamu menghapus data aplikasi.'**
  String get faq2A;

  /// No description provided for @faq3Q.
  ///
  /// In id, this message translates to:
  /// **'Apa harganya harga asli?'**
  String get faq3Q;

  /// No description provided for @faq3A.
  ///
  /// In id, this message translates to:
  /// **'Bukan. Harga di sini adalah simulasi, dan kamu belum bisa memesan lewat aplikasi ini.'**
  String get faq3A;

  /// No description provided for @faq4Q.
  ///
  /// In id, this message translates to:
  /// **'Apa gambarnya sama dengan barang asli?'**
  String get faq4Q;

  /// No description provided for @faq4A.
  ///
  /// In id, this message translates to:
  /// **'Tidak persis. Gambar adalah ilustrasi. Ukuran tiap komponen tertulis di katalog.'**
  String get faq4A;

  /// No description provided for @ctaTitle.
  ///
  /// In id, this message translates to:
  /// **'Siap racik charm versimu?'**
  String get ctaTitle;

  /// No description provided for @ctaBody.
  ///
  /// In id, this message translates to:
  /// **'Mulai dari satu base, lalu gantung charm favoritmu.'**
  String get ctaBody;

  /// No description provided for @catalogBody.
  ///
  /// In id, this message translates to:
  /// **'Ada {n} komponen dan ring sambung otomatis. Ketuk satu komponen untuk melihat warna dan ukurannya.'**
  String catalogBody(int n);

  /// No description provided for @ringBody.
  ///
  /// In id, this message translates to:
  /// **'Kartu ini ring 10 mm untuk sambungan base dan rantai. Ring charm 6 mm terpasang otomatis dan mengikuti warnanya; charm LICHÉRA memakai ring 10 mm.'**
  String get ringBody;

  /// No description provided for @filterAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get filterAll;

  /// No description provided for @roleBase.
  ///
  /// In id, this message translates to:
  /// **'Base'**
  String get roleBase;

  /// No description provided for @roleChain.
  ///
  /// In id, this message translates to:
  /// **'Rantai'**
  String get roleChain;

  /// No description provided for @roleCharm.
  ///
  /// In id, this message translates to:
  /// **'Charm'**
  String get roleCharm;

  /// No description provided for @priceEach.
  ///
  /// In id, this message translates to:
  /// **'Harga simulasi per buah'**
  String get priceEach;

  /// No description provided for @useInDesign.
  ///
  /// In id, this message translates to:
  /// **'Pakai di racikan'**
  String get useInDesign;

  /// No description provided for @addToDesign.
  ///
  /// In id, this message translates to:
  /// **'Pasang di racikan'**
  String get addToDesign;

  /// No description provided for @material.
  ///
  /// In id, this message translates to:
  /// **'Bahan'**
  String get material;

  /// No description provided for @size.
  ///
  /// In id, this message translates to:
  /// **'Ukuran'**
  String get size;

  /// No description provided for @holds.
  ///
  /// In id, this message translates to:
  /// **'Muat'**
  String get holds;

  /// No description provided for @holdsCharms.
  ///
  /// In id, this message translates to:
  /// **'{n} charm'**
  String holdsCharms(int n);

  /// No description provided for @illustrationNote.
  ///
  /// In id, this message translates to:
  /// **'Gambar adalah ilustrasi. Bentuk dan warna barang asli bisa berbeda.'**
  String get illustrationNote;

  /// No description provided for @notFoundTitle.
  ///
  /// In id, this message translates to:
  /// **'Halaman tidak ditemukan'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In id, this message translates to:
  /// **'Alamatnya salah atau halamannya sudah dipindah.'**
  String get notFoundBody;

  /// No description provided for @goHome.
  ///
  /// In id, this message translates to:
  /// **'Ke Beranda'**
  String get goHome;

  /// No description provided for @statusClean.
  ///
  /// In id, this message translates to:
  /// **'Belum diubah'**
  String get statusClean;

  /// No description provided for @statusSaved.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan'**
  String get statusSaved;

  /// No description provided for @startOver.
  ///
  /// In id, this message translates to:
  /// **'Ulang dari awal'**
  String get startOver;

  /// No description provided for @startedOver.
  ///
  /// In id, this message translates to:
  /// **'Racikan kembali ke awal.'**
  String get startedOver;

  /// No description provided for @componentType.
  ///
  /// In id, this message translates to:
  /// **'Jenis komponen'**
  String get componentType;

  /// No description provided for @inUse.
  ///
  /// In id, this message translates to:
  /// **'Terpasang'**
  String get inUse;

  /// No description provided for @inUseCount.
  ///
  /// In id, this message translates to:
  /// **'{n} terpasang'**
  String inUseCount(int n);

  /// No description provided for @holdsCount.
  ///
  /// In id, this message translates to:
  /// **'Muat {n} charm'**
  String holdsCount(int n);

  /// No description provided for @cardSelected.
  ///
  /// In id, this message translates to:
  /// **'{name} dipilih. Belum ditambahkan.'**
  String cardSelected(String name);

  /// No description provided for @addCharm.
  ///
  /// In id, this message translates to:
  /// **'+ Tambah Charm'**
  String get addCharm;

  /// No description provided for @swapBase.
  ///
  /// In id, this message translates to:
  /// **'Ganti Base'**
  String get swapBase;

  /// No description provided for @swapChain.
  ///
  /// In id, this message translates to:
  /// **'Ganti Rantai'**
  String get swapChain;

  /// No description provided for @charmFixed.
  ///
  /// In id, this message translates to:
  /// **'Slot {n}. Hanya ada warna {color}.'**
  String charmFixed(int n, String color);

  /// No description provided for @chainEmpty.
  ///
  /// In id, this message translates to:
  /// **'Rantaimu masih kosong. Pilih charm favoritmu untuk mulai merakit!'**
  String get chainEmpty;

  /// No description provided for @pickCharm.
  ///
  /// In id, this message translates to:
  /// **'Pilih charm untuk dipasang di rantai.'**
  String get pickCharm;

  /// No description provided for @simulatedPrice.
  ///
  /// In id, this message translates to:
  /// **'Harga simulasi'**
  String get simulatedPrice;

  /// No description provided for @saveDesign.
  ///
  /// In id, this message translates to:
  /// **'Simpan desain'**
  String get saveDesign;

  /// No description provided for @viewDetails.
  ///
  /// In id, this message translates to:
  /// **'Lihat rincian'**
  String get viewDetails;

  /// No description provided for @activeComposition.
  ///
  /// In id, this message translates to:
  /// **'Komposisi Aktif'**
  String get activeComposition;

  /// No description provided for @total.
  ///
  /// In id, this message translates to:
  /// **'Total simulasi'**
  String get total;

  /// No description provided for @compositionArt.
  ///
  /// In id, this message translates to:
  /// **'Ilustrasi rangkaian charm'**
  String get compositionArt;

  /// No description provided for @rejectFull.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada slot digital kosong. Desain tidak berubah.'**
  String get rejectFull;

  /// No description provided for @rejectShort.
  ///
  /// In id, this message translates to:
  /// **'Rantai target hanya memiliki {capacity} slot digital; {used} charm terpasang. Desain tidak berubah.'**
  String rejectShort(int capacity, int used);

  /// No description provided for @rejectStructural.
  ///
  /// In id, this message translates to:
  /// **'Bagian ini selalu terpasang. Kamu bisa mengganti jenis atau warnanya.'**
  String get rejectStructural;

  /// No description provided for @rejectInvalid.
  ///
  /// In id, this message translates to:
  /// **'Pilihan ini tidak ada di katalog.'**
  String get rejectInvalid;

  /// No description provided for @rejectRestore.
  ///
  /// In id, this message translates to:
  /// **'Versi atau identitas desain tidak cocok. Desain saat ini tetap aman.'**
  String get rejectRestore;

  /// No description provided for @designNameHint.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Tas kuliah'**
  String get designNameHint;

  /// No description provided for @designNameTooLong.
  ///
  /// In id, this message translates to:
  /// **'Nama desain maksimal {n} huruf.'**
  String designNameTooLong(int n);

  /// No description provided for @saveChanges.
  ///
  /// In id, this message translates to:
  /// **'Simpan Perubahan'**
  String get saveChanges;

  /// No description provided for @saveAsNew.
  ///
  /// In id, this message translates to:
  /// **'Simpan sebagai Desain Baru'**
  String get saveAsNew;

  /// No description provided for @orSaveCopy.
  ///
  /// In id, this message translates to:
  /// **'Atau simpan salinan dengan nama lain.'**
  String get orSaveCopy;

  /// No description provided for @nothingToSave.
  ///
  /// In id, this message translates to:
  /// **'Belum ada perubahan untuk disimpan.'**
  String get nothingToSave;

  /// No description provided for @collectionFull.
  ///
  /// In id, this message translates to:
  /// **'Koleksimu sudah berisi {n} desain. Pilih satu desain untuk diganti. Desain lama tidak bisa dikembalikan.'**
  String collectionFull(int n);

  /// No description provided for @replaceDesign.
  ///
  /// In id, this message translates to:
  /// **'Ganti desain ini'**
  String get replaceDesign;

  /// No description provided for @pickReplace.
  ///
  /// In id, this message translates to:
  /// **'Pilih desain yang mau diganti.'**
  String get pickReplace;

  /// No description provided for @overwriteTitle.
  ///
  /// In id, this message translates to:
  /// **'Ganti desain di Slot {n}?'**
  String overwriteTitle(int n);

  /// No description provided for @overwriteBody.
  ///
  /// In id, this message translates to:
  /// **'\"{name}\" akan diganti dengan racikanmu sekarang.'**
  String overwriteBody(String name);

  /// No description provided for @replace.
  ///
  /// In id, this message translates to:
  /// **'Ganti'**
  String get replace;

  /// No description provided for @designSaved.
  ///
  /// In id, this message translates to:
  /// **'Desain tersimpan di Slot {n}.'**
  String designSaved(int n);

  /// No description provided for @view.
  ///
  /// In id, this message translates to:
  /// **'Lihat'**
  String get view;

  /// No description provided for @saving.
  ///
  /// In id, this message translates to:
  /// **'Menyimpan…'**
  String get saving;

  /// No description provided for @collectionCount.
  ///
  /// In id, this message translates to:
  /// **'{n} dari {max} desain tersimpan di perangkat ini'**
  String collectionCount(int n, int max);

  /// No description provided for @designOptions.
  ///
  /// In id, this message translates to:
  /// **'Pilihan untuk {name}'**
  String designOptions(String name);

  /// No description provided for @openDesign.
  ///
  /// In id, this message translates to:
  /// **'Buka {name}'**
  String openDesign(String name);

  /// No description provided for @openInComposer.
  ///
  /// In id, this message translates to:
  /// **'Buka di Racik'**
  String get openInComposer;

  /// No description provided for @rename.
  ///
  /// In id, this message translates to:
  /// **'Ubah nama'**
  String get rename;

  /// No description provided for @deleteDesign.
  ///
  /// In id, this message translates to:
  /// **'Hapus desain'**
  String get deleteDesign;

  /// No description provided for @newTile.
  ///
  /// In id, this message translates to:
  /// **'Racik baru'**
  String get newTile;

  /// No description provided for @collectionEmptyTitle.
  ///
  /// In id, this message translates to:
  /// **'Belum ada desain tersimpan di perangkat ini.'**
  String get collectionEmptyTitle;

  /// No description provided for @collectionEmptyBody.
  ///
  /// In id, this message translates to:
  /// **'Racik charm pertamamu lalu ketuk Simpan desain. Koleksi muat {n} desain.'**
  String collectionEmptyBody(int n);

  /// No description provided for @saveName.
  ///
  /// In id, this message translates to:
  /// **'Simpan nama'**
  String get saveName;

  /// No description provided for @renamed.
  ///
  /// In id, this message translates to:
  /// **'Nama desain diubah.'**
  String get renamed;

  /// No description provided for @deleteTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus desain ini?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In id, this message translates to:
  /// **'Slot {n}, \"{name}\", akan dihapus dari perangkat ini.'**
  String deleteBody(int n, String name);

  /// No description provided for @designDeleted.
  ///
  /// In id, this message translates to:
  /// **'Desain dihapus.'**
  String get designDeleted;

  /// No description provided for @cannotOpen.
  ///
  /// In id, this message translates to:
  /// **'Tidak bisa dibuka'**
  String get cannotOpen;

  /// No description provided for @dirtyTitle.
  ///
  /// In id, this message translates to:
  /// **'Racikanmu belum disimpan'**
  String get dirtyTitle;

  /// No description provided for @dirtyBody.
  ///
  /// In id, this message translates to:
  /// **'Kalau kamu lanjut, perubahan di layar Racik akan hilang.'**
  String get dirtyBody;

  /// No description provided for @continueWithoutSaving.
  ///
  /// In id, this message translates to:
  /// **'Lanjut tanpa menyimpan'**
  String get continueWithoutSaving;

  /// No description provided for @saveFirst.
  ///
  /// In id, this message translates to:
  /// **'Simpan dahulu'**
  String get saveFirst;

  /// No description provided for @loginBody.
  ///
  /// In id, this message translates to:
  /// **'Opsional. Desainmu tersimpan tanpa akun.'**
  String get loginBody;

  /// No description provided for @signUpBody.
  ///
  /// In id, this message translates to:
  /// **'Opsional, untuk nama dan gambar profil.'**
  String get signUpBody;

  /// No description provided for @name.
  ///
  /// In id, this message translates to:
  /// **'Nama'**
  String get name;

  /// No description provided for @nameHint.
  ///
  /// In id, this message translates to:
  /// **'Nama panggilanmu'**
  String get nameHint;

  /// No description provided for @email.
  ///
  /// In id, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In id, this message translates to:
  /// **'nama@email.com'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi'**
  String get password;

  /// No description provided for @passwordRule.
  ///
  /// In id, this message translates to:
  /// **'Minimal 8 karakter'**
  String get passwordRule;

  /// No description provided for @showPassword.
  ///
  /// In id, this message translates to:
  /// **'Lihat kata sandi'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In id, this message translates to:
  /// **'Sembunyikan kata sandi'**
  String get hidePassword;

  /// No description provided for @consent.
  ///
  /// In id, this message translates to:
  /// **'Saya setuju nama dan email saya disimpan di perangkat ini.'**
  String get consent;

  /// No description provided for @demoTitle.
  ///
  /// In id, this message translates to:
  /// **'Ini akun demo.'**
  String get demoTitle;

  /// No description provided for @demoBody.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi tidak disimpan dan tidak diperiksa. Jangan pakai kata sandi aslimu.'**
  String get demoBody;

  /// No description provided for @continueAsGuest.
  ///
  /// In id, this message translates to:
  /// **'Lanjut sebagai tamu'**
  String get continueAsGuest;

  /// No description provided for @errName.
  ///
  /// In id, this message translates to:
  /// **'Isi namamu dulu.'**
  String get errName;

  /// No description provided for @errNameLong.
  ///
  /// In id, this message translates to:
  /// **'Nama maksimal 40 huruf.'**
  String get errNameLong;

  /// No description provided for @errEmail.
  ///
  /// In id, this message translates to:
  /// **'Tulis email yang lengkap, contoh nama@email.com.'**
  String get errEmail;

  /// No description provided for @errEmailTaken.
  ///
  /// In id, this message translates to:
  /// **'Email ini sudah terdaftar. Masuk dengan email ini.'**
  String get errEmailTaken;

  /// No description provided for @errEmailUnknown.
  ///
  /// In id, this message translates to:
  /// **'Email ini belum terdaftar di perangkat ini. Buat akun dulu.'**
  String get errEmailUnknown;

  /// No description provided for @errPassword.
  ///
  /// In id, this message translates to:
  /// **'Kata sandi minimal 8 karakter.'**
  String get errPassword;

  /// No description provided for @errConsent.
  ///
  /// In id, this message translates to:
  /// **'Centang persetujuan untuk membuat akun.'**
  String get errConsent;

  /// No description provided for @alreadyIn.
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah masuk'**
  String get alreadyIn;

  /// No description provided for @alreadyInBody.
  ///
  /// In id, this message translates to:
  /// **'Akun yang dipakai: {name}. Keluar dulu dari Profil kalau mau memakai akun lain.'**
  String alreadyInBody(String name);

  /// No description provided for @openProfile.
  ///
  /// In id, this message translates to:
  /// **'Buka profil'**
  String get openProfile;

  /// No description provided for @profileCount.
  ///
  /// In id, this message translates to:
  /// **'{n} dari {max} desain tersimpan'**
  String profileCount(int n, int max);

  /// No description provided for @account.
  ///
  /// In id, this message translates to:
  /// **'Akun'**
  String get account;

  /// No description provided for @display.
  ///
  /// In id, this message translates to:
  /// **'Tampilan'**
  String get display;

  /// No description provided for @editProfile.
  ///
  /// In id, this message translates to:
  /// **'Ubah profil'**
  String get editProfile;

  /// No description provided for @myCollection.
  ///
  /// In id, this message translates to:
  /// **'Koleksi saya'**
  String get myCollection;

  /// No description provided for @language.
  ///
  /// In id, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @reduceMotion.
  ///
  /// In id, this message translates to:
  /// **'Kurangi animasi'**
  String get reduceMotion;

  /// No description provided for @reduceMotionBody.
  ///
  /// In id, this message translates to:
  /// **'Matikan gerakan charm dan lembar'**
  String get reduceMotionBody;

  /// No description provided for @help.
  ///
  /// In id, this message translates to:
  /// **'Bantuan'**
  String get help;

  /// No description provided for @logOut.
  ///
  /// In id, this message translates to:
  /// **'Keluar'**
  String get logOut;

  /// No description provided for @deleteAccount.
  ///
  /// In id, this message translates to:
  /// **'Hapus akun'**
  String get deleteAccount;

  /// No description provided for @passLabel.
  ///
  /// In id, this message translates to:
  /// **'ORBIÉ PASS'**
  String get passLabel;

  /// No description provided for @guestTitle.
  ///
  /// In id, this message translates to:
  /// **'Kamu belum masuk'**
  String get guestTitle;

  /// No description provided for @guestBody.
  ///
  /// In id, this message translates to:
  /// **'Akun tidak wajib. Desainmu tetap tersimpan di perangkat ini.'**
  String get guestBody;

  /// No description provided for @profilePicture.
  ///
  /// In id, this message translates to:
  /// **'Gambar profil'**
  String get profilePicture;

  /// No description provided for @saveProfile.
  ///
  /// In id, this message translates to:
  /// **'Simpan profil'**
  String get saveProfile;

  /// No description provided for @profileSaved.
  ///
  /// In id, this message translates to:
  /// **'Profil disimpan.'**
  String get profileSaved;

  /// No description provided for @loggedOut.
  ///
  /// In id, this message translates to:
  /// **'Kamu sudah keluar.'**
  String get loggedOut;

  /// No description provided for @logOutTitle.
  ///
  /// In id, this message translates to:
  /// **'Keluar dari akun?'**
  String get logOutTitle;

  /// No description provided for @logOutBody.
  ///
  /// In id, this message translates to:
  /// **'Desainmu tetap tersimpan di Koleksi pada perangkat ini.'**
  String get logOutBody;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In id, this message translates to:
  /// **'Hapus akun?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In id, this message translates to:
  /// **'Nama, email, dan gambar profilmu akan dihapus dan tidak bisa dikembalikan. Desain di Koleksi tetap ada.'**
  String get deleteAccountBody;

  /// No description provided for @accountDeleted.
  ///
  /// In id, this message translates to:
  /// **'Akun sudah dihapus.'**
  String get accountDeleted;

  /// No description provided for @help1Q.
  ///
  /// In id, this message translates to:
  /// **'Di mana desain saya disimpan?'**
  String get help1Q;

  /// No description provided for @help1A.
  ///
  /// In id, this message translates to:
  /// **'Di perangkat yang kamu pakai sekarang. Desain tidak muncul di ponsel lain, dan hilang kalau data aplikasi dihapus.'**
  String get help1A;

  /// No description provided for @help2Q.
  ///
  /// In id, this message translates to:
  /// **'Apakah harganya harga asli?'**
  String get help2Q;

  /// No description provided for @help2A.
  ///
  /// In id, this message translates to:
  /// **'Bukan. Harga adalah simulasi untuk membandingkan desain. Kamu tidak bisa membeli charm di sini.'**
  String get help2A;

  /// No description provided for @help3Q.
  ///
  /// In id, this message translates to:
  /// **'Kenapa gambarnya berupa ilustrasi?'**
  String get help3Q;

  /// No description provided for @help3A.
  ///
  /// In id, this message translates to:
  /// **'Versi ponsel memakai gambar 2D supaya ringan. Bentuk dan ukurannya bisa berbeda dari barang asli.'**
  String get help3A;

  /// No description provided for @help4Q.
  ///
  /// In id, this message translates to:
  /// **'Bagaimana kalau lupa kata sandi?'**
  String get help4Q;

  /// No description provided for @help4A.
  ///
  /// In id, this message translates to:
  /// **'Ini akun demo, jadi kata sandi tidak diperiksa. Masuk dengan email yang sama dan kata sandi apa saja, minimal 8 karakter.'**
  String get help4A;

  /// No description provided for @savedDesignsTitle.
  ///
  /// In id, this message translates to:
  /// **'Desain Tersimpan'**
  String get savedDesignsTitle;

  /// No description provided for @roleConnector.
  ///
  /// In id, this message translates to:
  /// **'Ring Sambung'**
  String get roleConnector;

  /// No description provided for @starter.
  ///
  /// In id, this message translates to:
  /// **'Starter'**
  String get starter;

  /// No description provided for @charmSlots.
  ///
  /// In id, this message translates to:
  /// **'{n} slot charm'**
  String charmSlots(int n);

  /// No description provided for @cardColors.
  ///
  /// In id, this message translates to:
  /// **'{n} warna, warna awal {color}'**
  String cardColors(int n, String color);

  /// No description provided for @rolesTitle.
  ///
  /// In id, this message translates to:
  /// **'Empat peran untuk racikanmu'**
  String get rolesTitle;

  /// No description provided for @roleBaseBody.
  ///
  /// In id, this message translates to:
  /// **'Pengait utama, pusat orbit'**
  String get roleBaseBody;

  /// No description provided for @roleConnectorBody.
  ///
  /// In id, this message translates to:
  /// **'Penghubung base dan rantai; ring charm mengikuti warnanya otomatis'**
  String get roleConnectorBody;

  /// No description provided for @roleChainBody.
  ///
  /// In id, this message translates to:
  /// **'Jalur gantung dengan {slots} slot'**
  String roleChainBody(String slots);

  /// No description provided for @roleCharmBody.
  ///
  /// In id, this message translates to:
  /// **'Aksen personal berwarna {color}'**
  String roleCharmBody(String color);

  /// No description provided for @orLast.
  ///
  /// In id, this message translates to:
  /// **'{items}, atau {last}'**
  String orLast(String items, String last);

  /// No description provided for @availableColors.
  ///
  /// In id, this message translates to:
  /// **'Warna tersedia'**
  String get availableColors;

  /// No description provided for @viewInCatalog.
  ///
  /// In id, this message translates to:
  /// **'Lihat di katalog'**
  String get viewInCatalog;

  /// No description provided for @pricesTitle.
  ///
  /// In id, this message translates to:
  /// **'Rincian harga referensi'**
  String get pricesTitle;

  /// No description provided for @starterDesign.
  ///
  /// In id, this message translates to:
  /// **'Racikan Starter'**
  String get starterDesign;

  /// No description provided for @slotsFilled.
  ///
  /// In id, this message translates to:
  /// **'{used} dari {capacity} slot terisi'**
  String slotsFilled(int used, int capacity);

  /// No description provided for @priceNote.
  ///
  /// In id, this message translates to:
  /// **'Harga simulasi referensi, bukan checkout atau penawaran komersial final.'**
  String get priceNote;

  /// No description provided for @connectorColor.
  ///
  /// In id, this message translates to:
  /// **'Ring Sambung: {color}'**
  String connectorColor(String color);

  /// No description provided for @charmRingAggregate.
  ///
  /// In id, this message translates to:
  /// **'Ring charm {size} ×{count}'**
  String charmRingAggregate(String size, int count);

  /// No description provided for @change.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get change;

  /// No description provided for @slogan.
  ///
  /// In id, this message translates to:
  /// **'Rancang orbitmu, wujudkan gayamu.'**
  String get slogan;

  /// No description provided for @aboutTitle.
  ///
  /// In id, this message translates to:
  /// **'Tentang ORBIÉ'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In id, this message translates to:
  /// **'ORBIÉ adalah merek aksesori bag charm modular. Kamu merakit sendiri base, rantai, dan charm. Harga dan gambar di aplikasi ini adalah referensi digital.'**
  String get aboutBody;

  /// No description provided for @brandInstagram.
  ///
  /// In id, this message translates to:
  /// **'Instagram {handle}'**
  String brandInstagram(String handle);

  /// No description provided for @copyValue.
  ///
  /// In id, this message translates to:
  /// **'Salin {value}'**
  String copyValue(String value);

  /// No description provided for @copied.
  ///
  /// In id, this message translates to:
  /// **'Disalin'**
  String get copied;

  /// No description provided for @copyright.
  ///
  /// In id, this message translates to:
  /// **'© 2026 ORBIÉ'**
  String get copyright;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
