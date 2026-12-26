# PRD — ORBIÉ Mobile App (DIY Bag Charm Configurator — Non-3D)

- **Versi Dokumen:** 1.0 (Mobile Adaptation — Android-First, Pre-Backend)
- **Sumber Baseline:** Notebook FP (`real-assets-v1@1.0.0`, `fixtureVersion: 2.0.0`, `designSchemaVersion: 3`, `CR-SAVE-01/02`)
- **Platform Target:** Mobile App — Flutter (Dart), prioritas **Android** terlebih dahulu
- **Fase Implementasi:** Layout Statis + Interaksi Visual + Data Dummy Terisolasi (siap disambungkan ke Backend di fase berikutnya)
- **Dokumen Pendamping Wajib:** `DESIGN.md` (di direktori proyek) & Desain Framer (diakses via Framer MCP)

---

## 1. Ringkasan Produk & Identitas Merek

**ORBIÉ** adalah merek *Direct-to-Consumer (D2C)* aksesori **DIY Bag Charm modular** untuk pasar konsumen muda Indonesia (Gen-Z & dewasa muda 17–25 tahun).

### 1.1 Adaptasi Khusus Versi Mobile (Non-3D)
Berbeda dengan konfigurator desktop-web yang menggunakan viewport 3D (`.glb`), versi aplikasi mobile ini **TIDAK memuat 3D renderer, mesh GLB, atau kontrol kamera 3D (Orbit/Zoom/Reset)**. Pengguna tetap dapat merakit dan mengkustomisasi bag charm secara penuh melalui antarmuka 2D terstruktur:
- **Panel Komposisi Aktif (2D):** Menampilkan komponen struktural terpasang (*Base*, *Connector*, *Rantai*) lengkap dengan indikator warna (*color swatch*) dan harga simulasi.
- **Indikator Slot Charm Digital:** Menampilkan charm yang terpasang beserta sisa slot kosong secara eksplisit (mis. `1/8`, `0/8`, `4/4`) agar pengguna langsung memahami kapasitas rantai tanpa pratinjau 3D.
- **Katalog 3 Tab & Inspector:** Pemilihan *Base*, *Rantai*, dan *Charm*, pengaturan warna, serta kalkulasi estimasi harga IDR secara real-time.

### 1.2 Identitas Merek & Aturan Copywriting
- **Penulisan Nama Merek:** Selalu tulis **ORBIÉ** (huruf kapital dengan aksen akut pada **É**) di seluruh teks UI. Nama folder/kode ASCII tetap `orbie`.
- **Aturan Logo:** Rasio aspek logo (`header` & `icon`) wajib dikunci (dilarang *stretch*/pipihkan), dilarang menghilangkan aksen **É**, dan dilarang menambah *heavy drop shadow* atau *outline* buatan.
- **Persona Suara:** *Playful Creator × Supportive Bestie*.
  - Gunakan sapaan akrab namun sopan: **"kamu"** (ID) / **"you"** (EN).
  - Gunakan kata kerja aktif (*racik, pilih, pasang, tukar, simpan, hapus*).
  - Label tombol ringkas (2–4 kata), pesan umpan balik maksimal 1–2 kalimat.
  - **Dilarang** menampilkan pesan error teknis mentah (mis. `Error 400`, `NullPointer`, `Schema mismatch`) tanpa penjelasan ramah pengguna.
  - **Dilarang** menggunakan emoji berlebihan di dalam workspace inti.
- **Bilingual (ID / EN):**
  - Default kunjungan pertama: **Bahasa Indonesia (ID)**.
  - Tersedia sakelar bahasa **ID | EN** yang terlihat jelas.
  - Pada satu waktu hanya menampilkan satu bahasa aktif (jangan menampilkan label ID dan EN berdampingan secara ganda pada kontrol ringkas).
  - Pergantian bahasa **tidak boleh** mengubah *semantic state*, komposisi desain, identitas produk, atau payload tersimpan.
  - Antisipasi teks Bahasa Indonesia yang 15–25% lebih panjang daripada Bahasa Inggris agar tidak terpotong (*overflow/truncation*) di layar Android sempit.

---

## 2. Ruang Lingkup & Batasan Produk (Scope Boundaries)

