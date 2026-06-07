import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../../models/app_user.dart';
import '../../models/entry.dart';
import '../../models/entry_statistics.dart';
import '../../state/entry_store.dart';
import '../../theme/app_colors.dart';
import '../../utils/localization_utils.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/entry_card.dart';
import '../entry/entry_detail_screen.dart';

/// Pestana de inicio con saludo, resumen rapido y entradas recientes.
class HomeTab extends StatelessWidget {
  final AppUser user;
  final EntryStore store;

  const HomeTab({super.key, required this.user, required this.store});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: AnimatedBuilder(
        animation: store,
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: store.refreshHome,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(26),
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
                  '${l10n.welcome}, ${user.name}',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 32),
                _buildLastEntry(context, l10n),
                const SizedBox(height: 22),
                _buildStats(context, l10n),
                const SizedBox(height: 28),
                Text(
                  l10n.recentEntries,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                _buildRecentEntries(context, l10n),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLastEntry(BuildContext context, AppLocalizations l10n) {
    if (store.isLoadingRecentEntries && store.recentEntries.isEmpty) {
      return _SectionCard(
        title: l10n.lastEntry,
        child: const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    final entriesError = store.recentEntriesError;
    if (entriesError != null && store.recentEntries.isEmpty) {
      return _SectionCard(
        title: l10n.lastEntry,
        child: AsyncStateView(
          icon: Icons.cloud_off_outlined,
          message: localizedApiError(context, entriesError),
          onRetry: store.loadRecentEntries,
        ),
      );
    }

    if (store.recentEntries.isEmpty) {
      return _SectionCard(
        title: l10n.lastEntry,
        child: Text(
          l10n.noEntries,
          style: const TextStyle(color: AppColors.mutedText, fontSize: 16),
        ),
      );
    }

    return _SectionCard(
      title: l10n.lastEntry,
      child: EntryCard(
        entry: store.recentEntries.first,
        previewLines: 2,
        onTap: () => _openEntry(context, store.recentEntries.first),
      ),
    );
  }

  Widget _buildStats(BuildContext context, AppLocalizations l10n) {
    final stats = store.statistics;

    if (store.isLoadingStats && stats == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (stats == null) {
      return _SectionCard(
        title: l10n.stats,
        child: Text(
          store.statsError == null
              ? l10n.noStatsAvailable
              : localizedApiError(context, store.statsError!),
          style: const TextStyle(color: AppColors.mutedText, fontSize: 16),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _QuickStatCard(
                value: '${stats.totalEntries}',
                label: l10n.entries,
                icon: Icons.menu_book_outlined,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _QuickStatCard(
                value: '${stats.totalWords}',
                label: l10n.words,
                icon: Icons.edit_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _FavoriteGenreCard(genre: _favoriteGenre(l10n, stats)),
      ],
    );
  }

  Widget _buildRecentEntries(BuildContext context, AppLocalizations l10n) {
    if (store.recentEntries.isEmpty) {
      return Text(
        l10n.noEntries,
        style: const TextStyle(color: AppColors.mutedText, fontSize: 16),
      );
    }

    return Column(
      children: store.recentEntries
          .map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: EntryCard(
                entry: entry,
                onTap: () => _openEntry(context, entry),
              ),
            );
          })
          .toList(growable: false),
    );
  }

  String _favoriteGenre(AppLocalizations l10n, EntryStatistics stats) {
    final counts = stats.entriesByGenre.map(
      (name, count) => MapEntry(genreDisplayName(l10n, name), count),
    );
    final maxCount = counts.values.fold<int>(0, (max, value) {
      return value > max ? value : max;
    });

    if (maxCount == 0) {
      return l10n.noneYet;
    }

    return counts.entries.firstWhere((entry) => entry.value == maxCount).key;
  }

  void _openEntry(BuildContext context, Entry entry) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EntryDetailScreen(store: store, entry: entry),
      ),
    );
  }
}

/// Seccion visual reutilizable dentro del panel de inicio.
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.14)),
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

/// Tarjeta compacta para una metrica destacada.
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
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.gold),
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
            style: const TextStyle(color: AppColors.mutedText, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta que muestra el genero mas usado del usuario.
class _FavoriteGenreCard extends StatelessWidget {
  final String genre;

  const _FavoriteGenreCard({required this.genre});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.gold),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.favoriteGenre,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 16),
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
