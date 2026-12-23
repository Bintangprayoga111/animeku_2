import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/firebase_config.dart';

/// Menginisialisasi Firebase secara aman.
///
/// Jika `google-services.json` / `firebase_options.dart` belum tersedia
/// atau flag `--dart-define=USE_DEMO_AUTH=true` aktif, fungsi ini akan
/// mengembalikan `false` sehingga aplikasi otomatis menggunakan mode demo lokal.
Future<bool> tryInitializeFirebase() async {
  if (FirebaseConfig.forceDemoMode) {
    debugPrint('AnimeKu: USE_DEMO_AUTH aktif — menggunakan autentikasi demo lokal.');
    return false;
  }

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    debugPrint('AnimeKu: Firebase berhasil diinisialisasi.');
    return true;
  } catch (e) {
    debugPrint(
      'AnimeKu: Firebase belum terkonfigurasi ($e). '
      'Beralih otomatis ke mode demo lokal.',
    );
    return false;
  }
}
