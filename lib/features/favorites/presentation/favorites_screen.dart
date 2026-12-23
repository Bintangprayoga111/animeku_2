import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../data/models/user_profile.dart';
import '../../auth/presentation/login_screen.dart';
import '../../auth/presentation/register_screen.dart';

/// Layar **Favorit / Watchlist**.
///
/// Bagi **Pengunjung Tamu (Guest)**, layar ini menampilkan pesan ajakan masuk
/// sesuai pedoman PRD AnimeKu v1.0.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorit')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: user.isGuest ? _buildGuestView(context) : _buildEmptyView(context),
        ),
      ),
    );
  }

  Widget _buildGuestView(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
              ),
            ),
            child: const Icon(
              Icons.bookmark_border_rounded,
              size: 36,
              color: AppColors.primaryLight,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Daftar favorit terkunci',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Masuk dulu untuk menyimpan anime ini ke daftar favoritmu.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        SkyGradientButton(
          label: 'Masuk ke Akun',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
            );
          },
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
            );
          },
          child: const Text('Buat Akun Baru'),
        ),
      ],
    );
  }

  Widget _buildEmptyView(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: const Icon(
            Icons.favorite_border_rounded,
            size: 34,
            color: AppColors.primaryLight,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Belum ada anime favorit',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Saat katalog Fase 2 & sinkronisasi Firestore Fase 3 aktif, anime '
          'favoritmu akan tersimpan otomatis di akun ${user.email}.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