### 2.1 Termasuk dalam Scope (In-Scope)
1. Seluruh halaman, overlay, bottom sheet, dan dialog sesuai desain Framer yang selaras dengan `DESIGN.md`.
2. Katalog komponen 3 tab (*Base*, *Rantai*, *Charm*) dengan total 10 *runtime options* (9 kartu yang dapat dipilih pelanggan + 1 *Connector* struktural).
3. Perakitan & mutasi desain: *Swap Base*, *Swap Chain*, *Add Charm*, *Remove Leaf Charm*, dan *Ubah Warna* per instance.
4. Ringkasan komposisi, pelacakan kapasitas slot digital dinamis (`6` / `8` / `4`), dan kalkulasi estimasi harga simulasi IDR.
5. Penyimpanan desain lokal **5 slot tetap (Slot 1–5)** menggunakan skema **Saved-Design v3** (dengan data dummy/in-memory atau local mock repository pada fase pre-backend).
6. Pemberitahuan *Reference-Only* (MVP-D06) dan pembedaan status validasi (MVP-D08).

### 2.2 Di Luar Scope Fase Ini (Strict Exclusions)
- **Tidak ada** 3D engine / renderer `.glb` / kontrol kamera 3D.
- **Tidak ada** sistem akun, login, registrasi, atau autentikasi pengguna.
- **Tidak ada** keranjang belanja (*cart*), *checkout*, pembayaran, pemesanan, pelacakan pengiriman, atau klaim stok fisik nyata.
- **Tidak ada** backend/server database aktif, cloud sync lintas perangkat, atau admin panel.
- **Tidak ada** klaim kecocokan fisik, toleransi manufaktur, kapasitas beban, atau kelayakan perakitan DIY.
- **Tidak ada** fitur *repositioning drag-and-drop* bebas, *autosave* diam-diam, *silent overwrite*, atau penambahan SKU artisan di luar katalog baseline.

*(Catatan Konflik Framer: Jika desain Framer memuat halaman pendukung tambahan di luar workspace inti—misalnya onboarding, beranda/home, atau navigasi tambahan—implementasikan tata letak UI-nya sesuai Framer, tetapi tetap patuhi aturan non-commerce dan isolasi data dummy di atas, lalu konfirmasikan ke pemilik proyek saat fase audit.)*

---

## 3. Kontrak Data, Katalog Produk & Starter Baseline

### 3.1 Identitas Kontrol Baseline
| Field | Nilai Wajib |
|---|---|
| `starterId` | `bag-charm-real-asset-starter` |
| `fixtureVersion` | `2.0.0` |
| `catalogId` | `real-assets-v1` |
| `catalogVersion` | `1.0.0` |
| `designSchemaVersion` | `3` (integer) |

### 3.2 Komposisi Starter Default
Saat pengguna masuk ke workspace untuk pertama kali (tanpa membuka desain tersimpan):
- **Base (`instance-base`):** `base-03-heart-carabiner` — warna `hitam` (Rp 2.500)
- **Connector (`instance-connector`):** `connector-01-jump-ring` — warna `abu-abu` (estimasi Rp 70)
- **Chain (`instance-chain`):** `chain-01-metal-extender-70mm` — warna `silver` (Rp 350)
- **Jumlah Awal:** 3 komponen struktural, 2 koneksi struktural, 0 charm dekoratif, **0/8 slot digital terisi**.
- **Total Harga Simulasi Awal:** **Rp 2.920** (Rp 2.500 + Rp 70 + Rp 350).
  - Contoh verifikasi: Setelah menambah 1× `charm-03-mini-star` (Rp 400) → **1/8 slot**, total simulasi menjadi **Rp 3.320**.

### 3.3 Daftar Lengkap Komponen Katalog (`real-assets-v1@1.0.0`)
Total **10 runtime product IDs** pada 4 peran (**9 kartu tampil di katalog pelanggan**; Connector bersifat struktural dan hanya dapat diinspeksi/diubah warnanya dari Komposisi Aktif).

> **Penting:** Token `colorId` (mis. `hitam`, `abu-abu`, `birel`, `silver`, `gold`, `rose-gold`) adalah identifier eksak—**dilarang** menerjemahkan atau menormalisasi ID tersebut di layer data.

