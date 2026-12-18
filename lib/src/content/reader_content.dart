import 'package:equatable/equatable.dart';

/// A chapter payload understood by the reader.
///
/// The reader does not fetch chapters. A host application supplies a
/// [ReaderChapter] (or [ReaderContent] directly) and wires navigation,
/// persistence, network access and authentication itself.
class ReaderChapter extends Equatable {
  final String id;
  final String title;
  final ReaderContent content;

  const ReaderChapter({
    required this.id,
    required this.title,
    required this.content,
  });

  @override
  List<Object?> get props => [id, title, content];
}

class ReaderContent extends Equatable {
  final List<ReaderContentElement> elements;

  const ReaderContent({required this.elements});

  @override
  List<Object?> get props => [elements];
}

sealed class ReaderContentElement extends Equatable {}

/// Inline ruby annotation: [start, end) in the parent text and its [note].
class ReaderRubyNote extends Equatable {
  final int start;
  final int end;
  final String note;

  const ReaderRubyNote({
    required this.start,
    required this.end,
    required this.note,
  });

  @override
  List<Object?> get props => [start, end, note];
}

class ReaderText extends ReaderContentElement {
  final String text;
  final List<ReaderRubyNote> notes;

  ReaderText({required this.text, this.notes = const []});

  ReaderText copyWith({String? text, List<ReaderRubyNote>? notes}) {
    return ReaderText(text: text ?? this.text, notes: notes ?? this.notes);
  }

  @override
  List<Object?> get props => [text, notes];
}

class ReaderImage extends ReaderContentElement {
  final String src;

  ReaderImage({required this.src});

  @override
  List<Object?> get props => [src];
}

/// Heading block. Level 1 is a volume/part heading, level 2 a section.
class ReaderHeading extends ReaderContentElement {
  final int level;
  final String text;

  ReaderHeading({required this.level, required this.text});

  @override
  List<Object?> get props => [level, text];
}
