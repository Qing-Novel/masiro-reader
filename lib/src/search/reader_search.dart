import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:masiro_reader/src/content/reader_content.dart';
import 'package:masiro_reader/src/text/chapter_search.dart';
import 'package:masiro_reader/src/text/render.dart';

/// The result returned by `ReaderSearchSheet`: the query the user confirmed
/// and the specific hit they tapped.
class ReaderSearchResult extends Equatable {
  const ReaderSearchResult({required this.keyword, required this.hit});

  final String keyword;
  final ReaderSearchHit hit;

  @override
  List<Object?> get props => [keyword, hit];
}

/// Search highlight ranges for the current chapter.
///
/// [ranges] maps an element index to absolute UTF-16 ranges inside that
/// element. Hosts can pass [ranges] directly to `ReaderView.searchHighlights`
/// and use [chapterId] / [firstLineIndent] to invalidate it when the chapter
/// or layout changes.
class ReaderSearchHighlight extends Equatable {
  const ReaderSearchHighlight({
    required this.ranges,
    this.chapterId,
    this.firstLineIndent = false,
  });

  /// Build a highlight model from search hits.
  ///
  /// Duplicate ranges are kept as-is; callers usually pass the result of
  /// `findReaderSearchHits`.
  factory ReaderSearchHighlight.fromHits(
    Iterable<ReaderSearchHit> hits, {
    Object? chapterId,
    bool firstLineIndent = false,
  }) {
    return ReaderSearchHighlight(
      ranges: rangesForHits(hits),
      chapterId: chapterId,
      firstLineIndent: firstLineIndent,
    );
  }

  /// Search the prepared [content] and build all hit ranges.
  factory ReaderSearchHighlight.fromQuery(
    ReaderContent content,
    String query, {
    Object? chapterId,
    bool firstLineIndent = false,
  }) {
    return ReaderSearchHighlight.fromHits(
      findReaderSearchHits(content, query),
      chapterId: chapterId,
      firstLineIndent: firstLineIndent,
    );
  }

  final Map<int, List<TextSearchRange>> ranges;

  /// Opaque host identifier (chapter id, version, etc).
  final Object? chapterId;

  /// Whether the ranges were computed for first-line-indented content.
  final bool firstLineIndent;

  bool get isEmpty => ranges.isEmpty;

  bool get isNotEmpty => ranges.isNotEmpty;

  /// Convert hits into the element-indexed range map expected by the reader.
  static Map<int, List<TextSearchRange>> rangesForHits(
    Iterable<ReaderSearchHit> hits,
  ) {
    final ranges = <int, List<TextSearchRange>>{};
    for (final hit in hits) {
      ranges
          .putIfAbsent(hit.elementIndex, () => <TextSearchRange>[])
          .add(TextSearchRange(start: hit.start, end: hit.end));
    }
    return ranges;
  }

  ReaderSearchHighlight copyWith({
    Map<int, List<TextSearchRange>>? ranges,
    Object? chapterId,
    bool? firstLineIndent,
  }) {
    return ReaderSearchHighlight(
      ranges: ranges ?? this.ranges,
      chapterId: chapterId ?? this.chapterId,
      firstLineIndent: firstLineIndent ?? this.firstLineIndent,
    );
  }

  @override
  List<Object?> get props => [ranges, chapterId, firstLineIndent];
}

/// Optional helper for hosts that want to store and clear the active search
/// highlight without wiring their own state.
class ReaderSearchController extends ChangeNotifier {
  ReaderSearchHighlight? _highlight;

  /// The active highlight, or null when nothing is highlighted.
  ReaderSearchHighlight? get highlight => _highlight;

  /// Ranges to pass to `ReaderView.searchHighlights`.
  Map<int, List<TextSearchRange>>? get highlights => _highlight?.ranges;

  bool get hasHighlight => _highlight != null;

  /// Replace the highlight. Passing null clears it.
  void setHighlight(ReaderSearchHighlight? highlight) {
    if (_highlight == highlight) {
      return;
    }
    _highlight = highlight;
    notifyListeners();
  }

  /// Set highlight ranges directly.
  ///
  /// Passing null clears the highlight.
  void setRanges(
    Map<int, List<TextSearchRange>>? ranges, {
    Object? chapterId,
    bool firstLineIndent = false,
  }) {
    if (ranges == null) {
      clear();
      return;
    }
    setHighlight(
      ReaderSearchHighlight(
        ranges: ranges,
        chapterId: chapterId,
        firstLineIndent: firstLineIndent,
      ),
    );
  }

  /// Build and set highlight ranges from hits.
  void setHits(
    Iterable<ReaderSearchHit> hits, {
    Object? chapterId,
    bool firstLineIndent = false,
  }) {
    setHighlight(
      ReaderSearchHighlight.fromHits(
        hits,
        chapterId: chapterId,
        firstLineIndent: firstLineIndent,
      ),
    );
  }

  /// Clear the active highlight.
  void clear() {
    setHighlight(null);
  }
}