| Role | Product ID | Nama (ID / EN) | Harga Simulasi | Spesifikasi Referensi (Ukuran & Bahan) | `allowedColors` (Token & Label ID) | `defaultColorId` | Kapasitas Slot / Aksi |
|---|---|---|---|---|---|---|---|
| **Base** | `base-01-star-ring` | Base Ring Bintang / Star Split Ring Base | Rp 1.500 | 35 × 30 mm, tebal 3 mm • Zinc Alloy | `hitam` (Hitam), `putih` (Putih), `merah` (Merah), `pink` (Pink), `kuning` (Kuning) | `hitam` | Anchor: `lower-eye` • Aksi: **Ganti Base** |
| **Base** | `base-02-round-spring-ring` | Base Ring Kait Bulat / Round Spring Ring Base | Rp 1.300 | Ø luar 23,5 mm, Ø dalam 16,5 mm, tebal 3 mm • Zinc Alloy | `hitam` (Hitam), `putih` (Putih), `merah` (Merah), `pink` (Pink), `kuning` (Kuning), `hijau` (Hijau), `emas` (Emas) | `hitam` | Anchor: `lower-eye` • Aksi: **Ganti Base** |
| **Base** | `base-03-heart-carabiner` | Base Carabiner Hati / Heart Carabiner Base | Rp 2.500 | 41 × 44 mm, tebal kawat 4,6 mm, ±5 g • Zinc Alloy | `hitam` (Hitam), `putih` (Putih), `merah` (Merah), `pink` (Pink), `kuning` (Kuning), `hijau` (Hijau), `emas` (Emas), `ungu` (Ungu), `birel` (Birel), `coklat` (Coklat) | `hitam` | Anchor: `lower-eye` • Aksi: **Ganti Base** |
| **Connector** *(Struktural)* | `connector-01-jump-ring` | Ring Sambung / Jump Ring (8 mm) / Open Jump Ring (8 mm) | Rp 70 *(est. dari Rp 3.200/10 gr)* | Ø luar 8 mm, tebal 1,2 mm (Ø dalam ±5,6 mm) • Besi | `abu-abu` (Abu-abu), `emas` (Emas), `merah` (Merah), `biru` (Biru), `pink` (Pink), `hijau` (Hijau), `oren` (Oren), `putih` (Putih) | `abu-abu` | Struktural (non-katalog swap) • Aksi: **Inspect & Ubah Warna** |
| **Chain** | `chain-01-metal-extender-50mm` | Rantai Besi 50 mm / Metal Extender Chain (50 mm) | Rp 350 | Mata rantai 5,5 × 3,5 mm, panjang 50 mm • Besi | `silver` (Silver), `gold` (Gold), `rose-gold` (Rose Gold) | `silver` | **6 slot digital** (`link-01`..`link-06`) • Aksi: **Ganti Rantai** |
| **Chain** | `chain-01-metal-extender-70mm` | Rantai Besi 70 mm / Metal Extender Chain (70 mm) | Rp 350 | Mata rantai 5,5 × 3,5 mm, panjang 70 mm • Besi | `silver` (Silver), `gold` (Gold), `rose-gold` (Rose Gold) | `silver` | **8 slot digital** (`link-01`..`link-08`) • Aksi: **Ganti Rantai** |
| **Chain** | `chain-02-plastic-oval` | Rantai Oval Plastik (4-Link) / Plastic Oval Link Chain (4-Link) | Rp 450 | Panjang 25 mm, lebar link 7 mm, tebal 1,5 mm • Plastik ABS | `hitam` (Hitam), `putih` (Putih), `merah` (Merah), `pink` (Pink), `kuning` (Kuning) | `putih` | **4 slot digital** (`link-01`..`link-04`) • Aksi: **Ganti Rantai** |
| **Charm** | `charm-01-double-starburst` | Charm Bintang Kilau Ganda / Double Starburst Charm | Rp 900 | 35 × 12 mm • Besi / Zinc Alloy | `silver` (Silver — tetap) | `silver` | Anchor: `top-bail` • Aksi: **+ Tambah Charm** |
| **Charm** | `charm-02-crescent-moon-star` | Charm Bulan Sabit & Bintang / Crescent Moon & Star Charm | Rp 600 | 20 × 16 mm • Besi / Zinc Alloy | `silver` (Silver — tetap) | `silver` | Anchor: `top-bail` • Aksi: **+ Tambah Charm** |
| **Charm** | `charm-03-mini-star` | Charm Bintang Mini / Mini Star Charm | Rp 400 | 12 × 9 mm • Besi / Zinc Alloy | `silver` (Silver — tetap) | `silver` | Anchor: `top-bail` • Aksi: **+ Tambah Charm** |

