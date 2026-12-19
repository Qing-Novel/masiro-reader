import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masiro_reader/masiro_reader.dart';

List<TextSpan> _leafSpans(InlineSpan span) {
  final leaves = <TextSpan>[];
  void visit(InlineSpan node) {
    if (node is! TextSpan) {
      return;
    }
    final children = node.children;
    if (children == null || children.isEmpty) {
      if (node.text != null && node.text!.isNotEmpty) {
        leaves.add(node);
      }
      return;
    }
    for (final child in children) {
      visit(child);
    }
  }

  visit(span);
  return leaves;
}

String _textWithBackground(InlineSpan span, Color color) {
  return _leafSpans(span)
      .where((leaf) => leaf.style?.backgroundColor == color)
      .map((leaf) => leaf.text ?? '')
      .join();
}

void main() {
  group('findReaderSearchHits', () {
    test('uses indices after first-line indent and skips non-text elements', () {
      final content = ReaderContent(
        elements: [
          ReaderText(text: '第一段 keyword 文本'),
          ReaderHeading(level: 1, text: 'keyword'),
          ReaderText(text: 'Second keyword here'),
        ],
      );
      final prepared = applyFirstLineIndent(content, true);
      final hits = findReaderSearchHits(prepared, 'keyword');

      expect(hits, hasLength(2));
      expect(hits[0].elementIndex, 0);
      expect(hits[0].start, 6);
      expect(hits[0].end, 13);
      expect(hits[0].snippet, contains('keyword'));
      expect(hits[1].elementIndex, 2);
      expect(hits[1].start, 9);
      expect(hits[1].end, 16);
    });

    test('trims the query and matches case-insensitively', () {
      final content = ReaderContent(
        elements: [ReaderText(text: 'Alpha BETA')],
      );

      final hits = findReaderSearchHits(content, '  beta  ');

      expect(hits, hasLength(1));
      expect(hits.single.start, 6);
      expect(hits.single.end, 10);
    });

    test('returns nothing for an empty query', () {
      final content = ReaderContent(elements: [ReaderText(text: 'text')]);
      expect(findReaderSearchHits(content, '   '), isEmpty);
    });

    test('caps the result list at 200 hits', () {
      final content = ReaderContent(
        elements: [ReaderText(text: List.filled(500, 'a').join())],
      );
      final hits = findReaderSearchHits(content, 'a');

      expect(hits, hasLength(200));
      expect(hits.first.start, 0);
      expect(hits.last.start, 199);
      expect(hits.last.end, 200);
    });
  });

  group('highlight rendering', () {
    const style = TextStyle(fontSize: 16);
    const highlight = Color(0x44FF0000);

    test('styles only the search range', () {
      final element = ReaderText(text: 'abcdef');
      final span = chapterTextSpan(
        element,
        style,
        searchRanges: const [TextSearchRange(start: 1, end: 4)],
        searchHighlightColor: highlight,
      );

      expect(span.toPlainText(), 'abcdef');
      expect(_textWithBackground(span, highlight), 'bcd');
    });

    test('maps ranges into a paginated fragment', () {
      final element = ReaderText(text: '0123456789');
      final span = chapterTextSpan(
        element,
        style,
        start: 2,
        end: 8,
        searchRanges: const [
          TextSearchRange(start: 0, end: 3),
          TextSearchRange(start: 7, end: 9),
          TextSearchRange(start: 20, end: 30),
        ],
        searchHighlightColor: highlight,
      );

      expect(span.toPlainText(), '234567');
      expect(_textWithBackground(span, highlight), '27');
    });

    test('merges highlights with links without losing either style', () {
      final element = ReaderText(text: 'see https://example.com now');
      final recognizers = <TapGestureRecognizer>[];
      final span = chapterTextSpan(
        element,
        style,
        searchRanges: const [TextSearchRange(start: 4, end: 23)],
        searchHighlightColor: highlight,
        linkColor: Colors.blue,
        linkRecognizer: (url) {
          final recognizer = TapGestureRecognizer();
          recognizers.add(recognizer);
          return recognizer;
        },
      );

      final leaves = _leafSpans(span);
      expect(span.toPlainText(), 'see https://example.com now');
      expect(_textWithBackground(span, highlight), 'https://example.com');
      final linkLeaves = leaves.where((leaf) => leaf.recognizer != null);
      expect(linkLeaves, isNotEmpty);
      expect(linkLeaves.map((leaf) => leaf.text).join(), 'https://example.com');
      expect(
        linkLeaves.every(
          (leaf) => leaf.style?.decoration == TextDecoration.underline,
        ),
        isTrue,
      );

      for (final recognizer in recognizers) {
        recognizer.dispose();
      }
    });
  });

  group('ReaderSearchHighlight and controller', () {
    const hits = [
      ReaderSearchHit(
        elementIndex: 1,
        start: 2,
        end: 5,
        snippet: 'abc',
      ),
      ReaderSearchHit(
        elementIndex: 1,
        start: 8,
        end: 11,
        snippet: 'def',
      ),
      ReaderSearchHit(
        elementIndex: 3,
        start: 0,
        end: 2,
        snippet: 'gh',
      ),
    ];

    test('builds ranges grouped by element', () {
      final highlight = ReaderSearchHighlight.fromHits(
        hits,
        chapterId: 'chapter-1',
        firstLineIndent: true,
      );

      expect(highlight.chapterId, 'chapter-1');
      expect(highlight.firstLineIndent, isTrue);
      expect(highlight.ranges[1], const [
        TextSearchRange(start: 2, end: 5),
        TextSearchRange(start: 8, end: 11),
      ]);
      expect(highlight.ranges[3], const [TextSearchRange(start: 0, end: 2)]);
      expect(highlight.isEmpty, isFalse);
    });

    test('controller sets and clears the active highlight', () {
      final controller = ReaderSearchController();
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setHits(hits);
      expect(controller.hasHighlight, isTrue);
      expect(controller.highlights?[1], hasLength(2));
      expect(notifications, 1);

      controller.clear();
      expect(controller.hasHighlight, isFalse);
      expect(notifications, 2);

      controller.dispose();
    });
  });
}
