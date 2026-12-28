import 'dart:async';

import 'package:flutter/material.dart';
import 'package:masiro_reader/src/localization/reader_strings.dart';
import 'package:masiro_reader/src/platform.dart';
import 'package:masiro_reader/src/reader/reader_progress.dart';

const Duration _bottomBarDuration = Duration(milliseconds: 300);
const Curve _bottomBarCurve = Curves.easeOutCubic;

/// Height of the icon row.
const bottomBarHeight = kToolbarHeight;

/// Height of the progress row (horizontal mode only).
const _progressRowHeight = 40.0;

/// Height of the chapter information row.
const _infoRowHeight = 34.0;

/// Sliding reader bottom bar with chapter navigation, chapter information,
/// page progress, settings, comments and chapter-list entries.
///
/// It is an [AnimatedPositioned], so it must live inside a [Stack].
class BottomBar<T> extends StatelessWidget {
  final bool isVisible;
  final T? prevChapterId;
  final T? nextChapterId;

  /// Called with [prevChapterId] or [nextChapterId] when a navigation button
  /// is pressed.
  final ValueChanged<T> onNavigateTo;
  final VoidCallback? onSettingsClicked;
  final VoidCallback? onCommentClicked;

  final String chapterTitle;
  final int pageIndex;
  final int pageCount;
  final bool showProgress;
  final ValueChanged<int> onSeek;
  final VoidCallback? onChapterListClicked;

  /// Bar background supplied by the host (usually the active paper).
  final Color? backgroundColor;

  /// Text and icon color.
  final Color? foregroundColor;

  final ReaderStrings? strings;

  const BottomBar({
    super.key,
    required this.isVisible,
    this.backgroundColor,
    this.foregroundColor,
    this.prevChapterId,
    this.nextChapterId,
    required this.onNavigateTo,
    this.onSettingsClicked,
    this.onCommentClicked,
    required this.chapterTitle,
    required this.pageIndex,
    required this.pageCount,
    required this.showProgress,
    required this.onSeek,
    this.onChapterListClicked,
    this.strings,
  });

  List<Widget> _buildActionButtons(ReaderStrings s) {
    return [
      IconButton(
        iconSize: 28,
        visualDensity: VisualDensity.compact,
        tooltip: s.previousChapterTooltip,
        onPressed: prevChapterId == null
            ? null
            : () => onNavigateTo(prevChapterId as T),
        icon: const Icon(Icons.skip_previous_rounded),
      ),
      if (onSettingsClicked != null)
        IconButton(
          iconSize: 28,
          visualDensity: VisualDensity.compact,
          tooltip: s.settingsTooltip,
          onPressed: onSettingsClicked,
          icon: const Icon(Icons.settings_rounded),
        ),
      if (onCommentClicked != null)
        IconButton(
          iconSize: 28,
          visualDensity: VisualDensity.compact,
          tooltip: s.commentsTooltip,
          onPressed: onCommentClicked,
          icon: const Icon(Icons.comment_rounded),
        ),
      IconButton(
        iconSize: 28,
        visualDensity: VisualDensity.compact,
        tooltip: s.nextChapterTooltip,
        onPressed: nextChapterId == null
            ? null
            : () => onNavigateTo(nextChapterId as T),
        icon: const Icon(Icons.skip_next_rounded),
      ),
    ];
  }

  double get _contentHeight =>
      bottomBarHeight +
      _infoRowHeight +
      (showProgress ? _progressRowHeight : 0);

