# Mamyukk 🍜

**"Laper? Mamyukk aja!"**

Aplikasi mobile untuk membantu **mahasiswa, anak kos, dan anak muda** menemukan
warung makan serta tempat kuliner di sekitar lokasi mereka — lengkap dengan
harga, jarak, jam buka, peta, favorit, dan rekomendasi hemat.

> **Status: FASE 2 — FRONTEND FEATURES & LOGIC + AKUN LOKAL (selesai).**
> Belum ada backend, PHP, MySQL, XAMPP, REST API, atau hosting — sesuai batasan.
> Semua data warung masih **mock data** di sekitar Purwokerto dan **belum
> terverifikasi**. Struktur model, repository, dan service sudah disiapkan agar
> integrasi backend (Fase 3) tidak merombak UI.
> **Alur masuk:** Splash → **Landing** (Masuk / Buat akun / Lanjut sebagai tamu).
> Login & daftar berjalan **lokal di perangkat** (SharedPreferences + SHA-256
> bersalt), sesi bertahan setelah aplikasi ditutup. Fitur **Pesan** hanya untuk
> pengguna yang sudah masuk; tamu tetap bisa menjelajah & menyimpan favorit.

---

## 1. Ringkasan

| Item | Nilai |
| --- | --- |
| Nama aplikasi | Mamyukk |
| Package / applicationId | `id.mamyukk.mamyukk` |
| Versi | `1.0.0+1` (Fase 2 · Frontend + akun lokal) |
| Framework | Flutter (channel stable) + Dart 3 |
| State management | `provider` (ChangeNotifier) |
| Gaya visual | Claymorphism + playful 3D food discovery |
| Font | Plus Jakarta Sans (bundled, 5 weight) |
| Target perangkat | Android low-end → mid-range, portrait |

Hasil verifikasi terakhir:

```text
flutter analyze   → No issues found!
flutter test      → 114 test lulus (unit + widget + alur aplikasi)
```

---

### Galeri tampilan

Screenshot diambil dari build web (lebar 390 dp) hanya untuk dokumentasi; target rilis tetap Android.
File asli ada di `docs/screenshots/`.

| Splash | Onboarding | Izin lokasi | Home |
| --- | --- | --- | --- |
| ![Splash](docs/screenshots/01-splash.jpg) | ![Onboarding](docs/screenshots/02-onboarding.jpg) | ![Izin lokasi](docs/screenshots/03-izin-lokasi.jpg) | ![Home](docs/screenshots/04-home.jpg) |

| Explore | Filter | Detail warung | Mode Tanggal Tua |
| --- | --- | --- | --- |
| ![Explore](docs/screenshots/05-explore.jpg) | ![Filter](docs/screenshots/06-filter.jpg) | ![Detail](docs/screenshots/07-detail.jpg) | ![Mode Tanggal Tua](docs/screenshots/08-mode-tanggal-tua.jpg) |

| Favorit (kosong) | Profil | Tambah warung | Peta (tanpa API key) |
| --- | --- | --- | --- |
| ![Favorit](docs/screenshots/09-favorit.jpg) | ![Profil](docs/screenshots/10-profil.jpg) | ![Tambah warung](docs/screenshots/11-tambah-warung.jpg) | ![Peta](docs/screenshots/12-peta.jpg) |

| Landing (setelah splash) | Masuk | Daftar akun |
| --- | --- | --- |
| ![Landing](docs/screenshots/14-landing.jpg) | ![Masuk](docs/screenshots/15-masuk.jpg) | ![Daftar](docs/screenshots/16-daftar.jpg) |

| Form pesanan (khusus pengguna masuk) | Profil dengan akun & riwayat | Blok "Lokasi pada peta" |
| --- | --- | --- |
| ![Pesan](docs/screenshots/17-pesan.jpg) | ![Profil akun](docs/screenshots/18-profil-akun.jpg) | ![Detail lokasi](docs/screenshots/13-detail-lokasi.jpg) |

## 2. Fitur yang sudah BERFUNGSI (bukan tampilan statis)

- **Splash** dengan animasi logo + tagline, lalu otomatis lanjut:
  sudah punya sesi (akun/tamu) → onboarding/Home, belum punya → **landing**.