---

## 4. Persyaratan Fungsional & Aturan Domain

### FR-01: Startup & Fail-Closed Loading (`UX-S01`, `UX-S02`)
- Saat startup, sistem memuat katalog dan starter baseline.
- Selama memuat, tampilkan state loading dan nonaktifkan seluruh tombol mutasi.
- Jika data katalog/starter hilang, rusak, atau tidak valid, masuk ke state **Blocked** dengan pesan jelas; **dilarang** menampilkan desain parsial atau fallback diam-diam.

### FR-02: Katalog 3 Tab & Seleksi Sementara (`UX-S03`)
- Katalog dibagi ke 3 tab: **Base (3)**, **Rantai (3)**, dan **Charm (3)**.
- Mengetuk kartu di katalog **hanya** melakukan seleksi sementara (*transient selection*) untuk menampilkan detail di Inspector (`"[Nama Item] dipilih. Belum ditambahkan."`).
- Komposisi desain **tidak berubah** sampai pengguna menekan tombol aksi eksplisit (`Ganti Base`, `Ganti Rantai`, atau `+ Tambah Charm`).
- Seleksi kartu katalog dan seleksi komponen aktif (*instance*) harus dibedakan secara state.

### FR-03: Tambah Charm & Okupansi Slot Digital (`UX-S04`)
- Menekan **+ Tambah Charm** memvalidasi kapasitas slot rantai aktif (`chain-01-metal-extender-50mm` = 6, `chain-01-metal-extender-70mm` = 8, `chain-02-plastic-oval` = 4).
- Kapasitas slot wajib dibaca secara dinamis dari definisi rantai aktif, **bukan** angka hardcoded `6`.
- Penambahan charm menempati **slot kosong pertama secara berurutan** (`link-01`, `link-02`, dst.). Satu charm per anchor/slot.
- Saat slot penuh (`8/8`, `6/6`, `4/4`), tolak aksi secara atomik tanpa mengubah komposisi aktif, dan tampilkan pesan penolakan di dekat pemicu.

### FR-04: Ganti Base & Ganti Rantai secara Atomik (`UX-S05`, `UX-S06`)
- **Ganti Base:** Mengganti `productId` pada `instance-base` dengan mempertahankan Connector, Rantai, dan seluruh Charm terpasang.
- **Ganti Rantai:** Memvalidasi jumlah charm terpasang terhadap kapasitas rantai target:
  - Jika jumlah charm terpasang lebih kecil atau sama dengan kapasitas rantai target: commit pergantian rantai dan petakan ulang slot secara stabil dari indeks awal.
  - Jika jumlah charm terpasang melebihi kapasitas rantai target (contoh: 5 charm terpasang lalu memilih Rantai Oval Plastik 4-Link): **tolak secara atomik**, desain aktif tidak berubah sama sekali, jangan membuang charm secara otomatis, dan jelaskan alasan penolakan (jumlah charm vs kapasitas slot target).

### FR-05: Varian Warna per Instance (`UX-S07`)
- Saat pengguna memilih instance **Base**, **Connector**, atau **Rantai** pada Komposisi Aktif, tampilkan pemilih *color swatch* berbentuk kapsul (*pill*) yang **wajib memiliki label teks warna terlihat** (jangan hanya lingkaran warna tanpa teks).
- Perubahan warna hanya diizinkan jika `colorId` termasuk dalam `allowedColors` produk terkait.
- Untuk instance **Charm**, tampilkan informasi finish tetap **`Silver`** (tidak bisa diubah ke warna lain).

### FR-06: Safe Leaf Removal — Aturan MVP-D07 (`UX-S08`)
- Hanya **charm dekoratif (leaf)** tanpa *dependent child* yang boleh menampilkan tombol **Hapus**.
- Komponen struktural (**Base**, **Connector**, **Rantai**) dilindungi dan **dilarang** menampilkan kontrol hapus.
- Penolakan penghapusan tidak boleh memicu *cascade delete* atau mutasi parsial.

### FR-07: Kalkulasi Harga Simulasi IDR & Disclaimer (`MVP-REQ-12`, `MVP-REQ-15`)
- Harga per komponen dan **Total Simulasi (IDR)** dihitung secara deterministik hanya dari state komposisi yang sudah *committed* (Base + Connector + Rantai + seluruh Charm terpasang).
- Harga tidak dihitung ulang dari item yang baru dipilih sementara (*uncommitted*).
- Wajib menampilkan disclaimer tepat di bawah total harga:
  - **ID:** *"Harga simulasi referensi — bukan checkout atau penawaran komersial final."*
  - **EN:** *"Simulated reference pricing only — not checkout or final commercial offer."*
