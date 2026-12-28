import 'dart:ui' show FlutterView;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:masiro_reader/src/platform.dart';

/// Font family for reading text. `null`, empty and 'system' mean the theme
/// default. A host can register a custom family (see [registerReaderFont])
/// and assign it here.
final ValueNotifier<String?> readerFontFamilyNotifier =
    ValueNotifier<String?>(null);

/// Tablet / desktop reading text is rendered 26/21 larger than the stored
/// value, so a phone's 21 and a tablet's stored 21 look equivalent.
const double readerNonPhoneFontScale = 26 / 21;
const int readerMinFontSize = 10;
const int readerMaxFontSize = 32;
const double readerMinLineHeight = 1;
const double readerMaxLineHeight = 2.5;

double readerFontScaleFor({
  required bool desktop,
  required double shortestSide,
}) {
  if (desktop || shortestSide >= 600) {
    return readerNonPhoneFontScale;
  }
  return 1.0;
}

double readerFontScale(BuildContext context) {
  return readerFontScaleFor(
    desktop: isDesktop,
    shortestSide: _deviceShortestSide(context),
  );
}

double _deviceShortestSide(BuildContext context) {
  return readerDeviceShortestSide(View.of(context));
}

double readerDeviceShortestSide(FlutterView view) {
  try {
    final display = view.display;
    if (display.size.width > 0 &&
        display.size.height > 0 &&
        display.devicePixelRatio > 0) {
      return (display.size / display.devicePixelRatio).shortestSide;
    }
  } catch (_) {
    // Fall back to the view size.
  }
  return (view.physicalSize / view.devicePixelRatio).shortestSide;
}

double effectiveReaderFontSize(BuildContext context, int storedSize) {
  return storedSize * readerFontScale(context);
}

String? get activeReaderFontFamily {
  final family = readerFontFamilyNotifier.value;
  if (family == null || family.isEmpty || family == 'system') {
    return null;
  }
  return family;
}

/// Register a custom font family for the reader. The host supplies the raw
/// font bytes (ttf/otf); platforms where FontLoader is unsupported simply
/// keep the default font.
Future<void> registerReaderFont({
  required String family,
  required Uint8List bytes,
}) async {
  if (family.isEmpty || bytes.isEmpty) {
    return;
  }
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}
