import 'package:flutter/material.dart';
import 'package:masiro_reader/src/content/reader_content.dart';
import 'package:masiro_reader/src/localization/reader_strings.dart';
import 'package:masiro_reader/src/search/reader_search.dart';
import 'package:masiro_reader/src/text/chapter_search.dart';

/// In-text search bottom sheet.
///
/// The widget owns its [TextEditingController] and result list, so rebuilding
/// the sheet because the keyboard opened or closed keeps both the typed query
/// and the current results. Confirming with Enter runs the search again and
/// keeps the query; tapping a result pops a [ReaderSearchResult].
class ReaderSearchSheet extends StatefulWidget {
  final ReaderContent content;
  final String? initialQuery;
  final ReaderStrings? strings;
  final bool autofocus;

  const ReaderSearchSheet({
    super.key,
    required this.content,
    this.initialQuery,
    this.strings,
    this.autofocus = true,
  });

  /// Show the sheet as a modal bottom sheet and return the chosen result.
  static Future<ReaderSearchResult?> show(
    BuildContext context, {
    required ReaderContent content,
    String? initialQuery,
    ReaderStrings? strings,
    bool isScrollControlled = true,
  }) {
    return showModalBottomSheet<ReaderSearchResult>(
      context: context,
      isScrollControlled: isScrollControlled,
      builder: (_) => ReaderSearchSheet(
        content: content,
        initialQuery: initialQuery,
        strings: strings,
      ),
    );
  }

  @override
  State<ReaderSearchSheet> createState() => _ReaderSearchSheetState();
}

class _ReaderSearchSheetState extends State<ReaderSearchSheet> {
  late final TextEditingController _controller;
  String _keyword = '';
  List<ReaderSearchHit> _results = const <ReaderSearchHit>[];

  @override
  void initState() {
    super.initState();
    final initial = (widget.initialQuery ?? '').trim();
    _controller = TextEditingController(text: initial);
    _keyword = initial;
    _results = findReaderSearchHits(widget.content, initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String raw) {
    final keyword = raw.trim();
    final next = findReaderSearchHits(widget.content, keyword);
    setState(() {
      _keyword = keyword;
      _results = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? const ReaderStrings();
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                key: const ValueKey<String>('reader-search-field'),
                controller: _controller,
                autofocus: widget.autofocus,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: s.searchHint,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: _search,
                onSubmitted: _search,
              ),
            ),
            Expanded(
              child: _results.isEmpty
                  ? Center(
                      child: Text(
                        _controller.text.isEmpty
                            ? s.searchEmptyHint
                            : s.searchNoResults,
                      ),
                    )
                  : ListView.separated(
                      key: const ValueKey<String>('reader-search-results'),
                      itemCount: _results.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final hit = _results[index];
                        return ListTile(
                          dense: true,
                          title: Text(
                            hit.snippet,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () {
                            final keyword = _keyword.trim();
                            if (keyword.isEmpty) {
                              return;
                            }
                            FocusScope.of(context).unfocus();
                            Navigator.of(context).pop(
                              ReaderSearchResult(keyword: keyword, hit: hit),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