- Wajib menampilkan **Reference-Only Notice (MVP-D06)** di ruang kerja yang menegaskan bahwa pratinjau, item katalog, dan aturan koneksi bersifat referensi desain digital (bukan bukti ketersediaan produk nyata, dimensi/kecocokan fisik, kekuatan, atau kelayakan manufaktur).

### FR-08: Pembedaan Status Validasi — Aturan MVP-D08
Di lapisan domain internal, pertahankan pembedaan 4 hasil fixture dan 1 respons kapabilitas (teks UI boleh dilokalkan ke ID/EN tanpa mengubah makna):
1. `SUPPORTED BY THIS REFERENCE FIXTURE`
2. `NOT REPRESENTED BY THIS FIXTURE`
3. `INSUFFICIENT INFORMATION`
4. `KNOWN MISMATCH UNDER FIXTURE RULES`
5. `NOT SUPPORTED BY THIS DEMONSTRATOR` *(respons batas kapabilitas terpisah, bukan status kompatibilitas kelima)*

---

## 5. Persistensi Desain Lokal 5 Slot & Kontrak Saved-Design v3 (`CR-SAVE-01/02`)

### 5.1 Aturan 5 Slot Tetap (Slot 1–5)
- Pengguna dapat menyimpan hingga **5 desain lokal** dengan nomor slot tetap `1` sampai `5` (indikator `n/5`).
- Metadata slot (disimpan di luar payload v3): `slotId` (1–5), `displayName` (plain text trim, rekomendasi maks. 60 karakter; jika kosong otomatis `Desain Slot [n]` / `Design Slot [n]`; nama duplikat diizinkan), `thumbnail` (opsional / placeholder lokal), `lastSavedAt` (waktu aktual setelah commit), dan `revisionToken`.
- **Simpan Perubahan (F11):** Hanya aktif jika desain aktif terhubung ke suatu slot (*linked slot*) dan memiliki perubahan belum disimpan (*dirty*). Memperbarui slot terkait secara atomik.
- **Simpan sebagai Desain Baru (F08):**
  - Jika ada slot kosong di antara 1–5 → otomatis isi **slot kosong nomor terkecil** tanpa konfirmasi timpa.
  - Jika semua 5 slot terisi (`5/5`) → tampilkan pemilihan slot target + **Dialog Konfirmasi Timpa (*Overwrite Confirmation*)** (`Batal` / `Ganti`). Pembatalan wajib menjaga seluruh slot tetap utuh.
- **Buka Desain Tersimpan (F09):**
  - Jika desain aktif memiliki perubahan belum disimpan (*dirty*), tampilkan **Dirty Guard Dialog** dengan tepat 3 opsi: **Batal** | **Lanjut tanpa menyimpan** | **Simpan dahulu**.
  - Validasi penuh 5 field identitas/versi + `colorId` + graph sebelum me-restore. Jika payload corrupt/v1/v2/mismatch → tolak restore tanpa migrasi otomatis dan pertahankan desain aktif.
- **Hapus Desain Tersimpan (F10):**
  - Wajib melalui dialog konfirmasi yang menyebut nomor slot dan nama desain.
  - Menghapus slot **tidak menggeser** nomor slot lainnya.
  - Jika slot yang dihapus adalah slot yang sedang terhubung dengan desain aktif, lepas tautannya (*unlink*) tanpa menghapus komposisi yang sedang dikerjakan pengguna.

### 5.2 Kontrak Exact JSON Schema Saved-Design v3
Payload desain tersimpan WAJIB memiliki **tepat 7 top-level keys**, tanpa field tambahan (jangan menyimpan bahasa UI, state seleksi sementara, atau total harga di dalam payload ini—harga selalu dihitung ulang saat restore):

