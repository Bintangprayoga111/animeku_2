import 'package:material_ui/material_ui.dart';

/// Definisi tingkatan **Level Tonton** sesuai PRD AnimeKu v1.0.
@immutable
class LevelTier {
  const LevelTier({
    required this.minLevel,
    required this.maxLevel,
    required this.title,
    required this.minXp,
    required this.maxXp,
    required this.rewardSummary,
    required this.frameId,
    required this.frameLabel,
    required this.frameColors,
    this.badgeId,
    this.badgeLabel,
    this.offlineTrialDays = 0,
  });

  final int minLevel;
  final int? maxLevel;
  final String title;
  final int minXp;
  final int? maxXp;
  final String rewardSummary;
  final String frameId;
  final String frameLabel;
  final List<Color> frameColors;
  final String? badgeId;
  final String? badgeLabel;
  final int offlineTrialDays;

  String get levelRangeLabel =>
      maxLevel == null ? 'Lv. $minLevel+' : 'Lv. $minLevel–$maxLevel';

  String get xpRangeLabel => maxXp == null
      ? '$minXp+ XP'
      : '${_formatNumber(minXp)} – ${_formatNumber(maxXp!)} XP';

  static String _formatNumber(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

/// Tabel XP, gelar, bingkai avatar, badge, dan hadiah *trial* Level Tonton.
abstract final class LevelTable {
  /// XP yang diberikan setiap menonton minimal 80% durasi episode unik.
  static const int xpPerEpisode = 50;

  /// Ambang minimum durasi aktif agar episode dihitung selesai.
  static const double completionThreshold = 0.80;

  static const List<LevelTier> tiers = [
    LevelTier(
      minLevel: 1,
      maxLevel: 2,
      title: 'Pemula',
      minXp: 0,
      maxXp: 249,
      rewardSummary: 'Bingkai Avatar Biru Langit Dasar',
      frameId: 'sky_basic',
      frameLabel: 'Biru Langit Dasar',
      frameColors: [Color(0xFF38BDF8), Color(0xFF0C4A6E)],
    ),
    LevelTier(
      minLevel: 3,
      maxLevel: 5,
      title: 'Penjelajah',
      minXp: 250,
      maxXp: 749,
      rewardSummary: 'Badge "Penjelajah Awal" + Bingkai Kilau Langit',
      frameId: 'sky_glow',
      frameLabel: 'Kilau Langit',
      frameColors: [Color(0xFF7DD3FC), Color(0xFF38BDF8), Color(0xFF0284C7)],
      badgeId: 'badge_explorer',
      badgeLabel: 'Penjelajah Awal',
    ),
    LevelTier(
      minLevel: 6,
      maxLevel: 9,
      title: 'Penggemar',
      minXp: 750,
      maxXp: 1499,
      rewardSummary: 'Badge "Penonton Setia" + Trial Unduh Offline 3 Hari',
      frameId: 'sky_glow',
      frameLabel: 'Kilau Langit',
      frameColors: [Color(0xFF7DD3FC), Color(0xFF38BDF8), Color(0xFF0284C7)],
      badgeId: 'badge_loyal',
      badgeLabel: 'Penonton Setia',
      offlineTrialDays: 3,
    ),
    LevelTier(
      minLevel: 10,
      maxLevel: 14,
      title: 'Maratoner',
      minXp: 1500,
      maxXp: 2499,
      rewardSummary: 'Bingkai Neon Langit + Trial Unduh Offline 7 Hari',
      frameId: 'neon_sky',
      frameLabel: 'Neon Langit',
      frameColors: [Color(0xFFBAE6FD), Color(0xFF38BDF8), Color(0xFF6366F1)],
      offlineTrialDays: 7,
    ),
    LevelTier(
      minLevel: 15,
      maxLevel: null,
      title: 'Legenda',
      minXp: 2500,
      maxXp: null,
      rewardSummary: 'Badge "Legenda AnimeKu" + Bingkai Obsidian Biru',
      frameId: 'obsidian_blue',
      frameLabel: 'Obsidian Biru',
      frameColors: [Color(0xFFFBBF24), Color(0xFF38BDF8), Color(0xFF0F172A)],
      badgeId: 'badge_legend',
      badgeLabel: 'Legenda AnimeKu',
    ),
  ];

  /// Mengembalikan [LevelTier] berdasarkan total [xp].
  static LevelTier tierForXp(int xp) {
    final safeXp = xp < 0 ? 0 : xp;
    for (var i = tiers.length - 1; i >= 0; i--) {
      if (safeXp >= tiers[i].minXp) {
        return tiers[i];
      }
    }
    return tiers.first;
  }

  /// Menghitung angka level detail (1, 2, 3, ...) dari total [xp].
  static int levelForXp(int xp) {
    final safeXp = xp < 0 ? 0 : xp;
    if (safeXp < 250) return 1 + (safeXp ~/ 125); // Lv. 1–2
    if (safeXp < 750) return 3 + ((safeXp - 250) ~/ 167).clamp(0, 2); // Lv. 3–5
    if (safeXp < 1500) return 6 + ((safeXp - 750) ~/ 188).clamp(0, 3); // Lv. 6–9
    if (safeXp < 2500) {
      return 10 + ((safeXp - 1500) ~/ 200).clamp(0, 4); // Lv. 10–14
    }
    return 15 + ((safeXp - 2500) ~/ 300); // Lv. 15+
  }

  /// Mengembalikan progres 0.0–1.0 menuju tier berikutnya.
  static double progressInCurrentTier(int xp) {
    final safeXp = xp < 0 ? 0 : xp;
    final tier = tierForXp(safeXp);
    if (tier.maxXp == null) return 1.0;
    final span = (tier.maxXp! + 1) - tier.minXp;
    if (span <= 0) return 1.0;
    return ((safeXp - tier.minXp) / span).clamp(0.0, 1.0);
  }

  /// Mengembalikan warna bingkai avatar berdasarkan [frameId].
  static List<Color> frameColorsById(String frameId) {
    for (final tier in tiers) {
      if (tier.frameId == frameId) return tier.frameColors;
    }
    return tiers.first.frameColors;
  }
}
