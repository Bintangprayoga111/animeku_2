import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animeku_logo.dart';
import '../../../core/widgets/guest_auth_prompt.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../auth/application/auth_providers.dart';

/// Placeholder **Beranda** untuk Fase 1 (katalog JSON lokal akan ditambahkan pada Fase 2).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backendMode = ref.watch(authBackendModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const AnimeKuLogo(iconSize: 32),
        actions: [
          if (user.isGuest)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: TextButton.icon(
                onPressed: () => showGuestAuthPrompt(
                  context,
                  title: 'Simpan progres tontonanmu',
                  message:
                      'Masuk untuk menyimpan favorit, riwayat lanjut nonton, dan naikkan Level Tontonmu.',
                ),
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text('Masuk'),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Chip(
                avatar: const Icon(
                  Icons.bolt_rounded,
                  size: 16,
                  color: AppColors.primaryLight,
                ),
                label: Text(
                  'Lv. ${user.level}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryLight,
                  ),
                ),
                backgroundColor: AppColors.primaryContainer,
                side: BorderSide(
                  color: AppColors.primary.withValues(alpha: 0.35),
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            user.isGuest
                ? 'Halo, Pengunjung!'
                : 'Halo, ${user.displayName}!',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            user.isGuest
                ? 'Kamu sedang menjelajah dalam Mode Tamu.'
                : 'Siap melanjutkan tontonan anime hari ini?',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF0C2D48), Color(0xFF0E131B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Fase 1 Selesai — Fondasi & Autentikasi',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryLight,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Katalog anime hadir di Fase 2',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Carousel banner unggulan, daftar Sedang Tayang, Terpopuler, '
                  'dan Baru Diperbarui akan dimuat dari JSON lokal dengan Repository Pattern.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatusBadge(
                      label: backendMode == AuthBackendMode.firebase
                          ? 'Firebase Aktif'
                          : 'Mode Demo Lokal',
                      color: backendMode == AuthBackendMode.firebase
                          ? AppColors.statusSuccess
                          : AppColors.primaryLight,
                    ),
                    _StatusBadge(
                      label: user.isGuest ? 'Sesi Tamu' : 'Sesi Terdaftar',
                      color: user.isGuest
                          ? AppColors.textSecondary
                          : AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Aksi Cepat Uji Coba',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: AppColors.primaryLight,
                ),
              ),
              title: const Text('Coba Simpan ke Favorit'),
              subtitle: Text(
                user.isGuest
                    ? 'Akan menampilkan ajakan masuk untuk Mode Tamu.'
                    : 'Tersedia untuk akunmu (sync Firestore di Fase 3).',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                if (user.isGuest) {
                  showGuestAuthPrompt(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Sinkronisasi Favorit akan aktif setelah katalog Fase 2–3 selesai.',
                      ),
                    ),
                  );
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.statusPremium.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.download_for_offline_outlined,
                  color: AppColors.statusPremium,
                ),
              ),
              title: const Text('Unduh Offline'),
              subtitle: Text(
                user.hasOfflineAccess
                    ? 'Akses aktif untuk akunmu.'
                    : 'Khusus akun Premium atau pemilik trial Level Tonton.',
              ),
              trailing: const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.statusPremium,
              ),
              onTap: () {
                if (user.isGuest) {
                  showGuestAuthPrompt(
                    context,
                    title: 'Unduh Offline (Premium)',
                    message:
                        'Masuk dulu untuk melihat status akun dan membuka akses trial Unduh Offline.',
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Layar Premium & Unduh Offline akan dibangun pada Fase 5.',
                      ),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
