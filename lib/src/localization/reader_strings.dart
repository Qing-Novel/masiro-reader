/// A small, dependency-free strings bundle for the reader chrome.
///
/// The defaults are Chinese. A host can pass its own instance to components,
/// override individual fields, or use [ReaderStrings.english].
class ReaderStrings {
  const ReaderStrings({
    this.back = '返回',
    this.searchTooltip = '文内搜索',
    this.searchHint = '输入关键词搜索本章',
    this.searchEmptyHint = '输入关键词搜索本章',
    this.searchNoResults = '没有找到匹配内容',
    this.copy = '复制',
    this.selectAll = '全选',
    this.searchInText = '文内搜索',
    this.webSearch = '网络搜索',
    this.share = '分享',
    this.previousPage = '上一页',
    this.nextPage = '下一页',
    this.menu = '菜单',
    this.settingsTooltip = '阅读设置',
    this.commentsTooltip = '评论',
    this.chapterListTooltip = '章节列表',
    this.previousChapterTooltip = '上一章',
    this.nextChapterTooltip = '下一章',
    this.chapterList = '章节列表',
    this.fontSize = '字号',
    this.lineHeight = '行高',
    this.longPressImage = '长按图片全屏查看',
    this.longPressImageHint = '关闭后单击图片即可全屏查看',
    this.fontFamily = '字体',
    this.systemFont = '系统默认',
    this.customFont = '导入的字体',
    this.importFont = '导入字体文件（.ttf / .otf）',
    this.removeFont = '删除已导入的字体',
    this.readerDirection = '阅读方向',
    this.directionVertical = '上下滚动',
    this.directionLtr = '左右翻页（从左到右）',
    this.directionRtl = '左右翻页（从右到左）',
    this.directionPerNovel = '方向仅对当前作品生效',
    this.directionPerNovelHint = '关闭后，切换方向会应用到所有作品',
    this.readerPageTurn = '左右翻页动画',
    this.pageTurnNone = '默认',
    this.pageTurnInstant = '无动画',
    this.pageTurnCover = '覆盖',
    this.pageTurnCoverFade = '覆盖（透明）',
    this.pageTurnCurl = '景深',
    this.pageTurnPeel = '仿真',
    this.pageTurnTranslate = '平移',
    this.autoNextChapter = '自动下一章',
    this.autoNextChapterHint = '读完本章后自动进入下一章',
    this.marginHorizontal = '左右边距',
    this.marginVertical = '上下边距',
    this.showChapterActions = '显示章节操作按钮',
    this.showChapterActionsHint = '在底栏上方显示接入方提供的章节操作',
    this.allowTextSelection = '允许文本选择',
    this.allowTextSelectionHint = '长按正文选择文字，可复制或文内搜索',
    this.firstLineIndent = '段首缩进',
    this.firstLineIndentHint = '段首缩进两个字',
    this.showOriginalBlank = '显示原文空行',
    this.showOriginalBlankHint = '保留正文源文件中的空行',
    this.volumeKeysPageTurn = '音量键翻页',
    this.volumeKeysPageTurnHint = '按音量键翻到上一页或下一页',
    this.paper = '纸张',
    this.paperTheme = '跟随主题',
    this.paperColor = '纯色',
    this.paperBuiltin = '内置纸张',
    this.paperImage = '自定义图片',
    this.paperFitCrop = '裁切铺满',
    this.paperFitContain = '完整显示',
    this.paperFitStretch = '拉伸铺满',
    this.paperPickImage = '选择背景图片',
    this.paperDark = '深色纸张',
    this.paperAutoTextColor = '文字颜色自动跟随纸张',
    this.paperLetterbox = '留白颜色',
    this.paperBlur = '模糊',
    this.paperGrayscale = '灰度',
    this.paperVineYellow = '羊皮纸',
    this.paperCustomColor = '自定义颜色',
    this.paperFixedTurnBackground = '翻页时固定背景图案',
    this.paperFixedTurnBackgroundHint =
        '仅覆盖、景深、平移生效。关闭：新页背景图案随翻页覆盖旧页；开启：背景图案固定不动（原样式）。',
    this.noNextChapter = '已经是最后一章了',
    this.noPreviousChapter = '已经是第一章了',
    this.onlineSettings = '在线设置',
    this.cancel = '取消',
    this.confirm = '确定',
  });

