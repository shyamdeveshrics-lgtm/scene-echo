import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/empty_error_states.dart';
import '../../../core/widgets/quote_type_badge.dart';
import '../../../data/models/quote_model.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  String _search = '';
  String? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(appSessionProvider);
    final content = ref.watch(contentRepositoryProvider);
    final lang = session.languagePreference;
    final theme = Theme.of(context);

    final favoriteQuotes = session.favorites
        .map((f) => content.getQuoteById(f.quoteId))
        .whereType<QuoteModel>()
        .where((q) {
          if (_categoryFilter != null && q.category != _categoryFilter) {
            return false;
          }
          if (_search.trim().isNotEmpty) {
            final s = _search.trim().toLowerCase();
            final movie = content.getMovieById(q.movieId);
            final char = content.getCharacterById(q.characterId);
            return q.text.toLowerCase().contains(s) ||
                (movie?.title.toLowerCase().contains(s) ?? false) ||
                (char?.name.toLowerCase().contains(s) ?? false);
          }
          return true;
        })
        .toList();

    final availableCategories = session.favorites
        .map((f) => f.category)
        .toSet()
        .toList()
      ..sort();

    return Scaffold(
      appBar: AppBar(
        title: Text('Favorites (${session.favorites.length})'),
      ),
      body: Column(
        children: [
          if (session.favorites.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search saved quotes, movies, characters...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                  if (availableCategories.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _categoryFilter == null,
                            onSelected: (_) =>
                                setState(() => _categoryFilter = null),
                          ),
                          const SizedBox(width: 8),
                          for (final cat in availableCategories) ...[
                            ChoiceChip(
                              label: Text(cat),
                              selected: _categoryFilter == cat,
                              onSelected: (_) => setState(() {
                                _categoryFilter =
                                    _categoryFilter == cat ? null : cat;
                              }),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          Expanded(
            child: favoriteQuotes.isEmpty
                ? SceneEmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: session.favorites.isEmpty
                        ? 'No saved favorites yet'
                        : 'No matching favorites',
                    subtitle: session.favorites.isEmpty
                        ? 'Tap the heart on any quote to keep it here for offline reflection.'
                        : 'Try clearing your search or category filter.',
                    actionLabel: session.favorites.isEmpty
                        ? 'Explore Quotes'
                        : null,
                    onAction: session.favorites.isEmpty
                        ? () => context.go('/explore')
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    itemCount: favoriteQuotes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      final q = favoriteQuotes[idx];
                      final movie = content.getMovieById(q.movieId);
                      final char = content.getCharacterById(q.characterId);
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => context.push('/quote/${q.id}'),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    QuoteTypeBadge(quoteType: q.quoteType),
                                    const Spacer(),
                                    IconButton(
                                      tooltip: 'Remove from favorites',
                                      onPressed: () => ref
                                          .read(appSessionProvider.notifier)
                                          .toggleFavorite(q),
                                      icon: const Icon(
                                        Icons.favorite_rounded,
                                        color: AppColors.favoriteRose,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '“${q.displayText(lang)}”',
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  char != null && movie != null
                                      ? '${char.name} • ${movie.title}'
                                      : 'Original Quote',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
