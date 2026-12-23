import 'package:flutter/material.dart';
import 'package:masiro_reader/src/color_compat.dart';
import 'package:masiro_reader/src/localization/reader_strings.dart';
import 'package:masiro_reader/src/theme/reader_paper.dart';

/// Host callback used to pick a custom background image.
///
/// The package does not open file pickers or load local files itself. The host
/// returns a [ReaderPaperImagePick] containing an [ImageProvider] and the
/// brightness information used for automatic text contrast.
typedef ReaderPaperImagePicker = Future<ReaderPaperImagePick?> Function(
  BuildContext context,
);

/// Paper/background controls shared by the reading settings panel.
class ReaderPaperSettings extends StatefulWidget {
  final ReaderPaper paper;
  final ValueChanged<ReaderPaper> onChanged;
  final ReaderPaperImagePicker? onPickImage;
  final ReaderStrings? strings;

  const ReaderPaperSettings({
    super.key,
    required this.paper,
    required this.onChanged,
    this.onPickImage,
    this.strings,
  });

  @override
  State<ReaderPaperSettings> createState() => _ReaderPaperSettingsState();
}

class _ReaderPaperSettingsState extends State<ReaderPaperSettings> {
  static const _paperColors = <Color>[
    Color(0xFFF3DDB3),
    Color(0xFFF7F3E8),
    Color(0xFFE8F1E4),
    Color(0xFFEDEDED),
    Color(0xFF2B2B2B),
    Color(0xFF121212),
  ];

  static const _textColors = <Color>[
    Color(0xFF1F1F1F),
    Color(0xFF5B4636),
    Color(0xFFF5EBDC),
    Color(0xFFFFFFFF),
  ];

  late ReaderPaper _paper;

  @override
  void initState() {
    super.initState();
    _paper = widget.paper;
  }

