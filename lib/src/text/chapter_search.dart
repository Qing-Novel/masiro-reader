import 'package:equatable/equatable.dart';
import 'package:masiro_reader/src/content/reader_content.dart';

/// One in-text search hit.
///
/// All offsets are absolute UTF-16 indices into the element's text as it is
/// actually rendered. Hosts should search the same content they pass to the
/// reader (for example after `applyFirstLineIndent`) so the indices line up
/// with the highlight ranges.
class ReaderSearchHit extends Equatable {
  const ReaderSearchHit({
    required this.elementIndex,
    required this.start,
    required this.end,
    required this.snippet,
  });

  final int elementIndex;
  final int start;
  final int end;
  final String snippet;

  @override
  List<Object?> get props => [elementIndex, start, end, snippet];
}

/// Find [raw] in the rendered content and return up to 200 hits.
///
/// Only [ReaderText] elements are searched; headings and images are skipped.
/// Matching is case-insensitive and the query is trimmed. The search range of
/// each hit is `[start, end)` in absolute UTF-16 indices, matching the
/// `TextSearchRange` used by `ChapterContentHorizontal` and
/// `ChapterContentScroll`.
List<ReaderSearchHit> findReaderSearchHits(
  ReaderContent content,
  String raw,
) {
  final keyword = raw.trim();
  if (keyword.isEmpty) {
    return const <ReaderSearchHit>[];
  }
  final lower = keyword.toLowerCase();
  final hits = <ReaderSearchHit>[];
  for (var i = 0; i < content.elements.length; i++) {
    final element = content.elements[i];
    if (element is! ReaderText) {
      continue;
    }
    final text = element.text;
    final haystack = text.toLowerCase();
    var from = 0;
    while (hits.length < 200) {
      final index = haystack.indexOf(lower, from);
      if (index < 0) {
        break;
      }
      final start = (index - 12).clamp(0, text.length).toInt();
      final end = (index + keyword.length + 12).clamp(0, text.length).toInt();
      hits.add(
        ReaderSearchHit(
          elementIndex: i,
          start: index,
          end: index + keyword.length,
          snippet: text.substring(start, end).replaceAll('\n', ' ').trim(),
        ),
      );
      from = index + keyword.length;
    }
    if (hits.length >= 200) {
      break;
    }
  }
  return hits;
}
