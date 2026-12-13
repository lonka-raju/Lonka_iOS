import 'package:flutter/material.dart';
import 'package:open_air/src/models/catalog.dart';
import 'package:open_air/src/screens/album_page.dart';
import 'package:open_air/src/services/archive_catalog.dart';
import 'package:open_air/src/theme/air_theme.dart';
import 'package:open_air/src/widgets/artwork.dart';
import 'package:open_air/src/widgets/messages.dart';
import 'package:provider/provider.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _query = TextEditingController();
  SourceFilter _filter = SourceFilter.all;
  final List<AlbumSummary> _albums = [];
  int _total = 0;
  bool _loading = false;
  bool _searched = false;
  String? _error;
  int _request = 0;

  static const _suggestions = [
    'piano',
    'jazz',
    'ambient',
    'guitar',
    'folk',
    'choir',
  ];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search({bool more = false}) async {
    final catalog = context.read<ArchiveCatalog>();
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
      if (!more) {
        _albums.clear();
        _searched = true;
      }
    });
    try {
      final page = await catalog.search(
        query: _query.text,
        filter: _filter,
        start: more ? _albums.length : 0,
      );
      if (!mounted || request != _request) return;
      setState(() {
        _total = page.total;
        _albums.addAll(page.albums);
      });
    } catch (error) {
      if (!mounted || request != _request) return;
      final message = friendlyError(error);
      if (more && _albums.isNotEmpty) {
        showAirMessage(context, message);
      } else {
        setState(() => _error = message);
      }
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  void _useSuggestion(String word) {
    _query.text = word;
    _search();
  }

  void _setFilter(SourceFilter filter) {
    if (_filter == filter) return;
    setState(() => _filter = filter);
    if (_query.text.trim().isNotEmpty) _search();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Open Air', style: airDisplay()),
                const SizedBox(height: 8),
                Text(
                  'Search netlabels, public-domain, and open-source recordings. Save a song and it plays with no connection.',
                  style: airBody(size: 15, color: AirColors.muted),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _query,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  style: airBody(),
                  cursorColor: AirColors.amber,
                  decoration: InputDecoration(
                    hintText: 'Artist, album, or title',
                    hintStyle: airBody(color: AirColors.muted),
                    filled: true,
                    fillColor: AirColors.surface,
                    prefixIcon: const Icon(Icons.search, color: AirColors.muted),
                    suffixIcon: IconButton(
                      tooltip: 'Search',
                      onPressed: _loading ? null : () => _search(),
                      icon: const Icon(Icons.arrow_forward_rounded, color: AirColors.amber),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final filter in SourceFilter.values) ...[
                        _FilterChip(
                          label: _filterLabel(filter),
                          selected: _filter == filter,
                          onSelected: () => _setFilter(filter),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        if (_loading && _albums.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null && _albums.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _Message(text: _error!, onRetry: () => _search()),
          )
        else if (_searched && _albums.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _Message(text: 'No open recordings matched that search.'),
          )
        else if (!_searched)
          SliverToBoxAdapter(child: _Suggestions(onPick: _useSuggestion, words: _suggestions))
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index == _albums.length) {
                  if (_albums.length >= _total) return const SizedBox(height: 24);
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: OutlinedButton(
                      onPressed: _loading ? null : () => _search(more: true),
                      child: Text(_loading ? 'Loading…' : 'Load more · $_total found'),
                    ),
                  );
                }
                final album = _albums[index];
                return _AlbumTile(
                  album: album,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AlbumPage(album: album),
                      ),
                    );
                  },
                );
              },
              childCount: _albums.length + 1,
            ),
          ),
      ],
    );
  }
}

String _filterLabel(SourceFilter filter) {
  return switch (filter) {
    SourceFilter.all => 'All sources',
    SourceFilter.netlabels => 'Netlabels',
    SourceFilter.publicDomain => 'Public domain',
    SourceFilter.openSource => 'Open source',
  };
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      labelStyle: airBody(
        size: 13,
        weight: FontWeight.w600,
        color: selected ? AirColors.amber : AirColors.muted,
      ),
      selectedColor: AirColors.amber.withValues(alpha: 0.16),
      backgroundColor: Colors.transparent,
      side: BorderSide(color: selected ? AirColors.amber : AirColors.line),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.words, required this.onPick});

  final List<String> words;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Try a search', style: airBody(size: 13, color: AirColors.muted)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final word in words)
                ActionChip(
                  label: Text(word),
                  labelStyle: airBody(size: 14),
                  backgroundColor: AirColors.surface,
                  side: const BorderSide(color: AirColors.line),
                  onPressed: () => onPick(word),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AlbumTile extends StatelessWidget {
  const _AlbumTile({required this.album, required this.onTap});

  final AlbumSummary album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Artwork(url: album.artworkUrl, size: 64),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    album.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: airBody(size: 16, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    album.creator,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: airBody(size: 13, color: AirColors.muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    album.source,
                    style: airBody(size: 12, weight: FontWeight.w600, color: AirColors.amber),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AirColors.muted),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text, textAlign: TextAlign.center, style: airBody(color: AirColors.muted)),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}
