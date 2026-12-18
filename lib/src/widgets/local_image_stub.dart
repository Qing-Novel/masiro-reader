import 'package:flutter/material.dart';

/// Local file images are only available on dart:io platforms.
Widget buildLocalImage(
  String path, {
  double? width,
  double? height,
  BoxFit? fit,
}) {
  return const Center(child: Icon(Icons.broken_image_outlined));
}