  @override
  Widget build(BuildContext context) {
    final s = strings ?? const ReaderStrings();
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // 收起时要完全滑出屏幕底部（Stack 在 SafeArea 内，需要额外加上系统安全区）。
    return AnimatedPositioned(
      left: 0,
      right: 0,
      bottom: isVisible ? 0.0 : -(_contentHeight + bottomPadding + 8),
      duration: _bottomBarDuration,
      curve: _bottomBarCurve,
      child: Material(
        // 用不透明 Material 保证滑动过程中不出现任何透明度变化。
        type: MaterialType.canvas,
        color: backgroundColor ?? colorScheme.surface,
        elevation: 0,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Builder(
          builder: (context) {
            final fg = foregroundColor;
            final base = Theme.of(context);
            final barTheme = fg == null
                ? base
                : base.copyWith(
                    colorScheme: base.colorScheme.copyWith(
                      onSurface: fg,
                      onSurfaceVariant: fg,
                    ),
                    textTheme: base.textTheme.apply(
                      bodyColor: fg,
                      displayColor: fg,
                    ),
                    iconTheme: base.iconTheme.copyWith(color: fg),
                  );
            return Theme(
              data: barTheme,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: bottomPadding,
                  left: MediaQuery.paddingOf(context).left,
                  right: MediaQuery.paddingOf(context).right,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showProgress)
                      SizedBox(
                        height: _progressRowHeight,
                        child: _ProgressRow(
                          pageIndex: pageIndex,
                          pageCount: pageCount,
                          onSeek: onSeek,
                        ),
                      ),
                    SizedBox(
                      height: _infoRowHeight,
                      child: _ChapterRow(
                        chapterTitle: chapterTitle,
                        pageIndex: pageIndex,
                        pageCount: pageCount,
                        showPageNumbers: showProgress,
                        onChapterListClicked: onChapterListClicked,
                        chapterListTooltip: s.chapterListTooltip,
                      ),
                    ),
                    SizedBox(
                      height: bottomBarHeight,
                      child: isDesktop
                          ? Align(
                              alignment: Alignment.centerRight,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: _buildActionButtons(s),
                                ),
                              ),
                            )
                          : Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: _buildActionButtons(s),
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final int pageIndex;
  final int pageCount;
  final ValueChanged<int> onSeek;

  const _ProgressRow({
    required this.pageIndex,
    required this.pageCount,
    required this.onSeek,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = pageCount <= 1 ? 1 : pageCount;
    final current = pageIndex.clamp(0, total - 1);
    final ratio = total <= 1 ? 0.0 : current / (total - 1);

    return Row(
      children: [
        const SizedBox(width: 16),
        Expanded(
          child: ReaderProgressBar(
            ratio: ratio,
            dotCount: total.clamp(0, 48),
            onChanged: (value) => onSeek((value * (total - 1)).round()),
            onChangeEnd: (value) => onSeek((value * (total - 1)).round()),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '${current + 1}/$pageCount',
          style: theme.textTheme.labelSmall,
        ),
        const SizedBox(width: 12),
      ],
    );
  }
}

class _ChapterRow extends StatelessWidget {
  final String chapterTitle;
  final int pageIndex;
  final int pageCount;
  final bool showPageNumbers;
  final VoidCallback? onChapterListClicked;
  final String chapterListTooltip;

  const _ChapterRow({
    required this.chapterTitle,
    required this.pageIndex,
    required this.pageCount,
    required this.showPageNumbers,
    required this.onChapterListClicked,
    required this.chapterListTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall;

    return Row(
      children: [
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            chapterTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        if (onChapterListClicked != null)
          IconButton(
            tooltip: chapterListTooltip,
            visualDensity: VisualDensity.compact,
            iconSize: 22,
            onPressed: onChapterListClicked,
            icon: const Icon(Icons.list_rounded),
          ),
        Text(
          showPageNumbers ? '${pageIndex + 1}/$pageCount' : '',
          style: theme.textTheme.labelSmall,
        ),
        const SizedBox(width: 8),
        _ReaderClock(
          style: theme.textTheme.labelSmall,
          prefix: showPageNumbers && pageCount > 0
              ? '${pageIndex + 1}/$pageCount  '
              : '',
        ),
        const SizedBox(width: 12),
      ],
    );
  }
}

/// A small clock that updates every 30 seconds and cancels its timer on
/// dispose, so the bar does not leak a periodic stream.
class _ReaderClock extends StatefulWidget {
  final TextStyle? style;
  final String prefix;

  const _ReaderClock({required this.style, required this.prefix});

  @override
  State<_ReaderClock> createState() => _ReaderClockState();
}

class _ReaderClockState extends State<_ReaderClock> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clock = '${_now.hour.toString().padLeft(2, '0')}:'
        '${_now.minute.toString().padLeft(2, '0')}';
    return Text('${widget.prefix}$clock', style: widget.style);
  }
}
