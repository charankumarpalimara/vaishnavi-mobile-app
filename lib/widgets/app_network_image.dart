import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Shared disk-cached network image widget with automatic memory resize
/// and Cloudinary delivery optimization.
class AppNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final int? memCacheWidth;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.memCacheWidth,
    this.placeholder,
    this.errorWidget,
  });

  String _optimizeUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.contains('res.cloudinary.com') &&
        trimmed.contains('/image/upload/') &&
        !trimmed.contains('/image/upload/f_auto')) {
      final targetW = memCacheWidth ??
          (width != null && width!.isFinite ? (width! * 2).round() : 900);
      return trimmed.replaceFirst(
        '/image/upload/',
        '/image/upload/f_auto,q_auto,w_$targetW/',
      );
    }
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final resolvedMemWidth = memCacheWidth ??
        (width != null && width!.isFinite ? (width! * 2).round() : 900);

    return CachedNetworkImage(
      imageUrl: _optimizeUrl(imageUrl),
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: resolvedMemWidth,
      fadeInDuration: const Duration(milliseconds: 160),
      fadeOutDuration: const Duration(milliseconds: 100),
      placeholder: (context, url) =>
          placeholder ??
          Container(
            width: width,
            height: height,
            color: AppTheme.primaryLight,
          ),
      errorWidget: (context, url, error) =>
          errorWidget ??
          Container(
            width: width,
            height: height,
            color: AppTheme.primaryLight,
            alignment: Alignment.center,
            child: const Icon(
              Icons.spa_outlined,
              size: 20,
              color: AppTheme.primary,
            ),
          ),
    );
  }
}
