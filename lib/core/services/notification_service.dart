/// Layanan notifikasi lokal / FCM dasar.
///
/// Disiapkan sejak Fase 1 sebagai titik integrasi notifikasi episode baru
/// pada Fase 4 (FR-07).
class NotificationService {
  const NotificationService();

  Future<void> initialize() async {
    // Integrasi notifikasi lokal dan FCM akan ditambahkan pada Fase 4.
  }

  Future<void> scheduleNewEpisodeReminder({
    required String animeTitle,
    required int episodeNumber,
  }) async {
    // Placeholder untuk penjadwalan notifikasi episode baru.
  }
}
