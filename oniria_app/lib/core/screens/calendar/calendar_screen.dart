import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../../models/entry.dart';
import '../../services/api_exception.dart';
import '../../services/api_service.dart';
import '../../state/entry_store.dart';
import '../../theme/app_colors.dart';
import '../../utils/localization_utils.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/entry_card.dart';
import '../entry/entry_detail_screen.dart';

/// Calendario mensual con recuento diario de entradas y detalle por dia.
class CalendarScreen extends StatefulWidget {
  final EntryStore store;
  final ApiService apiService;

  CalendarScreen({super.key, required this.store, ApiService? apiService})
    : apiService = apiService ?? ApiService.instance;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _selectedDay;
  Map<DateTime, int> _countsByDay = const {};
  List<Entry> _selectedEntries = const [];
  ApiException? _calendarError;
  ApiException? _entriesError;
  bool _isLoadingCalendar = false;
  bool _isLoadingEntries = false;

  @override
  void initState() {
    super.initState();
    _loadCalendar();
  }

  Future<void> _loadCalendar() async {
    setState(() {
      _isLoadingCalendar = true;
      _calendarError = null;
    });

    try {
      final days = await widget.apiService.getEntryCalendar(
        month: _visibleMonth,
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _countsByDay = {for (final day in days) _dateOnly(day.date): day.count};
      });
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _calendarError = exception;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingCalendar = false;
        });
      }
    }
  }

  Future<void> _selectDay(DateTime day) async {
    final normalizedDay = _dateOnly(day);
    setState(() {
      _selectedDay = normalizedDay;
      _selectedEntries = const [];
      _entriesError = null;
    });

    if ((_countsByDay[normalizedDay] ?? 0) == 0) {
      return;
    }

    setState(() {
      _isLoadingEntries = true;
    });

    try {
      final result = await widget.apiService.getEntries(
        page: 0,
        size: 100,
        dateFrom: normalizedDay,
        dateTo: normalizedDay,
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _selectedEntries = result.content;
      });
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          _entriesError = exception;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingEntries = false;
        });
      }
    }
  }

  Future<void> _changeMonth(int delta) async {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
      _selectedDay = null;
      _selectedEntries = const [];
    });
    await _loadCalendar();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadCalendar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(26, 26, 26, 110),
          children: [
            Text(
              l10n.calendar,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.entryCalendarSubtitle,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 18),
            ),
            const SizedBox(height: 24),
            _buildMonthHeader(l10n),
            const SizedBox(height: 14),
            if (_calendarError != null)
              AsyncStateView(
                icon: Icons.calendar_month_outlined,
                message: localizedApiError(context, _calendarError!),
                onRetry: _loadCalendar,
              )
            else
              _buildCalendarGrid(l10n),
            const SizedBox(height: 24),
            _buildSelectedDayEntries(l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthHeader(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final label = DateFormat.yMMMM(locale).format(_visibleMonth);

    return Row(
      children: [
        IconButton(
          tooltip: l10n.previousMonth,
          onPressed: _isLoadingCalendar ? null : () => _changeMonth(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.text,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.nextMonth,
          onPressed: _isLoadingCalendar ? null : () => _changeMonth(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildCalendarGrid(AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final daysInMonth = DateUtils.getDaysInMonth(
      _visibleMonth.year,
      _visibleMonth.month,
    );
    final firstDay = DateTime(_visibleMonth.year, _visibleMonth.month);
    final leadingEmptyDays = firstDay.weekday - DateTime.monday;
    final cellCount = leadingEmptyDays + daysInMonth;
    final weekdayLabels = List.generate(
      7,
      (index) => DateFormat.E(locale).format(DateTime(2024, 1, 1 + index)),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          Row(
            children: weekdayLabels
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(growable: false),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cellCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              if (index < leadingEmptyDays) {
                return const SizedBox.shrink();
              }

              final dayNumber = index - leadingEmptyDays + 1;
              final date = DateTime(
                _visibleMonth.year,
                _visibleMonth.month,
                dayNumber,
              );
              final count = _countsByDay[_dateOnly(date)] ?? 0;
              final selected = _isSameDay(date, _selectedDay);

              return _CalendarDayCell(
                day: dayNumber,
                count: count,
                selected: selected,
                onTap: () => _selectDay(date),
              );
            },
          ),
          if (_isLoadingCalendar) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectedDayEntries(AppLocalizations l10n) {
    final selectedDay = _selectedDay;
    if (selectedDay == null) {
      return Text(
        l10n.selectMarkedDay,
        style: const TextStyle(color: AppColors.mutedText),
      );
    }

    final locale = Localizations.localeOf(context).toLanguageTag();
    final label = DateFormat.yMMMMd(locale).format(selectedDay);

    if (_isLoadingEntries) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_entriesError != null) {
      return AsyncStateView(
        icon: Icons.cloud_off_outlined,
        message: localizedApiError(context, _entriesError!),
        onRetry: () => _selectDay(selectedDay),
      );
    }

    if (_selectedEntries.isEmpty) {
      return AsyncStateView(
        icon: Icons.event_busy_outlined,
        message: l10n.noEntriesThisDay,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.entriesForDate(label),
          style: const TextStyle(
            color: AppColors.gold,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        ..._selectedEntries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: EntryCard(
              entry: entry,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        EntryDetailScreen(store: widget.store, entry: entry),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  bool _isSameDay(DateTime first, DateTime? second) {
    return second != null &&
        first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }
}

/// Celda individual del calendario con indicador de actividad.
class _CalendarDayCell extends StatelessWidget {
  final int day;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _CalendarDayCell({
    required this.day,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasEntries = count > 0;

    return Semantics(
      button: true,
      label: hasEntries ? '$day, $count entries' : '$day',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: selected
                ? AppColors.gold
                : hasEntries
                ? AppColors.gold.withValues(alpha: 0.18)
                : AppColors.cardLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasEntries || selected ? AppColors.gold : AppColors.border,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '$day',
                style: TextStyle(
                  color: selected ? Colors.black : AppColors.text,
                  fontWeight: hasEntries ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              if (hasEntries)
                Positioned(
                  bottom: 5,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: selected ? Colors.black : AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
