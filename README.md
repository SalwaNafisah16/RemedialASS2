# JobFinder – Portal Lowongan Kerja Kabupaten Bandung (`jobfinder_mobile_707012400112`)

Aplikasi mobile Flutter untuk Asesmen Praktikum 2.2 PPBL yang mengonsumsi REST API Laravel JobFinder dengan pendekatan **offline-first**, sinkronisasi otomatis, autentikasi Sanctum persisten, upload CV multipart, serta mode terang dan gelap.

## Arsitektur & Teknologi (Mengacu Modul 13)

- **State Management**: `Cubit` (`flutter_bloc`) — `AuthCubit`, `LowonganCubit`, `LamaranCubit`, `ThemeCubit`, dan `ConnectivityCubit`.
- **Penyimpanan Lokal**:
  - **Android / Mobile**: **SQLite (`sqflite` + `path`)** dengan file database `jobfinder.db` berisi tabel `session`, `settings`, `lowongan`, dan `lamaran`.
  - **Web (Chrome / Edge)**: fallback otomatis ke **`shared_preferences`** (localStorage) karena `sqflite` tidak berjalan secara native di browser.
- **Konsumsi REST API**: `http` (`ApiService`) dengan batas waktu (`timeout`) 10 detik, header `Accept: application/json` dan `Authorization: Bearer <token>`, penanganan status code `200/201`, `401`, `403`, `404`, `409`, dan `422`, serta `MultipartRequest` + `_method=PATCH` untuk upload/ubah CV.
- **Konektivitas & File**: `connectivity_plus`, `file_picker` (validasi PDF/DOC/DOCX maks. 2 MB sebelum dikirim), dan `url_launcher`.

## Konfigurasi Server API

Ubah alamat server pada file `lib/config/api_config.dart`:

```dart
class ApiConfig {
  static const String ip = '10.21.36.25';
  static const String port = '8000';
  static const String baseUrl = 'http://$ip:$port/api';
}
```

> Catatan: gunakan IPv4 laptop server Laravel (`php artisan serve --host=0.0.0.0 --port=8000`). Jika menggunakan Android Emulator pada laptop yang sama dengan server, gunakan `10.0.2.2`.

## Cara Menjalankan

### Tahap Online (Pertama Kali / Cache Package)

```bash
cd jobfinder_mobile_707012400112
flutter pub get

# HP Android / Emulator
flutter run -d android

# Web Chrome (memuat CanvasKit dari SDK lokal agar siap offline)
flutter run -d chrome --no-web-resources-cdn
```

### Tahap Offline (Mode Offline Asesmen)

```bash
# HP Android / Emulator
flutter run -d android --no-pub

# Web Chrome
flutter run -d chrome --no-web-resources-cdn --no-pub
```

### Build APK Release

```bash
flutter build apk --release
```

Hasil APK berada di: `build/app/outputs/flutter-apk/app-release.apk`.

## Akun Uji

| Role | Email | Password |
|---|---|---|
| Admin | `admin@jobfinder.test` | `admin123` |
| Pelamar | `pelamar1@jobfinder.test` | `password123` |
