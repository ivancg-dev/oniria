import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';
import 'package:oniria_app/core/services/api_service.dart';
import 'package:oniria_app/core/services/session_service.dart';
import 'package:oniria_app/core/theme/app_colors.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late Future<Map<String, dynamic>?> statsFuture;

  @override
  void initState() {
    super.initState();
    statsFuture = loadStats();
  }

  Future<Map<String, dynamic>?> loadStats() async {
    final userId = await SessionService.getUserId();

    if (userId == null) {
      return null;
    }

    return ApiService.getStats(userId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: FutureBuilder<Map<String, dynamic>?>(
          future: statsFuture,
          builder: (context, snapshot) {
            final stats = snapshot.data;

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (stats == null) {
              return const Center(
                child: Text(
                  'No stats available.',
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 18,
                  ),
                ),
              );
            }

            return ListView(
              children: [
                Text(
                  l10n.stats,
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.yourWritingRhythm,
                  style: TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Entries',
                        value: '${stats['totalEntries']}',
                        icon: Icons.menu_book_outlined,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _StatCard(
                        label: 'Words',
                        value: '${stats['totalWords']}',
                        icon: Icons.edit_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _GenreBar(
                  label: 'Poetry',
                  value: stats['poetryEntries'] ?? 0,
                  total: stats['totalEntries'] ?? 0,
                ),
                _GenreBar(
                  label: 'Tale',
                  value: stats['taleEntries'] ?? 0,
                  total: stats['totalEntries'] ?? 0,
                ),
                _GenreBar(
                  label: 'Thought',
                  value: stats['thoughtEntries'] ?? 0,
                  total: stats['totalEntries'] ?? 0,
                ),
                const SizedBox(height: 22),
                _StatCard(
                  label: 'Favorites',
                  value: '${stats['favoriteEntries']}',
                  icon: Icons.star_border,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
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
          color: AppColors.gold.withOpacity(0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.gold,
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 32,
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

class _GenreBar extends StatelessWidget {
  final String label;
  final int value;
  final int total;

  const _GenreBar({
    required this.label,
    required this.value,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : value / total;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.gold.withOpacity(0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 17,
                  ),
                ),
              ),
              Text(
                '$value',
                style: const TextStyle(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.cardLight,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}