- **Landing page**: mascot, 3 keunggulan, tombol **Masuk**, **Buat akun baru**,
  dan **Lanjut sebagai tamu** (bisa dimatikan lewat `AppConfig.allowGuestBrowsing`).
- **Login & daftar lokal**: form divalidasi (nama 2–40 karakter, email, password
  ≥ 8 karakter, konfirmasi password), password di-hash SHA-256 + salt acak,
  pesan error Bahasa Indonesia, sesi tersimpan setelah aplikasi ditutup
  (tanpa server — lihat bagian 12).
- **Pesan makanan**: pilih jumlah porsi (1–10) + catatan, estimasi total
  dihitung ulang, pesanan disimpan sebagai draft lokal dan muncul di
  **Profil → Pesanan saya**. Hanya untuk pengguna yang sudah masuk; pengguna
  tamu melihat ajakan masuk/daftar.
- **Onboarding** 3 halaman (terdekat → budget → jelajah) dengan `PageView`,
  indikator halaman, tombol *Lewati*.
- **Izin lokasi**: minta izin via `geolocator`, tangani `denied`,
  `deniedForever`, GPS nonaktif, timeout, serta fallback **lokasi demo
  Purwokerto**.
- **Home**: sapaan sesuai jam, info lokasi, search, kategori, aksi cepat,
  section "Di sekitarmu" (urut jarak), "Rekomendasi buat kamu", "Ramah kantong",
  banner **Mode Tanggal Tua**.
- **Explore**: pencarian lokal (debounce 250 ms), filter kategori, filter harga,
  filter radius, sorting (terdekat / termurah / rating), reset filter, empty state.
- **Peta**: `google_maps_flutter` dengan marker warung + marker lokasi pengguna,
  tombol current location, bottom card saat marker dipilih. Tanpa API key →
  placeholder konfigurasi yang jujur (bukan peta palsu).
- **Detail warung**: foto, nama, kategori, rating, alamat, jam operasional +
  status buka/tutup, kisaran harga, deskripsi, tag, favorit, petunjuk arah
  (membuka Google Maps via `url_launcher`).
- **Favorit**: tambah/hapus (ikon hati & swipe-to-remove), tersimpan lokal di
  `SharedPreferences`, empty state, hapus semua.
- **Mode Tanggal Tua**: pilih budget (Rp 8rb/10rb/15rb/20rb), rekomendasi
  "paling worth it", daftar warung hemat, tips, desain berbeda namun konsisten.
- **Tambah warung**: form dengan validasi frontend lengkap (nama, alamat,
  kategori, deskripsi, harga min/maks + cek silang, latitude/longitude,
  foto), tombol "Ambil dari lokasi saya", hasil disimpan ke state lokal.
- **Profil**: kartu akun (nama + email + tombol **Keluar**, atau tombol
  **Masuk/Daftar** bila masih tamu), riwayat pesanan lokal, ubah nama, status &
  pengaturan lokasi, toggle preferensi, kelola favorit, tentang aplikasi,
  ulangi onboarding, hapus data lokal.
- **Perhitungan jarak Haversine** dengan cache agar tidak dihitung di `build`.

---

## 3. Design System

### 3.1 Palet warna (`lib/core/theme/app_colors.dart`)

| Token | Hex | Pemakaian |
| --- | --- | --- |
| `primary` | `#FF784F` | CTA, ikon aktif, harga |
| `background` | `#FFF4E8` | latar layar |
| `peach` | `#FFD8C2` | aksen, chip, ilustrasi |
| `mint` | `#A9D9B3` | status buka, badge sukses |
| `butter` | `#FFE08A` | highlight, badge hemat |
| `brown` | `#46352D` | teks utama |
| `white` | `#FFFFFF` | permukaan kartu |
| `muted` | `#9B8E83` | teks sekunder / caption |

Turunan (shadow clay, hairline, soft surface, gradien) juga tersentral di file
yang sama — **tidak ada warna hardcode** di widget/screen.

### 3.2 Tipografi (`app_text_styles.dart`)

Plus Jakarta Sans, 5 weight (400/500/600/700/800) di-*bundle* di
`assets/fonts/` sehingga tidak butuh koneksi internet saat runtime.

Hierarki: `display` 30/800 → `h1` 26/800 → `h2` 21/700 → `h3` 17/700 →
`subtitle` 15/600 → `body` 14/400 → `caption` 12/500 → `micro` 10.5/700,
ditambah `price` 16/800 dan `distance` 12.5/700 agar **harga & jarak** paling
mudah dipindai.

