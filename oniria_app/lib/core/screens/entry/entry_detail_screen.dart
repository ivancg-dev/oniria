import 'package:flutter/material.dart';

import 'package:oniria_app/core/services/api_service.dart';
import 'package:oniria_app/core/theme/app_colors.dart';
import 'entry_form_screen.dart';

class EntryDetailScreen extends StatefulWidget {
  final dynamic entry;

  const EntryDetailScreen({
    super.key,
    required this.entry,
  });

  @override
  State<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends State<EntryDetailScreen> {
  late dynamic entry;

  @override
  void initState() {
    super.initState();
    entry = widget.entry;
  }

  String getGenreName() {
    final genre = entry['genre'];

    if (genre == null) {
      return 'Unknown';
    }

    return genre['name'] ?? 'Unknown';
  }

  List<dynamic> getTags() {
    final tags = entry['tags'];

    if (tags == null) {
      return [];
    }

    return tags;
  }

  Future<void> toggleFavorite() async {
    final updatedEntry = await ApiService.toggleFavorite(entry['id']);

    if (updatedEntry == null) {
      return;
    }

    setState(() {
      entry = updatedEntry;
    });
  }

  Future<void> deleteEntry(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Delete entry?'),
          content: const Text('This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    final success = await ApiService.deleteEntry(entry['id']);

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Entry deleted' : 'Error deleting entry',
        ),
      ),
    );

    if (success) {
      Navigator.pop(context, true);
    }
  }

  Future<void> editEntry(BuildContext context) async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EntryFormScreen(entry: entry),
      ),
    );

    if (!context.mounted) {
      return;
    }

    if (updated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Entry updated'),
        ),
      );

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tags = getTags();
    final isFavorite = entry['isFavorite'] == true;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.gold,
        elevation: 0,
        title: const Text('Entry'),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.star : Icons.star_border,
            ),
            onPressed: toggleFavorite,
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              editEntry(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              deleteEntry(context);
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: ListView(
            children: [
              Text(
                entry['title'] ?? '',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    getGenreName(),
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 16,
                    ),
                  ),
                  if (isFavorite) ...[
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.star,
                      color: AppColors.gold,
                      size: 18,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 18),

              if (tags.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.gold.withOpacity(0.18),
                        ),
                      ),
                      child: Text(
                        tag['name'] ?? '',
                        style: const TextStyle(
                          color: AppColors.goldLight,
                        ),
                      ),
                    );
                  }).toList(),
                ),

              if (entry['imageUrl'] != null) ...[
                const SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.network(
                    'http://10.0.2.2:8089${entry['imageUrl']}',
                    width: double.infinity,
                    height: 240,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        height: 240,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.gold,
                            size: 40,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 28),

              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.gold.withOpacity(0.12),
                  ),
                ),
                child: Text(
                  entry['text'] ?? '',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 18,
                    height: 1.5,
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