  final String back;
  final String searchTooltip;
  final String searchHint;
  final String searchEmptyHint;
  final String searchNoResults;
  final String copy;
  final String selectAll;
  final String searchInText;
  final String webSearch;
  final String share;
  final String previousPage;
  final String nextPage;
  final String menu;
  final String settingsTooltip;
  final String commentsTooltip;
  final String chapterListTooltip;
  final String previousChapterTooltip;
  final String nextChapterTooltip;
  final String chapterList;
  final String fontSize;
  final String lineHeight;
  final String longPressImage;
  final String longPressImageHint;
  final String fontFamily;
  final String systemFont;
  final String customFont;
  final String importFont;
  final String removeFont;
  final String readerDirection;
  final String directionVertical;
  final String directionLtr;
  final String directionRtl;
  final String directionPerNovel;
  final String directionPerNovelHint;
  final String readerPageTurn;
  final String pageTurnNone;
  final String pageTurnInstant;
  final String pageTurnCover;
  final String pageTurnCoverFade;
  final String pageTurnCurl;
  final String pageTurnPeel;
  final String pageTurnTranslate;
  final String autoNextChapter;
  final String autoNextChapterHint;
  final String marginHorizontal;
  final String marginVertical;
  final String showChapterActions;
  final String showChapterActionsHint;
  final String allowTextSelection;
  final String allowTextSelectionHint;
  final String firstLineIndent;
  final String firstLineIndentHint;
  final String showOriginalBlank;
  final String showOriginalBlankHint;
  final String volumeKeysPageTurn;
  final String volumeKeysPageTurnHint;
  final String paper;
  final String paperTheme;
  final String paperColor;
  final String paperBuiltin;
  final String paperImage;
  final String paperFitCrop;
  final String paperFitContain;
  final String paperFitStretch;
  final String paperPickImage;
  final String paperDark;
  final String paperAutoTextColor;
  final String paperLetterbox;
  final String paperBlur;
  final String paperGrayscale;
  final String paperVineYellow;
  final String paperCustomColor;
  final String paperFixedTurnBackground;
  final String paperFixedTurnBackgroundHint;
  final String noNextChapter;
  final String noPreviousChapter;
  final String onlineSettings;
  final String cancel;
  final String confirm;

  static const ReaderStrings english = ReaderStrings(
    back: 'Back',
    searchTooltip: 'Search in chapter',
    searchHint: 'Search this chapter',
    searchEmptyHint: 'Enter a keyword to search this chapter',
    searchNoResults: 'No matches found',
    copy: 'Copy',
    selectAll: 'Select all',
    searchInText: 'Search in chapter',
    webSearch: 'Web search',
    share: 'Share',
    previousPage: 'Previous page',
    nextPage: 'Next page',
    menu: 'Menu',
    settingsTooltip: 'Reading settings',
    commentsTooltip: 'Comments',
    chapterListTooltip: 'Chapter list',
    previousChapterTooltip: 'Previous chapter',
    nextChapterTooltip: 'Next chapter',
    chapterList: 'Chapters',
    fontSize: 'Font size',
    lineHeight: 'Line height',
    longPressImage: 'Long-press image for full screen',
    longPressImageHint: 'When off, tap an image to open it full screen',
    fontFamily: 'Font',
    systemFont: 'System default',
    customFont: 'Imported font',
    importFont: 'Import a font file (.ttf / .otf)',
    removeFont: 'Remove imported font',
    readerDirection: 'Reading direction',
    directionVertical: 'Vertical scroll',
    directionLtr: 'Horizontal, left to right',
    directionRtl: 'Horizontal, right to left',
    directionPerNovel: 'Apply direction to this work only',
    directionPerNovelHint: 'When off, changing direction applies everywhere',
    readerPageTurn: 'Page-turn animation',
    pageTurnNone: 'None',
    pageTurnInstant: 'No animation',
    pageTurnCover: 'Cover',
    pageTurnCoverFade: 'Cover (fade)',
    pageTurnCurl: 'Depth',
    pageTurnPeel: 'Peel',
    pageTurnTranslate: 'Translate',
    autoNextChapter: 'Auto next chapter',
    autoNextChapterHint: 'Open the next chapter after the last page',
    marginHorizontal: 'Horizontal margin',
    marginVertical: 'Vertical margin',
    showChapterActions: 'Show chapter actions',
    showChapterActionsHint: 'Show host-provided actions above the bottom bar',
    allowTextSelection: 'Allow text selection',
    allowTextSelectionHint: 'Long press to select, copy or search in chapter',
    firstLineIndent: 'First-line indent',
    firstLineIndentHint: 'Indent paragraphs by two characters',
    showOriginalBlank: 'Show original blank lines',
    showOriginalBlankHint: 'Keep blank lines from the source text',
    volumeKeysPageTurn: 'Volume keys turn pages',
    volumeKeysPageTurnHint: 'Use volume keys to turn pages',
    paper: 'Paper',
    paperTheme: 'Theme',
    paperColor: 'Solid color',
    paperBuiltin: 'Built-in paper',
    paperImage: 'Custom image',
    paperFitCrop: 'Crop',
    paperFitContain: 'Contain',
    paperFitStretch: 'Stretch',
    paperPickImage: 'Choose background image',
    paperDark: 'Dark paper',
    paperAutoTextColor: 'Auto text color',
    paperLetterbox: 'Letterbox color',
    paperBlur: 'Blur',
    paperGrayscale: 'Grayscale',
    paperVineYellow: 'Parchment',
    paperCustomColor: 'Custom color',
    paperFixedTurnBackground: 'Fixed background pattern when turning pages',
    paperFixedTurnBackgroundHint:
        'Applies to Cover, Depth and Translate. Off: the pattern on the next page moves in and covers the old one. On: the pattern stays fixed across page turns (original style).',
    noNextChapter: 'This is the last chapter.',
    noPreviousChapter: 'This is the first chapter.',
    onlineSettings: 'Online settings',
    cancel: 'Cancel',
    confirm: 'OK',
  );
}
