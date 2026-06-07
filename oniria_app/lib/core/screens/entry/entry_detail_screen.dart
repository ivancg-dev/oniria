import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../../models/entry.dart';
import '../../services/api_exception.dart';
import '../../services/api_service.dart';
import '../../state/entry_store.dart';
import '../../theme/app_colors.dart';
import '../../utils/localization_utils.dart';
import '../../widgets/authenticated_image.dart';
import 'entry_form_screen.dart';

/// Vista completa de una entrada con acciones de editar, borrar y favorito.
class EntryDetailScreen extends StatefulWidget {
  final Entry entry;
  final EntryStore store;

  const EntryDetailScreen({
    super.key,
    required this.entry,
    required this.store,
  });

  @override
  State<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends State<EntryDetailScreen> {
  late Entry _entry;
  bool _isTogglingFavorite = false;
  bool _isDeleting = false;
  bool _isOpeningEditor = false;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
    widget.store.addListener(_syncEntry);
  }

  @override
  void dispose() {
    widget.store.removeListener(_syncEntry);
    super.dispose();
  }

  void _syncEntry() {
    final updated = widget.store.findById(_entry.id);
    if (updated != null && mounted) {
      setState(() {
        _entry = updated;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isTogglingFavorite) {
      return;
    }

    setState(() {
      _isTogglingFavorite = true;
    });

    try {
      final updated = await widget.store.toggleFavorite(_entry.id);
      if (mounted) {
        setState(() {
          _entry = updated;
        });
      }
    } on ApiException catch (exception) {
      _showError(exception);
    } finally {
      if (mounted) {
        setState(() {
          _isTogglingFavorite = false;
        });
      }
    }
  }

  Future<void> _deleteEntry() async {
    if (_isDeleting) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(l10n.deleteEntryQuestion),
          content: Text(l10n.deleteEntryWarning),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) {
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      final imageUrl = _entry.imageUrl;
      await widget.store.deleteEntry(_entry.id);
      if (imageUrl != null) {
        try {
          await ApiService.instance.deleteImage(imageUrl);
        } on ApiException {
          // Entry deletion succeeded; image cleanup is best effort.
        }
      }
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.entryDeleted)));
      Navigator.pop(context, true);
    } on ApiException catch (exception) {
      _showError(exception);
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  Future<void> _editEntry() async {
    if (_isOpeningEditor) {
      return;
    }

    setState(() {
      _isOpeningEditor = true;
    });

    final updated = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(
        builder: (_) => EntryFormScreen(store: widget.store, entry: _entry),
      ),
    );

    if (mounted) {
      setState(() {
        _isOpeningEditor = false;
        if (updated != null) {
          _entry = updated;
        }
      });
    }
  }

  void _showError(ApiException exception) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(localizedApiError(context, exception))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.gold,
        elevation: 0,
        title: Text(l10n.entry),
        actions: [
          IconButton(
            tooltip: l10n.favorites,
            icon: _isTogglingFavorite
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(_entry.isFavorite ? Icons.star : Icons.star_border),
            onPressed: _isTogglingFavorite ? null : _toggleFavorite,
          ),
          IconButton(
            tooltip: l10n.editEntry,
            icon: const Icon(Icons.edit_outlined),
            onPressed: _isOpeningEditor || _isDeleting ? null : _editEntry,
          ),
          IconButton(
            tooltip: l10n.delete,
            icon: _isDeleting
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_outline),
            onPressed: _isDeleting ? null : _deleteEntry,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(26),
          children: [
            Text(
              _entry.title,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: AppColors.gold,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  genreDisplayName(l10n, _entry.genre.name),
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 16,
                  ),
                ),
                if (_entry.isFavorite) ...[
                  const SizedBox(width: 10),
                  const Icon(Icons.star, color: AppColors.gold, size: 18),
                ],
              ],
            ),
            if (_entry.tags.isNotEmpty) ...[
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _entry.tags
                    .map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          tag.name,
                          style: const TextStyle(color: AppColors.goldLight),
                        ),
                      );
                    })
                    .toList(growable: false),
              ),
            ],
            if (_entry.imageUrl != null) ...[
              const SizedBox(height: 24),
              Semantics(
                image: true,
                label: _entry.title,
                child: AuthenticatedImage(
                  path: _entry.imageUrl!,
                  width: double.infinity,
                  height: 240,
                  borderRadius: BorderRadius.circular(22),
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
                  color: AppColors.gold.withValues(alpha: 0.12),
                ),
              ),
              child: SelectableText(
                _entry.text,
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
    );
  }
}
