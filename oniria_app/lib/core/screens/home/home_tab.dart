import 'package:flutter/material.dart';

import 'package:oniria_app/core/services/api_service.dart';
import 'package:oniria_app/core/services/session_service.dart';
import 'package:oniria_app/core/theme/app_colors.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

class HomeTab extends StatefulWidget {
  final Map<String, dynamic> user;

  const HomeTab({
    super.key,
    required this.user,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late Future<List<dynamic>> entriesFuture;
  late Future<Map<String, dynamic>?> statsFuture;

  @override
  void initState() {
    super.initState();
    entriesFuture = loadEntries();
    statsFuture = loadStats();
  }

  Future<List<dynamic>> loadEntries() async {
    final userId = await SessionService.getUserId();

    if (userId == null) {
      return [];
    }

    return ApiService.getRecentEntries(userId);
  }

  Future<Map<String, dynamic>?> loadStats() async {
    final userId = await SessionService.getUserId();

    if (userId == null) {
      return null;
    }

    return ApiService.getHomeStats(userId);
  }

  String getGenreName(dynamic entry) {
    final genre = entry['genre'];

    if (genre == null) {
      return 'Unknown';
    }

    return genre['name'] ?? 'Unknown';
  }

  String getFavoriteGenre(Map<String, dynamic> stats,
      AppLocalizations l10n,
      ) {
    final poetry = stats['poetryEntries'] ?? 0;
    final tale = stats['taleEntries'] ?? 0;
    final thought = stats['thoughtEntries'] ?? 0;

    if (poetry == 0 && tale == 0 && thought == 0) {
      return AppLocalizations.of(context)!.noneYet;
    }

    if (poetry >= tale && poetry >= thought) {
      return 'Poetry';
    }

    if (tale >= poetry && tale >= thought) {
      return 'Tale';
    }

    return 'Thought';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: ListView(
          children: [
            Text(
              l10n.appName,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.welcome}, ${widget.user['name']}',
              style: const TextStyle(
                color: AppColors.mutedText,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 32),
            FutureBuilder<List<dynamic>>(
              future: entriesFuture,
              builder: (context, snapshot) {
                final entries = snapshot.data ?? [];

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (entries.isEmpty) {
                  return _SectionCard(
                    title: l10n.lastEntry,
                    child: const Text(
                      'No entries yet.',
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 16,
                      ),
                    ),
                  );
                }

                return _SectionCard(
                  title: l10n.lastEntry,
                  child: _EntryPreviewCard(
                    entry: entries.first,
                    genre: getGenreName(entries.first),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),
            FutureBuilder<Map<String, dynamic>?>(
              future: statsFuture,
              builder: (context, snapshot) {
                final stats = snapshot.data;

                if (stats == null) {
                  return const SizedBox.shrink();
                }

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _QuickStatCard(
                            value: '${stats['totalEntries']}',
                            label: l10n.entries,
                            icon: Icons.menu_book_outlined,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _QuickStatCard(
                            value: '${stats['totalWords']}',
                            label: l10n.words,
                            icon: Icons.edit_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _FavoriteGenreCard(
                      genre: getFavoriteGenre(stats, l10n),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            Text(
              l10n.recentEntries,
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            FutureBuilder<List<dynamic>>(
              future: entriesFuture,
              builder: (context, snapshot) {
                final entries = snapshot.data ?? [];

                if (entries.isEmpty) {
                  return const Text(
                    'No entries yet.',
                    style: TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 16,
                    ),
                  );
                }

                return Column(
                  children: entries.take(4).map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _EntryPreviewCard(
                        entry: entry,
                        genre: getGenreName(entry),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.gold.withOpacity(0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _EntryPreviewCard extends StatelessWidget {
  final dynamic entry;
  final String genre;

  const _EntryPreviewCard({
    required this.entry,
    required this.genre,
  });

  @override
  Widget build(BuildContext context) {
    final isFavorite = entry['isFavorite'] == true;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.backgroundSoft,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.gold.withOpacity(
            isFavorite ? 0.34 : 0.12,
          ),
        ),
        boxShadow: isFavorite
            ? [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  entry['title'] ?? '',
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (isFavorite)
                const Icon(
                  Icons.star,
                  color: AppColors.gold,
                  size: 20,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            genre,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            entry['text'] ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const _QuickStatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.gold.withOpacity(0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.gold,
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.mutedText,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteGenreCard extends StatelessWidget {
  final String genre;

  const _FavoriteGenreCard({
    required this.genre,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.gold.withOpacity(0.14),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome,
            color: AppColors.gold,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.favoriteGenre,
              style: TextStyle(
                color: AppColors.mutedText,
                fontSize: 16,
              ),
            ),
          ),
          Text(
            genre,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}