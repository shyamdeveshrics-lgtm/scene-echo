import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/services/share_service.dart';
import '../../../core/widgets/cinematic_artwork.dart';
import '../../../core/widgets/empty_error_states.dart';
import '../../../core/widgets/quote_type_badge.dart';

class QuoteDetailsScreen extends ConsumerStatefulWidget {
  const QuoteDetailsScreen({super.key, required this.quoteId});

  final String quoteId;

  @override
  ConsumerState<QuoteDetailsScreen> createState() => _QuoteDetailsScreenState();
}

class _QuoteDetailsScreenState extends ConsumerState<QuoteDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final quote = ref.read(contentRepositoryProvider).getQuoteById(widget.quoteId);
      if (quote != null) {
        ref.read(appSessionProvider.notifier).recordQuoteViewed(quote);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final session = ref.watch(appSessionProvider);
    final lang = session.languagePreference;
    final isTamil = lang == AppLanguage.tamil;
    final isBilingual = lang == AppLanguage.bilingual;

    final quote = content.getQuoteById(widget.quoteId);
    if (quote == null) {
      return const Scaffold(
        body: SceneErrorState(message: 'Quote could not be found.'),
      );
    }

    final character = content.getCharacterById(quote.characterId);
    final movie = content.getMovieById(quote.movieId);
    final related = content.relatedQuotes(quote);
    final isFav = session.isFavorite(quote.id);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quote Details'),
        actions: [
          IconButton(
            tooltip: isFav ? 'Remove favorite' : 'Save favorite',
            onPressed: () =>
                ref.read(appSessionProvider.notifier).toggleFavorite(quote),
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColors.favoriteRose : null,
            ),
          ),
          IconButton(
            tooltip: 'Share as image',
            onPressed: () => context.push('/share/${quote.id}'),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: CharacterAvatarArt(
              characterName: character?.name ?? AppConstants.appName,
              movieTitle: movie?.title ?? AppConstants.appName,
              imageReference: character?.imageReference ?? quote.imageReference,
              collectionId: movie?.collection ?? 'animated_movies',
              size: 132,
              borderRadius: 34,
            ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                QuoteTypeBadge(quoteType: quote.quoteType, tamil: isTamil),
                Chip(label: Text(quote.category)),
                Chip(label: Text(quote.language)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '“${quote.displayText(lang)}”',
                    style: AppTypography.quoteStyle(
                      context,
                      fontSize: 27,
                      isTamil: isTamil,
                    ),
                  ),
                  if (isBilingual &&
                      quote.textTa != null &&
                      quote.textTa!.trim().isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      quote.textTa!,
                      style: AppTypography.quoteStyle(
                        context,
                        fontSize: 18,
                        isTamil: true,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  if (character != null)
                    InkWell(
                      onTap: () => context.push('/character/${character.id}'),
                      child: Text(
                        '— ${character.name}',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    )
                  else
                    Text(
                      '— Original Quote',
                      style: theme.textTheme.titleLarge,
                    ),
                  if (movie != null) ...[
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () => context.push('/movie/${movie.id}'),
                      child: Text(
                        'From ${movie.title}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Meaning & Context', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    quote.displayExplanation(lang),
                    style: theme.textTheme.bodyLarge,
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Icon(
                        Icons.lightbulb_rounded,
                        color: AppColors.mutedGold,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text('Life Lesson', style: theme.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    quote.displayLifeLesson(lang),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: () =>
                    ref.read(appSessionProvider.notifier).toggleFavorite(quote),
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                ),
                label: Text(isFav ? 'Saved' : 'Favorite'),
              ),
              OutlinedButton.icon(
                onPressed: () => ShareService.copyToClipboard(
                  context,
                  text: ShareService.formatShareText(
                    quote: quote,
                    character: character,
                    movie: movie,
                    language: lang,
                  ),
                ),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy'),
              ),
              OutlinedButton.icon(
                onPressed: () => ShareService.shareNative(
                  ShareService.formatShareText(
                    quote: quote,
                    character: character,
                    movie: movie,
                    language: lang,
                  ),
                ),
                icon: const Icon(Icons.share_rounded),
                label: const Text('Share Text'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.push('/share/${quote.id}'),
                icon: const Icon(Icons.image_outlined),
                label: const Text('Share as Image'),
              ),
            ],
          ),
          if (related.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text('Related Reflections', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final rel in related) ...[
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  title: Text(
                    '“${rel.displayText(lang)}”',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${content.getCharacterById(rel.characterId)?.name ?? 'Original Quote'} • ${rel.category}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/quote/${rel.id}'),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}
