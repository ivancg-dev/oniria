import 'dart:async';

import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../../models/entry.dart';
import '../../models/entry_filters.dart';
import '../../models/genre.dart';
import '../../services/api_exception.dart';
import '../../services/api_service.dart';
import '../../services/export_service.dart';
import '../../state/entry_store.dart';
import '../../theme/app_colors.dart';
import '../../utils/localization_utils.dart';
import '../../widgets/async_state_view.dart';
import '../../widgets/entry_card.dart';
import 'entry_detail_screen.dart';

/// Alcance que puede tener una exportacion desde el listado.
enum _ExportScope { selected, visible, all }

/// Listado principal de entradas con busqueda, filtros, paginacion y exportacion.
class EntriesScreen extends StatefulWidget {
  final EntryStore store;
  final ExportService exportService;

  const EntriesScreen({
    super.key,
    required this.store,
    ExportService? exportService,
  }) : exportService = exportService ?? const ExportService();

  @override
  State<EntriesScreen> createState() => _EntriesScreenState();
}

class _EntriesScreenState extends State<EntriesScreen> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;
  Timer? _searchDebounce;
  final _selectedEntryIds = <int>{};
  bool _isExporting = false;

  bool get _selectionMode => _selectedEntryIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.store.query);
    _scrollController = ScrollController()..addListener(_handleScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    if (_scrollController.position.extentAfter < 320) {
      widget.store.loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) {
        return;
      }

      unawaited(widget.store.setFilters(query: value));
    });
  }

  Future<void> _clearFilters() async {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _selectedEntryIds.clear();
    });
    await widget.store.clearFilters();
  }

  void _toggleSelection(Entry entry) {
    setState(() {
      if (!_selectedEntryIds.remove(entry.id)) {
        _selectedEntryIds.add(entry.id);
      }
    });
  }

  Future<void> _openAdvancedFilters() async {
    final result = await showModalBottomSheet<_AdvancedFiltersResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      builder: (_) {
        return _AdvancedFiltersSheet(
          filters: widget.store.filters,
          genres: widget.store.genres,
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    await widget.store.setFilters(
      title: result.title,
      text: result.text,
      tag: result.tag,
      genre: result.genre,
      favoritesOnly: result.favoritesOnly,
      dateFrom: result.dateFrom,
      dateTo: result.dateTo,
    );
  }

  Future<void> _exportEntries() async {
    if (_isExporting) {
      return;
    }

    final choice = await _chooseExport();
    if (choice == null) {
      return;
    }
    if (!mounted) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isExporting = true;
    });

    try {
      final entries = await _entriesForScope(choice.scope);
      if (entries.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.noEntriesToExport)));
        }
        return;
      }

      await widget.exportService.exportEntries(
        entries: entries,
        format: choice.format,
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.exportReady)));
      }
    } on ApiException catch (exception) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedApiError(context, exception))),
        );
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
        });
      }
    }
  }

  Future<List<Entry>> _entriesForScope(_ExportScope scope) async {
    switch (scope) {
      case _ExportScope.selected:
        return widget.store.entries
            .where((entry) => _selectedEntryIds.contains(entry.id))
            .toList(growable: false);
      case _ExportScope.visible:
        return widget.store.entries;
      case _ExportScope.all:
        return ApiService.instance.getAllEntries(filters: const EntryFilters());
    }
  }

  Future<_ExportChoice?> _chooseExport() async {
    final l10n = AppLocalizations.of(context)!;
    _ExportScope scope = _selectionMode
        ? _ExportScope.selected
        : _ExportScope.visible;
    ExportFormat format = ExportFormat.pdf;

    return showModalBottomSheet<_ExportChoice>(
      context: context,
      backgroundColor: AppColors.card,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.exportEntries,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.exportScope,
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                    _ScopeOption(
                      label: l10n.exportSelected,
                      selected: scope == _ExportScope.selected,
                      enabled: _selectionMode,
                      onTap: () {
                        setSheetState(() {
                          scope = _ExportScope.selected;
                        });
                      },
                    ),
                    _ScopeOption(
                      label: l10n.exportVisible,
                      selected: scope == _ExportScope.visible,
                      onTap: () {
                        setSheetState(() {
                          scope = _ExportScope.visible;
                        });
                      },
                    ),
                    _ScopeOption(
                      label: l10n.exportAll,
                      selected: scope == _ExportScope.all,
                      onTap: () {
                        setSheetState(() {
                          scope = _ExportScope.all;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.exportFormat,
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                    SegmentedButton<ExportFormat>(
                      segments: [
                        ButtonSegment(
                          value: ExportFormat.txt,
                          label: Text(l10n.exportTxt),
                        ),
                        ButtonSegment(
                          value: ExportFormat.json,
                          label: Text(l10n.exportJson),
                        ),
                        ButtonSegment(
                          value: ExportFormat.pdf,
                          label: Text(l10n.exportPdf),
                        ),
                      ],
                      selected: {format},
                      onSelectionChanged: (values) {
                        setSheetState(() {
                          format = values.first;
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(
                          sheetContext,
                          _ExportChoice(scope: scope, format: format),
                        );
                      },
                      icon: const Icon(Icons.download),
                      label: Text(l10n.export),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          _selectedEntryIds.removeWhere(
            (id) => !widget.store.entries.any((entry) => entry.id == id),
          );

          return Padding(
            padding: const EdgeInsets.fromLTRB(26, 26, 26, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(l10n),
                const SizedBox(height: 8),
                Text(
                  l10n.yourWrittenDreams,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.searchEntries,
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.goldLight,
                    ),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.clearFilters,
                            icon: const Icon(Icons.close),
                            onPressed: _clearFilters,
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _FilterButton(
                        label: l10n.all,
                        selected: !widget.store.favoritesOnly,
                        onPressed: () {
                          widget.store.setFilters(favoritesOnly: false);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _FilterButton(
                        label: l10n.favorites,
                        icon: Icons.star_border,
                        selected: widget.store.favoritesOnly,
                        onPressed: () {
                          widget.store.setFilters(favoritesOnly: true);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildGenres(l10n),
                const SizedBox(height: 12),
                _buildFilterActions(l10n),
                Expanded(child: _buildEntries(l10n)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n) {
    if (_selectionMode) {
      return Row(
        children: [
          IconButton(
            tooltip: l10n.cancel,
            onPressed: () => setState(_selectedEntryIds.clear),
            icon: const Icon(Icons.close),
          ),
          Expanded(
            child: Text(
              l10n.selectedEntriesCount(_selectedEntryIds.length),
              style: const TextStyle(
                color: AppColors.gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.export,
            onPressed: _isExporting ? null : _exportEntries,
            icon: _isExporting
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_outlined),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.entries,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          tooltip: l10n.advancedFilters,
          onPressed: _openAdvancedFilters,
          icon: const Icon(Icons.tune),
        ),
        IconButton(
          tooltip: l10n.export,
          onPressed: _isExporting ? null : _exportEntries,
          icon: _isExporting
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.download_outlined),
        ),
      ],
    );
  }

  Widget _buildFilterActions(AppLocalizations l10n) {
    return Row(
      children: [
        OutlinedButton.icon(
          onPressed: _openAdvancedFilters,
          icon: const Icon(Icons.tune),
          label: Text(l10n.advancedFilters),
        ),
        const Spacer(),
        if (widget.store.filters.hasAny)
          TextButton.icon(
            onPressed: _clearFilters,
            icon: const Icon(Icons.filter_alt_off_outlined),
            label: Text(l10n.clearFilters),
          ),
      ],
    );
  }

  Widget _buildGenres(AppLocalizations l10n) {
    final store = widget.store;

    if (store.isLoadingGenres && store.genres.isEmpty) {
      return const LinearProgressIndicator();
    }

    if (store.genresError != null && store.genres.isEmpty) {
      return Row(
        children: [
          Expanded(
            child: Text(
              l10n.genresUnavailable,
              style: const TextStyle(color: AppColors.mutedText),
            ),
          ),
          TextButton(onPressed: store.loadGenres, child: Text(l10n.retry)),
        ],
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: store.genres
            .map((genre) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  backgroundColor: AppColors.card,
                  selectedColor: AppColors.gold.withValues(alpha: 0.25),
                  checkmarkColor: AppColors.gold,
                  labelStyle: const TextStyle(color: AppColors.text),
                  label: Text(genreDisplayName(l10n, genre.name)),
                  selected: store.selectedGenre == genre.name,
                  onSelected: (selected) {
                    store.setFilters(genre: selected ? genre.name : null);
                  },
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }

  Widget _buildEntries(AppLocalizations l10n) {
    final store = widget.store;

    if (store.isLoadingEntries && store.entries.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final entriesError = store.entriesError;
    if (entriesError != null && store.entries.isEmpty) {
      return _RefreshableState(
        onRefresh: store.refresh,
        child: AsyncStateView(
          icon: Icons.cloud_off_outlined,
          message: localizedApiError(context, entriesError),
          onRetry: store.refresh,
        ),
      );
    }

    if (store.entries.isEmpty) {
      return _RefreshableState(
        onRefresh: store.refresh,
        child: AsyncStateView(
          icon: Icons.menu_book_outlined,
          message: store.filters.hasAny ? l10n.noEntriesFound : l10n.noEntries,
        ),
      );
    }

    final showFooter =
        store.isLoadingMore || store.entriesError != null || store.hasMore;

    return RefreshIndicator(
      onRefresh: store.refresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 110),
        itemCount: store.entries.length + (showFooter ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          if (index == store.entries.length) {
            return _buildFooter(l10n);
          }

          final entry = store.entries[index];
          return EntryCard(
            entry: entry,
            selected: _selectedEntryIds.contains(entry.id),
            onLongPress: () => _toggleSelection(entry),
            onTap: _selectionMode
                ? () => _toggleSelection(entry)
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EntryDetailScreen(store: store, entry: entry),
                      ),
                    );
                  },
          );
        },
      ),
    );
  }

  Widget _buildFooter(AppLocalizations l10n) {
    final store = widget.store;

    if (store.isLoadingMore) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (store.entriesError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: OutlinedButton.icon(
          onPressed: store.loadMore,
          icon: const Icon(Icons.refresh),
          label: Text(localizedApiError(context, store.entriesError!)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: OutlinedButton(
        onPressed: store.loadMore,
        child: Text(l10n.loadMore),
      ),
    );
  }
}

/// Seleccion de formato y alcance confirmada por el usuario.
class _ExportChoice {
  final _ExportScope scope;
  final ExportFormat format;

  const _ExportChoice({required this.scope, required this.format});
}

/// Valores resultantes del panel de filtros avanzados.
class _AdvancedFiltersResult {
  final String title;
  final String text;
  final String tag;
  final String? genre;
  final bool favoritesOnly;
  final DateTime? dateFrom;
  final DateTime? dateTo;

  const _AdvancedFiltersResult({
    required this.title,
    required this.text,
    required this.tag,
    required this.genre,
    required this.favoritesOnly,
    required this.dateFrom,
    required this.dateTo,
  });
}

/// Hoja inferior que permite editar filtros detallados.
class _AdvancedFiltersSheet extends StatefulWidget {
  final EntryFilters filters;
  final List<Genre> genres;

  const _AdvancedFiltersSheet({required this.filters, required this.genres});

  @override
  State<_AdvancedFiltersSheet> createState() => _AdvancedFiltersSheetState();
}

class _AdvancedFiltersSheetState extends State<_AdvancedFiltersSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _textController;
  late final TextEditingController _tagController;
  String? _selectedGenre;
  late bool _favoritesOnly;
  DateTime? _dateFrom;
  DateTime? _dateTo;

  @override
  void initState() {
    super.initState();
    final filters = widget.filters;
    _titleController = TextEditingController(text: filters.title);
    _textController = TextEditingController(text: filters.text);
    _tagController = TextEditingController(text: filters.tag);
    _selectedGenre = filters.genre;
    _favoritesOnly = filters.favoritesOnly;
    _dateFrom = filters.dateFrom;
    _dateTo = filters.dateTo;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool from}) async {
    final now = DateTime.now();
    final initialDate = from ? _dateFrom : _dateTo;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
    );

    if (!mounted || picked == null) {
      return;
    }

    setState(() {
      final normalized = DateTime(picked.year, picked.month, picked.day);
      if (from) {
        _dateFrom = normalized;
      } else {
        _dateTo = normalized;
      }
    });
  }

  void _applyFilters() {
    Navigator.pop(
      context,
      _AdvancedFiltersResult(
        title: _titleController.text,
        text: _textController.text,
        tag: _tagController.text,
        genre: _selectedGenre,
        favoritesOnly: _favoritesOnly,
        dateFrom: _dateFrom,
        dateTo: _dateTo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          22,
          22,
          MediaQuery.viewInsetsOf(context).bottom + 22,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.advancedFilters,
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _titleController,
                decoration: InputDecoration(labelText: l10n.titleContains),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _textController,
                decoration: InputDecoration(labelText: l10n.textContains),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _tagController,
                decoration: InputDecoration(labelText: l10n.tagContains),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                initialValue: _selectedGenre,
                dropdownColor: AppColors.card,
                decoration: InputDecoration(labelText: l10n.genre),
                items: [
                  DropdownMenuItem<String?>(value: null, child: Text(l10n.all)),
                  ...widget.genres.map(
                    (genre) => DropdownMenuItem<String?>(
                      value: genre.name,
                      child: Text(genreDisplayName(l10n, genre.name)),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedGenre = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                value: _favoritesOnly,
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.favorites),
                onChanged: (value) {
                  setState(() {
                    _favoritesOnly = value;
                  });
                },
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _DateFilterButton(
                      label: l10n.dateFrom,
                      value: _dateFrom,
                      onPressed: () => _pickDate(from: true),
                      onClear: _dateFrom == null
                          ? null
                          : () {
                              setState(() {
                                _dateFrom = null;
                              });
                            },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateFilterButton(
                      label: l10n.dateTo,
                      value: _dateTo,
                      onPressed: () => _pickDate(from: false),
                      onClear: _dateTo == null
                          ? null
                          : () {
                              setState(() {
                                _dateTo = null;
                              });
                            },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _applyFilters,
                child: Text(l10n.applyFilters),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opcion visual para elegir el alcance de una exportacion.
class _ScopeOption extends StatelessWidget {
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _ScopeOption({
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: enabled,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        selected ? Icons.check_circle : Icons.radio_button_unchecked,
        color: selected ? AppColors.gold : AppColors.mutedText,
      ),
      title: Text(label),
      onTap: enabled ? onTap : null,
    );
  }
}

/// Boton reutilizable para seleccionar o limpiar fechas de filtro.
class _DateFilterButton extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onPressed;
  final VoidCallback? onClear;

  const _DateFilterButton({
    required this.label,
    required this.value,
    required this.onPressed,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final displayValue = value == null
        ? AppLocalizations.of(context)!.chooseDate
        : _formatDate(value!);

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  displayValue,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.text),
                ),
              ],
            ),
          ),
          if (onClear != null)
            IconButton(
              tooltip: AppLocalizations.of(context)!.clearDate,
              onPressed: onClear,
              icon: const Icon(Icons.close, size: 18),
            ),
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

/// Boton compacto que indica si un filtro rapido esta activo.
class _FilterButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onPressed;

  const _FilterButton({
    required this.label,
    required this.selected,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
        Text(label),
      ],
    );

    if (selected) {
      return ElevatedButton(onPressed: onPressed, child: child);
    }

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.gold,
        side: const BorderSide(color: AppColors.gold),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: child,
    );
  }
}

/// Envoltorio que permite refrescar estados vacios o de error.
class _RefreshableState extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;

  const _RefreshableState({required this.onRefresh, required this.child});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [SizedBox(height: 360, child: child)],
      ),
    );
  }
}
