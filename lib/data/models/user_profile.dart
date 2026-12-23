import 'package:flutter/foundation.dart';

import '../../core/constants/level_table.dart';

/// Model profil pengguna sesuai skema koleksi `users/{uid}` di PRD AnimeKu v1.0.
@immutable
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.xp = 0,
    this.level = 1,
    this.activeFrameId = 'sky_basic',
    this.unlockedBadges = const [],
    this.isPremium = false,
    this.premiumUntil,
    this.offlineTrialUntil,
    this.createdAt,
    this.isGuest = false,
  });

  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final int xp;
  final int level;
  final String activeFrameId;
  final List<String> unlockedBadges;
  final bool isPremium;
  final DateTime? premiumUntil;
  final DateTime? offlineTrialUntil;
  final DateTime? createdAt;

  /// Menandai sesi **Pengunjung Tamu (Guest)** lokal tanpa akun terdaftar.
  final bool isGuest;

  /// Profil tamu standar untuk menjelajahi katalog dan memutar video sampel.
  factory UserProfile.guest() {
    return UserProfile(
      uid: 'guest_local',
      displayName: 'Tamu AnimeKu',
      email: '',
      xp: 0,
      level: 1,
      activeFrameId: 'sky_basic',
      isGuest: true,
      createdAt: DateTime.now(),
    );
  }

  /// Gelar saat ini berdasarkan tabel **Level Tonton**.
  String get levelTitle => LevelTable.tierForXp(xp).title;

  /// Progres 0.0–1.0 dalam rentang tier level saat ini.
  double get levelProgress => LevelTable.progressInCurrentTier(xp);

  /// Mengecek apakah pengguna memiliki akses aktif ke fitur **Unduh Offline**.
  bool get hasOfflineAccess {
    if (isGuest) return false;
    final now = DateTime.now();
    if (isPremium && (premiumUntil == null || premiumUntil!.isAfter(now))) {
      return true;
    }
    if (offlineTrialUntil != null && offlineTrialUntil!.isAfter(now)) {
      return true;
    }
    return false;
  }

  /// Inisial nama untuk avatar ketika [photoUrl] kosong.
  String get initials {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return 'A';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }

  UserProfile copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? photoUrl,
    int? xp,
    int? level,
    String? activeFrameId,
    List<String>? unlockedBadges,
    bool? isPremium,
    DateTime? premiumUntil,
    DateTime? offlineTrialUntil,
    DateTime? createdAt,
    bool? isGuest,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      activeFrameId: activeFrameId ?? this.activeFrameId,
      unlockedBadges: unlockedBadges ?? this.unlockedBadges,
      isPremium: isPremium ?? this.isPremium,
      premiumUntil: premiumUntil ?? this.premiumUntil,
      offlineTrialUntil: offlineTrialUntil ?? this.offlineTrialUntil,
      createdAt: createdAt ?? this.createdAt,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'xp': xp,
      'level': level,
      'activeFrameId': activeFrameId,
      'unlockedBadges': unlockedBadges,
      'isPremium': isPremium,
      'premiumUntil': premiumUntil?.toIso8601String(),
      'offlineTrialUntil': offlineTrialUntil?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'isGuest': isGuest,
    };
  }

  /// Payload pembuatan dokumen awal `users/{uid}` di Cloud Firestore.
  ///
  /// Field `isPremium` dan `premiumUntil` hanya di-set `false`/`null` saat
  /// pembuatan pertama dan tidak boleh dimodifikasi sendiri dari aplikasi.
  Map<String, dynamic> toInitialFirestoreMap() {
    return {
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'xp': xp,
      'level': level,
      'activeFrameId': activeFrameId,
      'unlockedBadges': unlockedBadges,
      'isPremium': false,
      'premiumUntil': null,
      'offlineTrialUntil': null,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is DateTime) return value;
      if (value is String) return DateTime.tryParse(value);
      // Mendukung Timestamp Firestore tanpa mengimpor paket di model murni.
      try {
        final dynamic converted = (value as dynamic).toDate();
        if (converted is DateTime) return converted;
      } catch (_) {}
      return null;
    }

    final rawBadges = json['unlockedBadges'];
    final badges = rawBadges is Iterable
        ? rawBadges.map((e) => e.toString()).toList()
        : const <String>[];

    final rawXp = (json['xp'] as num?)?.toInt() ?? 0;

    return UserProfile(
      uid: (json['uid'] as String?) ?? '',
      displayName: (json['displayName'] as String?) ?? 'Pengguna AnimeKu',
      email: (json['email'] as String?) ?? '',
      photoUrl: json['photoUrl'] as String?,
      xp: rawXp,
      level: (json['level'] as num?)?.toInt() ?? LevelTable.levelForXp(rawXp),
      activeFrameId: (json['activeFrameId'] as String?) ?? 'sky_basic',
      unlockedBadges: badges,
      isPremium: (json['isPremium'] as bool?) ?? false,
      premiumUntil: parseDate(json['premiumUntil']),
      offlineTrialUntil: parseDate(json['offlineTrialUntil']),
      createdAt: parseDate(json['createdAt']),
      isGuest: (json['isGuest'] as bool?) ?? false,
    );
  }
}
