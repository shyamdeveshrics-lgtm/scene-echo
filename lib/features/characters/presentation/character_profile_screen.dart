import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/cinematic_artwork.dart';
import '../../../core/widgets/empty_error_states.dart';
import '../../../core/widgets/quote_type_badge.dart';

class CharacterProfileScreen extends ConsumerWidget {
  const CharacterProfileScreen({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider);
    final session = ref.watch(appSessionProvider);
    final lang = session.languagePreference;
    final character = content.getCharacterById(characterId);

    if (character == null) {
      return const Scaffold(
        body: SceneErrorState(message: 'Character profile not found.'),
      );
    }

    final movie = content.getMovieById(character.movieId);
    final quotes = content.quotesForCharacter(character.id);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(character.name)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Center(
            child: CharacterAvatarArt(
              characterName: character.name,
              movieTitle: movie?.title ?? '',
              imageReference: character.imageReference,
              collectionId: movie?.collection ?? 'animated_movies',
              size: 136,
              borderRadius: 36,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            character.name,
            textAlign: TextAlign.center,
            style: theme.textTheme.displayMedium,
          ),
          if (movie != null) ...[
            const SizedBox(height: 6),
            Center(
              child: TextButton.icon(
                onPressed: () => context.push('/movie/${movie.id}'),
                icon: const Icon(Icons.movie_outlined, size: 18),
                label: Text(movie.title),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                character.description,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Quotes & Lessons (${quotes.length})',
            style: theme.textTheme.titleLarge,
          ),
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
                          IconButton(
                            onPressed: () => ref
                                .read(appSessionProvider.notifier)
                                .toggleFavorite(quote),
                            icon: Icon(
                              session.isFavorite(quote.id)
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: session.isFavorite(quote.id)
                                  ? AppColors.favoriteRose
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '“${quote.displayText(lang)}”',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Lesson: ${quote.displayLifeLesson(lang)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
