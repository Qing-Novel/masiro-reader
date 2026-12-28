import 'package:flutter_test/flutter_test.dart';
import 'package:masiro_reader/masiro_reader.dart';

void main() {
  test('content and settings models are public', () {
    final content = ReaderContent(
      elements: [
        ReaderHeading(level: 1, text: 'Chapter'),
        ReaderText(text: 'Hello', notes: const [
          ReaderRubyNote(start: 0, end: 5, note: 'hi'),
        ]),
        ReaderImage(src: 'https://example.com/image.png'),
      ],
    );
    expect(content.elements, hasLength(3));
    expect((content.elements[1] as ReaderText).notes.single.note, 'hi');

    const settings = ReaderSettings(
      direction: ReaderDirection.horizontalLtr,
      pageTurn: ReaderPageTurn.peel,
    );
    expect(settings.direction.isHorizontal, isTrue);
    expect(settings.pageTurn, ReaderPageTurn.peel);
    const newSettings = ReaderSettings(
      pageTurn: ReaderPageTurn.instant,
      lineHeight: 1.6,
      longPressImage: true,
    );
    expect(newSettings.pageTurn, ReaderPageTurn.instant);
    expect(newSettings.lineHeight, 1.6);
    expect(newSettings.longPressImage, isTrue);
  });

  test('first line indent prepends two full-width spaces', () {
    final content = ReaderContent(
      elements: [
        ReaderText(text: '第一段'),
        ReaderText(text: '　第二段'),
        ReaderHeading(level: 1, text: '标题'),
      ],
    );
    final indented = applyFirstLineIndent(content, true);
    expect((indented.elements[0] as ReaderText).text, '　　第一段');
    expect((indented.elements[1] as ReaderText).text, '　第二段');
    expect(indented.elements[2], isA<ReaderHeading>());
  });

  test('reader start position is element zero', () {
    expect(readerStartPosition.elementIndex, 0);
  });

  test('paper keeps the fixed-turn-background flag when copied', () {
    const paper = ReaderPaper(mode: ReaderPaperMode.builtin);
    expect(paper.fixedTurnBackground, isFalse);
    expect(
      paper.copyWith(fixedTurnBackground: true).fixedTurnBackground,
      isTrue,
    );
  });
}
