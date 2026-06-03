import 'package:flutter/material.dart';

import 'package:oniria_app/core/services/api_service.dart';
import 'package:oniria_app/core/services/session_service.dart';
import 'package:oniria_app/core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import 'entry_detail_screen.dart';

class EntriesScreen extends StatefulWidget {
  const EntriesScreen({super.key});

  @override
  State<EntriesScreen> createState() => _EntriesScreenState();
}

class _EntriesScreenState extends State<EntriesScreen> {
  late Future<List<dynamic>> entriesFuture;
  final searchController = TextEditingController();

  bool showFavoritesOnly = false;
  String? selectedGenre;

  @override
  void initState() {
    super.initState();
    entriesFuture = loadEntries();
  }

  Future<List<dynamic>> loadEntries() async {
    final userId = await SessionService.getUserId();

    if (userId == null) {
      return [];
    }

    return ApiService.getEntriesByUser(userId);
  }

  Future<void> searchEntries(String value) async {
    final userId = await SessionService.getUserId();

    if (userId == null) {
      return;
    }

    setState(() {
      entriesFuture = ApiService.searchEntries(
        userId: userId,
        query: value,
      );
    });
  }

  String getGenreName(dynamic entry) {
    final genre = entry['genre'];

    if (genre == null) {
      return 'Unknown';
    }

    return genre['name'] ?? 'Unknown';
  }

  void refreshEntries() {
    setState(() {
      entriesFuture = loadEntries();
    });
  }

  void clearFilters() {
    setState(() {
      showFavoritesOnly = false;
      selectedGenre = null;
      searchController.clear();
      entriesFuture = loadEntries();
    });
  }

  List<dynamic> applyFilters(List<dynamic> entries) {
    var visibleEntries = entries;

    if (showFavoritesOnly) {
      visibleEntries = visibleEntries
          .where((entry) => entry['isFavorite'] == true)
          .toList();
    }

    if (selectedGenre != null) {
      visibleEntries = visibleEntries.where((entry) {
        final genre = entry['genre'];

        if (genre == null) {
          return false;
        }

        return genre['name'] == selectedGenre;
      }).toList();
    }

    return visibleEntries;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Entries',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your written dreams.',
              style: TextStyle(
                color: AppColors.mutedText,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: searchController,
              onChanged: searchEntries,
              decoration: InputDecoration(
                hintText: l10n.searchEntries,
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.goldLight,
                ),
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: clearFilters,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        showFavoritesOnly = false;
                      });
                    },
                    child: Text(l10n.all),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        showFavoritesOnly = true;
                      });
                    },
                    icon: const Icon(Icons.star_border),
                    label: Text(l10n.favorites),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.gold,
                      side: const BorderSide(
                        color: AppColors.gold,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _GenreChip(
                    label: 'Poetry',
                    selectedGenre: selectedGenre,
                    onTap: () {
                      setState(() {
                        selectedGenre =
                        selectedGenre == 'Poetry' ? null : 'Poetry';
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _GenreChip(
                    label: 'Tale',
                    selectedGenre: selectedGenre,
                    onTap: () {
                      setState(() {
                        selectedGenre = selectedGenre == 'Tale' ? null : 'Tale';
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _GenreChip(
                    label: 'Thought',
                    selectedGenre: selectedGenre,
                    onTap: () {
                      setState(() {
                        selectedGenre =
                        selectedGenre == 'Thought' ? null : 'Thought';
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: entriesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final entries = snapshot.data ?? [];
                  final visibleEntries = applyFilters(entries);

                  if (visibleEntries.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.noEntriesFound,
                        style: TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 18,
                        ),
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      refreshEntries();
                    },
                    child: ListView.separated(
                      itemCount: visibleEntries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final entry = visibleEntries[index];
                        final isFavorite = entry['isFavorite'] == true;

                        return InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () async {
                            final changed = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EntryDetailScreen(
                                  entry: entry,
                                ),
                              ),
                            );

                            if (changed == true) {
                              refreshEntries();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.gold.withOpacity(
                                  isFavorite ? 0.34 : 0.16,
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
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (isFavorite)
                                      const Icon(
                                        Icons.star,
                                        color: AppColors.gold,
                                        size: 21,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  getGenreName(entry),
                                  style: const TextStyle(
                                    color: AppColors.mutedText,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  entry['text'] ?? '',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.text,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GenreChip extends StatelessWidget {
  final String label;
  final String? selectedGenre;
  final VoidCallback onTap;

  const _GenreChip({
    required this.label,
    required this.selectedGenre,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedGenre == label;

    return FilterChip(
      backgroundColor: AppColors.card,
      selectedColor: AppColors.gold.withOpacity(0.25),
      checkmarkColor: AppColors.gold,
      labelStyle: const TextStyle(
        color: AppColors.text,
      ),
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        onTap();
      },
    );
  }
}