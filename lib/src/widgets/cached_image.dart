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
  final bool showProgressIndicator;
  final bool showErrorPlaceholder;
  final VoidCallback? onLoaded;
  final VoidCallback? onError;

  const CachedImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit,
    this.showProgressIndicator = true,
    this.showErrorPlaceholder = true,
    this.onLoaded,
    this.onError,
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
      imageBuilder: onLoaded == null
          ? null
          : (context, imageProvider) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                onLoaded?.call();
              });
              return Image(
                image: imageProvider,
                width: width,
                height: height,
                fit: fit,
              );
            },
      progressIndicatorBuilder: (context, url, progress) {
        if (!showProgressIndicator) {
          return const SizedBox(width: 1, height: 1);
        }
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
      errorWidget: (context, url, error) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onError?.call();
        });
        if (!showErrorPlaceholder) {
          return const SizedBox(width: 1, height: 1);
        }
        return const Center(
          child: Icon(Icons.broken_image_outlined),
        );
      },
    );
  }
}