```json
{
  "designSchemaVersion": 3,
  "starterId": "bag-charm-real-asset-starter",
  "fixtureVersion": "2.0.0",
  "catalogId": "real-assets-v1",
  "catalogVersion": "1.0.0",
  "instances": [
    { "id": "instance-base", "productId": "base-03-heart-carabiner", "colorId": "hitam" },
    { "id": "instance-connector", "productId": "connector-01-jump-ring", "colorId": "abu-abu" },
    { "id": "instance-chain", "productId": "chain-01-metal-extender-70mm", "colorId": "silver" }
  ],
  "attachments": [
    {
      "parentInstance": "instance-base",
      "parentAnchor": "lower-eye",
      "childInstance": "instance-connector",
      "childAnchor": "inner",
      "rotationOffset": [0, 0, 0, 1]
    },
    {
      "parentInstance": "instance-connector",
      "parentAnchor": "outer",
      "childInstance": "instance-chain",
      "childAnchor": "top-end",
      "rotationOffset": [0, 0, 0, 1]
    }
  ]
}
```

---

## 6. Inventaris State UI & Kamus Microcopy Bilingual

### 6.1 Inventaris State & Overlay (`UX-S01`–`UX-S17`)
| Kode | State / Overlay | Kondisi Inti |
|---|---|---|
| `UX-S01` | Loading / Blocked | Loader saat inisialisasi; blocking screen bila data katalog/starter rusak |
| `UX-S02` | Workspace Ready (Starter) | Notice reference-only, default ID, komposisi awal 0/8 slot, Rp 2.920 |
| `UX-S03` | Catalog Item Selected | Item terpilih di tab Base/Rantai/Charm, CTA eksplisit, belum commit |
| `UX-S04` | Add Charm Result | Feedback sukses (`link-01`), atau ditolak karena slot penuh (`8/8`, `6/6`, `4/4`) |
| `UX-S05` | Swap Base Result | Komposisi & harga terupdate; atau penolakan menjaga state |
| `UX-S06` | Swap Chain Result | Kapasitas slot berubah; atau ditolak jika jumlah charm melebihi kapasitas target |
| `UX-S07` | Instance Selected + Color | Swatch berlabel untuk Base/Connector/Rantai; fixed `Silver` untuk Charm |
| `UX-S08` | Remove Charm Result | Leaf charm terhapus; struktural terlindungi tanpa tombol hapus |
| `UX-S09` | Save State | Idle / Saving / Saved / Failed (hanya sukses setelah transaksi commit) |
| `UX-S10` | Overwrite Confirmation (`5/5`) | Pilih slot target + konfirmasi `Batal` / `Ganti` |
| `UX-S11` | Reopen Result | Sukses restore, slot kosong, atau restore ditolak (mismatch/corrupt) |
| `UX-S12` | Language Switch | Pergantian ID ↔ EN setara tanpa mengubah state desain |
| `UX-S15..17` | Saved Designs List & Dirty Guard | Daftar 5 slot (`n/5`), konfirmasi hapus slot, dialog *dirty guard* 3 opsi |

### 6.2 Kamus Label & Microcopy Baku (ID / EN)
| Konteks | Bahasa Indonesia (Default) | English (Secondary) |
|---|---|---|
| Aksi Tambah Charm | `+ Tambah Charm` | `+ Add Charm` |
| Aksi Ganti Base / Rantai | `Ganti Base` / `Ganti Rantai` | `Swap Base` / `Swap Chain` |
| Aksi Hapus | `Hapus` | `Remove` |
| Aksi Simpan | `Simpan Perubahan` / `Simpan sebagai Desain Baru` | `Save Changes` / `Save as New Design` |
| Aksi Buka Tersimpan | `Buka Desain Tersimpan` | `Open Saved Designs` |
| Dialog Dirty Guard | `Batal` / `Lanjut tanpa menyimpan` / `Simpan dahulu` | `Cancel` / `Continue without saving` / `Save first` |
| Seleksi Sementara | `"[Nama] dipilih. Belum ditambahkan."` | `"[Name] selected. Not added yet."` |
| Empty State Charm | `"Rantaimu masih kosong. Pilih charm favoritmu untuk mulai merakit!"` | `"Your chain is ready. Pick your favorite charm to start building!"` |
| Slot Penuh | `"Tidak ada slot digital kosong. Desain tidak berubah."` | `"No free digital slot. Design unchanged."` |
| Gagal Ganti Rantai | `"Rantai target hanya memiliki [X] slot digital; [Y] charm terpasang. Desain tidak berubah."` | `"Target chain only has [X] digital slots; [Y] charms attached. Design unchanged."` |
| Belum Ada Simpanan | `"Belum ada desain tersimpan di perangkat ini."` | `"No saved designs on this device yet."` |
| Restore Ditolak | `"Versi atau identitas desain tidak cocok. Desain saat ini tetap aman."` | `"Design version or identity mismatch. Your current design is preserved."` |
| Notice Reference-Only | `"Hanya referensi desain digital — bukan checkout, stok nyata, atau klaim kecocokan fisik."` | `"Digital design reference only — not checkout, live stock, or physical fit guarantee."` |

