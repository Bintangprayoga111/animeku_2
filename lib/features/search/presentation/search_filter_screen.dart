import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

/// Placeholder **Cari & Filter** untuk Fase 1 (pencarian real-time hadir pada Fase 2).
class SearchFilterScreen extends StatelessWidget {
  const SearchFilterScreen({super.key});

  static const _sampleGenres = [
    'Aksi',
    'Fantasi',
    'Petualangan',
    'Komedi',
    'Misteri',
    'Drama',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cari Anime')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TextField(
              enabled: false,
              decoration: InputDecoration(
                hintText: 'Cari judul anime... (aktif di Fase 2)',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Filter Genre Populer',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _sampleGenres
                  .map(
                    (genre) => Chip(
                      label: Text(genre),
                      backgroundColor: AppColors.surfaceVariant,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 28),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: const Icon(
                        Icons.manage_search_rounded,
                        size: 36,
                        color: AppColors.primaryLight,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Pencarian & Filter hadir di Fase 2',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Nantinya kamu bisa mencari judul secara instan serta '
                      'memfilter berdasarkan genre, status tayang, dan tahun rilis.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