### 3.3 Prinsip claymorphism (`lib/core/theme/clay.dart`)

- Radius konsisten: 10 / 14 / 18 / 24 / 30 / 36 / pill (`AppRadius`).
- 4 tingkat kedalaman: `flat`, `soft`, `raised`, `pressed` (inset).
- Permukaan memakai **gradien highlight lembut** (kiri-atas lebih terang) +
  maksimal **3 shadow** per elemen → hemat GPU.
- Efek timbul **hanya** pada komponen utama: tombol, kartu konten, bottom nav,
  chip aktif. Section lain dibiarkan datar agar layar tidak "berat".
- Kontras teks dijaga (brown `#46352D` di atas cream/putih) supaya tetap
  terbaca; teks di atas primary memakai putih.

---

## 4. Struktur folder

```text
lib/
├── main.dart                  # entry point + system UI
├── app.dart                   # MultiProvider + MaterialApp + routing
├── core/
│   ├── config/
│   │   ├── app_config.dart    # API key Maps, base URL API (Fase 2), flag mock
│   │   └── app_routes.dart    # nama route, onGenerateRoute, ClayPageRoute
│   ├── constants/
│   │   └── app_constants.dart # spasi, radius, durasi, key storage, aset, default lokasi
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   ├── app_theme.dart
│   │   └── clay.dart          # helper dekorasi clay
│   ├── ui.dart                # barrel Material (satu titik migrasi)
│   └── utils/
│       ├── distance_utils.dart# Haversine + validasi koordinat
│       ├── formatters.dart    # rupiah, jarak, jam, greeting, initials
│       ├── time_utils.dart    # parsing jam & status buka (termasuk lewat tengah malam)
│       ├── validators.dart    # validasi form
│       ├── responsive.dart    # breakpoint + PageContent
│       ├── navigation.dart    # helper navigasi
│       └── app_snackbar.dart  # snackbar & dialog konfirmasi clay
├── models/
│   ├── warung.dart            # + fromJson/toJson/copyWith (siap API)
│   ├── food_category.dart     # enum kategori (id = slug backend)
│   ├── price_range.dart
│   ├── sort_option.dart
│   ├── coordinate.dart
│   ├── location_result.dart
│   ├── user_profile.dart
│   ├── user_account.dart      # akun lokal (id, nama, email, createdAt)
│   └── warung_order.dart      # pesanan draft lokal + total
├── data/
│   ├── mock_data/mock_warungs.dart      # 12 warung contoh Purwokerto
│   └── repositories/warung_repository.dart # abstraksi + MockWarungRepository
├── services/
│   ├── location_service.dart   # pembungkus Geolocator
│   ├── storage_service.dart    # SharedPreferences (favorit, preferensi, akun, pesanan)
│   ├── auth_repository.dart    # AuthRepository + LocalAuthRepository (SHA-256 + salt)
│   ├── map_marker_service.dart # marker peta testable
│   ├── maps_launcher.dart      # buka Google Maps via url_launcher
│   └── api_client.dart         # kerangka REST API Fase 3 (belum dipakai)
├── providers/
│   ├── auth_provider.dart      # status sesi, login/daftar/keluar, error form
│   ├── order_provider.dart     # riwayat pesanan lokal
│   ├── location_provider.dart
│   ├── warung_provider.dart    # filter, search, sort, cache hasil
│   ├── favorites_provider.dart
│   ├── profile_provider.dart
│   └── shell_provider.dart     # tab aktif
├── widgets/                    # komponen clay reusable
│   ├── clay_button.dart  clay_card.dart  clay_icon_button.dart
│   ├── clay_text_field.dart  clay_toggle.dart  pressable.dart
│   ├── category_chip.dart  search_field.dart  badges.dart
│   ├── food_card.dart  favorite_heart.dart  warung_image.dart
│   ├── bottom_navigation.dart  section_header.dart  empty_state.dart
│   ├── app_loading.dart  info_note.dart  illustration.dart
│   └── screen_background.dart
└── screens/
    ├── splash/  landing/  auth/  order/  onboarding/  location/
    ├── home/  explore/  map/  detail/  favorites/  budget/
    ├── add_warung/  profile/
    ├── main_shell.dart        # 5 tab + bottom nav
    └── main_shell_scope.dart  # akses ganti tab dari screen mana pun

tool/
└── screenshot_app.dart        # entry point khusus screenshot dokumentasi (bukan app)
```