---

## 7. Persyaratan Teknis & Arsitektur Flutter (Android-First)

### 7.1 Target Platform & Prioritas Visual
- **Prioritas Android:** Uji responsivitas pada viewport Android sempit (`360×800 dp`) hingga layar standar/besar (`412×915 dp`), hormati `SafeArea` dan *system navigation bar* Android, serta pastikan nol `RenderFlex overflow`.
- **Fase Layout Statis Terlebih Dahulu:** Prioritaskan akurasi tata letak statis 1:1 terhadap Framer & `DESIGN.md`, netralkan perilaku generik Material 3 (`surfaceTintColor`, elevation bawaan, ripple default). Animasi kompleks ditunda ke fase berikutnya.
- **Aset Brand:** Gunakan file `header` dan `icon` brand ORBIÉ yang tersedia di proyek lokal (jangan menggambar ulang logo memakai teks polos atau ikon generik).

### 7.2 Aturan Wajib: Isolasi Data Dummy 100% Mudah Dihapus (Zero-Coupling Mock Layer)
Karena backend akan diintegrasikan pada tahap berikutnya, struktur kode Flutter wajib memisahkan kontrak domain dan data dummy secara ketat:
1. **Domain Layer (`lib/domain/`):**
   - Berisi `entities/` (Model murni Dart: `CatalogProduct`, `ColorVariant`, `DesignInstance`, `DesignAttachment`, `SavedDesignV3`, `SavedSlotRecord`, `ValidationOutcome`) dan `repositories/` (`abstract class CatalogRepository`, `abstract class DesignRepository`).
   - Dilarang memiliki dependensi ke UI widget maupun data dummy.
2. **Mock Layer Terisolasi (`lib/data/mock/`):**
   - **SELURUH** data dummy (daftar 10 komponen katalog, starter default, contoh slot tersimpan dummy, dan implementasi `MockCatalogRepository` / `MockDesignRepository`) WAJIB berada **hanya di dalam folder `lib/data/mock/`**.
   - **DILARANG KERAS** menaruh array/map data dummy secara hardcoded di dalam file screen, widget, atau state controller.
3. **Single Swap Point (`lib/core/di/`):**
   - Registrasi implementasi repository dilakukan di **satu file pusat** (mis. `lib/core/di/repositories_provider.dart` atau `service_locator.dart`).
   - **Kriteria Migrasi Backend:** Saat backend siap, developer cukup **menghapus seluruh folder `lib/data/mock/`**, menambahkan implementasi `lib/data/remote/`, dan mengganti binding di 1 file registrasi tanpa perlu memodifikasi kode UI/screen sama sekali.

### 7.3 Kriteria Penerimaan Fase Pre-Backend (Acceptance Checklist)
- [ ] `flutter analyze` selesai dengan **0 error dan 0 warning**.
- [ ] Seluruh halaman dari desain Framer terimplementasi dengan navigasi aktif dan bebas `RenderFlex overflow` di layar Android `360 dp` dan `412 dp`.
- [ ] Starter awal menampilkan `0/8` slot dan total simulasi `Rp 2.920`; menambah `Mini Star` mengubah state menjadi `1/8` slot dan `Rp 3.320`.
- [ ] Mengetuk kartu katalog tidak langsung mengubah komposisi sebelum tombol aksi eksplisit ditekan.
- [ ] Ganti rantai ke kapasitas lebih kecil dari jumlah charm terpasang ditolak tanpa mengubah desain aktif.
- [ ] Komponen struktural (Base, Connector, Rantai) tidak memiliki tombol hapus; hanya charm *leaf* yang dapat dihapus.
- [ ] Sakelar bahasa **ID | EN** mengganti seluruh teks UI tanpa merusak layout atau mereset desain.
- [ ] Penghapusan folder `lib/data/mock/` hanya memunculkan error kompilasi di 1 file binding DI (nol import `data/mock` di file UI/screen).