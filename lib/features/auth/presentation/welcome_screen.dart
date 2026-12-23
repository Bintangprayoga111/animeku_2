import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/animeku_logo.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../data/repositories/auth_repository.dart';
import '../application/auth_providers.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Layar sambutan utama **AnimeKu** (Bahasa Indonesia penuh, tanpa sapaan Jepang).
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final backendMode = ref.watch(authBackendModeProvider);

    return Scaffold(
      body: Stack(
        children: [
          const _AmbientBackground(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 44).clamp(
                        0.0,
                        double.infinity,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const AnimeKuLogo(iconSize: 40),
                            if (backendMode == AuthBackendMode.localDemo)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.primary.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.bolt_rounded,
                                      size: 14,
                                      color: AppColors.primaryLight,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Mode Demo',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _FeaturePreviewBanner(),
                            const SizedBox(height: 28),
                            Text(
                              'Selamat datang di AnimeKu',
                              style: Theme.of(context).textTheme.displaySmall,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Nikmati streaming anime favorit dengan tampilan gelap biru '
                              'langit, simpan daftar tontonan, dan naikkan Level Tontonmu.',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 20),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _HighlightPill(
                                  icon: Icons.play_circle_outline_rounded,
                                  label: 'Mode Tamu Instan',
                                ),
                                _HighlightPill(
                                  icon: Icons.workspace_premium_outlined,
                                  label: 'Level Tonton & XP',
                                ),
                                _HighlightPill(
                                  icon: Icons.sync_rounded,
                                  label: 'Sinkronisasi Favorit',
                                ),
                              ],
                            ),
                            const SizedBox(height: 32),
                            SkyGradientButton(
                              label: 'Mulai Menonton',
                              icon: Icons.play_arrow_rounded,
                              isLoading: authState.isSubmitting,
                              onPressed: () {
                                ref
                                    .read(authControllerProvider.notifier)
                                    .continueAsGuest();
                              },
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: authState.isBusy
                                  ? null
                                  : () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => const LoginScreen(),
                                        ),
                                      );
                                    },
                              child: const Text('Masuk ke Akun'),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Belum punya akun?',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                TextButton(
                                  onPressed: authState.isBusy
                                      ? null
                                      : () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  const RegisterScreen(),
                                            ),
                                          );
                                        },
                                  child: const Text('Buat akun baru'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: AppColors.background),
        Positioned(
          top: -90,
          right: -70,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primary.withValues(alpha: 0.24),
                  AppColors.primary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 180,
          left: -120,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.primaryContainer.withValues(alpha: 0.85),
                  AppColors.background.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeaturePreviewBanner extends StatelessWidget {
  const _FeaturePreviewBanner();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 196,
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: _PosterTile(
              title: 'Aksi & Fantasi',
              subtitle: 'Koleksi Unggulan',
              icon: Icons.auto_awesome_rounded,
              gradient: const LinearGradient(
                colors: [Color(0xFF0C2D48), Color(0xFF0E131B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              accent: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Column(
              children: [
                Expanded(
                  child: _PosterTile(
                    title: 'Lv. 1 → 15+',
                    subtitle: 'Kejar Gelar',
                    icon: Icons.military_tech_rounded,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF16253A), Color(0xFF0E131B)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    accent: AppColors.primaryLight,
                    compact: true,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _PosterTile(
                    title: 'Unduh Offline',
                    subtitle: 'Premium & Trial',
                    icon: Icons.download_for_offline_rounded,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF292112), Color(0xFF0E131B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    accent: AppColors.statusPremium,
                    compact: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PosterTile extends StatelessWidget {
  const _PosterTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.accent,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      padding: EdgeInsets.all(compact ? 8 : 10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: accent, size: compact ? 20 : 26),
    );

    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: compact ? 13 : 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: compact ? 11 : 12,
            color: AppColors.textSecondary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 12 : 18),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.28)),
      ),
      child: compact
          ? Row(
              children: [
                badge,
                const SizedBox(width: 10),
                Expanded(child: texts),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [badge, texts],
            ),
    );
  }
}

class _HighlightPill extends StatelessWidget {
  const _HighlightPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primaryLight),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