### Alur data

```
Mock/REST Repository  →  Provider (ChangeNotifier)  →  Widget/Screen
       ↑                        ↓
  models/*.dart        lokasi, filter, favorit, profil, auth, pesanan
```

Alur masuk: `LocalAuthRepository` (atau `ApiAuthRepository` di Fase 3) →
`AuthProvider` → landing/login/daftar/detail/profil. UI tidak pernah menyentuh
SharedPreferences langsung.

- `WarungProvider` adalah **single source of truth** untuk daftar warung:
  jarak diisi dari `LocationProvider`, lalu daftar turunan (`results`,
  `nearest`, `recommended`, `forBudget`) di-cache dan hanya dihitung ulang
  ketika filter berubah.
- Widget tidak melakukan perhitungan jarak/filter di `build`.

---

## 5. Dependency

| Package | Versi | Alasan |
| --- | --- | --- |
| `provider` | ^6.1.5 | state management ringan, mudah dites |
| `geolocator` | ^14.1.2 | izin & posisi GPS |
| `shared_preferences` | ^2.5.6 | favorit + preferensi lokal |
| `google_maps_flutter` | ^2.19.0 | peta interaktif |
| `url_launcher` | ^6.3.3 | petunjuk arah ke Google Maps |
| `crypto` | ^3.0.8 | hash SHA-256 password akun **lokal** (bukan kriptografi produksi) |
| `flutter_lints` (dev) | ^6.0.0 | aturan analisis kode |

Sengaja **tidak** ditambahkan: `intl` (format rupiah/jarak dibuat sendiri),
`google_fonts` (font dibundel), `image_picker`, `http` (dipakai di Fase 2),
maupun state management berat — agar APK kecil & perangkat low-end tetap lancar.

---

## 6. Cara menjalankan

### Prasyarat

- Flutter **stable** (disarankan 3.24 atau lebih baru; project diuji pada 3.50.1)
- Android SDK + emulator/perangkat (untuk target Android)
- Dart 3

### Langkah

```bash
cd mamyukk
flutter pub get
flutter devices          # pastikan emulator/perangkat terdeteksi
flutter run              # mode debug
```

Build APK:

```bash
flutter build apk --debug    # cepat, untuk uji perangkat
flutter build apk --release  # perlu signing config sendiri (lihat android/app/build.gradle.kts)
```

### Catatan versi Flutter

Semua widget Material diimpor lewat **satu file**: `lib/core/ui.dart`
(`export 'package:flutter/material.dart';` dengan `// ignore: deprecated_member_use`).
Flutter 3.47+ mulai memindahkan Material ke paket `material_ui`; bila kamu
memakai Flutter tersebut dan ingin bebas peringatan deprecation:

1. tambahkan `material_ui: ^1.1.0` di `pubspec.yaml`, lalu
2. ubah `lib/core/ui.dart` menjadi
   `export 'package:material_ui/material_ui.dart';`

Tidak ada file lain yang perlu disentuh.

---

## 7. Mengaktifkan Google Maps (opsional)

Tanpa API key aplikasi **tetap berjalan**: tab Peta menampilkan penjelasan
konfigurasi + daftar koordinat warung (tidak ada peta tiruan).

1. Di Google Cloud Console: aktifkan **Maps SDK for Android**, buat API key,
   batasi ke package `id.mamyukk.mamyukk` + SHA-1 debug/release.
2. Tambahkan key ke `android/local.properties` (file ini tidak di-commit):

   ```properties
   MAPS_API_KEY=AIzaSy...
   ```

   Key ini otomatis diteruskan ke `AndroidManifest.xml` lewat
   `manifestPlaceholders["mapsApiKey"]`.
3. Jalankan dengan dart-define yang sama agar UI mengaktifkan peta:

   ```bash
   flutter run --dart-define=GOOGLE_MAPS_API_KEY=AIzaSy...
   ```

   atau simpan permanen di `dart_defines.json` (contoh ada di
   `dart_defines.example.json`) lalu:

   ```bash
   flutter run --dart-define-from-file=dart_defines.json
   ```

