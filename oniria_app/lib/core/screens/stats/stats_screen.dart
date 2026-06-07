import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../../models/entry_statistics.dart';
import '../../services/api_exception.dart';
import '../../services/api_service.dart';
import '../../state/entry_store.dart';
import '../../theme/app_colors.dart';
import '../../utils/localization_utils.dart';
import '../../widgets/async_state_view.dart';

/// Pantalla de estadisticas agregadas, con filtro opcional por periodo.
class StatsScreen extends StatefulWidget {
  final EntryStore store;
  final ApiService apiService;

  StatsScreen({super.key, required this.store, ApiService? apiService})
    : apiService = apiService ?? ApiService.instance;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  EntryStatistics? _statistics;
  ApiException? _error;
  DateTime? _dateFrom;
  DateTime? _dateTo;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _statistics = widget.store.statistics;
    _loadStats();
  }

  Future<void> _loadStats() async {
    if (_isLoading) {
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final stats = await widget.apiService.getStats(
        dateFrom: _dateFrom,
        dateTo: _dateTo,
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _statistics = stats;
      });
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _error = exception;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _pickDate({required bool from}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (from ? _dateFrom : _dateTo) ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null) {
      return;
    }
    if (!mounted) {
      return;
    }

    setState(() {
      if (from) {
        _dateFrom = DateTime(picked.year, picked.month, picked.day);
      } else {
        _dateTo = DateTime(picked.year, picked.month, picked.day);
      }
    });
    await _loadStats();
  }

  Future<void> _clearPeriod() async {
    setState(() {
      _dateFrom = null;
      _dateTo = null;
    });
    await _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          if (_isLoading && _statistics == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_statistics == null) {
            return RefreshIndicator(
              onRefresh: _loadStats,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 500,
                    child: AsyncStateView(
                      icon: Icons.bar_chart_outlined,
                      message: _error == null
                          ? l10n.noStatsAvailable
                          : localizedApiError(context, _error!),
                      onRetry: _loadStats,
                    ),
                  ),
                ],
              ),
            );
          }

          final stats = _statistics!;
          final genreCounts = <String, int>{
            for (final genre in widget.store.genres)
              genre.name: stats.entriesByGenre[genre.name] ?? 0,
            for (final entry in stats.entriesByGenre.entries)
              if (!widget.store.genres.any((genre) => genre.name == entry.key))
                entry.key: entry.value,
          };

          return RefreshIndicator(
            onRefresh: _loadStats,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(26),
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
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 22),
                _buildPeriodControls(l10n),
                if (_isLoading) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: l10n.entries,
                        value: '${stats.totalEntries}',
                        icon: Icons.menu_book_outlined,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _StatCard(
                        label: l10n.words,
                        value: '${stats.totalWords}',
                        icon: Icons.edit_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: l10n.currentStreak,
                        value: '${stats.currentStreakDays}',
                        icon: Icons.local_fire_department_outlined,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _StatCard(
                        label: l10n.maxStreak,
                        value: '${stats.maxStreakDays}',
                        icon: Icons.emoji_events_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: l10n.wordsThisWeek,
                        value: '${stats.wordsThisWeek}',
                        icon: Icons.calendar_view_week_outlined,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _StatCard(
                        label: l10n.wordsThisMonth,
                        value: '${stats.wordsThisMonth}',
                        icon: Icons.calendar_month_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _InsightCard(
                  label: l10n.mostActiveWeekday,
                  value: weekdayDisplayName(l10n, stats.mostActiveWeekday),
                  icon: Icons.event_available_outlined,
                ),
                const SizedBox(height: 14),
                _InsightCard(
                  label: l10n.mostUsedGenreInPeriod,
                  value: stats.mostUsedGenreInPeriod == null
                      ? l10n.noneYet
                      : genreDisplayName(l10n, stats.mostUsedGenreInPeriod!),
                  icon: Icons.category_outlined,
                ),
                const SizedBox(height: 14),
                _InsightCard(
                  label: l10n.averageWords,
                  value:
                      '${l10n.week}: ${stats.averageWordsPerWeek.toStringAsFixed(1)} · '
                      '${l10n.month}: ${stats.averageWordsPerMonth.toStringAsFixed(1)}',
                  icon: Icons.show_chart_outlined,
                ),
                const SizedBox(height: 22),
                ...genreCounts.entries.map(
                  (entry) => _GenreBar(
                    label: genreDisplayName(l10n, entry.key),
                    value: entry.value,
                    total: stats.totalEntries,
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodControls(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.period,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(from: true),
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    _dateFrom == null ? l10n.dateFrom : _formatDate(_dateFrom!),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(from: false),
                  icon: const Icon(Icons.date_range),
                  label: Text(
                    _dateTo == null ? l10n.dateTo : _formatDate(_dateTo!),
                  ),
                ),
              ),
            ],
          ),
          if (_dateFrom != null || _dateTo != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _clearPeriod,
                icon: const Icon(Icons.close),
                label: Text(l10n.clearPeriod),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime value) {
    return '${value.day.toString().padLeft(2, '0')}/'
        '${value.month.toString().padLeft(2, '0')}/'
        '${value.year.toString().padLeft(4, '0')}';
  }
}

/// Tarjeta de metrica numerica principal.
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
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.gold),
          const SizedBox(height: 16),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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

/// Tarjeta de insight textual derivado de las estadisticas.
class _InsightCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InsightCard({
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
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.gold),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(color: AppColors.text, fontSize: 17),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra horizontal que representa el peso de un genero.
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
    final progress = total == 0
        ? 0.0
        : (value / total).clamp(0.0, 1.0).toDouble();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: AppColors.text, fontSize: 17),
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
