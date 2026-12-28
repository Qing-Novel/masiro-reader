import 'package:flutter/material.dart';
import 'package:masiro_reader/src/localization/reader_strings.dart';
import 'package:masiro_reader/src/models/reader_settings.dart';
import 'package:masiro_reader/src/reader/reader_paper_settings.dart';
import 'package:masiro_reader/src/reader_font.dart';
import 'package:masiro_reader/src/theme/reader_paper.dart';

/// Reusable reading-settings panel.
///
/// The sheet is fully stateful for its own controls, but all persistence and
/// integration with the reading page are handled by the callbacks. It has no
/// dependency on a host preferences store or state-management library.
class SettingsSheet extends StatefulWidget {
  final int fontSize;
  final ReaderSettings settings;

  /// When provided, paper controls are shown.
  final ReaderPaper? paper;

  final ValueChanged<int>? onFontSizeChanged;
  final ValueChanged<double>? onLineHeightChanged;
  final ValueChanged<bool>? onLongPressImageChanged;
  final WidgetBuilder? onlineSettingsBuilder;
  final void Function(ReaderDirection direction, bool perNovel)?
      onDirectionChanged;
  final ValueChanged<bool>? onAutoNextChapterChanged;
  final void Function(double horizontal, double vertical)? onMarginsChanged;
  final ValueChanged<bool>? onVolumeKeysChanged;
  final ValueChanged<bool>? onShowOriginalBlankChanged;
  final ValueChanged<bool>? onFirstLineIndentChanged;
  final ValueChanged<bool>? onShowChapterActionsChanged;
  final ValueChanged<bool>? onAllowTextSelectionChanged;
  final ValueChanged<ReaderPageTurn>? onPageTurnChanged;
  final ValueChanged<ReaderPaper>? onPaperChanged;

  /// Host-side custom image picker for the paper section.
  final ReaderPaperImagePicker? onPickPaperImage;

  /// Current font family identifier (for example `system` or `custom`).
  final String? fontFamily;

  /// Available font families: identifier -> display label.
  final Map<String, String>? fontFamilies;
  final ValueChanged<String>? onFontFamilyChanged;

  /// Optional host actions for importing/removing a custom font.
  final VoidCallback? onImportFont;
  final VoidCallback? onRemoveFont;

  final ReaderStrings? strings;

  const SettingsSheet({
    super.key,
    required this.fontSize,
    required this.settings,
    this.paper,
    this.onFontSizeChanged,
    this.onLineHeightChanged,
    this.onLongPressImageChanged,
    this.onlineSettingsBuilder,
    this.onDirectionChanged,
    this.onAutoNextChapterChanged,
    this.onMarginsChanged,
    this.onVolumeKeysChanged,
    this.onShowOriginalBlankChanged,
    this.onFirstLineIndentChanged,
    this.onShowChapterActionsChanged,
    this.onAllowTextSelectionChanged,
    this.onPageTurnChanged,
    this.onPaperChanged,
    this.onPickPaperImage,
    this.fontFamily,
    this.fontFamilies,
    this.onFontFamilyChanged,
    this.onImportFont,
    this.onRemoveFont,
    this.strings,
  });

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late int _fontSize;
  late ReaderSettings _settings;
  late ReaderPaper? _paper;
  late String _fontFamily;

  @override
  void initState() {
    super.initState();
    _fontSize = widget.fontSize;
    _settings = widget.settings;
    _paper = widget.paper;
    _fontFamily = widget.fontFamily ?? 'system';
  }

