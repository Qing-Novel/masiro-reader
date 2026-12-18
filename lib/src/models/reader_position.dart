import 'package:equatable/equatable.dart';

/// Immutable place in a chapter.
///
/// [elementIndex] identifies a content element. [elementCharacterIndex] and
/// [articleCharacterIndex] are optional, finer-grained positions used by the
/// paginator and host persistence.
class ReaderPosition extends Equatable {
  final int elementIndex;
  final double elementTopOffset;
  final int? elementCharacterIndex;
  final int? articleCharacterIndex;

  const ReaderPosition({
    required this.elementIndex,
    this.elementTopOffset = 0,
    this.elementCharacterIndex,
    this.articleCharacterIndex,
  });

  bool isTextPosition() {
    return elementCharacterIndex != null && articleCharacterIndex != null;
  }

  @override
  List<Object?> get props => [
        elementIndex,
        elementTopOffset,
        elementCharacterIndex,
        articleCharacterIndex,
      ];
}

const readerStartPosition = ReaderPosition(elementIndex: 0);
