import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/animeku_logo.dart';
import 'data/repositories/firebase_bootstrap.dart';
import 'features/auth/application/auth_providers.dart';
import 'features/auth/presentation/welcome_screen.dart';
import 'features/shell/presentation/main_shell_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final firebaseReady = await tryInitializeFirebase();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseReadyProvider.overrideWithValue(firebaseReady),
      ],
      child: const AnimeKuApp(),
    ),
  );
}

/// Root widget aplikasi **AnimeKu**.
class AnimeKuApp extends StatelessWidget {
  const AnimeKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AnimeKu',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.dark,
      home: const AuthGate(),
    );
  }
}

/// Mengarahkan pengguna ke [MainShellScreen] bila sesi (akun atau Tamu) aktif,
/// atau ke [WelcomeScreen] bila belum memilih cara masuk.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const _SplashLoadingView(),
      error: (_, _) => const WelcomeScreen(),
      data: (user) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: user == null
              ? const WelcomeScreen(key: ValueKey('welcome'))
              : MainShellScreen(
                  key: ValueKey('shell_${user.uid}_${user.isGuest}'),
                  user: user,
                ),
        );
      },
    );
  }
}

class _SplashLoadingView extends StatelessWidget {
  const _SplashLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimeKuLogo(iconSize: 64, axis: Axis.vertical),
            SizedBox(height: 28),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