  @override
  void didUpdateWidget(covariant SettingsSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fontSize != widget.fontSize) {
      _fontSize = widget.fontSize;
    }
    if (oldWidget.settings != widget.settings) {
      _settings = widget.settings;
    }
    if (oldWidget.paper != widget.paper) {
      _paper = widget.paper;
    }
    final incomingFamily = widget.fontFamily ?? 'system';
    if (oldWidget.fontFamily != widget.fontFamily) {
      _fontFamily = incomingFamily;
    }
  }

  String _pageTurnLabel(ReaderStrings s, ReaderPageTurn pageTurn) {
    return switch (pageTurn) {
      ReaderPageTurn.none => s.pageTurnNone,
      ReaderPageTurn.instant => s.pageTurnInstant,
      ReaderPageTurn.cover => s.pageTurnCover,
      ReaderPageTurn.coverFade => s.pageTurnCoverFade,
      ReaderPageTurn.curl => s.pageTurnCurl,
      ReaderPageTurn.peel => s.pageTurnPeel,
      ReaderPageTurn.translate => s.pageTurnTranslate,
    };
  }

  String _directionLabel(ReaderStrings s, ReaderDirection direction) {
    return switch (direction) {
      ReaderDirection.vertical => s.directionVertical,
      ReaderDirection.horizontalLtr => s.directionLtr,
      ReaderDirection.horizontalRtl => s.directionRtl,
    };
  }

  void _updateFontSize(int value) {
    setState(() => _fontSize = value);
    widget.onFontSizeChanged?.call(value);
  }

  void _updateDirection(ReaderDirection direction) {
    final next = _settings.copyWith(direction: direction);
    setState(() => _settings = next);
    widget.onDirectionChanged?.call(direction, next.perNovel);
  }

  void _updatePerNovel(bool perNovel) {
    final next = _settings.copyWith(perNovel: perNovel);
    setState(() => _settings = next);
    widget.onDirectionChanged?.call(next.direction, perNovel);
  }

  void _updatePageTurn(ReaderPageTurn pageTurn) {
    setState(() => _settings = _settings.copyWith(pageTurn: pageTurn));
    widget.onPageTurnChanged?.call(pageTurn);
  }

  void _updateMargins({double? horizontal, double? vertical}) {
    final next = _settings.copyWith(
      horizontalMargin: horizontal,
      verticalMargin: vertical,
    );
    setState(() => _settings = next);
    widget.onMarginsChanged?.call(next.horizontalMargin, next.verticalMargin);
  }

  void _updateAutoNext(bool value) {
    setState(() => _settings = _settings.copyWith(autoNextChapter: value));
    widget.onAutoNextChapterChanged?.call(value);
  }

  void _updateShowChapterActions(bool value) {
    setState(() => _settings = _settings.copyWith(showChapterActions: value));
    widget.onShowChapterActionsChanged?.call(value);
  }

  void _updateAllowTextSelection(bool value) {
    setState(() => _settings = _settings.copyWith(allowTextSelection: value));
    widget.onAllowTextSelectionChanged?.call(value);
  }

  void _updateFirstLineIndent(bool value) {
    setState(() => _settings = _settings.copyWith(firstLineIndent: value));
    widget.onFirstLineIndentChanged?.call(value);
  }

  void _updateShowOriginalBlank(bool value) {
    setState(() => _settings = _settings.copyWith(showOriginalBlank: value));
    widget.onShowOriginalBlankChanged?.call(value);
  }

  void _updateVolumeKeys(bool value) {
    setState(() => _settings = _settings.copyWith(volumeKeysPageTurn: value));
    widget.onVolumeKeysChanged?.call(value);
  }

  void _updatePaper(ReaderPaper paper) {
    setState(() => _paper = paper);
    widget.onPaperChanged?.call(paper);
  }

  void _updateFontFamily(String family) {
    setState(() => _fontFamily = family);
    widget.onFontFamilyChanged?.call(family);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? const ReaderStrings();
    final titleStyle = Theme.of(context).textTheme.titleSmall;
    final fontFamilies = widget.fontFamilies;
    final paper = _paper;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: [
              Text(s.fontSize),
              Expanded(
                child: Slider(
                  value: _fontSize
                      .clamp(readerMinFontSize, readerMaxFontSize)
                      .toDouble(),
                  min: readerMinFontSize.toDouble(),
                  max: readerMaxFontSize.toDouble(),
                  divisions: readerMaxFontSize - readerMinFontSize,
                  label: _fontSize.toString(),
                  onChanged: (value) => _updateFontSize(value.round()),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(s.lineHeight),
              Expanded(
                child: Slider(
                  value: _settings.lineHeight
                      .clamp(readerMinLineHeight, readerMaxLineHeight)
                      .toDouble(),
                  min: readerMinLineHeight,
                  max: readerMaxLineHeight,
                  divisions:
                      ((readerMaxLineHeight - readerMinLineHeight) * 10)
                          .round(),
                  label: _settings.lineHeight.toStringAsFixed(1),
                  onChanged: (value) {
                    final next = (value * 10).round() / 10;
                    setState(
                      () => _settings = _settings.copyWith(lineHeight: next),
                    );
                    widget.onLineHeightChanged?.call(next);
                  },
                ),
              ),
            ],
          ),
          if (widget.onlineSettingsBuilder != null)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cloud_outlined),
              title: Text(s.onlineSettings),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                final builder = widget.onlineSettingsBuilder!;
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: builder),
                );
              },
            ),
          if (fontFamilies != null && fontFamilies.isNotEmpty) ...[
            const Divider(),
            Text(s.fontFamily, style: titleStyle),
            for (final entry in fontFamilies.entries)
              RadioListTile<String>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: entry.key,
                // ignore: deprecated_member_use
                groupValue: _fontFamily,
                title: Text(entry.value),
                // ignore: deprecated_member_use
                onChanged: (value) {
                  if (value != null) {
                    _updateFontFamily(value);
                  }
                },
              ),
            if (widget.onImportFont != null)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.file_open_outlined),
                title: Text(s.importFont),
                onTap: widget.onImportFont,
              ),
            if (widget.onRemoveFont != null)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.delete_outline),
                title: Text(s.removeFont),
                onTap: widget.onRemoveFont,
              ),
          ],
          const Divider(),
          Text(s.readerDirection, style: titleStyle),
          ...ReaderDirection.values.map(
            (direction) => RadioListTile<ReaderDirection>(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: direction,
              // ignore: deprecated_member_use
              groupValue: _settings.direction,
              title: Text(_directionLabel(s, direction)),
              // ignore: deprecated_member_use
              onChanged: (value) {
                if (value != null) {
                  _updateDirection(value);
                }
              },
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _settings.perNovel,
            title: Text(s.directionPerNovel),
            subtitle: Text(s.directionPerNovelHint),
            onChanged: _updatePerNovel,
          ),
          if (_settings.direction.isHorizontal) ...[
            const Divider(),
            Text(s.readerPageTurn, style: titleStyle),
            ...ReaderPageTurn.values.map(
              (pageTurn) => RadioListTile<ReaderPageTurn>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: pageTurn,
                // ignore: deprecated_member_use
                groupValue: _settings.pageTurn,
                title: Text(_pageTurnLabel(s, pageTurn)),
                // ignore: deprecated_member_use
                onChanged: (value) {
                  if (value != null) {
                    _updatePageTurn(value);
                  }
                },
              ),
            ),
          ],
          if (paper != null)
            ReaderPaperSettings(
              paper: paper,
              onChanged: _updatePaper,
              onPickImage: widget.onPickPaperImage,
              strings: s,
            ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _settings.autoNextChapter,
            title: Text(s.autoNextChapter),
            subtitle: Text(s.autoNextChapterHint),
            onChanged: _updateAutoNext,
          ),
          const Divider(),
          Row(
            children: [
              Text(s.marginHorizontal),
              Expanded(
                child: Slider(
                  value: _settings.horizontalMargin.clamp(0, 80).toDouble(),
                  min: 0,
                  max: 80,
                  divisions: 16,
                  label: _settings.horizontalMargin.round().toString(),
                  onChanged: (value) => _updateMargins(horizontal: value),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(s.marginVertical),
              Expanded(
                child: Slider(
                  value: _settings.verticalMargin.clamp(0, 80).toDouble(),
                  min: 0,
                  max: 80,
                  divisions: 16,
                  label: _settings.verticalMargin.round().toString(),
                  onChanged: (value) => _updateMargins(vertical: value),
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _settings.showChapterActions,
            title: Text(s.showChapterActions),
            subtitle: Text(s.showChapterActionsHint),
            onChanged: _updateShowChapterActions,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _settings.allowTextSelection,
            title: Text(s.allowTextSelection),
            subtitle: Text(s.allowTextSelectionHint),
            onChanged: _updateAllowTextSelection,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _settings.longPressImage,
            title: Text(s.longPressImage),
            subtitle: Text(s.longPressImageHint),
            onChanged: (value) {
              setState(
                () => _settings = _settings.copyWith(longPressImage: value),
              );
              widget.onLongPressImageChanged?.call(value);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _settings.firstLineIndent,
            title: Text(s.firstLineIndent),
            subtitle: Text(s.firstLineIndentHint),
            onChanged: _updateFirstLineIndent,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _settings.showOriginalBlank,
            title: Text(s.showOriginalBlank),
            subtitle: Text(s.showOriginalBlankHint),
            onChanged: _updateShowOriginalBlank,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _settings.volumeKeysPageTurn,
            title: Text(s.volumeKeysPageTurn),
            subtitle: Text(s.volumeKeysPageTurnHint),
            onChanged: _updateVolumeKeys,
          ),
        ],
      ),
    );
  }
}
