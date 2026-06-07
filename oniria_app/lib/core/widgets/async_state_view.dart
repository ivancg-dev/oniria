import 'package:flutter/material.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../theme/app_colors.dart';

/// Estado reutilizable para cargas fallidas, vacios o mensajes con reintento.
class AsyncStateView extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  const AsyncStateView({
    super.key,
    required this.icon,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: AppColors.gold),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 17),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
