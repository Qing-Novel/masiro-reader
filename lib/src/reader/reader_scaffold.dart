import 'package:flutter/material.dart';
import 'package:masiro_reader/src/content/reader_content.dart';
import 'package:masiro_reader/src/localization/reader_strings.dart';
import 'package:masiro_reader/src/models/reader_position.dart';
import 'package:masiro_reader/src/models/reader_settings.dart';
import 'package:masiro_reader/src/reader/bottom_bar.dart';
import 'package:masiro_reader/src/reader/chapter_actions_button.dart';
import 'package:masiro_reader/src/reader/reader_paper_settings.dart';
import 'package:masiro_reader/src/reader/reader_progress.dart';
import 'package:masiro_reader/src/reader/settings_sheet.dart';
import 'package:masiro_reader/src/reader/tap_aware_selection.dart';
import 'package:masiro_reader/src/reader/top_bar.dart';
import 'package:masiro_reader/src/reader_view.dart';
import 'package:masiro_reader/src/render/chapter_content_horizontal.dart';
import 'package:masiro_reader/src/render/chapter_content_scroll.dart';
import 'package:masiro_reader/src/search/reader_search.dart';
import 'package:masiro_reader/src/search/reader_search_sheet.dart';
import 'package:masiro_reader/src/text/chapter_search.dart';
import 'package:masiro_reader/src/text/render.dart';
import 'package:masiro_reader/src/theme/reader_paper.dart';

/// A complete, callback-driven reading page.
///
/// It composes [ReaderView] with the top/bottom bars, selection menu, in-text
/// search sheet, settings sheet, progress controls and chapter action button.
/// All host-specific concerns (chapter navigation, comments, chapter lists,
/// persistence, custom fonts, paper images, web search/share) are callbacks.
///
/// [ReaderScaffold] keeps local copies of settings, font size, paper and
/// position so it also works when the parent does not rebuild immediately; it
/// still calls the matching host callbacks for every change.
class ReaderScaffold<T> extends StatefulWidget {
  final ReaderContent content;
  final ReaderSettings settings;
  final int fontSize;
  final ReaderPosition position;
  final String title;

  final ReaderPaper? paper;
  final ReaderStrings? strings;

  /// Extra actions placed before the search icon in the top bar.
  final List<Widget> topBarActions;

  final bool initialHudVisible;
  final bool enableInTextSearch;

  final ValueChanged<ReaderPosition>? onPositionChange;
  final ValueChanged<double>? onProgressChanged;
  final ValueChanged<bool>? onBoundary;
  final bool Function(bool next)? canSwitchChapter;
  final ValueChanged<String>? onImageTap;
  final void Function(int current, int total)? onPageChanged;
  final bool openAtEnd;
  final int restoreToken;

  final ValueChanged<ReaderSettings>? onSettingsChanged;
  final void Function(ReaderDirection direction, bool perNovel)?
      onDirectionChanged;
  final ValueChanged<int>? onFontSizeChanged;
  final ValueChanged<ReaderPaper>? onPaperChanged;
  final ReaderPaperImagePicker? onPickPaperImage;

  final String? fontFamily;
  final Map<String, String>? fontFamilies;
  final ValueChanged<String>? onFontFamilyChanged;
  final VoidCallback? onImportFont;
  final VoidCallback? onRemoveFont;

  final VoidCallback? onBack;
  final T? prevChapterId;
  final T? nextChapterId;
  final ValueChanged<T>? onNavigateToChapter;
  final VoidCallback? onComments;
  final VoidCallback? onChapterList;
  final List<ChapterActionItem> chapterActions;

  final ValueChanged<String>? onWebSearchSelection;
  final ValueChanged<String>? onShareSelection;
  final ValueChanged<bool>? onSelectionChanged;
  final ValueChanged<bool>? onHudVisibilityChanged;
  final Color? searchHighlightColor;

  /// Optional host-supplied online settings page. When null, no online
  /// settings entry is shown. The host owns the site/API fields.
  final WidgetBuilder? onlineSettingsBuilder;