  @override
  void didUpdateWidget(covariant ReaderPaperSettings oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.paper != widget.paper) {
      _paper = widget.paper;
    }
  }

  void _update(ReaderPaper next) {
    setState(() => _paper = next);
    widget.onChanged(next);
  }

  String _modeLabel(ReaderStrings s, ReaderPaperMode mode) {
    return switch (mode) {
      ReaderPaperMode.theme => s.paperTheme,
      ReaderPaperMode.color => s.paperColor,
      ReaderPaperMode.builtin => s.paperBuiltin,
      ReaderPaperMode.image => s.paperImage,
    };
  }

  String _fitLabel(ReaderStrings s, ReaderPaperFit fit) {
    return switch (fit) {
      ReaderPaperFit.crop => s.paperFitCrop,
      ReaderPaperFit.contain => s.paperFitContain,
      ReaderPaperFit.stretch => s.paperFitStretch,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? const ReaderStrings();
    final showImageMode = widget.onPickImage != null ||
        _paper.mode == ReaderPaperMode.image;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(s.paper, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final mode in ReaderPaperMode.values)
              if (mode != ReaderPaperMode.image || showImageMode)
                ChoiceChip(
                  label: Text(_modeLabel(s, mode)),
                  selected: _paper.mode == mode,
                  onSelected: (selected) {
                    if (selected) {
                      _update(_paper.copyWith(mode: mode));
                    }
                  },
                ),
          ],
        ),
        if (_paper.mode == ReaderPaperMode.color)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                for (final color in _paperColors)
                  _dot(
                    color,
                    colorToArgb32(_paper.color) == colorToArgb32(color),
                    () => _update(_paper.copyWith(color: color)),
                  ),
                _customDot(
                  _paper.color,
                  (c) => _update(_paper.copyWith(color: c)),
                ),
              ],
            ),
          ),
        if (_paper.mode == ReaderPaperMode.builtin)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final builtin in builtinPapers)
                  ChoiceChip(
                    label: Text(
                      builtin.id == 'vine_yellow'
                          ? s.paperVineYellow
                          : builtin.id,
                    ),
                    selected: _paper.builtin == builtin.id,
                    onSelected: (selected) {
                      if (selected) {
                        _update(_paper.copyWith(builtin: builtin.id));
                      }
                    },
                  ),
              ],
            ),
          ),
        if (_paper.mode == ReaderPaperMode.image) ...[
          if (widget.onPickImage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: () async {
                  final pick = await widget.onPickImage!(context);
                  if (pick == null || !mounted) {
                    return;
                  }
                  _update(
                    _paper.copyWith(
                      mode: ReaderPaperMode.image,
                      imageProvider: pick.imageProvider,
                      imageIsDark: pick.isDark,
                      imageColor: pick.averageColor,
                    ),
                  );
                },
                icon: const Icon(Icons.image_rounded),
                label: Text(s.paperPickImage),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              children: [
                for (final fit in ReaderPaperFit.values)
                  ChoiceChip(
                    label: Text(_fitLabel(s, fit)),
                    selected: _paper.fit == fit,
                    onSelected: (selected) {
                      if (selected) {
                        _update(_paper.copyWith(fit: fit));
                      }
                    },
                  ),
              ],
            ),
          ),
        ],
        if (_paper.mode != ReaderPaperMode.theme)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _paper.dark,
            title: Text(s.paperDark),
            onChanged: (value) => _update(_paper.copyWith(dark: value)),
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _paper.autoTextColor,
          title: Text(s.paperAutoTextColor),
          onChanged: (value) =>
              _update(_paper.copyWith(autoTextColor: value)),
        ),
        if (_paper.mode == ReaderPaperMode.image) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Text(s.paperLetterbox),
                const SizedBox(width: 8),
                for (final color in _paperColors)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _dot(
                      color,
                      colorToArgb32(_paper.letterboxColor) ==
                          colorToArgb32(color),
                      () => _update(_paper.copyWith(letterboxColor: color)),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              Text(s.paperBlur),
              Expanded(
                child: Slider(
                  value: _paper.blurSigma.clamp(0, 20),
                  min: 0,
                  max: 20,
                  divisions: 20,
                  label: _paper.blurSigma.toStringAsFixed(0),
                  onChanged: (value) =>
                      _update(_paper.copyWith(blurSigma: value)),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(s.paperGrayscale),
              Expanded(
                child: Slider(
                  value: _paper.grayscale.clamp(0, 1),
                  min: 0,
                  max: 1,
                  divisions: 10,
                  label: '${(_paper.grayscale * 100).round()}%',
                  onChanged: (value) =>
                      _update(_paper.copyWith(grayscale: value)),
                ),
              ),
            ],
          ),
        ],
        if (!_paper.autoTextColor)
          Wrap(
            spacing: 10,
            runSpacing: 6,
            children: [
              for (final color in _textColors)
                _dot(
                  color,
                  colorToArgb32(_paper.textColor) == colorToArgb32(color),
                  () => _update(_paper.copyWith(textColor: color)),
                ),
              _customDot(
                _paper.textColor,
                (c) => _update(_paper.copyWith(textColor: c)),
              ),
            ],
          ),
        if (_paper.mode == ReaderPaperMode.builtin ||
            _paper.mode == ReaderPaperMode.image) ...[
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _paper.fixedTurnBackground,
            title: Text(s.paperFixedTurnBackground),
            subtitle: Text(s.paperFixedTurnBackgroundHint),
            onChanged: (value) => _update(
              _paper.copyWith(fixedTurnBackground: value),
            ),
          ),
        ],
      ],
    );
  }

  Widget _customDot(Color current, void Function(Color) onPicked) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _pickColor(current, onPicked),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const SweepGradient(
            colors: [
              Color(0xFFFF0000),
              Color(0xFFFFFF00),
              Color(0xFF00FF00),
              Color(0xFF00FFFF),
              Color(0xFF0000FF),
              Color(0xFFFF00FF),
              Color(0xFFFF0000),
            ],
          ),
          border: Border.all(color: Colors.black26),
        ),
        child: const Icon(Icons.colorize, size: 18, color: Colors.white),
      ),
    );
  }

  Future<void> _pickColor(Color initial, void Function(Color) onPicked) async {
    var hsv = HSVColor.fromColor(initial);
    final s = widget.strings ?? const ReaderStrings();
    final result = await showDialog<Color>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(s.paperCustomColor),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 40,
                decoration: BoxDecoration(
                  color: hsv.toColor(),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.black26),
                ),
              ),
              Slider(
                value: hsv.hue,
                min: 0,
                max: 360,
                divisions: 360,
                label: 'H ${hsv.hue.round()}',
                onChanged: (value) => setDialogState(
                  () => hsv = hsv.withHue(value),
                ),
              ),
              Slider(
                value: hsv.saturation,
                min: 0,
                max: 1,
                divisions: 100,
                label: 'S ${(hsv.saturation * 100).round()}%',
                onChanged: (value) => setDialogState(
                  () => hsv = hsv.withSaturation(value),
                ),
              ),
              Slider(
                value: hsv.value,
                min: 0,
                max: 1,
                divisions: 100,
                label: 'V ${(hsv.value * 100).round()}%',
                onChanged: (value) => setDialogState(
                  () => hsv = hsv.withValue(value),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(s.cancel),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(hsv.toColor()),
              child: Text(s.confirm),
            ),
          ],
        ),
      ),
    );
    if (result != null) {
      onPicked(result);
    }
  }

  Widget _dot(Color color, bool selected, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).dividerColor,
            width: selected ? 2.5 : 1,
          ),
        ),
      ),
    );
  }
}
