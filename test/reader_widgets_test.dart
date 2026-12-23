import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:masiro_reader/masiro_reader.dart';

void main() {
  testWidgets('ReaderSearchSheet keeps its query after submit and returns a hit',
      (tester) async {
    final content = ReaderContent(
      elements: [ReaderText(text: 'alpha one alpha two')],
    );
    Future<ReaderSearchResult?>? pending;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () {
                  pending = ReaderSearchSheet.show(context, content: content);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    const fieldKey = ValueKey<String>('reader-search-field');
    await tester.enterText(find.byKey(fieldKey), 'alpha');
    await tester.pump();
    expect(find.byType(ListTile), findsNWidgets(2));

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(find.byType(ListTile), findsNWidgets(2));
    final field = tester.widget<TextField>(find.byKey(fieldKey));
    expect(field.controller?.text, 'alpha');

    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();

    final result = await pending!;
    expect(result, isNotNull);
    expect(result!.keyword, 'alpha');
    expect(result.hit.elementIndex, 0);
    expect(result.hit.start, 0);
    expect(result.hit.end, 5);
  });

  testWidgets('paper settings shows the fixed-background switch',
      (tester) async {
    ReaderPaper? changed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReaderPaperSettings(
              paper: const ReaderPaper(mode: ReaderPaperMode.builtin),
              onChanged: (value) => changed = value,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final label = find.text('翻页时固定背景图案');
    expect(label, findsOneWidget);
    await tester.ensureVisible(label);
    await tester.tap(label);
    await tester.pump();
    expect(changed?.fixedTurnBackground, isTrue);
  });

  testWidgets('search highlight tap clears it but edge taps still turn the page',
      (tester) async {
    final content = ReaderContent(
      elements: [
        ReaderText(text: List.filled(800, '阅读内容').join()),
      ],
    );
    var clearCalls = 0;
    var centerCalls = 0;
    var boundaryCalls = 0;
    var currentPage = 0;
    var pageTotal = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChapterContentHorizontal(
            content: content,
            padding: const EdgeInsets.all(16),
            position: readerStartPosition,
            direction: ReaderDirection.horizontalLtr,
            fontSize: 16,
            onPositionChange: (_) {},
            onBoundary: (_) => boundaryCalls++,
            onPageChanged: (current, total) {
              currentPage = current;
              pageTotal = total;
            },
            searchHighlights: const {
              0: [TextSearchRange(start: 0, end: 2)],
            },
            searchHighlightColor: const Color(0x44FF0000),
            searchHighlightActive: true,
            onSearchHighlightTap: () => clearCalls++,
            onCenterTap: () => centerCalls++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(pageTotal, greaterThan(1));

    final box = tester.getRect(find.byType(ChapterContentHorizontal));
    await tester.tapAt(box.center);
    await tester.pump();
    expect(clearCalls, 1);
    expect(centerCalls, 0);

    await tester.tapAt(Offset(box.left + box.width * 0.9, box.center.dy));
    await tester.pumpAndSettle();
    expect(clearCalls, 2);
    expect(centerCalls, 0);
    expect(currentPage, greaterThanOrEqualTo(1));
    expect(boundaryCalls, 0);
  });
}
