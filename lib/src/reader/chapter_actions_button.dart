import 'package:flutter/material.dart';

/// One entry in [ChapterActionsButton]'s action list.
///
/// The package only provides the UI; the host owns the action semantics
/// (search, bookmark, share, ...).
class ChapterActionItem {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  const ChapterActionItem({
    required this.icon,
    required this.onTap,
    this.label,
  });
}

/// Floating action button shown while the reader HUD is visible.
///
/// It expands upward into a host-supplied list of generic actions. It is a
/// [Positioned], so it must live inside a [Stack].
class ChapterActionsButton extends StatefulWidget {
  final List<ChapterActionItem> actions;

  /// Only visible while the HUD is shown.
  final bool visible;

  /// Primary button background (usually matches the top/bottom bars).
  final Color barColor;

  /// Primary button icon color.
  final Color foregroundColor;

  /// Expanded action background color.
  final Color itemColor;

  /// Expanded action icon and label color.
  final Color itemForegroundColor;

  /// Distance from the bottom of the screen.
  final double bottomOffset;

  const ChapterActionsButton({
    super.key,
    required this.actions,
    required this.visible,
    required this.barColor,
    required this.foregroundColor,
    required this.itemColor,
    required this.itemForegroundColor,
    required this.bottomOffset,
  });

  @override
  State<ChapterActionsButton> createState() => _ChapterActionsButtonState();
}

class _ChapterActionsButtonState extends State<ChapterActionsButton> {
  static const double _buttonSize = 48;
  static const double _gap = 12;

  bool _expanded = false;

  @override
  void didUpdateWidget(covariant ChapterActionsButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.visible && _expanded) {
      _expanded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rightInset = MediaQuery.paddingOf(context).right;
    final children = <Widget>[
      for (final action in widget.actions)
        Padding(
          padding: const EdgeInsets.only(bottom: _gap),
          child: _ItemButton(
            icon: action.icon,
            label: action.label,
            background: widget.itemColor,
            foreground: widget.itemForegroundColor,
            onTap: () {
              setState(() => _expanded = false);
              action.onTap();
            },
          ),
        ),
    ];

    return Positioned(
      right: rightInset + 16,
      bottom: widget.bottomOffset,
      child: IgnorePointer(
        ignoring: !widget.visible,
        child: AnimatedOpacity(
          opacity: widget.visible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                child: _expanded
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: children,
                      )
                    : const SizedBox(width: _buttonSize),
              ),
              SizedBox(
                width: _buttonSize,
                height: _buttonSize,
                child: Material(
                  color: widget.barColor,
                  shape: const CircleBorder(),
                  elevation: 3,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: AnimatedRotation(
                      turns: _expanded ? 0.125 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Icon(
                        Icons.add_rounded,
                        color: widget.foregroundColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ItemButton extends StatelessWidget {
  final IconData icon;
  final String? label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  const _ItemButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: foreground),
              if (label != null)
                Text(
                  label!,
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: TextStyle(fontSize: 9, color: foreground),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