Flag `AppConfig.hasGoogleMapsApiKey` membaca nilai ini; jika kosong, layar peta
memakai placeholder.

---

## 8. Izin lokasi

**Android** (`android/app/src/main/AndroidManifest.xml`) sudah memuat
`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `INTERNET`, dan
`uses-feature gps required="false"`.

**iOS** (`ios/Runner/Info.plist`) sudah memuat
`NSLocationWhenInUseUsageDescription`.

Perilaku yang sudah ditangani:

| Kondisi | Yang terjadi |
| --- | --- |
| Izin diberikan | koordinat dibaca, jarak dihitung ulang |
| Izin ditolak | kartu peringatan + tombol **Coba lagi** |
| Izin ditolak permanen | tombol **Buka pengaturan aplikasi** |
| GPS mati | tombol **Aktifkan GPS perangkat** |
| Timeout / gagal | pesan jelas + opsi lokasi demo |
| Pengguna tidak mau | **Lokasi demo Purwokerto** (ditandai "mode demo") |

Di emulator Android, set lokasi lewat **Extended controls → Location**
(mis. `-7.4249, 109.2396`).

---

## 9. Mock data

`lib/data/mock_data/mock_warungs.dart` berisi 12 warung contoh di Purwokerto
(Bakso Pak Kumis, Mie Ayam Pak Gendut, Nasi Goreng Mas Rohim, dst.) dengan field
lengkap: id, nama, alamat, latitude, longitude, kategori, harga min/maks,
deskripsi, foto, jam buka/tutup, rating, jumlah ulasan, tag, penanda ramah
mahasiswa.

> Semua data adalah **contoh untuk pengembangan** dan **belum diverifikasi**.
> Disclaimer ini ditampilkan di Home, Detail, Mode Tanggal Tua, Peta, dan
> halaman Tentang.

Gambar: 6 foto makanan + 4 ilustrasi clay, seluruhnya aset lokal
(`assets/images/`, total ±530 KB setelah dikompres).

---

## 10. Pengujian yang sudah dilakukan

```bash
flutter analyze   # No issues found!
flutter test      # 157 test lulus
```

| File test | Cakupan |
| --- | --- |
| `test/core/distance_utils_test.dart` | Haversine (nol, simetris, akurasi ±, validasi koordinat, filter radius) |
| `test/core/formatters_test.dart` | rupiah, rupiah ringkas, rentang harga, jarak m/km, greeting, initials |
| `test/core/time_utils_test.dart` | parsing jam, status buka termasuk jam lewat tengah malam & 24 jam |
| `test/core/validators_test.dart` | validasi nama/alamat/deskripsi/harga/lat-long, parsing angka Indonesia, plus validator akun (nama, email, password, konfirmasi) |
| `test/models/warung_test.dart` | kelengkapan mock data, id unik, json round-trip, `withDistance`, `PriceRange` |
| `test/providers/warung_provider_test.dart` | load, hitung jarak, urut terdekat, search, filter kategori+harga, sort, radius, reset, `forBudget`, `addWarung` |
| `test/providers/location_provider_test.dart` | alur izin lokasi (granted, denied, deniedForever, GPS mati), mode demo, penyimpanan koordinat |
| `test/providers/favorites_provider_test.dart` | persistensi favorit di SharedPreferences (toggle, reload, clear) |
| `test/widgets/clay_button_test.dart` | render, tap, disabled, state loading |
| `test/widgets/food_card_test.dart` | data pada kartu (nama/kategori/harga/jarak), toggle favorit, layout vertikal + status buka |
| `test/widgets/explore_flow_test.dart` | Explore: mengetik search menyaring hasil, empty state, chip kategori + sorting, alur favorit (toggle → tampil di halaman favorit → kosong lagi) |
| `test/widgets/home_screen_test.dart` | Home (sapaan, section, banner), scroll ke rail rekomendasi, **alur end-to-end**: splash → **landing** → tamu → onboarding 3 halaman → izin lokasi → bottom navigation |
| `test/services/location_service_test.dart` | **GPS**: MethodChannel Geolocator disimulasikan — izin granted, GPS mati, ditolak→disetujui, ditolak senyap, ditolak permanen, gagal baca posisi |
| `test/services/storage_service_test.dart` | **Penyimpanan lokal**: onboarding, favorit (bertahan setelah instance baru), koordinat, profil, `clearAll` |
| `test/services/map_markers_test.dart` | **Map**: marker per warung, marker pengguna, ikon aktif saat terpilih, tap marker, anchor pin, URL Google Maps |
| `test/widgets/map_screen_test.dart` | Placeholder jujur tanpa API key, pilih titik → kartu info, fokus dari halaman lain, tab Peta dari bottom nav |
| `test/widgets/detail_screen_test.dart` | **Detail**: info lengkap, tombol arah & favorit, toggle favorit persisten, blok lokasi tanpa API key, aksi "Lihat di peta" |
| `test/widgets/add_warung_form_test.dart` | **Form validation**: kosong, alamat < 8 karakter, harga maks < min, data valid masuk state lokal |
| `test/widgets/navigation_test.dart` | **Navigasi**: 5 tab bottom nav, detail dari kartu Home + tombol kembali, named route helper, ShellProvider lintas halaman |
| `test/widgets/budget_screen_test.dart` | **Mode Tanggal Tua**: rekomendasi hemat, filter kategori, ganti budget |
| `test/services/auth_repository_test.dart` | **Akun lokal**: daftar (normalisasi nama/email), password tidak tersimpan plaintext, email dobel ditolak, salt unik, login benar/salah, email belum terdaftar, sesi bertahan, mode tamu, signOut |
| `test/providers/auth_order_provider_test.dart` | **AuthProvider** (status unknown→signedOut, signUp/signIn/signOut, error & field, tamu, sesi dipulihkan, initialize idempoten) + **OrderProvider** (create/remove/clear, persistensi, data rusak tidak crash) |
| `test/widgets/auth_flow_test.dart` | **Alur layar**: landing (3 pilihan), buka login/daftar, lanjut sebagai tamu → onboarding, validasi form login & daftar, login berhasil `pop(true)`, pesanan bisa disimpan (dialog + state), pengguna tamu tidak bisa menyimpan, detail menampilkan **Masuk untuk pesan** vs **Pesan makanan**, profil menampilkan akun/email atau tombol **Keluar dari mode tamu** (tamu kembali ke landing) |

Widget test dijalankan pada viewport 360×800 (setara HP kecil) untuk menangkap
overflow layout.

---

### Verifikasi manual di browser (opsional)

Selain `flutter test`, tampilan & navigasi diverifikasi dengan build web pada viewport 390 × 844
(hasil tangkapan ada di `docs/screenshots/`). Yang dicek: transisi splash → onboarding → izin lokasi,
pergantian 5 tab, scroll beranda, buka detail, banner Mode Tanggal Tua, filter sheet, form tambah warung,
serta empty state favorit. Build web hanya alat bantu QA — target rilis tetap Android.

```bash
flutter build web --release --dart2js-optimization=O1 --no-wasm-dry-run
python3 -m http.server 8000 --directory build/web   # lalu buka http://localhost:8000
```

> `--dart2js-optimization=O1` dipakai bila mesin hanya punya RAM ±1 GB (dart2js default bisa OOM).

## 11. Catatan performa

- Tanpa `BackdropFilter`/blur; maksimal 3 `BoxShadow` per elemen.
- `ListView.separated`/`ListView.builder` + `IndexedStack` (state tab tidak
  hilang) dan animasi 160–420 ms.
- Gambar memakai `cacheWidth` agar tidak didekode melebihi ukuran tampil.
- `const` di hampir semua widget statis; hasil filter/sort di-cache di provider.
- `MediaQuery` textScaler dibatasi 0.9–1.25 agar layout clay tidak pecah.
- Layout adaptif: konten dibatasi `maxWidth` pada layar lebar.

---

## 12. Akun lokal & fitur Pesan (Fase 2)

Alur masuk dibuat **tanpa server**: seluruh logika ada di perangkat, tapi
dipisah rapi supaya Fase 3 cukup menukar implementasi repository.

| Layer | File | Isi |
| --- | --- | --- |
| Model | `lib/models/user_account.dart` | id, nama, email, `initials`, json |
| Model | `lib/models/warung_order.dart` | warung, porsi, catatan, harga satuan, waktu, `totalMin/totalMax/totalLabel` |
| Service | `lib/services/auth_repository.dart` | `AuthRepository` (kontrak) + `LocalAuthRepository` (SHA-256 + salt 16 byte dari `Random.secure()`) |
| Provider | `lib/providers/auth_provider.dart` | `AuthStatus {unknown, loading, signedOut, guest, signedIn}`, `signUp/signIn/signOut/continueAsGuest`, `isSignedIn`, `canBrowse`, `errorMessage/errorField` |
| Provider | `lib/providers/order_provider.dart` | riwayat pesanan lokal (`create/remove/clear`, persist) |
| Layar | `lib/screens/landing/landing_screen.dart` | landing page setelah splash |
| Layar | `lib/screens/auth/login_screen.dart`, `signup_screen.dart`, `auth_flow.dart` | form masuk/daftar + navigasi setelah berhasil |
| Layar | `lib/screens/order/order_screen.dart` | form pesanan (porsi, catatan, estimasi) |

- **Key penyimpanan**: `mamyukk.accounts`, `mamyukk.session_user`,
  `mamyukk.guest_session`, `mamyukk.orders` (ikut dihapus oleh
  *Profil → Hapus data lokal*).
- **Pesan error** (Bahasa Indonesia): *"Email ini sudah terdaftar. Coba masuk
  saja."*, *"Password salah. Periksa lagi ya."*, *"Email belum terdaftar. Daftar
  dulu, yuk."*, *"Terjadi kesalahan. Coba lagi ya."*
- **Gerbang fitur**: tombol di detail warung berubah menjadi **Masuk untuk
  pesan** bila belum masuk; halaman pesanan menolak menyimpan dan menampilkan
  ajakan masuk. Tamu boleh menjelajah, mencari, memakai peta, dan menyimpan
  favorit.
- **Keluar / ganti akun**: *Profil → Keluar* (pengguna masuk) dan
  *Profil → Keluar dari mode tamu* (tamu) mengembalikan pengguna ke landing
  page. Tanpa ini, tamu tidak punya jalan kembali ke landing karena sesi
  memang sengaja disimpan.
- **Landing hanya muncul bila belum ada sesi.** Bila aplikasi dibuka ulang dan
  sesi (akun atau tamu) masih ada, splash langsung ke onboarding/Home. Untuk
  memaksa landing selalu tampil, hapus sesi lebih dulu (Keluar) atau kosongkan
  data lokal (*Profil → Hapus data lokal*).
- **Konfigurasi**: `AppConfig.allowGuestBrowsing` (default `true`) bisa
  diubah menjadi `false` bila ingin **wajib login** sejak awal.
- **Screenshot QA**: `tool/screenshot_app.dart` adalah entry point khusus
  dokumentasi (state "sudah login") — bukan bagian aplikasi:
  `flutter build web -t tool/screenshot_app.dart -o build/shot`.

## 13. Yang baru di Fase 2

Fitur inti Fase 1 dipertahankan; Fase 2 melengkapi logika & interaksi:

| Area | Tambahan |
| --- | --- |
| **Peta** | Marker clay kustom (`assets/images/marker_warung*.png`), marker pengguna, marker terpilih berz-index lebih tinggi, kartu info bawah, tombol lokasi saya, dan pemilihan titik tetap bisa dilakukan saat API key belum ada (lewat daftar koordinat — bukan peta tiruan) |
| **Detail warung** | Blok **"Lokasi pada peta"**: mini Google Map bila key tersedia, atau kartu koordinat + disclaimer bila belum; tombol **Lihat di peta** (pindah tab Peta dengan warung terpilih) dan **Google Maps** (buka aplikasi peta) |
| **Mode Tanggal Tua** | Filter **kategori makanan** + chip budget, info jumlah & harga termurah, kartu "Paling worth it" (layout tahan layar sempit) |
| **Home** | **Tarik-untuk-menyegarkan** yang juga memperbarui posisi GPS bila izin aktif |
| **Navigasi** | `ShellProvider` menyimpan tab aktif sehingga halaman ber-route (detail) bisa mengarahkan ke tab lain tanpa route duplikat |
| **Arsitektur** | `services/map_marker_service.dart` (marker testable tanpa plugin), `services/maps_launcher.dart` (URL Google Maps), `providers/shell_provider.dart`, `forBudget(category:)`, `focusOnMap()` |
| **Aksesibilitas/QA** | Key pada field form (`add-name`, `add-price-min`, …), perbaikan overflow nyata yang ditemukan saat pengujian (kartu peta, hero Mode Tanggal Tua, row harga/jarak/status) |

## 14. Batasan Fase 2 (sengaja belum ada)

- Tidak ada backend/PHP/MySQL/REST API/hosting — **sesuai instruksi**.
- **Akun hanya lokal**: tersimpan di SharedPreferences perangkat (SHA-256 +
  salt), belum ada verifikasi email, lupa password, atau sinkronisasi antar
  perangkat. Siapa pun yang menguasai perangkat bisa membaca file aplikasi —
  UI memperingatkan agar tidak memakai password penting.
- Pesanan **belum terkirim ke warung** (tidak ada server); statusnya draft lokal
  dan hanya terlihat di perangkat.
- Warung hasil form hanya tersimpan di memori (hilang saat aplikasi ditutup).
- Foto warung dipilih dari aset contoh (belum ada upload/picker galeri).
- Notifikasi pengingat hanya berupa preferensi tersimpan.
- Rating/ulasan hanya data mock (belum bisa menulis ulasan).
- **Peta interaktif butuh API key**; di web `google_maps_flutter` belum dikonfigurasi, jadi yang tampil adalah placeholder + daftar koordinat.

## 15. Rencana Fase 3 (setelah Fase 2 disetujui)

1. Backend PHP native + MySQL: tabel `warungs`, `categories`, `favorites`,
   `reviews`, `users`, `orders` (menggantikan akun & pesanan lokal).
2. REST API: `GET /warungs`, `GET /warungs/{id}`, `POST /warungs`,
   `GET/POST /favorites`.
3. Implementasi `ApiWarungRepository implements WarungRepository` memakai
   `ApiClient` (kerangka sudah ada di `lib/services/api_client.dart`).
4. Ganti `AppConfig.useMockData = false` dan daftarkan repository baru di
   `WarungProvider` — **UI tidak berubah** karena semua screen bergantung pada
   interface repository & model yang sudah final.
5. `ApiAuthRepository implements AuthRepository` (token/JWT) + `ApiOrderRepository`;
   `AuthProvider`/`OrderProvider` tidak berubah karena hanya bergantung pada
   interface — screen tidak perlu disentuh.
6. Upload foto (multipart), verifikasi data warung, hosting.

---

## 16. Troubleshooting

| Masalah | Solusi |
| --- | --- |
| `flutter pub get` gagal | pastikan Flutter stable terbaru, cek koneksi |
| Peta kosong/abu-abu | API key belum benar / Maps SDK Android belum aktif / SHA-1 belum didaftarkan |
| GPS tidak jalan di emulator | set lokasi manual di Extended Controls, lalu tekan "Perbarui lokasi" |
| Build Android gagal karena Java | Flutter 3.50 membutuhkan JDK 17–25 (`flutter config --jdk-dir=...`) |
| Teks terlihat besar/kecil | aplikasi membatasi textScaler 0.9–1.25 |
| Marker peta tidak muncul | pastikan API key valid **dan** aset `marker_warung.png` tidak terhapus; tanpa key aplikasi memakai daftar koordinat |
| Tab tidak pindah setelah "Lihat di peta" | pastikan `ShellProvider` terdaftar di `app.dart` (sudah default) |
| Ingin wajib login (tanpa tombol tamu) | ubah `AppConfig.allowGuestBrowsing` menjadi `false` di `lib/core/config/app_config.dart` |
| Lupa password akun lokal | belum ada reset password (tanpa backend); daftar akun baru atau *Hapus data lokal* di Profil |
| Selalu kembali ke landing setelah app dibuka | belum pernah masuk/daftar; tekan **Masuk**/**Buat akun baru**, atau **Lanjut sebagai tamu** |

---

## 17. Kredit & lisensi

- Font **Plus Jakarta Sans** — SIL Open Font License 1.1.
- Ilustrasi clay 3D & foto makanan: aset khusus yang dibuat untuk project ini.
- Ikon antarmuka: Material Icons (bundled Flutter).
- Aplikasi ini dibuat untuk keperluan pembelajaran/pengembangan produk.

> Fase 1 (kerangka + design system) dan Fase 2 (fitur, logika frontend, dan
> akun lokal + fitur Pesan) selesai.
> Belum ada tahap backend yang dikerjakan — menunggu persetujuan Fase 2 sebelum
> lanjut ke Fase 3. 🍊
