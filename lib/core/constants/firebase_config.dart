/// Konfigurasi Firebase & Google Sign-In untuk AnimeKu.
///
/// Nilai [googleServerClientId] wajib diisi dengan **Web Client ID**
/// (OAuth 2.0 Client ID tipe *Web application*) dari Firebase Console
/// agar login Google di Android tidak mengalami `clientConfigurationError`.
///
/// Anda dapat mengirimkannya saat build/run:
/// ```bash
/// flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=123456.apps.googleusercontent.com
/// ```
abstract final class FirebaseConfig {
  /// Web Client ID untuk `google_sign_in` (`serverClientId`).
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '',
  );

  /// Paksa mode demo lokal meskipun konfigurasi Firebase sudah tersedia.
  static const bool forceDemoMode = bool.fromEnvironment(
    'USE_DEMO_AUTH',
    defaultValue: false,
  );

  static bool get hasGoogleServerClientId =>
      googleServerClientId.trim().isNotEmpty;
}
