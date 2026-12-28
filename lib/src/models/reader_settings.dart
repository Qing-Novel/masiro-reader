import 'package:equatable/equatable.dart';

/// Reading layout: vertical scroll, or horizontal pages left-to-right /
/// right-to-left.
enum ReaderDirection {
  vertical,
  horizontalLtr,
  horizontalRtl;

  bool get isHorizontal => this != ReaderDirection.vertical;
  bool get isRightToLeft => this == ReaderDirection.horizontalRtl;

  static ReaderDirection fromName(String? name) {
    return ReaderDirection.values.firstWhere(
      (direction) => direction.name == name,
      orElse: () => ReaderDirection.vertical,
    );
  }
}

/// Horizontal page-turn animations.
enum ReaderPageTurn {
  none,

  /// No animation: taps and swipes jump directly to the target page.
  instant,
  cover,
  coverFade,

  /// Depth/3D book-like rotation.
  curl,

  /// A page corner lifts and peels away.
  peel,
  translate;

  static ReaderPageTurn fromName(String? name) {
    return ReaderPageTurn.values.firstWhere(
      (value) => value.name == name,
      orElse: () => ReaderPageTurn.none,
    );
  }
}

/// Default line-height multiplier for reader text.
const double readerDefaultLineHeight = 1.43;

class ReaderSettings extends Equatable {
  final ReaderDirection direction;

  /// Whether [direction] applies only to the current work (host-defined).
  final bool perNovel;

  final bool autoNextChapter;

  /// Long-press an image to open it. Off means a single tap opens it.
  /// The default is false for backward compatibility with the original
  /// tap-to-open image callback.
  final bool longPressImage;

  /// Text line-height multiplier.
  final double lineHeight;

  final double horizontalMargin;
  final double verticalMargin;
  final bool volumeKeysPageTurn;
  final bool showOriginalBlank;
  final bool firstLineIndent;
  final bool showChapterActions;
  final bool allowTextSelection;
  final ReaderPageTurn pageTurn;

  const ReaderSettings({
    this.direction = ReaderDirection.vertical,
    this.perNovel = false,
    this.autoNextChapter = true,
    this.longPressImage = false,
    this.lineHeight = readerDefaultLineHeight,
    this.horizontalMargin = 20,
    this.verticalMargin = 12,
    this.volumeKeysPageTurn = true,
    this.showOriginalBlank = false,
    this.firstLineIndent = true,
    this.showChapterActions = true,
    this.allowTextSelection = false,
    this.pageTurn = ReaderPageTurn.none,
  });

  ReaderSettings copyWith({
    ReaderDirection? direction,
    bool? perNovel,
    bool? autoNextChapter,
    bool? longPressImage,
    double? lineHeight,
    double? horizontalMargin,
    double? verticalMargin,
    bool? volumeKeysPageTurn,
    bool? showOriginalBlank,
    bool? firstLineIndent,
    bool? showChapterActions,
    bool? allowTextSelection,
    ReaderPageTurn? pageTurn,
  }) {
    return ReaderSettings(
      direction: direction ?? this.direction,
      perNovel: perNovel ?? this.perNovel,
      autoNextChapter: autoNextChapter ?? this.autoNextChapter,
      longPressImage: longPressImage ?? this.longPressImage,
      lineHeight: lineHeight ?? this.lineHeight,
      horizontalMargin: horizontalMargin ?? this.horizontalMargin,
      verticalMargin: verticalMargin ?? this.verticalMargin,
      volumeKeysPageTurn: volumeKeysPageTurn ?? this.volumeKeysPageTurn,
      showOriginalBlank: showOriginalBlank ?? this.showOriginalBlank,
      firstLineIndent: firstLineIndent ?? this.firstLineIndent,
      showChapterActions: showChapterActions ?? this.showChapterActions,
      allowTextSelection: allowTextSelection ?? this.allowTextSelection,
      pageTurn: pageTurn ?? this.pageTurn,
    );
  }

  @override
  List<Object?> get props => [
        direction,
        perNovel,
        autoNextChapter,
        longPressImage,
        lineHeight,
        horizontalMargin,
        verticalMargin,
        volumeKeysPageTurn,
        showOriginalBlank,
        firstLineIndent,
        showChapterActions,
        allowTextSelection,
        pageTurn,
      ];
}
