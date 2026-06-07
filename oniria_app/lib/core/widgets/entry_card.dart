import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../models/entry.dart';
import '../theme/app_colors.dart';
import '../utils/localization_utils.dart';
import 'authenticated_image.dart';

/// Tarjeta reutilizable que resume una entrada en listados y paneles.
class EntryCard extends StatelessWidget {
  final Entry entry;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final int previewLines;
  final bool selected;

  const EntryCard({
    super.key,
    required this.entry,
    this.onTap,
    this.onLongPress,
    this.previewLines = 3,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      button: onTap != null,
      label: entry.title,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? AppColors.gold
                  : AppColors.gold.withValues(
                      alpha: entry.isFavorite ? 0.34 : 0.16,
                    ),
              width: selected ? 2 : 1,
            ),
            boxShadow: entry.isFavorite
                ? [
                    BoxShadow(
                      color: AppColors.gold.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : const [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.title,
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (entry.isFavorite)
                    const Icon(Icons.star, color: AppColors.gold, size: 20),
                  if (selected) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.gold,
                      size: 22,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Text(
                genreDisplayName(l10n, entry.genre.name),
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 14,
                ),
              ),
              if (entry.imageUrl != null) ...[
                const SizedBox(height: 12),
                Semantics(
                  image: true,
                  label: entry.title,
                  child: AuthenticatedImage(
                    path: entry.imageUrl!,
                    width: double.infinity,
                    height: 150,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Text(
                entry.text,
                maxLines: previewLines,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.text, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
