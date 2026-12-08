# Katalog Game Gratis (UAS Pemrograman Mobile)

Aplikasi mobile Flutter untuk menjelajahi daftar game gratis (*free-to-play*), memantau promo *giveaway* game aktif, menyimpan daftar favorit dan catatan pribadi, serta menerima notifikasi pengingat.

Project ini merupakan pengembangan **Ujian Akhir Semester (UAS)** yang melanjutkan project **UTS** pada mata kuliah **Pemrograman Mobile (Praktikum Mobile Programming Kelas M)**, Program Studi Teknik Informatika, UIN Maulana Malik Ibrahim Malang.

## Fitur Utama

### Fitur Lanjutan dari UTS
- **Katalog Game Dinamis (API FreeToGame)**: Menampilkan daftar game gratis (thumbnail, judul, genre, platform, tanggal rilis) menggunakan `FutureBuilder` dan `ListView.builder`.
- **Pencarian & Filter Kategori**: Pencarian judul secara *real-time* serta filter kategori (`mmorpg`, `shooter`, `strategy`, `moba`, dll.).
- **Halaman Detail Game**: Galeri screenshot horizontal, genre, platform, publisher, developer, tanggal rilis, dan deskripsi via *Named Route* dengan argumen.
- **Penanganan Status Data**: Indikator loading, tampilan error beserta tombol "Coba lagi", dan pesan saat hasil pencarian kosong.

### Fitur & Halaman Baru untuk UAS
- **Filter Dinamis Tambahan di Beranda**:
  - Filter **Platform** (`all`, `pc`, `browser`) dan **Urutkan** (`relevance`, `release-date`, `popularity`, `alphabetical`) yang langsung dikirim ke parameter API FreeToGame.
  - **Pull-to-Refresh** (`RefreshIndicator`) dan tombol **Pilih Game Acak** (*Random Pick*).
  - Tombol **Favorit cepat** langsung pada kartu game.
- **Halaman Baru 1 — Giveaway & Promo Game (`GiveawayPage`)**:
  - Mengambil daftar promo *giveaway* game/DLC gratis yang sedang aktif secara dinamis dari **API publik GamerPower** (`https://www.gamerpower.com/api/giveaways`).
  - Dilengkapi pencarian, filter platform (`PC`, `Steam`, `Epic Games`, `Android`, `DRM-Free`), nilai harga asli, jumlah klaim, instruksi klaim, tombol buka tautan klaim, dan tombol pengingat notifikasi.
- **Halaman Baru 2 — Favorit & Catatan Game (`FavoritesPage`)**:
  - Menyimpan game favorit secara persisten di penyimpanan lokal (`SharedPreferences`).
  - Fitur **CRUD Catatan & Rating Pribadi** (Tambah, Lihat, Edit, Hapus catatan + rating bintang 1–5) yang tersimpan lokal.
- **Halaman Baru 3 — Pusat Notifikasi (`NotificationsPage`)**:
  - Menampilkan riwayat notifikasi aplikasi beserta *badge* jumlah notifikasi belum dibaca di AppBar.
  - Mendukung **notifikasi lokal Android** instan maupun terjadwal (pengingat 5 detik) serta tombol pengecekan promo *giveaway* terbaru dari API.
- **Halaman Baru 4 — Preferensi & Deteksi Lokasi (`SettingsPage`)**:
  - Deteksi lokasi GPS perangkat & *reverse geocoding* (`geolocator` + `geocoding`) untuk menampilkan wilayah saat ini dan rekomendasi region server game terdekat.
  - Pengaturan **Mode Gelap (Dark Mode)** dan sakelar izin **Notifikasi Lokal Android**.
- **Peningkatan Informasi Halaman Detail (`DetailPage`)**:
  - Menampilkan badge **Status** (`Live`), kartu **Minimum System Requirements** (`OS`, `Processor`, `Memory`, `Graphics`, `Storage`), tombol **Buka Situs Game** & **Salin Link**, tombol **Favorit**, serta kartu **Catatan & Rating Pribadi**.

## Teknologi dan Package
- Flutter (`^3.47.8`) & Dart (`^3.13.7`)
- `http`: Permintaan HTTP GET ke API FreeToGame & API GamerPower
- `shared_preferences`: Penyimpanan lokal persisten (favorit, catatan CRUD, tema, lokasi, riwayat notifikasi)
- `flutter_local_notifications` & `timezone`: Notifikasi lokal Android (instan & terjadwal)
- `geolocator` & `geocoding`: Akses lokasi GPS dan *reverse geocoding* alamat
- `url_launcher`: Membuka tautan situs game & halaman klaim giveaway
- `intl`: Pemformatan tanggal dan waktu notifikasi/catatan

## Struktur Folder
```text
lib/
├─ main.dart                        # Inisialisasi AppState, NotificationService, Theme, dan Named Route
├─ models/
│  ├─ game.dart                     # Model Game & SystemRequirements (fromJson / toJson)
│  ├─ game_note.dart                # Model catatan & rating pribadi game
│  ├─ giveaway.dart                 # Model data giveaway dari API GamerPower
│  ├─ notification_item.dart        # Model item riwayat notifikasi
│  └─ screen_arguments.dart         # Argumen navigasi ke halaman Detail
├─ services/
│  ├─ game_service.dart             # Layanan HTTP API FreeToGame + penanganan error
│  ├─ giveaway_service.dart         # Layanan HTTP API GamerPower
│  ├─ local_storage_service.dart    # AppState & persistensi SharedPreferences
│  ├─ location_service.dart         # Layanan GPS & reverse geocoding
│  └─ notification_service.dart     # Layanan notifikasi lokal Android + riwayat
├─ pages/
│  ├─ main_shell.dart               # Navigasi utama Bottom NavigationBar (4 tab)
│  ├─ home_page.dart                # Beranda katalog game + filter platform/sort + random pick
│  ├─ detail_page.dart              # Detail game lengkap + system requirements + catatan
│  ├─ giveaway_page.dart            # Halaman promo & giveaway game aktif
│  ├─ favorites_page.dart           # Halaman daftar favorit & CRUD catatan game
│  ├─ notifications_page.dart       # Halaman pusat notifikasi & pengingat
│  └─ settings_page.dart            # Halaman preferensi, tema gelap, dan deteksi lokasi GPS
└─ widgets/
   ├─ game_item.dart                # Kartu item daftar game
   ├─ giveaway_item.dart            # Kartu item promo giveaway
   ├─ notification_bell_button.dart # Tombol lonceng dengan badge unread
   └─ safe_network_image.dart       # Widget gambar jaringan dengan loading & fallback error
```

## Langkah Menjalankan
1. Pastikan Flutter SDK sudah terpasang (`flutter doctor`).
2. Clone repositori ini lalu masuk ke folder project.
3. Jalankan `flutter pub get`.
4. Hubungkan emulator atau perangkat Android fisik dengan koneksi internet aktif.
5. Jalankan `flutter run`.
