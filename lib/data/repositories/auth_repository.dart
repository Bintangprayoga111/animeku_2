import '../models/user_profile.dart';

/// Mode backend autentikasi yang sedang aktif.
enum AuthBackendMode {
  firebase,
  localDemo,
}

/// Pengecualian autentikasi dengan pesan Bahasa Indonesia ramah pengguna.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Kontrak Repository Autentikasi (Repository Pattern sesuai PRD).
abstract class AuthRepository {
  /// Menunjukkan apakah repository memakai Firebase sungguhan atau mode demo lokal.
  AuthBackendMode get backendMode;

  /// Stream perubahan status sesi aktif (`null` berarti belum memilih mode / keluar).
  Stream<UserProfile?> authStateChanges();

  /// Sesi aktif saat ini secara sinkron jika tersedia.
  UserProfile? get currentUser;

  /// Masuk menggunakan email dan kata sandi.
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  });

  /// Mendaftarkan akun baru dan langsung memulai sesi.
  Future<UserProfile> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  });

  /// Masuk menggunakan Google Sign-In (`serverClientId` wajib di Android).
  Future<UserProfile> signInWithGoogle();

  /// Mengirim tautan reset kata sandi ke email terdaftar.
  Future<void> sendPasswordResetEmail(String email);

  /// Masuk sementara sebagai **Pengunjung Tamu (Guest)**.
  Future<UserProfile> continueAsGuest();

  /// Keluar dari sesi akun maupun Mode Tamu.
  Future<void> signOut();

  /// Membersihkan resource stream saat provider dibuang.
  void dispose();
}
