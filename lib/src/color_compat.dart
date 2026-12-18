import 'dart:ui' show Color;

/// Convert a [Color] to a 32-bit ARGB integer.
int colorToArgb32(Color color) {
  final a = (color.a * 255).round() & 0xff;
  final r = (color.r * 255).round() & 0xff;
  final g = (color.g * 255).round() & 0xff;
  final b = (color.b * 255).round() & 0xff;
  return (a << 24) | (r << 16) | (g << 8) | b;
}