  const ReaderScaffold({
    super.key,
    required this.content,
    required this.settings,
    required this.fontSize,
    required this.position,
    required this.title,
    this.paper,
    this.strings,
    this.topBarActions = const <Widget>[],
    this.initialHudVisible = true,
    this.enableInTextSearch = true,
    this.onPositionChange,
    this.onProgressChanged,
    this.onBoundary,
    this.canSwitchChapter,
    this.onImageTap,
    this.onPageChanged,
    this.openAtEnd = false,
    this.restoreToken = 0,
    this.onSettingsChanged,
    this.onDirectionChanged,
    this.onFontSizeChanged,
    this.onPaperChanged,
    this.onPickPaperImage,
    this.fontFamily,
    this.fontFamilies,
    this.onFontFamilyChanged,
    this.onImportFont,
    this.onRemoveFont,
    this.onBack,
    this.prevChapterId,
    this.nextChapterId,
    this.onNavigateToChapter,
    this.onComments,
    this.onChapterList,
    this.chapterActions = const <ChapterActionItem>[],
    this.onWebSearchSelection,
    this.onShareSelection,
    this.onSelectionChanged,
    this.onHudVisibilityChanged,
    this.searchHighlightColor,
    this.onlineSettingsBuilder,
  });

  @override
  State<ReaderScaffold<T>> createState() => _ReaderScaffoldState<T>();
}

class _ReaderScaffoldState<T> extends State<ReaderScaffold<T>> {
  late ReaderSettings _settings;
  late int _fontSize;
  late ReaderPaper _paper;
  late ReaderPosition _position;
  late bool _hudVisible;

  int _pageIndex = 0;
  int _pageTotal = 0;
  double _verticalProgress = 0;
  int _restoreToken = 0;
  ReaderSearchHighlight? _searchHighlight;
  DateTime? _suppressVerticalProgress;

