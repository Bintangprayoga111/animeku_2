import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/level_table.dart';
import '../models/user_profile.dart';
import 'auth_repository.dart';

/// Implementasi fallback autentikasi lokal agar aplikasi AnimeKu dapat
/// langsung dijalankan dan didemokan *end-to-end* tanpa kredensial Firebase.
class LocalDemoAuthRepository implements AuthRepository {
  LocalDemoAuthRepository(this._prefs) {
    _seedDefaultDemoAccount();
    _currentUser = _restoreSession();
  }

  static const String _sessionKey = 'animeku_demo_active_session_v1';
  static const String _accountsKey = 'animeku_demo_accounts_v1';

  /// Akun demo bawaan untuk memudahkan pengujian portofolio.
  static const String defaultDemoEmail = 'demo@animeku.id';
  static const String defaultDemoPassword = 'password123';

  final SharedPreferences _prefs;
  final StreamController<UserProfile?> _controller =
      StreamController<UserProfile?>.broadcast();

  UserProfile? _currentUser;

  @override
  AuthBackendMode get backendMode => AuthBackendMode.localDemo;

  @override
  UserProfile? get currentUser => _currentUser;

  @override
  Stream<UserProfile?> authStateChanges() async* {
    yield _currentUser;
    yield* _controller.stream;
  }

  void _seedDefaultDemoAccount() {
    final accounts = _loadAccounts();
    if (accounts.containsKey(defaultDemoEmail)) return;

    const seededXp = 320;
    final seededProfile = UserProfile(
      uid: 'demo_user_001',
      displayName: 'Raka Pratama',
      email: defaultDemoEmail,
      xp: seededXp,
      level: LevelTable.levelForXp(seededXp),
      activeFrameId: 'sky_glow',
      unlockedBadges: const ['Penjelajah Awal'],
      isPremium: false,
      createdAt: DateTime(2026, 12, 1),
    );
    accounts[defaultDemoEmail] = {
      'password': defaultDemoPassword,
      'profile': seededProfile.toJson(),
    };
    _saveAccounts(accounts);
  }

  UserProfile? _restoreSession() {
    final raw = _prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserProfile.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> _loadAccounts() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<void> _saveAccounts(Map<String, dynamic> accounts) async {
    await _prefs.setString(_accountsKey, jsonEncode(accounts));
  }

  Future<void> _setSession(UserProfile? profile) async {
    _currentUser = profile;
    if (profile == null) {
      await _prefs.remove(_sessionKey);
    } else {
      await _prefs.setString(_sessionKey, jsonEncode(profile.toJson()));
    }
    if (!_controller.isClosed) {
      _controller.add(profile);
    }
  }

  @override
  Future<UserProfile> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _loadAccounts();
    final entry = accounts[normalizedEmail];

    if (entry == null) {
      throw const AuthFailure(
        'Email belum terdaftar. Silakan buat akun baru terlebih dahulu.',
        code: 'user-not-found',
      );
    }

    final map = Map<String, dynamic>.from(entry as Map);
    if (map['password'] != password) {
      throw const AuthFailure(
        'Kata sandi salah. Periksa kembali dan coba lagi.',
        code: 'wrong-password',
      );
    }

    final profile = UserProfile.fromJson(
      Map<String, dynamic>.from(map['profile'] as Map),
    );
    await _setSession(profile);
    return profile;
  }

  @override
  Future<UserProfile> registerWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _loadAccounts();

    if (accounts.containsKey(normalizedEmail)) {
      throw const AuthFailure(
        'Email sudah digunakan. Silakan masuk atau pakai email lain.',
        code: 'email-already-in-use',
      );
    }

    final profile = UserProfile(
      uid: 'local_${DateTime.now().millisecondsSinceEpoch}',
      displayName: displayName.trim(),
      email: normalizedEmail,
      xp: 0,
      level: 1,
      activeFrameId: 'sky_basic',
      unlockedBadges: const [],
      isPremium: false,
      createdAt: DateTime.now(),
    );

    accounts[normalizedEmail] = {
      'password': password,
      'profile': profile.toJson(),
    };
    await _saveAccounts(accounts);
    await _setSession(profile);
    return profile;
  }

  @override
  Future<UserProfile> signInWithGoogle() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    const googleEmail = 'pengguna.google@animeku.id';
    final accounts = _loadAccounts();
    final existing = accounts[googleEmail];

    final UserProfile profile;
    if (existing != null) {
      final map = Map<String, dynamic>.from(existing as Map);
      profile = UserProfile.fromJson(
        Map<String, dynamic>.from(map['profile'] as Map),
      );
    } else {
      profile = UserProfile(
        uid: 'demo_google_001',
        displayName: 'Akun Google Demo',
        email: googleEmail,
        xp: 120,
        level: LevelTable.levelForXp(120),
        activeFrameId: 'sky_basic',
        unlockedBadges: const [],
        isPremium: false,
        createdAt: DateTime.now(),
      );
      accounts[googleEmail] = {
        'password': '',
        'profile': profile.toJson(),
      };
      await _saveAccounts(accounts);
    }

    await _setSession(profile);
    return profile;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    final normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.contains('@')) {
      throw const AuthFailure(
        'Format email tidak valid.',
        code: 'invalid-email',
      );
    }
    // Pada mode demo, permintaan reset selalu dianggap berhasil agar alur UI dapat diuji.
  }

  @override
  Future<UserProfile> continueAsGuest() async {
    final guest = UserProfile.guest();
    await _setSession(guest);
    return guest;
  }

  @override
  Future<void> signOut() async {
    await _setSession(null);
  }

  @override
  void dispose() {
    _controller.close();
  }
}
