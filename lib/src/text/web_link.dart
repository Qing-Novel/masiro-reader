import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Recognized http(s) links in chapter text.
final RegExp webLinkPattern = RegExp(r'https?://[^\s，。；、）】」』：？！“”‘’]+');

/// Host hook for opening links (e.g. with an in-app WebView).
typedef ReaderLinkOpener = Future<void> Function(
  BuildContext context,
  String url,
);

ReaderLinkOpener? readerLinkOpener;

/// Open a link using the host hook when present, otherwise the system browser.
Future<void> openWebLink(BuildContext context, String url) async {
  final opener = readerLinkOpener;
  if (opener != null) {
    await opener(context, url);
    return;
  }
  try {
    await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    // The host can provide an in-app opener through [readerLinkOpener].
  }
}
