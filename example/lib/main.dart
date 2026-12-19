import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
          '示例直接用 ReaderScaffold 组合完整阅读页：顶栏、底栏、进度条、章节操作按钮、设置面板、文内搜索和文字选择都由组件提供，宿主只需要处理业务回调。',
    ),
    ReaderText(
      text:
          '试试长按正文选择文字：菜单里有复制、全选、文内搜索和分享；顶栏的放大镜可以打开本章搜索面板，点击结果会跳到命中位置并高亮。底栏里可以打开阅读设置。',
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
    allowTextSelection: true,
  );
  int _fontSize = 18;
  ReaderPosition _position = readerStartPosition;
  ReaderPaper _paper = const ReaderPaper(
    mode: ReaderPaperMode.builtin,
    builtin: 'vine_yellow',
  );
  bool _showPointerAreas = false;

  @override
  void initState() {
    super.initState();
    setReaderPaper(_paper);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleBoundary(bool next) {
    _showMessage(
      next ? '已到本章末尾，接入方可在这里加载下一章。' : '已到本章开头，接入方可在这里加载上一章。',
    );
  }

  Future<void> _webSearch(String text) async {
    await openWebLink(
      context,
      Uri.https('www.bing.com', '/search', {'q': text}).toString(),
    );
  }

  Future<void> _shareText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) {
      return;
    }
    _showMessage('已复制选中的文字。');
  }

  void _handleBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }
    _showMessage('这是示例首页。');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ReaderScaffold<String>(
          content: _demoChapter.content,
          settings: _settings,
          fontSize: _fontSize,
          position: _position,
          title: _demoChapter.title,
          paper: _paper,
          topBarActions: [
            IconButton(
              tooltip: '点击区域',
              onPressed: () {
                setState(() => _showPointerAreas = !_showPointerAreas);
              },
              icon: Icon(
                _showPointerAreas ? Icons.grid_off : Icons.grid_on,
              ),
            ),
          ],
          onPositionChange: (value) => _position = value,
          onSettingsChanged: (value) {
            setState(() => _settings = value);
          },
          onFontSizeChanged: (value) {
            setState(() => _fontSize = value);
          },
          onPaperChanged: (value) {
            setState(() => _paper = value);
          },
          onBoundary: _handleBoundary,
          canSwitchChapter: (_) => false,
          onImageTap: (url) => _showMessage('打开图片：$url'),
          onBack: _handleBack,
          onComments: () => _showMessage('评论由接入方打开。'),
          onChapterList: () => _showMessage('章节列表由接入方提供。'),
          onWebSearchSelection: _webSearch,
          onShareSelection: _shareText,
          chapterActions: [
            ChapterActionItem(
              icon: Icons.bookmark_add_outlined,
              label: '书签',
              onTap: () => _showMessage('书签回调由接入方实现。'),
            ),
            ChapterActionItem(
              icon: Icons.share_rounded,
              label: '分享',
              onTap: () => _showMessage('章节分享回调由接入方实现。'),
            ),
          ],
        ),
        if (_showPointerAreas)
          Positioned.fill(
            child: PointerAreaIndicator(direction: _settings.direction),
          ),
      ],
    );
  }
}
