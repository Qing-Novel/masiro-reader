import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:masiro_reader/src/content/reader_content.dart';
import 'package:masiro_reader/src/models/reader_position.dart';
import 'package:masiro_reader/src/localization/reader_strings.dart';
import 'package:masiro_reader/src/models/reader_settings.dart';
import 'package:masiro_reader/src/render/chapter_content_horizontal.dart';
import 'package:masiro_reader/src/render/chapter_content_scroll.dart';
import 'package:masiro_reader/src/text/render.dart';
import 'package:masiro_reader/src/theme/reader_paper.dart';

/// Drop-in reading surface.
///
/// It renders [content] with either the horizontal paginator or the vertical
/// scroll view and paints the active [ReaderPaper]. Hosts can either own their
/// chrome (top/bottom bars, settings, chapter navigation) or use the bundled
/// reader chrome / `ReaderScaffold` components.
class ReaderView extends StatelessWidget {
  final ReaderContent content;
  final ReaderSettings settings;
  final int fontSize;
  final ReaderPosition position;
  final ValueChanged<ReaderPosition>? onPositionChange;
  final ValueChanged<double>? onProgressChanged;
  final ValueChanged<bool>? onBoundary;
  final bool Function(bool next)? canSwitchChapter;
  final ValueChanged<String>? onImageTap;

  /// Optional live value so an already-mounted image page follows setting
  /// changes without waiting for the PageView body cache to be rebuilt.
  final ValueListenable<bool>? longPressImageListenable;
  final VoidCallback? onCenterTap;
  final ReaderStrings? strings;
  final void Function(int current, int total)? onPageChanged;
  final bool openAtEnd;
  final int restoreToken;
  final EdgeInsets? padding;
  final Widget? pageTopBar;
  final Widget Function(int index, int total)? pageBottomBarBuilder;

  /// Optional keys that give a host access to the active content state (for
  /// example to seek, or to continue a page turn after dismissing a
  /// selection).
  final GlobalKey<ChapterContentHorizontalState>? horizontalKey;
  final GlobalKey<ChapterContentScrollState>? scrollKey;

  /// In-text search highlight ranges keyed by element index. The indices must
  /// refer to the content after first-line indent, which is the same content
  /// [ReaderView] renders.
  final Map<int, List<TextSearchRange>>? searchHighlights;
  final Color? searchHighlightColor;

  /// Whether a search highlight is active. When true, taps clear the highlight
  /// before any HUD action; sideways taps in horizontal mode still turn pages.
  final bool searchHighlightActive;

  /// Called when a tap should clear the active search highlight.
  final VoidCallback? onSearchHighlightTap;

  const ReaderView({
    super.key,
    required this.content,
    required this.settings,
    required this.fontSize,
    required this.position,
    this.onPositionChange,
    this.onProgressChanged,
    this.onBoundary,
    this.canSwitchChapter,
    this.onImageTap,
    this.longPressImageListenable,
    this.onCenterTap,
    this.strings,
    this.onPageChanged,
    this.openAtEnd = false,
    this.restoreToken = 0,
    this.padding,
    this.pageTopBar,
    this.pageBottomBarBuilder,
    this.horizontalKey,
    this.scrollKey,
    this.searchHighlights,
    this.searchHighlightColor,
    this.searchHighlightActive = false,
    this.onSearchHighlightTap,
  });

  @override
  Widget build(BuildContext context) {
    final paper = ReaderPaper.load();
    final prepared = applyFirstLineIndent(content, settings.firstLineIndent);
    final viewPadding = MediaQuery.viewPaddingOf(context);
    final contentPadding = padding ??
        EdgeInsets.symmetric(
          horizontal: settings.horizontalMargin,
          vertical: settings.verticalMargin,
        );
    final searchActive =
        searchHighlightActive || (searchHighlights?.isNotEmpty ?? false);

    final child = settings.direction.isHorizontal
        ? ChapterContentHorizontal(
            key: horizontalKey,
            content: prepared,
            padding: contentPadding,
            position: position,
            direction: settings.direction,
            fontSize: fontSize,
            lineHeight: settings.lineHeight,
            longPressImage: settings.longPressImage,
            longPressImageListenable: longPressImageListenable,
            onPositionChange: onPositionChange ?? (_) {},
            onBoundary: onBoundary ?? (_) {},
            onPageChanged: onPageChanged,
            canSwitchChapter: canSwitchChapter,
            onCenterTap: onCenterTap,
            strings: strings,
            onImageTap: onImageTap,
            pageTurn: settings.pageTurn,
            pageTopBar: pageTopBar,
            pageBottomBarBuilder: pageBottomBarBuilder,
            pageSafeInsets: viewPadding,
            openAtEnd: openAtEnd,
            restoreToken: restoreToken,
            showOriginalBlank: settings.showOriginalBlank,
            searchHighlights: searchHighlights,
            searchHighlightColor: searchHighlightColor,
            searchHighlightActive: searchActive,
            onSearchHighlightTap: onSearchHighlightTap,
          )
        : GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: !searchActive && onCenterTap == null
                ? null
                : (details) {
                    if (searchActive) {
                      onSearchHighlightTap?.call();
                      return;
                    }
                    final width = MediaQuery.sizeOf(context).width;
                    final dx = details.localPosition.dx;
                    if (dx > width * 0.3 && dx < width * 0.7) {
                      onCenterTap?.call();
                    }
                  },
            child: ChapterContentScroll(
              key: scrollKey,
              content: prepared,
              padding: contentPadding,
              position: position,
              onPositionChange: onPositionChange,
              onProgressChanged: onProgressChanged,
              fontSize: fontSize,
              lineHeight: settings.lineHeight,
              longPressImage: settings.longPressImage,
              longPressImageListenable: longPressImageListenable,
              restoreToken: restoreToken,
              showOriginalBlank: settings.showOriginalBlank,
              searchHighlights: searchHighlights,
              searchHighlightColor: searchHighlightColor,
              physics: null,
              onImageTap: onImageTap,
            ),
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: paper.surfaceColor(context)),
        ReaderBackground(paper: paper),
        child,
      ],
    );
  }
}
