import 'package:flutter/material.dart';
import 'package:masiro_reader/src/localization/reader_strings.dart';
import 'package:masiro_reader/src/models/reader_settings.dart';

/// Shows where taps turn pages and where they open the HUD.
///
/// In horizontal directions the left and right thirds turn pages and the
/// middle opens the menu. Vertical scrolling has one menu zone.
class PointerAreaIndicator extends StatelessWidget {
  final ReaderDirection direction;
  final ReaderStrings? strings;

  const PointerAreaIndicator({
    super.key,
    required this.direction,
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final s = strings ?? const ReaderStrings();
    final showPages = direction.isHorizontal;

    final previous = Expanded(
      child: ColoredBox(
        color: Colors.greenAccent.withValues(alpha: 0.5),
        child: Center(child: Text(s.previousPage)),
      ),
    );

    final next = Expanded(
      child: ColoredBox(
        color: Colors.orangeAccent.withValues(alpha: 0.5),
        child: Center(child: Text(s.nextPage)),
      ),
    );

    return IgnorePointer(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showPages) previous,
          Expanded(
            child: ColoredBox(
              color: Colors.blueAccent.withValues(alpha: 0.5),
              child: Center(child: Text(s.menu)),
            ),
          ),
          if (showPages) next,
        ],
      ),
    );
  }
}
