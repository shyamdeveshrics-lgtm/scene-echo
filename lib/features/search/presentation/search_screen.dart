import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/providers.dart';
import '../../../core/widgets/cinematic_artwork.dart';
import '../../../core/widgets/empty_error_states.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String? _collectionFilter;
  String? _categoryFilter;
  String? _languageFilter;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final session = ref.watch(appSessionProvider);
    final lang = session.languagePreference;
    final theme = Theme.of(context);

    final results = content.search(
      query: _controller.text,
      collectionId: _collectionFilter,
      category: _categoryFilter,
      languageFilter: _languageFilter,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Global Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search movies, characters, quotes, themes...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _controller.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _controller.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: _languageFilter,
                          hint: const Text('Language'),
                          items: const [
                            DropdownMenuItem(value: null, child: Text('All Languages')),
                            DropdownMenuItem(value: 'English', child: Text('English')),
                            DropdownMenuItem(value: 'Tamil', child: Text('Tamil')),
                            DropdownMenuItem(value: 'Bilingual', child: Text('Bilingual')),
                          ],
                          onChanged: (v) => setState(() => _languageFilter = v),
                        ),
                      ),
                      const SizedBox(width: 12),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: _collectionFilter,
                          hint: const Text('Collection'),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('All Collections'),
                            ),
                            for (final col in CollectionType.values)
                              DropdownMenuItem(
                                value: col.id,
                                child: Text(col.displayName),
                              ),
                          ],
                          onChanged: (v) =>
                              setState(() => _collectionFilter = v),
                        ),
                      ),
                      const SizedBox(width: 12),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          value: _categoryFilter,
                          hint: const Text('Category'),
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('All Categories'),
                            ),
                            for (final cat in QuoteCategories.all)
                              DropdownMenuItem(value: cat, child: Text(cat)),
                          ],
                          onChanged: (v) => setState(() => _categoryFilter = v),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: results.isEmpty
                ? const SceneEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matches found',
                    subtitle: 'Try adjusting your search keywords or filters.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                    children: [
                      if (results.movies.isNotEmpty) ...[
                        Text(
                          'Movies & Series (${results.movies.length})',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        for (final m in results.movies.take(15))
                          ListTile(
                            leading: MoviePosterArt(
                              title: m.title,
                              collectionId: m.collection,
                              width: 44,
                              height: 60,
                              borderRadius: 10,
                            ),
                            title: Text(m.title),
                            subtitle: Text(
                              '${CollectionType.fromId(m.collection).displayName} • ${m.language}',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.push('/movie/${m.id}'),
                          ),
                        const SizedBox(height: 18),
                      ],
                      if (results.characters.isNotEmpty) ...[
                        Text(
                          'Characters (${results.characters.length})',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        for (final c in results.characters.take(15))
                          ListTile(
                            leading: CharacterAvatarArt(
                              characterName: c.name,
                              movieTitle:
                                  content.getMovieById(c.movieId)?.title ?? '',
                              size: 46,
                              borderRadius: 14,
                            ),
                            title: Text(c.name),
                            subtitle: Text(
                              content.getMovieById(c.movieId)?.title ?? '',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => context.push('/character/${c.id}'),
                          ),
                        const SizedBox(height: 18),
                      ],
                      if (results.quotes.isNotEmpty) ...[
                        Text(
                          'Quotes (${results.quotes.length})',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),
                        for (final q in results.quotes.take(25)) ...[
                          Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(14),
                              title: Text(
                                '“${q.displayText(lang)}”',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                '${content.getCharacterById(q.characterId)?.name ?? 'Original Quote'} • ${q.category}',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.push('/quote/${q.id}'),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
