import 'package:flutter/material.dart';
import 'package:masiro_reader/src/localization/reader_strings.dart';

const Duration _topBarDuration = Duration(milliseconds: 500);
const Curve _topBarCurve = Curves.fastOutSlowIn;

/// Sliding reader top bar: back, chapter title and an optional search action.
///
/// It is an [AnimatedPositioned], so it must live inside a [Stack].
class TopBar extends StatelessWidget {
  final String title;
  final bool isVisible;

  /// Background color supplied by the host (usually the active paper).
  final Color? backgroundColor;

  /// Text and icon color.
  final Color? foregroundColor;

  final VoidCallback onNavigateBack;

  /// In-text search (magnifier). Hidden when null.
  final VoidCallback? onSearch;

  /// Extra actions shown before the search button.
  final List<Widget> actions;

  final ReaderStrings? strings;

  const TopBar({
    super.key,
    required this.title,
    required this.isVisible,
    this.backgroundColor,
    this.foregroundColor,
    required this.onNavigateBack,
    this.onSearch,
    this.actions = const <Widget>[],
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings ?? const ReaderStrings();
    final statusBarHeight = MediaQuery.paddingOf(context).top;
    return AnimatedPositioned(
      left: 0,
      right: 0,
      top: isVisible ? 0.0 : -(kToolbarHeight + statusBarHeight),
      duration: _topBarDuration,
      curve: _topBarCurve,
      child: AppBar(
        // Keep the bar flat when the page scrolls underneath it.
        scrolledUnderElevation: 0,
        backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.surface,
        foregroundColor: foregroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          tooltip: s.back,
          onPressed: onNavigateBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(title),
        actions: [
          ...actions,
          if (onSearch != null)
            IconButton(
              tooltip: s.searchTooltip,
              onPressed: onSearch,
              icon: const Icon(Icons.search_rounded),
            ),
        ],
      ),
    );
  }
}
