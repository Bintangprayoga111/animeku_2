import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/models/user_profile.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/firebase_auth_repository.dart';
import '../../../data/repositories/local_demo_auth_repository.dart';

/// Di-override pada `main()` dengan instance [SharedPreferences] yang sudah siap.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider wajib di-override di ProviderScope.',
  );
});

/// Menunjukkan apakah Firebase berhasil diinisialisasi pada saat startup.
final firebaseReadyProvider = Provider<bool>((ref) => false);

/// Menyediakan implementasi [AuthRepository] (Firebase atau fallback Demo Lokal).
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final firebaseReady = ref.watch(firebaseReadyProvider);

  final repository = firebaseReady
      ? FirebaseAuthRepository(prefs: prefs)
      : LocalDemoAuthRepository(prefs);

  ref.onDispose(repository.dispose);
  return repository;
});

/// Mode backend aktif (`firebase` atau `localDemo`) untuk informasi UI.
final authBackendModeProvider = Provider<AuthBackendMode>((ref) {
  return ref.watch(authRepositoryProvider).backendMode;
});

/// Stream status sesi aktif yang diamati oleh `AuthGate`.
final authStateProvider = StreamProvider<UserProfile?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges();
});

/// State aksi autentikasi (loading & error) untuk tombol/form.
class AuthActionState {
  const AuthActionState({
    this.isSubmitting = false,
    this.isGoogleSubmitting = false,
    this.errorMessage,
  });

  final bool isSubmitting;
  final bool isGoogleSubmitting;
  final String? errorMessage;

  bool get isBusy => isSubmitting || isGoogleSubmitting;

  AuthActionState copyWith({
    bool? isSubmitting,
    bool? isGoogleSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthActionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isGoogleSubmitting: isGoogleSubmitting ?? this.isGoogleSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Controller Riverpod untuk mengelola seluruh aksi login, daftar, tamu, dan logout.
class AuthController extends Notifier<AuthActionState> {
  @override
  AuthActionState build() => const AuthActionState();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _repo.signInWithEmail(email: email, password: password);
      state = state.copyWith(isSubmitting: false);
      return true;
    } on AuthFailure catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Tidak dapat masuk saat ini. Silakan coba lagi.',
      );
      return false;
    }
  }

  Future<bool> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _repo.registerWithEmail(
        displayName: displayName,
        email: email,
        password: password,
      );
      state = state.copyWith(isSubmitting: false);
      return true;
    } on AuthFailure catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Tidak dapat membuat akun saat ini. Silakan coba lagi.',
      );
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isGoogleSubmitting: true, clearError: true);
    try {
      await _repo.signInWithGoogle();
      state = state.copyWith(isGoogleSubmitting: false);
      return true;
    } on AuthFailure catch (e) {
      state = state.copyWith(
        isGoogleSubmitting: false,
        errorMessage: e.code == 'canceled' ? null : e.message,
      );
      return false;
    } catch (_) {
      state = state.copyWith(
        isGoogleSubmitting: false,
        errorMessage: 'Login Google mengalami kendala. Silakan coba lagi.',
      );
      return false;
    }
  }

  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _repo.sendPasswordResetEmail(email);
      return null;
    } on AuthFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal mengirim tautan reset kata sandi. Silakan coba lagi.';
    }
  }

  Future<void> continueAsGuest() async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _repo.continueAsGuest();
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _repo.signOut();
    } finally {
      state = state.copyWith(isSubmitting: false);
    }
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthActionState>(AuthController.new);
