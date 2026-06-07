import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_colors.dart';

/// Imagen de red que adjunta cabeceras de autenticacion cuando son necesarias.
class AuthenticatedImage extends StatelessWidget {
  final String path;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius borderRadius;

  const AuthenticatedImage({
    super.key,
    required this.path,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    final api = ApiService.instance;

    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        api.resolveMediaUrl(path),
        headers: api.mediaHeadersFor(path),
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) {
            return child;
          }

          return Container(
            width: width,
            height: height,
            color: AppColors.card,
            alignment: Alignment.center,
            child: const CircularProgressIndicator(),
          );
        },
        errorBuilder: (_, _, _) {
          return Container(
            width: width,
            height: height,
            color: AppColors.card,
            alignment: Alignment.center,
            child: const Icon(
              Icons.broken_image_outlined,
              color: AppColors.gold,
              size: 40,
            ),
          );
        },
      ),
    );
  }
}
