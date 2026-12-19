import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:masiro_reader/src/localization/reader_strings.dart';

/// Lets selectable text and normal taps coexist.
///
/// - A tap without an active selection goes to [onTap].
/// - A tap while text is selected clears the selection first and does not
///   trigger [onTap]; [onSelectionTap] receives the tap position so a
///   horizontal reader can still turn the page.
/// - The context menu provides copy, select all and optional host callbacks
///   for in-text search, web search and sharing.
class TapAwareSelection extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;

  /// Called with the selected text when the user chooses in-text search.
  final ValueChanged<String>? onSearchSelection;

  /// Called with the tap position when a tap only dismisses the selection.
  final ValueChanged<Offset>? onSelectionTap;

  /// Called with the selected text when the user chooses web search.
  final ValueChanged<String>? onWebSearch;

  /// Called with the selected text when the user chooses share. When null,
  /// the share item is not shown.
  final ValueChanged<String>? onShareSelection;

  /// Called when the selected state changes.
  final ValueChanged<bool>? onSelectionChanged;

  final ReaderStrings? strings;

  const TapAwareSelection({
    super.key,
    required this.child,
    required this.onTap,
    this.onSearchSelection,
    this.onSelectionTap,
    this.onWebSearch,
    this.onShareSelection,
    this.onSelectionChanged,
    this.strings,
  });

  @override
  State<TapAwareSelection> createState() => TapAwareSelectionState();
}

class TapAwareSelectionState extends State<TapAwareSelection> {
  // 固定 key：不再通过重建 SelectionArea 清选区。
  final UniqueKey _selectionKey = UniqueKey();
  bool _hasSelection = false;
  bool _everSelected = false;
  Offset? _downPosition;
  Duration? _downTimeStamp;

  /// 本次按下过程中是否产生/更新过选区。长按选词后抬手不能再当普通点击
  /// 清掉选区。
  bool _selectionDuringPointer = false;
  SelectableRegionState? _regionState;

  /// 当前选中的文字（不依赖剪贴板，避免平台读剪贴板返回空值）。
  String _selectedText = '';

  /// Clear the current selection. Hosts call this before opening a sheet.
  void clearSelection() {
    if (!_everSelected && !_hasSelection) {
      return;
    }
    _everSelected = false;
    _selectedText = '';
    final region = _regionState;
    if (region != null && region.mounted) {
      region.hideToolbar();
    }
    // SelectableRegion 失焦会清掉选区，这是最可靠的一步。
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _hasSelection = false);
    widget.onSelectionChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        _downPosition = event.position;
        _downTimeStamp = event.timeStamp;
        _selectionDuringPointer = false;
      },
      onPointerUp: (event) {
        final start = _downPosition;
        final downTime = _downTimeStamp;
        final selectionDuringPointer = _selectionDuringPointer;
        _downPosition = null;
        _downTimeStamp = null;
        _selectionDuringPointer = false;
        if (start == null) {
          return;
        }
        // 移动超过 12px 视为滑动/拖动选择，不算点击。
        if ((event.position - start).distance > 12) {
          return;
        }
        // 长按选择文字时，SelectableRegion 在手指还按着时就已经产生选区。
        final longPress = downTime != null &&
            event.timeStamp - downTime >= kLongPressTimeout;
        if (selectionDuringPointer || longPress) {
          return;
        }
        if (_everSelected || _hasSelection) {
          clearSelection();
          return;
        }
        widget.onTap();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 有选中时，正文不接受点击：否则这一次点击会同时触发
          // 「取消选中」和「呼出顶栏/翻页」。
          AbsorbPointer(
            absorbing: _everSelected || _hasSelection,
            child: SelectionArea(
              key: _selectionKey,
              contextMenuBuilder: (context, state) =>
                  _buildContextMenu(context, state),
              onSelectionChanged: (value) {
                // SelectableRegion 在单击文字后会把选区折叠成一个光标，
                // 此时回调的 SelectedContent 非 null 但 plainText 为空。
                // 只有选到非空文字才算选中，否则 AbsorbPointer 会吞掉滑动。
                final text = value?.plainText ?? '';
                final has = text.isNotEmpty;
                if (has) {
                  _everSelected = true;
                  _selectedText = text;
                  if (_downPosition != null) {
                    _selectionDuringPointer = true;
                  }
                }
                if (has != _hasSelection) {
                  setState(() => _hasSelection = has);
                  widget.onSelectionChanged?.call(has);
                }
              },
              child: RepaintBoundary(
                child: widget.child,
              ),
            ),
          ),
          if (_everSelected || _hasSelection)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  clearSelection();
                  widget.onSelectionTap?.call(details.localPosition);
                },
              ),
            ),
        ],
      ),
    );
  }

  /// 选中文字的菜单：复制 / 全选 / 文内搜索 / 网络搜索 / 分享。
  Widget _buildContextMenu(
    BuildContext context,
    SelectableRegionState state,
  ) {
    _regionState = state;
    // 菜单出现即说明有选中，标记下来，点空白/返回时才能可靠地取消选中。
    _everSelected = true;
    final s = widget.strings ?? const ReaderStrings();

    Future<String> selectedText() async {
      if (_selectedText.isNotEmpty) {
        return _selectedText;
      }
      // 兜底：实在拿不到时再试剪贴板。
      // ignore: deprecated_member_use
      state.copySelection(SelectionChangedCause.toolbar);
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      return data?.text ?? '';
    }

    // 阅读页的 Theme 可能被纸张色覆盖，菜单会跟着变黄；这里按主色重建一层。
    final base = Theme.of(context);
    final scheme = ColorScheme.fromSeed(
      seedColor: base.colorScheme.primary,
      brightness: base.brightness,
    );

    Future<void> runWithSelection(void Function(String text) action) async {
      state.hideToolbar();
      final text = await selectedText();
      if (text.isNotEmpty) {
        action(text);
      }
    }

    return Theme(
      data: base.copyWith(
        colorScheme: scheme,
        canvasColor: scheme.surfaceContainer,
        textTheme: base.textTheme.apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        ),
      ),
      child: AdaptiveTextSelectionToolbar.buttonItems(
        anchors: state.contextMenuAnchors,
        buttonItems: [
          ContextMenuButtonItem(
            label: s.copy,
            // ignore: deprecated_member_use
            onPressed: () => state.copySelection(SelectionChangedCause.toolbar),
          ),
          ContextMenuButtonItem(
            label: s.selectAll,
            onPressed: () => state.selectAll(SelectionChangedCause.toolbar),
          ),
          if (widget.onSearchSelection != null)
            ContextMenuButtonItem(
              label: s.searchInText,
              onPressed: () async {
                await runWithSelection((text) {
                  widget.onSearchSelection!(text);
                });
              },
            ),
          if (widget.onWebSearch != null)
            ContextMenuButtonItem(
              label: s.webSearch,
              onPressed: () async {
                await runWithSelection((text) {
                  widget.onWebSearch!(text);
                });
              },
            ),
          if (widget.onShareSelection != null)
            ContextMenuButtonItem(
              label: s.share,
              onPressed: () async {
                await runWithSelection((text) {
                  widget.onShareSelection!(text);
                });
              },
            ),
        ],
      ),
    );
  }
}
