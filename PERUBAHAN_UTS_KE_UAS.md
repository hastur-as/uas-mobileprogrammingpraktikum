# Ringkasan Perubahan dari UTS ke UAS (Bahan Laporan UAS)

Dokumen ini merangkum seluruh peningkatan yang dilakukan pada aplikasi **Katalog Game Gratis** dari versi **UTS** ke versi **UAS**, sesuai ketentuan tugas akhir mata kuliah Pemrograman Mobile.

## 1. Perbandingan Halaman (Pages / Routes)

| Aspek | Versi UTS | Versi UAS |
| --- | --- | --- |
| Jumlah halaman | 2 halaman (`HomePage`, `DetailPage`) | 6 halaman (`MainShell`, `HomePage`, `DetailPage`, `GiveawayPage`, `FavoritesPage`, `NotificationsPage`, `SettingsPage`) |
| Navigasi utama | `HomePage` langsung sebagai `initialRoute` + Named Route `/detail` | `MainShell` dengan `NavigationBar` (4 tab: **Katalog**, **Giveaway**, **Favorit**, **Preferensi**) + Named Route `/detail` dan `/notifications` |

## 2. Perubahan & Penambahan Fitur

1. **Penambahan Halaman Dinamis Baru — Giveaway & Promo Game (`GiveawayPage`)**
   - Mengambil data dinamis dari API publik **GamerPower** (`https://www.gamerpower.com/api/giveaways`).
   - Mendukung pencarian judul promo, filter platform (`Semua`, `PC`, `Steam`, `Epic Games`, `Android`, `DRM-Free`), *pull-to-refresh*, serta *bottom sheet* detail promo berisi nilai harga asli, jumlah klaim, instruksi klaim, tombol **Klaim Sekarang** (`url_launcher`), dan tombol **Ingatkan** (memicu notifikasi).

2. **Penambahan Halaman Baru — Favorit & Catatan Game (`FavoritesPage`)**
   - Tab **Favorit**: Menyimpan game favorit pengguna secara persisten menggunakan `SharedPreferences` lengkap dengan badge jumlah favorit di `NavigationBar`.
   - Tab **Catatan (CRUD Lokal)**: Pengguna dapat membuat (**Create**), melihat (**Read**), mengubah (**Update**), dan menghapus (**Delete**) catatan review singkat serta rating bintang 1–5 untuk setiap game.

3. **Penambahan Halaman Baru — Pusat Notifikasi (`NotificationsPage`) & Notifikasi Sistem**
   - Menggunakan `flutter_local_notifications` dan `timezone` untuk menampilkan notifikasi lokal Android secara langsung maupun terjadwal (*scheduled reminder*).
   - Dilengkapi tombol lonceng dengan badge jumlah notifikasi belum dibaca di AppBar (`NotificationBellButton`).
   - Memiliki tombol aksi uji: **Kirim Sekarang**, **Pengingat 5 Detik**, dan **Cek Promo API** (mengambil promo terbaru dari API lalu mengirim notifikasi).

4. **Penambahan Halaman Baru — Preferensi & Deteksi Lokasi GPS (`SettingsPage`)**
   - Menggunakan `geolocator` dan `geocoding` untuk mengambil koordinat GPS perangkat dan melakukan *reverse geocoding* (kelurahan/kecamatan, kota, negara) serta menampilkan rekomendasi server game terdekat (mis. `Asia Tenggara (SEA / Singapore)`).
   - Lokasi yang terdeteksi juga ditampilkan secara dinamis pada banner di halaman Beranda (`HomePage`).
   - Menyediakan pengaturan **Mode Gelap (Dark Mode)** yang mengubah tema aplikasi secara real-time dan tersimpan lokal.

5. **Peningkatan Halaman Beranda (`HomePage`)**
   - Menambahkan filter **Platform** (`all`, `pc`, `browser`) dan pengurutan **Sort By** (`relevance`, `release-date`, `popularity`, `alphabetical`) langsung ke parameter API FreeToGame.
   - Menambahkan **Pull-to-Refresh** (`RefreshIndicator`), tombol **Pilih Game Acak** (*Random Pick*), dan tombol favorit cepat di setiap kartu `GameItem`.

6. **Peningkatan Informasi Halaman Detail (`DetailPage`)**
   - Menambahkan badge **Status** game (`Live`, dll.).
   - Menambahkan kartu **Minimum System Requirements** (`OS`, `Processor`, `Memory`, `Graphics`, `Storage`) dari endpoint `/api/game?id=...`.
   - Menambahkan tombol **Buka Situs Game** (`url_launcher`), **Salin Link**, tombol **Favorit**, serta kartu **Catatan & Rating Pribadi** langsung di halaman detail.

## 3. Penambahan Package di `pubspec.yaml`

| Package | Versi UTS | Versi UAS | Fungsi |
| --- | --- | --- | --- |
| `http` | `^1.6.0` | `^1.6.0` | Permintaan HTTP GET ke API FreeToGame & GamerPower |
| `shared_preferences` | - | `^2.5.6` | Menyimpan favorit, catatan game, tema gelap, lokasi, dan riwayat notifikasi |
| `flutter_local_notifications` | - | `^23.0.4` | Menampilkan notifikasi lokal Android instan dan terjadwal |
| `timezone` | - | `^0.11.2` | Penjadwalan waktu notifikasi sesuai zona waktu lokal |
| `geolocator` | - | `^14.1.2` | Mengakses koordinat GPS perangkat |
| `geocoding` | - | `^5.0.1` | *Reverse geocoding* koordinat menjadi alamat (kecamatan, kota, negara) |
| `url_launcher` | - | `^6.3.3` | Membuka tautan situs game dan halaman klaim giveaway di browser |
| `intl` | - | `^0.20.3` | Pemformatan tanggal dan waktu |

## 4. Perbaikan Konfigurasi Android & Pengujian
- Menambahkan izin `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `POST_NOTIFICATIONS`, `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, receiver penjadwalan notifikasi, dan `<queries>` URL di `AndroidManifest.xml`.
- Mengaktifkan `coreLibraryDesugaring` dan `multiDexEnabled` di `android/app/build.gradle.kts` untuk kompatibilitas `flutter_local_notifications`.
- Menghapus duplikasi berkas `MainActivity.kt` sisa template UTS dan memperbarui `test/widget_test.dart` agar mencakup pengujian model, `AppState` (favorit, CRUD catatan, notifikasi), dan tampilan navigasi utama.
