import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:eco_task/constants/app_config.dart';
import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/common/api_links.dart';
import 'package:eco_task/infrastructure/services/private_image_cache.dart';

/// A photo from the API: file [id] is fetched once with the session's token (the files are private), kept in
/// [PrivateImageCache] and drawn cover-fitted; while loading, or when it cannot be loaded, it shows a tinted tile.
class AuthImage extends StatelessWidget {
  /// Id of the file.
  final int id;

  /// Corner radius of the picture.
  final double radius;

  /// Drawn while the file loads; null keeps the tinted tile.
  final Widget? placeholder;

  /// Drawn when the download failed; null keeps the tinted tile.
  final Widget? fallback;

  /// Builds the picture; it fills the space its parent gives it.
  const AuthImage(this.id, {super.key, this.radius = 0, this.placeholder, this.fallback});

  @override
  Widget build(BuildContext context) {
    final tone = theme.photoTones[id % theme.photoTones.length];

    /// Tinted tile standing in for a picture that is not there.
    final tile = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: tone),
      ),
      child: const SizedBox.expand(),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl: ApiLinks.file(id),
        // The same id on another server is another picture.
        cacheKey: '${AppConfig.apiHost}/${ApiLinks.file(id)}',
        cacheManager: PrivateImageCache.manager,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        fadeInDuration: const Duration(milliseconds: 150),
        fadeOutDuration: const Duration(milliseconds: 150),
        placeholder: (_, _) => placeholder ?? tile,
        errorWidget: (_, _, _) => fallback ?? tile,
      ),
    );
  }
}
