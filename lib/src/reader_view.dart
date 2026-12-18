import 'package:flutter/material.dart';

import 'package:masiro_reader/src/content/reader_content.dart';
import 'package:masiro_reader/src/models/reader_position.dart';
import 'package:masiro_reader/src/models/reader_settings.dart';
import 'package:masiro_reader/src/render/chapter_content_horizontal.dart';
import 'package:masiro_reader/src/render/chapter_content_scroll.dart';
import 'package:masiro_reader/src/text/render.dart';
import 'package:masiro_reader/src/theme/reader_paper.dart';

/// Drop-in reading surface.
///
/// It renders [content] with either the horizontal paginator or the vertical
/// scroll view and paints the active [ReaderPaper]. Hosts own chrome (top/bottom
/// bars, settings, chapter navigation) and persistence.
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
  final VoidCallback? onCenterTap;
  final void Function(int current, int total)? onPageChanged;
  final bool openAtEnd;
  final int restoreToken;
  final EdgeInsets? padding;
  final Widget? pageTopBar;
  final Widget Function(int index, int total)? pageBottomBarBuilder;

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
    this.onCenterTap,
    this.onPageChanged,
    this.openAtEnd = false,
    this.restoreToken = 0,
    this.padding,
    this.pageTopBar,
    this.pageBottomBarBuilder,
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

    final child = settings.direction.isHorizontal
        ? ChapterContentHorizontal(
            content: prepared,
            padding: contentPadding,
            position: position,
            direction: settings.direction,
            fontSize: fontSize,
            onPositionChange: onPositionChange ?? (_) {},
            onBoundary: onBoundary ?? (_) {},
            onPageChanged: onPageChanged,
            canSwitchChapter: canSwitchChapter,
            onCenterTap: onCenterTap,
            onImageTap: onImageTap,
            pageTurn: settings.pageTurn,
            pageTopBar: pageTopBar,
            pageBottomBarBuilder: pageBottomBarBuilder,
            pageSafeInsets: viewPadding,
            openAtEnd: openAtEnd,
            restoreToken: restoreToken,
            showOriginalBlank: settings.showOriginalBlank,
          )
        : GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: onCenterTap == null
                ? null
                : (details) {
                    final width = MediaQuery.sizeOf(context).width;
                    final dx = details.localPosition.dx;
                    if (dx > width * 0.3 && dx < width * 0.7) {
                      onCenterTap!();
                    }
                  },
            child: ChapterContentScroll(
              content: prepared,
              padding: contentPadding,
              position: position,
              onPositionChange: onPositionChange,
              onProgressChanged: onProgressChanged,
              fontSize: fontSize,
              restoreToken: restoreToken,
              showOriginalBlank: settings.showOriginalBlank,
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
