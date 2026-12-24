import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/spot_colors.dart';

/// Image distante avec placeholder et repli d'erreur (PHOTO-09).
///
/// - Mobile : `CachedNetworkImage` (cache disque, images visibles hors ligne, OFF-02).
/// - Web : `Image.network` en élément HTML `<img>` : les images d'autres
///   domaines s'affichent même sans en-têtes CORS.
class NetworkMedia extends StatelessWidget {
  const NetworkMedia({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallbackIcon = Icons.image_outlined,
  });

  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;

  /// Icône affichée sans URL ou en cas d'erreur (ex. icône de catégorie).
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null || url.isEmpty) return _Fallback(icon: fallbackIcon, width: width, height: height);
    if (kIsWeb) {
      return Image.network(
        url,
        fit: fit,
        width: width,
        height: height,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        errorBuilder: (_, _, _) => _Fallback(icon: fallbackIcon, width: width, height: height),
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _Fallback(width: width, height: height),
      );
    }
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: width,
      height: height,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, _) => _Fallback(width: width, height: height),
      errorWidget: (_, _, _) => _Fallback(icon: fallbackIcon, width: width, height: height),
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({this.icon, this.width, this.height});

  final IconData? icon;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: context.colors.surface2,
      alignment: Alignment.center,
      child: icon == null ? null : Icon(icon, color: context.colors.muted),
    );
  }
}
