import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:masiro_reader/src/widgets/local_image_stub.dart'
    if (dart.library.io) 'package:masiro_reader/src/widgets/local_image_io.dart';

/// Network image with disk caching; also accepts already-local image paths
/// on platforms that support dart:io. On Flutter Web only http(s) images work.
class CachedImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit? fit;

  const CachedImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit,
  });

  bool get _isRemote =>
      url.startsWith('http://') || url.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    if (!_isRemote) {
      final path =
          url.startsWith('file://') ? Uri.parse(url).toFilePath() : url;
      return buildLocalImage(path, width: width, height: height, fit: fit);
    }
    return CachedNetworkImage(
      width: width,
      height: height,
      imageUrl: url,
      fit: fit,
      progressIndicatorBuilder: (context, url, progress) {
        return Center(
          child: SizedBox(
            width: 36,
            height: 36,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              value: progress.progress,
            ),
          ),
        );
      },
      errorWidget: (context, url, error) => const Center(
        child: Icon(Icons.broken_image_outlined),
      ),
    );
  }
}