  final GlobalKey<ChapterContentHorizontalState> _horizontalKey =
      GlobalKey<ChapterContentHorizontalState>();
  final GlobalKey<ChapterContentScrollState> _scrollKey =
      GlobalKey<ChapterContentScrollState>();
  GlobalKey<TapAwareSelectionState> _selectionKey =
      GlobalKey<TapAwareSelectionState>();
  final ValueNotifier<bool> _longPressImageNotifier = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _settings = widget.settings;
    _fontSize = widget.fontSize;
    _paper = widget.paper ?? ReaderPaper.load();
    _position = widget.position;
    _hudVisible = widget.initialHudVisible;
    _longPressImageNotifier.value = _settings.longPressImage;
    final initialPaper = widget.paper;
    if (initialPaper != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setReaderPaper(initialPaper);
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant ReaderScaffold<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.content, widget.content)) {
      _searchHighlight = null;
      _pageIndex = 0;
      _pageTotal = 0;
      _verticalProgress = 0;
      _restoreToken++;
      _resetSelection();
      _position = widget.position;
    }

    if (widget.settings != oldWidget.settings) {
      _syncSettings(widget.settings);
    }
    if (widget.fontSize != oldWidget.fontSize &&
        widget.fontSize != _fontSize) {
      _fontSize = widget.fontSize;
    }
    if (widget.paper != null && widget.paper != oldWidget.paper) {
      final nextPaper = widget.paper!;
      _paper = nextPaper;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setReaderPaper(nextPaper);
        }
      });
    }
    if (widget.position != oldWidget.position &&
        widget.position != _position) {
      _position = widget.position;
    }
  }

  void _resetSelection() {
    _selectionKey = GlobalKey<TapAwareSelectionState>();
  }

  void _syncSettings(ReaderSettings next) {
    final directionChanged = next.direction != _settings.direction;
    final indentChanged = next.firstLineIndent != _settings.firstLineIndent;
    _settings = next;
    _longPressImageNotifier.value = next.longPressImage;
    if (directionChanged) {
      _restoreToken++;
      _resetSelection();
    }
    if (indentChanged) {
      _searchHighlight = null;
    }
  }

  void _applySettings(ReaderSettings next) {
    if (next == _settings) {
      return;
    }
    final directionChanged = next.direction != _settings.direction;
    final perNovelChanged = next.perNovel != _settings.perNovel;
    final indentChanged = next.firstLineIndent != _settings.firstLineIndent;
    setState(() {
      _settings = next;
      _longPressImageNotifier.value = next.longPressImage;
      if (directionChanged) {
        _restoreToken++;
        _resetSelection();
      }
      if (indentChanged) {
        _searchHighlight = null;
      }
    });
    widget.onSettingsChanged?.call(next);
    if (directionChanged || perNovelChanged) {
      widget.onDirectionChanged?.call(next.direction, next.perNovel);
    }
  }

  void _handleFontSize(int value) {
    if (value == _fontSize) {
      return;
    }
    setState(() => _fontSize = value);
    widget.onFontSizeChanged?.call(value);
  }

  void _handlePaper(ReaderPaper next) {
    setReaderPaper(next);
    setState(() => _paper = next);
    widget.onPaperChanged?.call(next);
  }

  void _toggleHud() {
    setState(() => _hudVisible = !_hudVisible);
    widget.onHudVisibilityChanged?.call(_hudVisible);
  }

  void _handleBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  void _handlePosition(ReaderPosition value) {
    // Do not rebuild the whole page for every scroll/page notification; the
    // latest position is used the next time the page settles or jumps.
    _position = value;
    widget.onPositionChange?.call(value);
  }

  void _handleProgress(double value) {
    final suppress = _suppressVerticalProgress;
    if (suppress != null && DateTime.now().isBefore(suppress)) {
      return;
    }
    if ((_verticalProgress - value).abs() > 0.005) {
      setState(() => _verticalProgress = value);
    }
    widget.onProgressChanged?.call(value);
  }

  void _handlePageChanged(int current, int total) {
    if (current != _pageIndex || total != _pageTotal) {
      setState(() {
        _pageIndex = current;
        _pageTotal = total;
      });
    }
    widget.onPageChanged?.call(current, total);
  }

  void _handleVerticalSeekEnd(double value) {
    _suppressVerticalProgress = DateTime.now().add(
      const Duration(milliseconds: 600),
    );
    setState(() => _verticalProgress = value);
    _scrollKey.currentState?.seekToRatio(value);
  }

  void _clearSearchHighlight() {
    if (_searchHighlight == null) {
      return;
    }
    setState(() => _searchHighlight = null);
  }

  Future<void> _openSearch({String? query}) async {
    _selectionKey.currentState?.clearSelection();
    final content = applyFirstLineIndent(
      widget.content,
      _settings.firstLineIndent,
    );
    final result = await ReaderSearchSheet.show(
      context,
      content: content,
      initialQuery: query,
      strings: widget.strings,
    );
    if (result == null || !mounted) {
      return;
    }
    // The chapter or indentation may have changed while the sheet was open.
    // Recompute against the current rendered content and only jump when the
    // chosen hit still exists.
    final current = applyFirstLineIndent(
      widget.content,
      _settings.firstLineIndent,
    );
    final hits = findReaderSearchHits(current, result.keyword);
    final stillValid = hits.any(
      (hit) =>
          hit.elementIndex == result.hit.elementIndex &&
          hit.start == result.hit.start &&
          hit.end == result.hit.end,
    );
    if (!stillValid) {
      return;
    }
    final position = ReaderPosition(
      elementIndex: result.hit.elementIndex,
      elementTopOffset: 0,
      elementCharacterIndex: result.hit.start,
      articleCharacterIndex: result.hit.start,
    );
    _selectionKey.currentState?.clearSelection();
    setState(() {
      _searchHighlight = ReaderSearchHighlight.fromHits(
        hits,
        chapterId: widget.content,
        firstLineIndent: _settings.firstLineIndent,
      );
      _position = position;
      _restoreToken++;
    });
    widget.onPositionChange?.call(position);
  }

  Future<void> _openSettings() async {
    final paper = _paper;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 9 / 16,
          ),
          child: SettingsSheet(
            fontSize: _fontSize,
            settings: _settings,
            paper: paper,
            onlineSettingsBuilder: widget.onlineSettingsBuilder,
            onFontSizeChanged: _handleFontSize,
            onDirectionChanged: (direction, perNovel) => _applySettings(
              _settings.copyWith(direction: direction, perNovel: perNovel),
            ),
            onAutoNextChapterChanged: (value) => _applySettings(
              _settings.copyWith(autoNextChapter: value),
            ),
            onLineHeightChanged: (value) => _applySettings(
              _settings.copyWith(lineHeight: value),
            ),
            onLongPressImageChanged: (value) => _applySettings(
              _settings.copyWith(longPressImage: value),
            ),
            onMarginsChanged: (horizontal, vertical) => _applySettings(
              _settings.copyWith(
                horizontalMargin: horizontal,
                verticalMargin: vertical,
              ),
            ),
            onVolumeKeysChanged: (value) => _applySettings(
              _settings.copyWith(volumeKeysPageTurn: value),
            ),
            onShowOriginalBlankChanged: (value) => _applySettings(
              _settings.copyWith(showOriginalBlank: value),
            ),
            onFirstLineIndentChanged: (value) => _applySettings(
              _settings.copyWith(firstLineIndent: value),
            ),
            onShowChapterActionsChanged: (value) => _applySettings(
              _settings.copyWith(showChapterActions: value),
            ),
            onAllowTextSelectionChanged: (value) => _applySettings(
              _settings.copyWith(allowTextSelection: value),
            ),
            onPageTurnChanged: (value) => _applySettings(
              _settings.copyWith(pageTurn: value),
            ),
            onPaperChanged: _handlePaper,
            onPickPaperImage: widget.onPickPaperImage,
            fontFamily: widget.fontFamily,
            fontFamilies: widget.fontFamilies,
            onFontFamilyChanged: widget.onFontFamilyChanged,
            onImportFont: widget.onImportFont,
            onRemoveFont: widget.onRemoveFont,
            strings: widget.strings,
          ),
        ),
      ),
    );
  }

  Color _actionsItemColor(BuildContext context, ReaderPaper paper) {
    final mode = paper.mode;
    if (mode == ReaderPaperMode.builtin || mode == ReaderPaperMode.image) {
      return const Color(0xFFF5EBDC);
    }
    final bar = paper.hasBackground
        ? paper.barColor(context)
        : Theme.of(context).colorScheme.surface;
    return bar.computeLuminance() < 0.5
        ? Color.lerp(bar, Colors.white, 0.24)!
        : Color.lerp(bar, Colors.black, 0.12)!;
  }

  Color _actionsItemForegroundColor(ReaderPaper paper) {
    final color = _actionsItemColor(context, paper);
    return color.computeLuminance() < 0.5
        ? const Color(0xFFF5F5F5)
        : const Color(0xFF1F1F1F);
  }

  double _actionsBottomOffset(BuildContext context, bool horizontal) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bars = bottomBarHeight + 34 + (horizontal ? 40 : 0);
    return bottomInset + bars + 14;
  }

  @override
  void dispose() {
    _longPressImageNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = _settings.direction.isHorizontal;
    final paper = _paper;
    final barColor = paper.hasBackground ? paper.barColor(context) : null;
    final barForeground =
        paper.hasBackground ? paper.barForeground(context) : null;
    final selectionEnabled = _settings.allowTextSelection;
    final searchActive = _searchHighlight != null;
    final highlightColor = widget.searchHighlightColor ??
        Theme.of(context).colorScheme.primary.withValues(alpha: 0.28);
    final contentPadding = horizontal
        ? EdgeInsets.symmetric(
            horizontal: _settings.horizontalMargin,
            vertical: _settings.verticalMargin,
          )
        : EdgeInsets.symmetric(
            horizontal: _settings.horizontalMargin,
            vertical: _settings.verticalMargin + kToolbarHeight + 20,
          );
    // In vertical selection mode the selection wrapper owns the tap-to-clear
    // path; avoiding a second clear keeps the tap from racing the HUD toggle.
    final readerSearchClear = selectionEnabled && !horizontal
        ? null
        : _clearSearchHighlight;

    final readerView = ReaderView(
      content: widget.content,
      settings: _settings,
      fontSize: _fontSize,
      position: _position,
      padding: contentPadding,
      restoreToken: _restoreToken + widget.restoreToken,
      horizontalKey: _horizontalKey,
      scrollKey: _scrollKey,
      onPositionChange: _handlePosition,
      onProgressChanged: _handleProgress,
      onImageTap: widget.onImageTap,
      strings: widget.strings,
      longPressImageListenable: _longPressImageNotifier,
      onCenterTap: selectionEnabled && !horizontal ? null : _toggleHud,
      onPageChanged: _handlePageChanged,
      onBoundary: widget.onBoundary,
      canSwitchChapter: widget.canSwitchChapter,
      openAtEnd: widget.openAtEnd,
      searchHighlights: _searchHighlight?.ranges,
      searchHighlightColor: highlightColor,
      searchHighlightActive: searchActive,
      onSearchHighlightTap: readerSearchClear,
    );

    Widget body = readerView;
    if (selectionEnabled) {
      body = TapAwareSelection(
        key: _selectionKey,
        onTap: horizontal
            ? () {}
            : () {
                if (_searchHighlight != null) {
                  _clearSearchHighlight();
                  return;
                }
                _toggleHud();
              },
        onSelectionChanged: (has) {
          if (has) {
            _clearSearchHighlight();
          }
          widget.onSelectionChanged?.call(has);
        },
        onSelectionTap: (position) {
          if (horizontal) {
            _horizontalKey.currentState?.tapAfterDismiss(position);
          }
        },
        onSearchSelection: widget.enableInTextSearch
            ? (text) => _openSearch(query: text)
            : null,
        onWebSearch: widget.onWebSearchSelection,
        onShareSelection: widget.onShareSelection,
        strings: widget.strings,
        child: readerView,
      );
    }

    final navigate = widget.onNavigateToChapter ?? (T _) {};
    final showNav = widget.onNavigateToChapter != null;

    return Scaffold(
      backgroundColor: paper.surfaceColor(context),
      body: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: paper.surfaceColor(context)),
          ReaderBackground(paper: paper),
          SafeArea(
            left: !horizontal,
            top: !horizontal,
            right: !horizontal,
            bottom: !horizontal,
            child: body,
          ),
          TopBar(
            title: widget.title,
            isVisible: _hudVisible,
            backgroundColor: barColor,
            foregroundColor: barForeground,
            onNavigateBack: widget.onBack ?? _handleBack,
            onSearch: widget.enableInTextSearch
                ? () => _openSearch()
                : null,
            actions: widget.topBarActions,
            strings: widget.strings,
          ),
          if (!horizontal)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              right: _hudVisible ? 8 : -48,
              top: MediaQuery.sizeOf(context).height * 0.25,
              bottom: MediaQuery.sizeOf(context).height * 0.25,
              child: _VerticalScrubber(
                progress: _verticalProgress,
                backgroundColor: barColor ??
                    Theme.of(context).colorScheme.surface,
                foregroundColor: barForeground ??
                    Theme.of(context).colorScheme.onSurface,
                onSeek: (value) {
                  setState(() => _verticalProgress = value);
                },
                onSeekEnd: _handleVerticalSeekEnd,
              ),
            ),
          BottomBar<T>(
            isVisible: _hudVisible,
            backgroundColor: barColor,
            foregroundColor: barForeground,
            prevChapterId: showNav ? widget.prevChapterId : null,
            nextChapterId: showNav ? widget.nextChapterId : null,
            onNavigateTo: navigate,
            onSettingsClicked: () => _openSettings(),
            onCommentClicked: widget.onComments,
            chapterTitle: widget.title,
            pageIndex: _pageIndex,
            pageCount: _pageTotal,
            showProgress: horizontal,
            onSeek: (page) => _horizontalKey.currentState?.seekToPage(page),
            onChapterListClicked: widget.onChapterList,
            strings: widget.strings,
          ),
          if (_settings.showChapterActions && widget.chapterActions.isNotEmpty)
            ChapterActionsButton(
              actions: widget.chapterActions,
              visible: _hudVisible,
              barColor: barColor ?? Theme.of(context).colorScheme.surface,
              foregroundColor:
                  barForeground ?? Theme.of(context).colorScheme.onSurface,
              itemColor: _actionsItemColor(context, paper),
              itemForegroundColor: _actionsItemForegroundColor(paper),
              bottomOffset: _actionsBottomOffset(context, horizontal),
            ),
        ],
      ),
    );
  }
}

/// 上下滚动模式的竖向进度条：带刻度、可拖动。
class _VerticalScrubber extends StatelessWidget {
  final double progress;
  final ValueChanged<double> onSeek;
  final ValueChanged<double> onSeekEnd;
  final Color backgroundColor;
  final Color foregroundColor;

  const _VerticalScrubber({
    required this.progress,
    required this.onSeek,
    required this.onSeekEnd,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
      child: RotatedBox(
        // 旋转 90°：进度 0 在顶部，随阅读向下增长。
        quarterTurns: 1,
        child: ReaderProgressBar(
          color: foregroundColor,
          ratio: progress,
          onChanged: onSeek,
          onChangeEnd: onSeekEnd,
        ),
      ),
    );
  }
}
