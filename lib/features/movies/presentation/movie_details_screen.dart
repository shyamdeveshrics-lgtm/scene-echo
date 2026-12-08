import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/providers.dart';
import '../../../core/widgets/cinematic_artwork.dart';
import '../../../core/widgets/empty_error_states.dart';
import '../../../core/widgets/quote_type_badge.dart';

class MovieDetailsScreen extends ConsumerWidget {
  const MovieDetailsScreen({super.key, required this.movieId});

  final String movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final session = ref.watch(appSessionProvider);
    final lang = session.languagePreference;
    final movie = content.getMovieById(movieId);

    if (movie == null) {
      return const Scaffold(
        body: SceneErrorState(message: 'Movie or series not found.'),
      );
    }

    final characters = content.charactersForMovie(movie.id);
    final quotes = content.quotesForMovie(movie.id);
    final related = content.relatedMovies(movie);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(movie.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MoviePosterArt(
                title: movie.title,
                collectionId: movie.collection,
                releaseYear: movie.releaseYear,
                posterReference: movie.posterReference,
                width: 126,
                height: 180,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final colId in movie.collections)
                          Chip(
                            label: Text(CollectionType.fromId(colId).displayName),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(movie.title, style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      [
                        if (movie.releaseYear != null) '${movie.releaseYear}',
                        movie.language,
                        movie.isSeries ? 'Series' : 'Film',
                      ].join(' • '),
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(movie.description, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text('Characters', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          if (characters.isEmpty)
            Text(
              'No character profiles added for this title yet.',
              style: theme.textTheme.bodyMedium,
            )
          else
            SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: characters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, idx) {
                  final char = characters[idx];
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => context.push('/character/${char.id}'),
                    child: SizedBox(
                      width: 108,
                      child: Column(
                        children: [
                          CharacterAvatarArt(
                            characterName: char.name,
                            movieTitle: movie.title,
                            imageReference: char.imageReference,
                            collectionId: movie.collection,
                            size: 80,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            char.name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
          Text('Quotes & Life Lessons', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final quote in quotes) ...[
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => context.push('/quote/${quote.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          QuoteTypeBadge(quoteType: quote.quoteType),
                          const Spacer(),
                          Text(quote.category, style: theme.textTheme.labelSmall),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '“${quote.displayText(lang)}”',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        content.getCharacterById(quote.characterId)?.name ??
                            'Original Quote',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (related.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Related Titles', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 170,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: related.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, idx) {
                  final rel = related[idx];
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => context.push('/movie/${rel.id}'),
                    child: MoviePosterArt(
                      title: rel.title,
                      collectionId: rel.collection,
                      releaseYear: rel.releaseYear,
                      posterReference: rel.posterReference,
                      width: 112,
                      height: 160,
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
