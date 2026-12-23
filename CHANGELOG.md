# Changelog

## Unreleased

- Add `ReaderPaper.fixedTurnBackground` (default `false`) and the paper-settings switch: built-in paper and custom image backgrounds follow the page during cover/depth/translate turns, or stay fixed when enabled. The host persists the flag.
- Add in-text search: `TextSearchRange`, `findReaderSearchHits`, `ReaderSearchHit`, search rendering merged with ruby/link spans.
- Add `ReaderSearchSheet`, `ReaderSearchResult`, `ReaderSearchHighlight` and `ReaderSearchController` for a reusable search panel and highlight state.
- Add `TapAwareSelection` with copy/select-all, in-text search and host web-search/share callbacks.
- Add search highlight tap-to-clear behavior to the horizontal reader surface.
- Add HUD components: `TopBar`, `BottomBar`, `ReaderProgressBar`, `PointerAreaIndicator`, `ChapterActionsButton`, `SettingsSheet` and `ReaderPaperSettings`.
- Add `ReaderStrings` (Chinese defaults plus English overrides) so ported chrome has no host localization dependency.
- Add `ReaderScaffold`, a callback-driven complete reading page composing surface, HUD, search, selection, settings and progress.
- Update the example to use `ReaderScaffold` and demonstrate search, selection, HUD and settings.
- Add tests for search hit indices, highlight span mapping/segmentation and search-sheet/highlight tap behavior.

## 0.1.0

- Initial extraction of Masiro's reader surface.
- Horizontal pagination, vertical scroll, page-turn animations, corner peel.
- CJK typography helpers, ruby annotations, images and links.
- Reader paper themes, paper bands and page-back textures.
- Web-safe image loading and ReaderView convenience surface.
