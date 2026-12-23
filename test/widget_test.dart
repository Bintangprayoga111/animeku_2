import 'dart:ui';

import 'package:animestreaming/core/constants/level_table.dart';
import 'package:animestreaming/data/repositories/auth_repository.dart';
import 'package:animestreaming/data/repositories/local_demo_auth_repository.dart';
import 'package:animestreaming/features/auth/application/auth_providers.dart';
import 'package:animestreaming/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LevelTable', () {
    test('memetakan XP ke tier dan level sesuai PRD', () {
      expect(LevelTable.tierForXp(0).title, 'Pemula');
      expect(LevelTable.levelForXp(0), 1);

      expect(LevelTable.tierForXp(250).title, 'Penjelajah');
      expect(LevelTable.levelForXp(250), 3);

      expect(LevelTable.tierForXp(750).title, 'Penggemar');
      expect(LevelTable.tierForXp(750).offlineTrialDays, 3);

      expect(LevelTable.tierForXp(1500).title, 'Maratoner');
      expect(LevelTable.tierForXp(1500).offlineTrialDays, 7);

      expect(LevelTable.tierForXp(2500).title, 'Legenda');
      expect(LevelTable.progressInCurrentTier(2600), 1.0);
    });
  });

  group('LocalDemoAuthRepository', () {
    test('mendukung daftar, keluar, masuk ulang, dan validasi sandi', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = LocalDemoAuthRepository(prefs);
      addTearDown(repo.dispose);

      final created = await repo.registerWithEmail(
        displayName: 'Bintang',
        email: 'bintang@animeku.id',
        password: 'password123',
      );
      expect(created.displayName, 'Bintang');
      expect(created.isGuest, isFalse);

      await repo.signOut();
      expect(repo.currentUser, isNull);

      await expectLater(
        () => repo.signInWithEmail(
          email: 'bintang@animeku.id',
          password: 'salah',
        ),
        throwsA(isA<AuthFailure>()),
      );

      final signedIn = await repo.signInWithEmail(
        email: 'bintang@animeku.id',
        password: 'password123',
      );
      expect(signedIn.email, 'bintang@animeku.id');
    });

    test('menyimpan sesi Mode Tamu di SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = LocalDemoAuthRepository(prefs);
      addTearDown(repo.dispose);

      final guest = await repo.continueAsGuest();
      expect(guest.isGuest, isTrue);

      final restoredRepo = LocalDemoAuthRepository(prefs);
      addTearDown(restoredRepo.dispose);
      expect(restoredRepo.currentUser?.isGuest, isTrue);
    });
  });

  group('AnimeKu Fase 1 Widget Flow', () {
    testWidgets('menampilkan WelcomeScreen dan masuk ke Mode Tamu 4 tab', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            firebaseReadyProvider.overrideWithValue(false),
          ],
          child: const AnimeKuApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Selamat datang di AnimeKu'), findsOneWidget);
      expect(find.text('Mulai Menonton'), findsOneWidget);
      expect(find.text('Masuk ke Akun'), findsOneWidget);

      await tester.tap(find.text('Mulai Menonton'));
      await tester.pumpAndSettle();

      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Cari'), findsOneWidget);
      expect(find.text('Favorit'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);

      await tester.tap(find.text('Favorit'));
      await tester.pumpAndSettle();

      expect(
        find.text('Masuk dulu untuk menyimpan anime ini ke daftar favoritmu.'),
        findsOneWidget,
      );
    });
  });
}
