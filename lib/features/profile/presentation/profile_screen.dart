import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/level_table.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/avatar_with_frame.dart';
import '../../../data/models/user_profile.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/presentation/login_screen.dart';
import '../../auth/presentation/register_screen.dart';

/// Layar **Profil** menampilkan status akun/tamu, progres **Level Tonton**,
/// daftar reward, serta aksi Masuk/Keluar.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backendMode = ref.watch(authBackendModeProvider);
    final authState = ref.watch(authControllerProvider);
    final tier = LevelTable.tierForXp(user.xp);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Text(
                  backendMode == AuthBackendMode.firebase
                      ? 'Firebase'
                      : 'Demo Lokal',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  AvatarWithFrame(
                    initials: user.initials,
                    frameId: user.activeFrameId,
                    isGuest: user.isGuest,
                    radius: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.isGuest
                              ? 'Mode Tamu — data belum tersinkron'
                              : user.email,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _MiniTag(
                              label: user.isGuest
                                  ? 'Tamu'
                                  : 'Lv. ${user.level} • ${tier.title}',
                              color: user.isGuest
                                  ? AppColors.textSecondary
                                  : AppColors.primaryLight,
                            ),
                            if (!user.isGuest && user.hasOfflineAccess)
                              const _MiniTag(
                                label: 'Premium',
                                color: AppColors.statusPremium,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (user.isGuest) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Buka Level Tonton & Sinkronisasi',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Daftar atau masuk untuk mengumpulkan +50 XP per episode, '
                      'menyimpan favorit, dan membuka bingkai avatar eksklusif.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    SkyGradientButton(
                      label: 'Masuk ke Akun',
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const LoginScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const RegisterScreen(),
                          ),
                        );
                      },
                      child: const Text('Buat Akun Baru'),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progres Level Tonton',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '${user.xp} XP',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: user.levelProgress),
                        duration: const Duration(milliseconds: 550),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) {
                          return LinearProgressIndicator(
                            value: value,
                            minHeight: 10,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Gelar saat ini: ${tier.title} (${tier.xpRangeLabel})',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (user.unlockedBadges.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: user.unlockedBadges
                            .map(
                              (badge) => Chip(
                                avatar: const Icon(
                                  Icons.military_tech_rounded,
                                  size: 16,
                                  color: AppColors.primaryLight,
                                ),
                                label: Text(badge),
                                backgroundColor: AppColors.primaryContainer,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(
            'Tingkatan Reward Level Tonton',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          ...LevelTable.tiers.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: t.frameColors),
                    ),
                    child: Text(
                      '${t.minLevel}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.background,
                      ),
                    ),
                  ),
                  title: Text('${t.title} (${t.levelRangeLabel})'),
                  subtitle: Text('${t.xpRangeLabel} • ${t.rewardSummary}'),
                  trailing: !user.isGuest && user.xp >= t.minXp
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.statusSuccess,
                        )
                      : const Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.textSecondary,
                          size: 20,
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: authState.isBusy
                ? null
                : () async {
                    await ref.read(authControllerProvider.notifier).signOut();
                  },
            icon: Icon(
              user.isGuest ? Icons.arrow_back_rounded : Icons.logout_rounded,
              color: user.isGuest
                  ? AppColors.textPrimary
                  : AppColors.statusError,
            ),
            label: Text(
              user.isGuest ? 'Kembali ke Layar Sambutan' : 'Keluar dari Akun',
              style: TextStyle(
                color: user.isGuest
                    ? AppColors.textPrimary
                    : AppColors.statusError,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
