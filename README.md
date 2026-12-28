# Masiro Reader

从 [Masiro](https://github.com/Qing-Novel/masiro) 的阅读页抽出的 Flutter 阅读组件库。它负责把一章文字排版好、翻动好，并提供文内搜索、文字选择、顶底栏、进度条、章节操作按钮和阅读设置面板等可复用阅读界面。它仍然不是一个完整 App：书源、账号、内容数据和业务逻辑由接入方提供。

- 包名：`masiro_reader`
- 项目名：**Masiro Reader**
- 目标：为用 Flutter 做文字阅读网站 / 阅读客户端的项目，提供一套经过长期使用的分页、滚动、翻页动画、排版和纸张背景方案。

> [!IMPORTANT]
> Masiro Reader 不是 Masiro 客户端本体，也不是真白萌官方网站或官方客户端。它不包含任何小说内容、书源、登录、账号或网络接口；小说内容和站点访问由接入方自行负责。

## 这是什么

Masiro Reader 是一个纯 UI 层的阅读组件库。接入方提供一章的结构化内容：

- 标题（可选的多级标题）
- 正文段落
- 行内注音（ruby）
- 图片（URL 或接入方自己的加载方式）
- 当前阅读位置

组件负责：

- 按屏幕、字号、边距和方向重新排版
- 左右分页，或上下连续滚动
- 左右翻页动画（默认 / 无动画 / 覆盖 / 景深 / 仿真 / 平移）
- 阅读位置回调、页码与进度回调
- 章节边界的拉动手势和提示
- 纸张背景、暗色纸张、模糊/灰度、纸背纹理
- 自动识别正文里的 http(s) 链接并回调给宿主
- 图片可由宿主设置长按打开，或关闭开关后单击打开；`onImageTap` 始终由宿主实现
- 平板/桌面字号倍率与阅读位置换算
- 文内搜索高亮、命中查找和可跳转的搜索结果
- 文字选择与上下文菜单（复制 / 全选 / 文内搜索 / 宿主回调）
- 顶栏、底栏、章节信息、页码/进度、悬浮章节操作按钮
- 阅读设置面板（方向、边距、字号、翻页、纸张等）
- `ReaderScaffold`：用回调组合上述组件的完整阅读页

它不负责小说网站的接口、账号 Cookie、登录 WebView、书架、评论内容与接口、支付、章节列表数据、离线下载或阅读进度持久化。那些是接入方的业务；**组件提供界面与回调，不包含业务实现**。

## 功能

### 排版

- 横向分页：按实际可用宽高和字号重新分页，不把页边距算错
- 纵向滚动：使用 `ScrollablePositionedList`，支持恢复章节位置
- 中文按字列对齐：行宽裁到整数个汉字，左右补零头
- 标题、段落、空白段、注音、图片
- 注音不参与分页测高，避免标题/注音把段落挤到下一页
- 首行缩进、显示/隐藏原文空行
- 行高（`ReaderSettings.lineHeight`）
- 手机与平板/桌面的字号倍率（非手机 26/21）
- 行内注音（ruby）和正文链接
- 阅读位置：元素序号 + 元素字符位置 + 像素偏移
- 旋转/改字号/换方向时，以锚点重新排版

### 翻页

- 左右模式支持五种动画：
  - 默认
  - 覆盖
  - 覆盖（透明）
  - 景深
  - 仿真（3D 纸卷，从页面角掀起）
  - 平移
- 仿真翻页包含纸面、纸背纹理、折线阴影和页边阴影
- 左右模式支持 LTR / RTL
- 点击左右两侧翻页，点击中间可回调切换 HUD
- 拖动到章节边界时，通过 `onBoundary` 通知宿主加载上一章/下一章
- 纸张背景翻页：内置纸张/自定义图片在覆盖、景深、平移时，默认新页背景图案随页面覆盖旧页；`ReaderPaper.fixedTurnBackground = true` 可恢复整屏图案固定样式
- **翻页动画只在左右模式生效**；上下模式是滚动，不套用上述翻页动画

### 文内搜索与文字选择

- `findReaderSearchHits(ReaderContent, query)`：返回最多 200 条命中，区间是元素内绝对 UTF-16 下标
- `TextSearchRange` 与 `searchHighlights`：把命中原位高亮，和注音、链接同时分段渲染
- 点击搜索高亮时先清除高亮；左右翻页区仍然翻页，中间区域只清除，不呼出 HUD
- `ReaderSearchSheet`：可复用的文内搜索底部面板，键盘开合时保留输入与结果，回车保持查询，点结果返回 `ReaderSearchResult`
- `ReaderSearchHighlight` / `ReaderSearchController`：宿主可以设置本章高亮区间、清除高亮，并跳到命中位置
- `TapAwareSelection`：文字选择与普通点击共存；上下文菜单提供复制、全选、文内搜索以及宿主提供的网络搜索/分享回调
- `ReaderStrings`：内置中文文案，可整体替换或按字段覆盖（也提供 `ReaderStrings.english`）

> 搜索命中使用传入内容的下标。开启首行缩进时，请先用 `applyFirstLineIndent` 处理内容，并用同一份内容渲染与搜索；`ReaderScaffold` 已自动按同一份内容处理。

### HUD 与设置

- `TopBar`：返回、章节标题、文内搜索按钮
- `BottomBar`：上一章/下一章、章节信息、页码、阅读设置、评论、章节列表回调
- `ReaderProgressBar`：左右/上下共用的可拖动进度条
- `PointerAreaIndicator`：点击区域提示
- `ChapterActionsButton`：可展开的章节操作按钮，动作由接入方提供
- `SettingsSheet`：方向、边距、字号、首行缩进、原文空行、翻页动画、自动下一章、文本选择、章节操作、音量键和纸张设置
- `ReaderPaperSettings`：主题/纯色/内置纸张/自定义图片与文字颜色设置；图片选择通过宿主回调提供；内置纸张/自定义图片下还有「翻页时固定背景图案」开关
- `ReaderScaffold`：把阅读表面、HUD、搜索、文字选择、设置和进度组合成完整阅读页，所有业务动作走回调
- `TopBar` / `BottomBar` 等使用 `AnimatedPositioned`，需要放在 `Stack` 中；`ReaderScaffold` 已处理

### 纸张与主题

- 跟随应用主题
- 纯色纸张
- 内置纸张（`assets/reader_themes/vine_yellow_full.jpg`）
- 自定义背景：由接入方传入任意 `ImageProvider`（Asset / Network / Memory）
- 深色纸张
- 自定义图片的裁切/完整/拉伸、模糊、灰度
- 翻页背景跟随：`ReaderPaper.fixedTurnBackground` 默认 `false`，内置纸张/自定义图片在覆盖、景深、平移时由新页图案跟随页面；设为 `true` 固定整屏图案。该字段由接入方随自己的纸张配置持久化
- 纸张不仅影响背景，也影响顶底栏、文字色和翻页纸背

### 图片、链接与缓存

- 网络图片使用 `CachedNetworkImage` 缓存
- `dart:io` 平台支持本地路径图片
- Web 平台支持 http(s) 图片；本地文件图片在 Web 上不可用
- 正文里的 http(s) 链接自动变可点击
- 接入方可以通过 `readerLinkOpener` 接管链接（例如用应用内 WebView）
- 点击正文图片通过 `onImageTap` 回调，接入方自行打开图片查看器

### 平台

- Flutter Web（示例工程会构建 Web）
- Android / iOS
- Windows / macOS / Linux

> 本仓库的 CI 会执行静态分析和测试，并构建 `example/` 的 Web 版本，作为 Web 兼容性回归检查。

## 适用场景

- 用 **Flutter Web** 做小说站、文字阅读站、文档/专栏阅读器
- 已有 Flutter 客户端，想替换或补齐阅读页
- 需要成熟的中文分页和仿真翻页方案
- 希望把阅读 UI 和业务逻辑（接口、账号、权限、存储）分离的项目

不适合：

- 直接当成一个可安装的小说 App（它没有书源、登录、章节接口）
- 希望组件帮您下载、抓取、解析或分发小说内容
- 希望组件替您处理账号 Cookie、付费章节或版权授权

## 项目结构

```
lib/
  masiro_reader.dart              # 公共导出
  src/
    content/reader_content.dart   # ReaderChapter / ReaderContent / 文本、图片、标题、注音
    models/reader_position.dart   # ReaderPosition
    models/reader_settings.dart   # ReaderDirection / ReaderPageTurn / ReaderSettings
    localization/reader_strings.dart # ReaderStrings 文案包
    reader/                       # TopBar / BottomBar / 设置 / 搜索面板 / 选择 / ReaderScaffold
    reader_font.dart              # 字号倍率、字体族、自定义字体注册
    reader_view.dart              # ReaderView：可直接使用的阅读表面
    render/                       # 分页、滚动、仿真翻页、页边阴影、ruby
    search/                       # ReaderSearchSheet / ReaderSearchHighlight
    text/                         # 排版、链接、简繁转换、文内搜索
    theme/reader_paper.dart       # 纸张与 ReaderBackground
    widgets/cached_image.dart     # 图片缓存封装
example/                          # 使用 ReaderScaffold 的完整阅读页示例
test/                             # 基础、搜索与交互测试
```

## 快速开始

目前尚未发布到 pub.dev，请通过 git 或 path 依赖：

```yaml
dependencies:
  flutter:
    sdk: flutter
  masiro_reader:
    git:
      url: https://github.com/Qing-Novel/masiro-reader
      ref: main
```

### 最简用法

```dart
import 'package:masiro_reader/masiro_reader.dart';

final content = ReaderContent(
  elements: [
    ReaderHeading(level: 1, text: '第一章'),
    ReaderText(text: '这是一段正文。'),
    ReaderText(
      text: '真白萌',
      notes: [ReaderRubyNote(start: 0, end: 3, note: 'Masiro')],
    ),
  ],
);

// 纸张是全局阅读表面的一部分；阅读页里读取 ReaderPaper.load()。
setReaderPaper(
  const ReaderPaper(
    mode: ReaderPaperMode.builtin,
    builtin: 'vine_yellow',
    // fixedTurnBackground 默认为 false；接入方负责持久化该字段。
  ),
);

ReaderView(
  content: content,
  settings: const ReaderSettings(
    direction: ReaderDirection.horizontalLtr,
    pageTurn: ReaderPageTurn.peel,
  ),
  fontSize: 18,
  position: readerStartPosition,
  onPositionChange: (position) {
    // 保存阅读位置（接入方负责持久化）
  },
  onProgressChanged: (progress) {
    // 0.0 ~ 1.0，上下模式使用
  },
  onPageChanged: (current, total) {
    // 左右模式页码
  },
  onCenterTap: () {
    // 接入方可在这里显示/隐藏自己的 HUD
  },
  onBoundary: (next) {
    // next == true：到章尾，准备下一页；false：到章首
  },
  canSwitchChapter: (next) => true,
  onImageTap: (url) {
    // 打开自己的图片查看器
  },
)
```

如果不想自己组合，可以直接使用 `ReaderScaffold`：

```dart
ReaderScaffold<String>(
  content: _demoChapter.content,
  title: _demoChapter.title,
  settings: _settings,
  fontSize: 18,
  position: _position,
  paper: _paper,
  onPositionChange: (value) => _position = value,
  onSettingsChanged: (value) => setState(() => _settings = value),
  onFontSizeChanged: (value) => setState(() => _fontSize = value),
  onPaperChanged: (value) => setState(() => _paper = value),
  onBack: () => Navigator.of(context).maybePop(),
  onBoundary: (next) {
    // 加载上一章/下一章
  },
  canSwitchChapter: (next) => true,
  onComments: () {
    // 打开评论页
  },
  onChapterList: () {
    // 打开章节列表
  },
)
```

完整示例见 [`example/lib/main.dart`](example/lib/main.dart)，其中包含：

- `ReaderScaffold` 组合的完整阅读页
- 文内搜索面板与搜索高亮
- 长按文字选择及其复制/全选/搜索/分享回调
- 顶栏、底栏、章节操作按钮和进度条
- 字号、方向、翻页动画、纸张切换
- 上下/左右模式切换
- 点击区域提示
- 页码/进度显示

运行示例：

```bash
cd example
flutter pub get
flutter run -d chrome
```

## 接入指南

### 1. 内容模型

`ReaderContent` 只包含阅读所需的元素：

```dart
ReaderHeading(level: 1, text: '标题')
ReaderText(text: '正文')
ReaderImage(src: 'https://example.com/image.png')
ReaderRubyNote(start: 0, end: 2, note: '注释')
```

完整的元素类型是：

- `ReaderHeading(level: 1|2, text: ...)`
- `ReaderImage(src: ...)`
- `ReaderText(text: ..., notes: [...])`
- `ReaderContent(elements: [...])`

接入方可以从自己的 HTML/JSON 解析器产出这些元素。

### 2. 阅读位置与持久化

`ReaderPosition` 包含：

- `elementIndex`
- `elementCharacterIndex`
- `articleCharacterIndex`
- `elementTopOffset`

`ReaderView` 不保存任何状态。接入方在 `onPositionChange` 和 `onPageChanged` 中记录位置，下次进入时把 `ReaderPosition` 传回 `ReaderView` 即可。

### 3. 章节切换

`ReaderView` 只渲染一章。到达边界时：

```dart
onBoundary: (next) async {
  if (next) {
    // 加载下一章
  } else {
    // 加载上一章
  }
},
canSwitchChapter: (next) => hasNextChapter,
```

加载完成后更换 `content`，并把新的 `ReaderPosition`（`elementIndex: 0` 或章末）传进去。组件会根据内容变化重建分页。

### 4. 纸张与字体

```dart
// 纸张
setReaderPaper(const ReaderPaper(
  mode: ReaderPaperMode.color,
  color: Color(0xFFF3DDB3),
));

// 自定义图片纸张（Web 也可用任意 ImageProvider）
setReaderPaper(ReaderPaper(
  mode: ReaderPaperMode.image,
  imageProvider: NetworkImage('https://example.com/paper.jpg'),
  fit: ReaderPaperFit.crop,
));
```

自定义字体：

```dart
await registerReaderFont(
  family: 'MySerif',
  bytes: fontBytes,
);
readerFontFamilyNotifier.value = 'MySerif';
```

### 5. 链接与图片

```dart
// 链接：用应用内 WebView / 路由接管
readerLinkOpener = (context, url) async {
  // open your in-app web view
};

// 正文图片点击
ReaderView(
  // ...
  onImageTap: (url) => openImageViewer(url),
)
```

### 6. 平台差异

- **Web**：`CachedImage` 支持 http(s) 图片；本地文件图片不支持。自定义纸张使用 `NetworkImage`/`AssetImage`/`MemoryImage` 均可。
- **Android/iOS/桌面**：支持本地文件图片；自定义纸张可以传入 `FileImage`（注意导入 `dart:io`）。
- 字体注册使用 `FontLoader`，需要在对应平台加载字体资源后调用。

### 7. 与完整阅读页的边界

包内同时提供底层 `ReaderView` 和可组合完整页 `ReaderScaffold`。`ReaderScaffold` 已经组合了：

- 阅读表面（`ReaderView`）
- 顶栏 / 底栏 HUD（`TopBar` / `BottomBar`）
- 进度条与上下模式竖向进度（`ReaderProgressBar`）
- 章节操作按钮（`ChapterActionsButton`，动作由宿主提供）
- 文内搜索面板、搜索高亮（`ReaderSearchSheet` / `TextSearchRange`）
- 文字选择与上下文菜单（`TapAwareSelection`）
- 阅读设置面板（`SettingsSheet` / `ReaderPaperSettings`）
- 点击区域提示（`PointerAreaIndicator`）

仍然不包含、需要接入方提供的内容：

- 书籍内容、章节列表数据、书籍/章节切换的业务请求
- 账号登录、Cookie、权限
- 网络请求和错误处理
- 阅读进度与设置持久化
- 评论内容与接口、点赞、打赏、支付等业务实现
- 原生分享/系统分享、打开外部链接、选择自定义纸张图片

这些能力通过回调接入。`ReaderScaffold` 的 `onNavigateToChapter`、`onComments`、`onChapterList`、`onWebSearchSelection`、`onShareSelection`、`onPickPaperImage`、`chapterActions` 都是宿主回调，包内不会替你做业务实现。需要更细粒度控制时，可以单独使用 `ReaderView` 和各个组件自己组合。

## 免责声明

Masiro Reader 是独立的开源组件项目，**不是真白萌官方网站/官方客户端，也不代表 Masiro 客户端项目或真白萌网站运营方**。项目名称、页面标题和功能说明中的站点名称仅用于说明组件来源和用途。

1. 本项目不提供、托管、抓取、解析或分发任何小说、图片、评论或其他站点内容。阅读内容、账号、权限、登录状态和站点访问由接入方自行负责，接入方应确保其内容来源、账号使用和访问行为符合适用法律及站点规则。
2. 本项目不包含任何遥测、统计或自动上传阅读记录的功能；本项目也不运营用于收集用户数据的服务器。组件运行时的图片、字体、链接等可能请求第三方服务，接收方、隐私政策和可用性由相应服务提供方负责。
3. 本项目按 GNU GPLv3 授权，并按现状提供，不附带明示或默示担保。因使用或无法使用本组件造成的损失，在法律允许的范围内由使用者自行承担；法律不得排除或限制的责任除外。
4. 本项目不保证分页、滚动、翻页动画、字体、图片或纸张在所有 Flutter 版本、设备、浏览器和接入方式下表现一致；升级 Flutter/本组件或更换字体、纸张前请先备份和验证。
5. 本组件仅提供渲染和交互能力。接入方自行接入的书源、账号体系、内容、第三方链接、图片服务及其合法性，不因使用本组件而转移给本项目维护者。第三方 fork、修改版或重新签名的构建由相应发布者自行负责。
6. 本说明不替代适用的法律法规、第三方站点协议或接入方自身的用户协议；本说明与 GNU GPLv3 冲突的，以许可证为准；与法律强制性规定冲突的，以法律规定为准。

## 许可与致谢

本项目基于 [Masiro](https://github.com/Qing-Novel/masiro) 的阅读页代码提取，遵循 [GNU GPLv3](LICENSE)。

感谢 Masiro 原项目、上游 [qixiaoo/masiro](https://github.com/qixiaoo/masiro) 以及所有为阅读排版、翻页和中文阅读体验做出贡献的人。
