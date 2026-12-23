import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/firebase_config.dart';
import '../models/user_profile.dart';
import 'auth_repository.dart';

/// Implementasi produksi **Firebase Auth + Cloud Firestore + Google Sign-In**.
///
/// Sesuai PRD AnimeKu v1.0, `google_sign_in` diinisialisasi dengan
/// [FirebaseConfig.googleServerClientId] (Web Client ID dari Firebase Console)
/// agar tidak memicu `clientConfigurationError` di Android.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required this._prefs,
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _auth = firebaseAuth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  static const String _guestFlagKey = 'animeku_guest_mode_active_v1';
  static bool _googleInitialized = false;

  final SharedPreferences _prefs;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final StreamController<UserProfile?> _controller =
      StreamController<UserProfile?>.broadcast();

  StreamSubscription<User?>? _authSub;
  UserProfile? _currentUser;

  @override
  AuthBackendMode get backendMode => AuthBackendMode.firebase;

  @override
  UserProfile? get currentUser => _currentUser;

  @override
  Stream<UserProfile?> authStateChanges() {
    _authSub ??= _auth.authStateChanges().listen((user) async {
      if (user != null) {
        await _prefs.remove(_guestFlagKey);
        final profile = await _fetchOrCreateProfile(user);
        _emit(profile);
      } else if (_prefs.getBool(_guestFlagKey) == true) {
        _emit(UserProfile.guest());
      } else {
        _emit(null);
      }
    });

    return Stream<UserProfile?>.multi((multi) {
      multi.add(_currentUser ??
          (_prefs.getBool(_guestFlagKey) == true ? UserProfile.guest() : null));
      final sub = _controller.stream.listen(
        multi.add,
        onError: multi.addError,
      );
      multi.onCancel = sub.cancel;
    });
  }

  void _emit(UserProfile? profile) {
    _currentUser = profile;
    if (!_controller.isClosed) {
      _controller.add(profile);
    }
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    if (!FirebaseConfig.hasGoogleServerClientId) {
      throw const AuthFailure(
        'Konfigurasi serverClientId (Web Client ID) belum diisi. Jalankan dengan '
        '--dart-define=GOOGLE_SERVER_CLIENT_ID=<WEB_CLIENT_ID> atau pakai mode demo.',
        code: 'missing-server-client-id',
      );
    }
    await GoogleSignIn.instance.initialize(
      serverClientId: FirebaseConfig.googleServerClientId,
    );
    _googleInitialized = true;
  }

  Future<UserProfile> _fetchOrCreateProfile(
    User user, {
    String? fallbackDisplayName,
  }) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final fallbackProfile = UserProfile(
      uid: user.uid,
      displayName: (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : (fallbackDisplayName?.trim().isNotEmpty ?? false)
              ? fallbackDisplayName!.trim()
              : (user.email?.split('@').first ?? 'Pengguna AnimeKu'),
      email: user.email ?? '',
      photoUrl: user.photoURL,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );

    try {
      final snapshot = await docRef.get();
      if (!snapshot.exists || snapshot.data() == null) {
        await docRef.set(fallbackProfile.toInitialFirestoreMap());
        return fallbackProfile;
      }
      final data = Map<String, dynamic>.from(snapshot.data()!);
      data['uid'] = user.uid;
      return UserProfile.fromJson(data);
    } catch (_) {
      // Kembalikan profil dari Firebase Auth bila jaringan Firestore sedang gagal.
      return fallbackProfile;
    }
  }

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _prefs.remove(_guestFlagKey);
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Gagal memuat data akun. Silakan coba lagi.');
      }
      final profile = await _fetchOrCreateProfile(user);
      _emit(profile);
      return profile;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<UserProfile> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _prefs.remove(_guestFlagKey);
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Gagal membuat akun baru. Silakan coba lagi.');
      }
      await user.updateDisplayName(displayName.trim());
      final profile = await _fetchOrCreateProfile(
        user,
        fallbackDisplayName: displayName,
      );
      _emit(profile);
      return profile;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<UserProfile> signInWithGoogle() async {
    await _ensureGoogleInitialized();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure(
          'Token Google tidak ditemukan. Pastikan serverClientId sudah sesuai.',
          code: 'missing-id-token',
        );
      }

      final oauthCredential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await _auth.signInWithCredential(oauthCredential);
      await _prefs.remove(_guestFlagKey);

      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailure('Login Google gagal. Silakan coba lagi.');
      }

      final profile = await _fetchOrCreateProfile(
        user,
        fallbackDisplayName: account.displayName,
      );
      _emit(profile);
      return profile;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure(
          'Login Google dibatalkan.',
          code: 'canceled',
        );
      }
      throw AuthFailure(
        'Login Google gagal (${e.code.name}). Pastikan konfigurasi SHA-1 dan '
        'serverClientId sudah benar.',
        code: e.code.name,
      );
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  @override
  Future<UserProfile> continueAsGuest() async {
    await _prefs.setBool(_guestFlagKey, true);
    final guest = UserProfile.guest();
    _emit(guest);
    return guest;
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_guestFlagKey);
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    await _auth.signOut();
    _emit(null);
  }

  AuthFailure _mapFirebaseError(FirebaseAuthException e) {
    final message = switch (e.code) {
      'user-not-found' => 'Akun dengan email tersebut belum terdaftar.',
      'wrong-password' ||
      'invalid-credential' => 'Email atau kata sandi tidak sesuai.',
      'invalid-email' => 'Format email tidak valid.',
      'email-already-in-use' =>
        'Email sudah terdaftar. Silakan masuk atau gunakan email lain.',
      'weak-password' => 'Kata sandi terlalu lemah. Gunakan minimal 6 karakter.',
      'network-request-failed' =>
        'Koneksi internet terputus. Periksa jaringan dan coba lagi.',
      'too-many-requests' =>
        'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.',
      'user-disabled' => 'Akun ini sedang dinonaktifkan.',
      _ => 'Terjadi kendala autentikasi (${e.code}). Silakan coba lagi.',
    };
    return AuthFailure(message, code: e.code);
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _controller.close();
  }
}
