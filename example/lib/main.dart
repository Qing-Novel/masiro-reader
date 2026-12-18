import 'package:flutter/material.dart';
import 'package:masiro_reader/masiro_reader.dart';

void main() {
  runApp(const ReaderDemoApp());
}

class ReaderDemoApp extends StatelessWidget {
  const ReaderDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Masiro Reader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF6750A4),
      ),
      home: const ReaderDemoPage(),
    );
  }
}

final ReaderChapter _demoChapter = ReaderChapter(
  id: 'demo-1',
  title: '第一章 纸页上的风',
  content: _demoContent(),
);

ReaderContent _demoContent() {
  final elements = <ReaderContentElement>[
    ReaderHeading(level: 1, text: '第一章 纸页上的风'),
    ReaderHeading(level: 2, text: '一、纸页'),
    ReaderText(
      text:
          '真白萌是一个安静的角落。把文字放进一个合适的阅读界面里，故事才会真正落到眼前。',
      notes: const [
        ReaderRubyNote(start: 0, end: 3, note: 'Masiro'),
      ],
    ),
    ReaderText(
      text:
          '这里没有账号、没有网络请求，也没有后端。示例只给你一块可以翻动的纸页，以及一套足够成熟的排版、分页、翻页和背景设置。你可以把它接到自己的接口、自己的路由、自己的阅读记录上。',
    ),
    ReaderText(
      text:
          '横向阅读时，文字会按可用宽度和高度重新分页。每一页都会记住自己从哪里开始，在旋转屏幕、调整字号或切换方向之后，阅读锚点仍然会留在同一句话上。',
    ),
    ReaderText(
      text:
          '左右翻页支持默认、覆盖、景深、仿真和 translate 五种方式。仿真模式把页面的角掀起来，卷成一小段纸卷，再让正面和背面沿着折线移动。它不是简单的一层透明度动画，而是按纸张的几何关系投影出来的。',
    ),
    ReaderHeading(level: 2, text: '二、边界'),
    ReaderText(
      text:
          '在章节的第一页继续向前，或者在最后一页继续向后，会先出现边界提示。宿主可以在这里接入上一章和下一章；示例为了保持独立，关闭了自动切章，只显示一条提示。',
    ),
    ReaderText(
      text:
          '上下滚动与左右翻页共用同一份内容模型。阅读位置用元素序号、字符位置和像素偏移共同表示，因此宿主可以把当前阅读位置保存下来，下次启动时恢复，也可以在两种模式之间来回切换。',
    ),
    ReaderText(
      text:
          '排版会把连续的汉字列裁到整数个字，避免一页的行宽和另一页差半个字。标题、段落、行内注音、图片和空白段落都有各自的处理方式。上标注音不会参与分页测高，因此不会让本应同页的段落被挤到下一页。',
    ),
    ReaderText(
      text:
          '行内链接会自动变为可点击链接。接入方可以用自己的 WebView 或路由接管链接，也可以让 url_launcher 交给系统浏览器。图片加载使用 CachedNetworkImage，点按图片时把地址回调给宿主处理。',
    ),
    ReaderHeading(level: 2, text: '三、纸张'),
    ReaderText(
      text:
          '阅读背景支持跟随主题、纯色、内置纸张以及自定义 ImageProvider。背景、页眉、页脚和翻页纸背共用同一套纸张定义，所以换成深色纸张时，文字颜色、页边阴影和翻页纸背会一起变化。',
    ),
    ReaderText(
      text:
          '如果你把这块阅读界面放进已有产品里，建议由应用层管理：书源、登录、章节列表、阅读进度、账号权限、设置持久化，以及上一章下一章。这个组件只负责把一章内容排好、画好、翻动起来。',
    ),
  ];

  for (var i = 1; i <= 18; i++) {
    elements.add(
      ReaderText(
        text:
            '第 $i 段：风从纸页的缝隙里经过，文字像一条缓慢的河。你可以继续向下阅读，测试滚动与分页的差异；也可以切换到左右模式，观察同一段文字在另一种纸张上的落点。',
      ),
    );
  }

  return ReaderContent(elements: elements);
}

class ReaderDemoPage extends StatefulWidget {
  const ReaderDemoPage({super.key});

  @override
  State<ReaderDemoPage> createState() => _ReaderDemoPageState();
}

