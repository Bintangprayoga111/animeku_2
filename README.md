# AnimeKu (`animestreaming`)

Aplikasi streaming anime Android berbasis **Flutter** dengan tema gelap
**Hitam & Biru Langit**, sistem **Level Tonton**, dan arsitektur **Hybrid**
(JSON lokal + Firebase Auth & Cloud Firestore) menggunakan **Riverpod** dan
**Repository Pattern**.

## Status Roadmap
- [x] **Fase 1 — Fondasi & Autentikasi**
  - Tema Hitam & Biru Langit (`lib/core/theme/app_theme.dart`)
  - Tabel XP & Reward Level Tonton (`lib/core/constants/level_table.dart`)
  - `WelcomeScreen`, `LoginScreen`, `RegisterScreen`, & `ForgotPasswordSheet` (Bahasa Indonesia penuh tanpa sapaan Jepang)
  - Mode Tamu (*Guest*), Email/Password, Google Sign-In (`serverClientId`), dan fallback Demo Lokal otomatis
  - Kerangka navigasi bawah 4 tab: **Beranda**, **Cari**, **Favorit**, **Profil**
- [ ] **Fase 2 — Katalog & Pencarian**
- [ ] **Fase 3 — Pemutar Video & Sinkronisasi**
- [ ] **Fase 4 — Sosial & Level Tonton**
- [ ] **Fase 5 — Premium, Offline & Polish**

## Menjalankan Aplikasi

### Mode Demo Lokal (tanpa kredensial Firebase)
```bash
flutter pub get
flutter run
```
Akun uji bawaan pada mode demo lokal:
- Email: `demo@animeku.id`
- Kata sandi: `password123`

### Mode Firebase & Google Sign-In
Lihat panduan lengkap di [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md), lalu jalankan:
```bash
flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID>.apps.googleusercontent.com
```

## Pengujian
```bash
flutter analyze
flutter test
```
