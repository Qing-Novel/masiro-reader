import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Handles the image open gesture. When [longPressImage] is true, a long press
/// opens the image and a single tap still belongs to the outer reader page.
/// When false, a single tap opens it.
///
/// [listenable] lets a host update the setting while an image page is already
/// mounted (the PageView body cache may keep the old widget otherwise).
class ReaderImageGesture extends StatelessWidget {
  final Widget child;
  final VoidCallback? onOpen;
  final bool longPressImage;
  final ValueListenable<bool>? listenable;

  const ReaderImageGesture({
    super.key,
    required this.child,
    this.onOpen,
    this.longPressImage = false,
    this.listenable,
  });

  @override
  Widget build(BuildContext context) {
    final listenable = this.listenable;
    if (listenable == null) {
      return _build(longPressImage);
    }
    return ValueListenableBuilder<bool>(
      valueListenable: listenable,
      builder: (context, enabled, _) => _build(enabled),
    );
  }

  Widget _build(bool longPress) {
    final open = onOpen;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: longPress || open == null ? null : open,
      onLongPress: !longPress || open == null ? null : open,
      child: child,
    );
  }
}
