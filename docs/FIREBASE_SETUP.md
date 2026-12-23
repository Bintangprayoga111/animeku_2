# Panduan Konfigurasi Firebase & Google Sign-In (Android)

Aplikasi **AnimeKu** sudah dilengkapi fallback **Mode Demo Lokal** sehingga dapat
langsung dijalankan tanpa file kredensial. Saat siap menghubungkan Firebase asli,
ikuti langkah berikut:

## 1. Tambah Aplikasi Android di Firebase Console
- Package name: `com.animeku.animestreaming`
- Tambahkan **SHA-1** debug dan release keystore:
  ```bash
  cd android && ./gradlew signingReport
  ```
- Unduh `google-services.json` lalu letakkan di:
  `android/app/google-services.json`
- Tambahkan plugin Google Services di `android/settings.gradle.kts` dan
  `android/app/build.gradle.kts` (atau jalankan `flutterfire configure`).

## 2. Aktifkan Metode Autentikasi
Pada Firebase Console → **Authentication → Sign-in method**:
1. Aktifkan **Email/Password**.
2. Aktifkan **Google**, lalu salin **Web Client ID** (tipe OAuth 2.0 *Web application*).

## 3. Kirim `serverClientId` saat Build / Run
Sesuai PRD v1.0, `google_sign_in` di Android wajib menerima `serverClientId`
agar tidak terjadi `clientConfigurationError`:

```bash
flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID_ANDA>.apps.googleusercontent.com
```

Untuk memaksa kembali ke mode demo lokal:

```bash
flutter run --dart-define=USE_DEMO_AUTH=true
```

## 4. Terapkan Firestore Security Rules
Salin isi [firestore.rules](../firestore.rules) ke Firebase Console →
**Firestore Database → Rules** agar pengguna tidak dapat mengubah `isPremium`
atau `premiumUntil` secara mandiri dari aplikasi.
