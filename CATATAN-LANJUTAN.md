# Catatan Lanjutan — Mamyukk (Fase 2 selesai)

Dokumen ini dibuat supaya kamu (atau sesi chat baru) bisa **lanjut tanpa mulai
dari nol**. Baca bagian 1–4 dulu; semuanya sudah terverifikasi.

> Tanggal catatan: 27 November 2026 · Status: **FASE 2 SELESAI & TERUJI**
> `flutter analyze` → `No issues found!` · `flutter test` → **157 test lulus**

---

## 1. Apa yang sudah jadi

| Area | Status |
| --- | --- |
| Splash → **Landing** (Masuk / Buat akun / Lanjut sebagai tamu) | ✅ |
| Login & daftar **lokal** (SHA-256 + salt, sesi bertahan) | ✅ |
| Onboarding 3 halaman + izin lokasi (Geolocator asli) | ✅ |
| Home, Explore + filter harga/radius/sort, Peta + marker clay | ✅ |
| Detail warung (info lengkap, favorit, petunjuk arah) | ✅ |
| Favorit persist (SharedPreferences) | ✅ |
| Mode Tanggal Tua (budget + kategori) | ✅ |
| Tambah warung (state lokal + validasi) | ✅ |
| **Pesan makanan** (khusus pengguna login, draft lokal) | ✅ |
| Profil: kartu akun, **Pesanan saya**, Keluar / Keluar dari mode tamu | ✅ |
| Design system Claymorphism (tidak diubah) | ✅ |
| **Belum ada**: backend/PHP/MySQL/REST API/hosting | ❌ sesuai instruksi |

Data warung = **mock data** Purwokerto (`lib/data/mock_data/mock_warungs.dart`,
12 warung `w01`–`w12`), selalu ditandai "data contoh, belum terverifikasi".

## 2. Struktur penting

```
lib/
├── app.dart                  # MultiProvider + MaterialApp + routing
├── core/config/app_config.dart   # allowGuestBrowsing, API key Maps, useMockData
├── core/config/app_routes.dart   # splash, landing, login, sign-up, order, ...
├── services/auth_repository.dart # AuthRepository + LocalAuthRepository
├── providers/auth_provider.dart  # status sesi, error form
├── providers/order_provider.dart # riwayat pesanan lokal
├── screens/landing/  screens/auth/  screens/order/
└── screens/ (home, explore, map, detail, favorites, budget, add_warung, profile)
tool/
├── preview_server.py         # server preview web (no-store + kill-switch SW)
└── screenshot_app.dart       # entry point khusus screenshot dokumentasi
```

Key penyimpanan lokal: `mamyukk.accounts`, `mamyukk.session_user`,
`mamyukk.guest_session`, `mamyukk.orders` (ikut terhapus di *Profil → Hapus
data lokal*).

## 3. Cara menjalankan

```bash
flutter pub get
flutter analyze          # harus "No issues found!"
flutter test             # harus 157 test lulus
flutter run              # Android/emulator
```

Build web untuk pratinjau:

```bash
flutter build web --release --dart2js-optimization=O1 --no-wasm-dry-run
python3 tool/preview_server.py 8000    # buka http://localhost:8000
```

Google Maps (opsional, peta interaktif butuh key):

```bash
flutter run --dart-define=GOOGLE_MAPS_API_KEY=xxx
# atau isi MAPS_API_KEY di android/local.properties
```

Tanpa key, aplikasi menampilkan koordinat apa adanya — **bukan peta tiruan**.

## 4. Keputusan yang sudah diambil (jangan diubah tanpa alasan)

1. Autentikasi **lokal di perangkat** sampai Fase 3 (tidak ada server).
2. Tamu boleh menjelajah & favorit, **tidak boleh memesan**.
   Bisa diubah lewat `AppConfig.allowGuestBrowsing` (`false` = wajib login).
3. Landing hanya muncul bila **belum ada sesi**; sesi tamu/akun bertahan.
   Keluar lewat *Profil → Keluar* / *Keluar dari mode tamu*.
4. Pesanan = **draft lokal**, tidak dikirim ke warung.
5. Design system Claymorphism dipertahankan; jangan redesign.

## 5. Yang belum dikerjakan (Fase 3 — tunggu persetujuan)

1. Backend PHP native + MySQL: `warungs`, `categories`, `reviews`, `users`,
   `orders`.
2. REST API: `GET /warungs`, `GET /warungs/{id}`, `POST /warungs`,
   `GET/POST /favorites`, `POST /auth/register|login`, `POST /orders`.
3. `ApiAuthRepository implements AuthRepository` + `ApiWarungRepository`
   memakai kerangka `lib/services/api_client.dart` (sudah ada).
4. Ganti `AppConfig.useMockData = false`, daftarkan repository baru.
   **UI tidak perlu diubah** — screen hanya bergantung pada interface.
5. Upload foto (multipart), verifikasi data warung, hosting.

## 6. Kalau mau simpan ke GitHub

Repo GitHub tidak bisa dihubungkan langsung dari sini (konektor GitHub tidak
tersedia). Alurnya manual dan cepat:

```bash
# 1) unduh mamyukk-fase2.zip dari workspace, lalu ekstrak
cd mamyukk

# 2) repo baru
git init && git add . && git commit -m "Fase 2: frontend + akun lokal + fitur pesan"
git branch -M main
git remote add origin https://github.com/USERNAME/NAMA-REPO.git
git push -u origin main --force   # --force hanya bila repo lama mau ditimpa
```

Tanpa Git juga aman: ZIP-nya sudah berisi seluruh kode + dokumentasi +
screenshot, jadi sesi chat baru cukup meminta "lanjutkan proyek Mamyukk dari
file ini".

## 7. Kalau lanjut di chat baru

Tempel ringkas ini sebagai konteks pertama:

> Lanjutkan proyek Flutter "Mamyukk" (folder `mamyukk`, Fase 2 selesai:
> landing + login/daftar lokal + fitur pesan, `flutter test` 157 lulus,
> `flutter analyze` bersih). Baca `README.md` dan `CATATAN-LANJUTAN.md`.
> Batasan: masih frontend saja, belum ada backend/PHP/MySQL/REST API/hosting.
> Tugas berikutnya: <tulis tugasmu>.

File pendukung: `README.md` (dokumentasi lengkap), `docs/screenshots/`
(18 screenshot), `docs/` (aset desain).
