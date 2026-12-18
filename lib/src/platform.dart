import 'package:flutter/foundation.dart';

/// Platform helpers kept web-safe. The reader package does not use dart:io.
bool get isWeb => kIsWeb;

bool get isDesktop =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux);

bool get isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

bool get isMobilePhone =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// HarmonyOS-specific tuning is disabled in the reusable package. Hosts can
/// override page overlap through their integration if needed.
bool get isOhos => false;