class _ReaderDemoPageState extends State<ReaderDemoPage> {
  ReaderSettings _settings = const ReaderSettings(
    direction: ReaderDirection.horizontalLtr,
    pageTurn: ReaderPageTurn.peel,
    firstLineIndent: true,
  );
  late int _fontSize = 18;
  late ReaderPosition _position = readerStartPosition;
  late ReaderPaper _paper = const ReaderPaper(
    mode: ReaderPaperMode.builtin,
    builtin: 'vine_yellow',
  );
  bool _hudVisible = true;
  double _progress = 0;
  int _pageIndex = 0;
  int _pageTotal = 0;
  int _restoreToken = 0;

  @override
  void initState() {
    super.initState();
    setReaderPaper(_paper);
  }

  void _applySettings(ReaderSettings value) {
    setState(() {
      if (value.direction != _settings.direction) {
        _restoreToken++;
      }
      _settings = value;
      _progress = 0;
    });
  }

  void _applyPaper(ReaderPaper value) {
    setReaderPaper(value);
    setState(() => _paper = value);
  }

  void _showBoundary(bool next) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(next ? '已到本章末尾，接入方可在这里加载下一章。' : '已到本章开头，接入方可在这里加载上一章。'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _showSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (context) => _ReaderSettingsSheet(
        settings: _settings,
        fontSize: _fontSize,
        paper: _paper,
        onSettingsChanged: _applySettings,
        onFontSizeChanged: (value) => setState(() => _fontSize = value),
        onPaperChanged: _applyPaper,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paper = _paper;
    final isVertical = !_settings.direction.isHorizontal;
    final contentPadding = isVertical
        ? EdgeInsets.fromLTRB(
            _settings.horizontalMargin,
            _settings.verticalMargin + 64,
            _settings.horizontalMargin,
            _settings.verticalMargin + 64,
          )
        : EdgeInsets.symmetric(
            horizontal: _settings.horizontalMargin,
            vertical: _settings.verticalMargin,
          );

    return Scaffold(
      backgroundColor: paper.surfaceColor(context),
      body: Stack(
        children: [
          ReaderView(
            content: _demoChapter.content,
            settings: _settings,
            fontSize: _fontSize,
            position: _position,
            padding: contentPadding,
            restoreToken: _restoreToken,
            onPositionChange: (value) => _position = value,
            onProgressChanged: (value) {
              if ((value - _progress).abs() > 0.005) {
                setState(() => _progress = value);
              }
            },
            onPageChanged: (current, total) {
              if (current != _pageIndex || total != _pageTotal) {
                setState(() {
                  _pageIndex = current;
                  _pageTotal = total;
                });
              }
            },
            onCenterTap: () => setState(() => _hudVisible = !_hudVisible),
            onBoundary: _showBoundary,
            canSwitchChapter: (_) => false,
          ),
          if (_hudVisible) _buildHud(context),
        ],
      ),
    );
  }

  Widget _buildHud(BuildContext context) {
    final paper = _paper;
    final foreground = paper.barForeground(context);
    final barColor = paper.barColor(context).withValues(alpha: 0.94);
    final horizontal = _settings.direction.isHorizontal;
    final progress = horizontal
        ? (_pageTotal == 0 ? 0.0 : (_pageIndex + 1) / _pageTotal)
        : _progress;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Container(
              color: barColor,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: '返回',
                    color: foreground,
                    onPressed: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('这是示例首页。')),
                        );
                      }
                    },
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: Text(
                      _demoChapter.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: foreground, fontSize: 16),
                    ),
                  ),
                  IconButton(
                    tooltip: '阅读设置',
                    color: foreground,
                    onPressed: _showSettings,
                    icon: const Icon(Icons.tune),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: SafeArea(
            top: false,
            child: Container(
              color: barColor,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        value: progress,
                        color: foreground,
                        backgroundColor: foreground.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    horizontal
                        ? (_pageTotal == 0
                            ? '准备中'
                            : '${_pageIndex + 1} / $_pageTotal')
                        : '${(progress * 100).round()}%',
                    style: TextStyle(color: foreground, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReaderSettingsSheet extends StatefulWidget {
  final ReaderSettings settings;
  final int fontSize;
  final ReaderPaper paper;
  final ValueChanged<ReaderSettings> onSettingsChanged;
  final ValueChanged<int> onFontSizeChanged;
  final ValueChanged<ReaderPaper> onPaperChanged;

  const _ReaderSettingsSheet({
    required this.settings,
    required this.fontSize,
    required this.paper,
    required this.onSettingsChanged,
    required this.onFontSizeChanged,
    required this.onPaperChanged,
  });

  @override
  State<_ReaderSettingsSheet> createState() => _ReaderSettingsSheetState();
}

class _ReaderSettingsSheetState extends State<_ReaderSettingsSheet> {
  late ReaderSettings settings = widget.settings;
  late int fontSize = widget.fontSize;
  late ReaderPaper paper = widget.paper;

  String _directionLabel(ReaderDirection value) {
    return switch (value) {
      ReaderDirection.vertical => '上下滚动',
      ReaderDirection.horizontalLtr => '左右翻页（从左到右）',
      ReaderDirection.horizontalRtl => '左右翻页（从右到左）',
    };
  }

  String _pageTurnLabel(ReaderPageTurn value) {
    return switch (value) {
      ReaderPageTurn.none => '默认',
      ReaderPageTurn.cover => '覆盖',
      ReaderPageTurn.coverFade => '覆盖（透明）',
      ReaderPageTurn.curl => '景深',
      ReaderPageTurn.peel => '仿真',
      ReaderPageTurn.translate => '平移',
    };
  }

  String _paperLabel(ReaderPaperMode value) {
    return switch (value) {
      ReaderPaperMode.theme => '跟随主题',
      ReaderPaperMode.color => '纯色',
      ReaderPaperMode.builtin => '内置纸张',
      ReaderPaperMode.image => '自定义图片',
    };
  }

  void _setSettings(ReaderSettings value) {
    setState(() => settings = value);
    widget.onSettingsChanged(value);
  }

  void _setFontSize(int value) {
    setState(() => fontSize = value);
    widget.onFontSizeChanged(value);
  }

  void _setPaper(ReaderPaper value) {
    setState(() => paper = value);
    widget.onPaperChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = settings.direction.isHorizontal;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '阅读设置',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<ReaderDirection>(
                value: settings.direction,
                decoration: const InputDecoration(labelText: '阅读方向'),
                items: [
                  for (final value in ReaderDirection.values)
                    DropdownMenuItem(
                      value: value,
                      child: Text(_directionLabel(value)),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _setSettings(settings.copyWith(direction: value));
                  }
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('字号'),
                  Expanded(
                    child: Slider(
                      value: fontSize.toDouble(),
                      min: readerMinFontSize.toDouble(),
                      max: readerMaxFontSize.toDouble(),
                      divisions: readerMaxFontSize - readerMinFontSize,
                      label: '$fontSize',
                      onChanged: (value) => _setFontSize(value.round()),
                    ),
                  ),
                  SizedBox(
                    width: 28,
                    child: Text('$fontSize', textAlign: TextAlign.end),
                  ),
                ],
              ),
              if (horizontal) ...[
                DropdownButtonFormField<ReaderPageTurn>(
                  value: settings.pageTurn,
                  decoration: const InputDecoration(labelText: '左右翻页动画'),
                  items: [
                    for (final value in ReaderPageTurn.values)
                      DropdownMenuItem(
                        value: value,
                        child: Text(_pageTurnLabel(value)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      _setSettings(settings.copyWith(pageTurn: value));
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
              const Divider(),
              DropdownButtonFormField<ReaderPaperMode>(
                value: paper.mode == ReaderPaperMode.image
                    ? ReaderPaperMode.theme
                    : paper.mode,
                decoration: const InputDecoration(labelText: '阅读背景'),
                items: [
                  for (final value in ReaderPaperMode.values)
                    if (value != ReaderPaperMode.image)
                      DropdownMenuItem(
                        value: value,
                        child: Text(_paperLabel(value)),
                      ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  _setPaper(
                    switch (value) {
                      ReaderPaperMode.theme =>
                        const ReaderPaper(mode: ReaderPaperMode.theme),
                      ReaderPaperMode.color => const ReaderPaper(
                          mode: ReaderPaperMode.color,
                          color: Color(0xFFF3DDB3),
                        ),
                      ReaderPaperMode.builtin => const ReaderPaper(
                          mode: ReaderPaperMode.builtin,
                          builtin: 'vine_yellow',
                        ),
                      ReaderPaperMode.image =>
                        const ReaderPaper(mode: ReaderPaperMode.theme),
                    },
                  );
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('纸张变暗'),
                value: paper.dark,
                onChanged: (value) => _setPaper(paper.copyWith(dark: value)),
              ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('段首缩进'),
                value: settings.firstLineIndent,
                onChanged: (value) =>
                    _setSettings(settings.copyWith(firstLineIndent: value)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('显示原文空行'),
                value: settings.showOriginalBlank,
                onChanged: (value) =>
                    _setSettings(settings.copyWith(showOriginalBlank: value)),
              ),
              const SizedBox(height: 8),
              Text(
                '本示例只负责阅读表面。书源、账号、章节切换、阅读进度保存与主题持久化由接入方自行提供。',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
