import 'dart:io';

import 'package:flutter/material.dart';

Widget buildLocalImage(
  String path, {
  double? width,
  double? height,
  BoxFit? fit,
}) {
  return Image.file(
    File(path),
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (context, error, stackTrace) => const Center(
      child: Icon(Icons.broken_image_outlined),
    ),
  );
}
