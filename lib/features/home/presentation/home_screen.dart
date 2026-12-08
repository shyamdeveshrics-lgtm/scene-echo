import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/services/share_service.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../core/widgets/cinematic_artwork.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/quote_type_badge.dart';
import '../../../core/widgets/scene_echo_logo.dart';
import '../../../data/models/character_model.dart';
import '../../../data/models/movie_model.dart';
import '../../../data/models/quote_model.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final content = ref.watch(contentRepositoryProvider);
    final isOnline = ref.watch(isOnlineProvider).value ?? true;
    final theme = Theme.of(context);
    final profile = session.profile;
    final lang = session.languagePreference;
    final isTamil = lang == AppLanguage.tamil;
    final now = DateTime.now();

    final dailyQuote = content.getOfficialDailyQuote(now);
    final dailyMovie = content.getMovieById(dailyQuote?.movieId);
    final dailyChar = content.getCharacterById(dailyQuote?.characterId);

    final movieOfDay = content.getMovieOfTheDay(now);
    final movieOfDayChars = movieOfDay != null
        ? content.charactersForMovie(movieOfDay.id)
        : <CharacterModel>[];

    final spotlightChar = content.getCharacterSpotlight(now);
    final spotlightMovie = content.getMovieById(spotlightChar?.movieId);
    final spotlightQuotes = spotlightChar != null
        ? content.quotesForCharacter(spotlightChar.id)
        : <QuoteModel>[];

    final streak = SceneDateUtils.calculateDailyStreak(
      profile?.streakDates ?? const [],
      referenceDate: now,
    );

    final recentQuotes = (profile?.recentlyViewedQuoteIds ?? const [])
        .map(content.getQuoteById)
        .whereType<QuoteModel>()
        .toList();
    final recentMovies = (profile?.recentlyViewedMovieIds ?? const [])
        .map(content.getMovieById)
        .whereType<MovieModel>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            const SceneEchoLogo(size: 32),
            const SizedBox(width: 10),
            Text(AppConstants.appName, style: theme.textTheme.titleLarge),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Search SceneEcho',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            tooltip: '365-Day Calendar',
            icon: const Icon(Icons.calendar_month_rounded),
            onPressed: () => context.push('/calendar'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              sliver: SliverList.list(
                children: [
                  if (!isOnline) ...[
                    OfflineBanner(tamil: isTamil),
                    const SizedBox(height: 14),
                  ],

                  // A. Personalized Greeting
                  Text(
                    SceneDateUtils.personalizedGreeting(
                      now,
                      profile?.preferredName ?? 'Friend',
                      tamil: isTamil,
                    ),
                    style: theme.textTheme.displayMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isTamil
                        ? 'சீன்எக்கோவிற்கு நல்வரவு. ${AppConstants.taglineTamil}'
                        : 'Welcome to ${AppConstants.appName}. ${AppConstants.tagline}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),

                  // B. Quote of the Day
                  if (dailyQuote != null)
                    _QuoteOfTheDayCard(
                      quote: dailyQuote,
                      character: dailyChar,
                      movie: dailyMovie,
                      language: lang,
                      isFavorite: session.isFavorite(dailyQuote.id),
                      onFavorite: () => ref
                          .read(appSessionProvider.notifier)
                          .toggleFavorite(dailyQuote),
                      onOpenDetails: () {
                        ref
                            .read(appSessionProvider.notifier)
                            .recordQuoteViewed(dailyQuote);
                        context.push('/quote/${dailyQuote.id}');
                      },
                      onShare: () => context.push('/share/${dailyQuote.id}'),
                      onDiscoverRandom: () {
                        final random = content.getRandomDiscoveryQuote(
                          excludeQuoteId: dailyQuote.id,
                        );
                        if (random != null) {
                          context.push('/quote/${random.id}');
                        }
                      },
                    ),

                  const SizedBox(height: 24),

                  // C. Movie of the Day
                  if (movieOfDay != null) ...[
                    _SectionHeader(
                      title: isTamil ? 'இன்றைய திரைப்படம்' : 'Movie of the Day',
                      actionLabel: 'Explore',
                      onAction: () => context.push('/movie/${movieOfDay.id}'),
                    ),
                    const SizedBox(height: 12),
                    _MovieOfTheDayCard(
                      movie: movieOfDay,
                      featuredCharacter: movieOfDayChars.isNotEmpty
                          ? movieOfDayChars.first
                          : null,
                      onExplore: () => context.push('/movie/${movieOfDay.id}'),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // D. Explore Collections
                  _SectionHeader(
                    title: isTamil ? 'தொகுப்புகள்' : 'Explore Collections',
                    actionLabel: 'See All',
                    onAction: () => context.go('/explore'),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 124,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: CollectionType.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        final col = CollectionType.values[idx];
                        final count = content.moviesByCollection(col.id).length;
                        final grad = AppColors.collectionGradients[col.id] ??
                            const [AppColors.deepTeal, AppColors.tealLight];
                        return Semantics(
                          button: true,
                          label: '${col.displayName} collection, $count titles',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () =>
                                context.go('/explore?collection=${col.id}'),
                            child: Container(
                              width: 164,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: grad,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Icon(
                                    Icons.movie_creation_outlined,
                                    color: AppColors.darkGold,
                                    size: 24,
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isTamil
                                            ? col.tamilName
                                            : col.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$count titles',
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.82,
                                          ),
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // E. Character Spotlight
                  if (spotlightChar != null) ...[
                    _SectionHeader(
                      title: isTamil
                          ? 'இன்றைய கதாபாத்திரம்'
                          : 'Character Spotlight',
                      actionLabel: 'Characters',
                      onAction: () => context.push('/characters'),
                    ),
                    const SizedBox(height: 12),
                    _CharacterSpotlightCard(
                      character: spotlightChar,
                      movie: spotlightMovie,
                      associatedQuote: spotlightQuotes.isNotEmpty
                          ? spotlightQuotes.first
                          : null,
                      language: lang,
                      onTap: () =>
                          context.push('/character/${spotlightChar.id}'),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // F. Recently Viewed
                  if (recentQuotes.isNotEmpty || recentMovies.isNotEmpty) ...[
                    _SectionHeader(
                      title: isTamil ? 'சமீபத்தில் பார்த்தவை' : 'Recently Viewed',
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 132,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final q in recentQuotes) ...[
                            _RecentQuoteChip(
                              quote: q,
                              character: content.getCharacterById(
                                q.characterId,
                              ),
                              language: lang,
                              onTap: () => context.push('/quote/${q.id}'),
                            ),
                            const SizedBox(width: 12),
                          ],
                          for (final m in recentMovies) ...[
                            InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => context.push('/movie/${m.id}'),
                              child: MoviePosterArt(
                                title: m.title,
                                collectionId: m.collection,
                                releaseYear: m.releaseYear,
                                posterReference: m.posterReference,
                                width: 96,
                                height: 132,
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // G. Daily Progress
                  _SectionHeader(
                    title: isTamil ? 'தினசரி முன்னேற்றம்' : 'Daily Progress',
                    actionLabel: '365-Day Calendar',
                    onAction: () => context.push('/calendar'),
                  ),
                  const SizedBox(height: 12),
                  _DailyProgressCard(
                    streak: streak,
                    quotesViewed: profile?.viewedQuoteIds.length ?? 0,
                    favoritesCount: session.favorites.length,
                    onOpenCalendar: () => context.push('/calendar'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(title, style: theme.textTheme.headlineMedium),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class _QuoteOfTheDayCard extends StatelessWidget {
  const _QuoteOfTheDayCard({
    required this.quote,
    this.character,
    this.movie,
    required this.language,
    required this.isFavorite,
    required this.onFavorite,
    required this.onOpenDetails,
    required this.onShare,
    required this.onDiscoverRandom,
  });

  final QuoteModel quote;
  final CharacterModel? character;
  final MovieModel? movie;
  final AppLanguage language;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onOpenDetails;
  final VoidCallback onShare;
  final VoidCallback onDiscoverRandom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTamil = language == AppLanguage.tamil;
    final isBilingual = language == AppLanguage.bilingual;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isTamil ? 'இன்றைய மேற்கோள்' : 'QUOTE OF THE DAY',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: QuoteTypeBadge(
                    quoteType: quote.quoteType,
                    tamil: isTamil,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CharacterAvatarArt(
                  characterName: character?.name ?? AppConstants.appName,
                  movieTitle: movie?.title ?? AppConstants.appName,
                  imageReference:
                      character?.imageReference ?? quote.imageReference,
                  collectionId: movie?.collection ?? 'animated_movies',
                  size: 86,
                  borderRadius: 24,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        character?.name ?? 'Original Quote',
                        style: theme.textTheme.titleLarge,
                      ),
                      if (movie != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          movie!.title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Chip(
                        label: Text(quote.category),
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(
                '“${quote.displayText(language)}”',
                key: ValueKey('${quote.id}_${language.code}'),
                style: AppTypography.quoteStyle(
                  context,
                  fontSize: 24,
                  isTamil: isTamil,
                ),
              ),
            ),
            if (isBilingual &&
                quote.textTa != null &&
                quote.textTa!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                quote.textTa!,
                style: AppTypography.quoteStyle(
                  context,
                  fontSize: 17,
                  isTamil: true,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quote.displayExplanation(language),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: AppColors.mutedGold,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Life Lesson: ${quote.displayLifeLesson(language)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _FavoriteHeartButton(
                  isFavorite: isFavorite,
                  onPressed: onFavorite,
                ),
                IconButton.outlined(
                  tooltip: 'Copy quote',
                  onPressed: () => ShareService.copyToClipboard(
                    context,
                    text: ShareService.formatShareText(
                      quote: quote,
                      character: character,
                      movie: movie,
                      language: language,
                    ),
                  ),
                  icon: const Icon(Icons.copy_rounded, size: 20),
                ),
                IconButton.outlined(
                  tooltip: 'Share quote',
                  onPressed: onShare,
                  icon: const Icon(Icons.ios_share_rounded, size: 20),
                ),
                ElevatedButton.icon(
                  onPressed: onOpenDetails,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('View Details'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onDiscoverRandom,
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                label: const Text('Discover Random Quote'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteHeartButton extends StatelessWidget {
  const _FavoriteHeartButton({
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      tooltip: isFavorite ? 'Remove from favorites' : 'Save to favorites',
      onPressed: onPressed,
      icon: AnimatedScale(
        scale: isFavorite ? 1.15 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFavorite ? AppColors.favoriteRose : null,
        ),
      ),
    );
  }
}

class _MovieOfTheDayCard extends StatelessWidget {
  const _MovieOfTheDayCard({
    required this.movie,
    this.featuredCharacter,
    required this.onExplore,
  });

  final MovieModel movie;
  final CharacterModel? featuredCharacter;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MoviePosterArt(
              title: movie.title,
              collectionId: movie.collection,
              releaseYear: movie.releaseYear,
              posterReference: movie.posterReference,
              width: 104,
              height: 148,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    CollectionType.fromId(movie.collection).displayName,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.mutedGold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(movie.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    movie.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (featuredCharacter != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Featured: ${featuredCharacter!.name}',
                      style: theme.textTheme.labelLarge?.copyWith(fontSize: 13),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: onExplore,
                    child: const Text('Explore Movie'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterSpotlightCard extends StatelessWidget {
  const _CharacterSpotlightCard({
    required this.character,
    this.movie,
    this.associatedQuote,
    required this.language,
    required this.onTap,
  });

  final CharacterModel character;
  final MovieModel? movie;
  final QuoteModel? associatedQuote;
  final AppLanguage language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CharacterAvatarArt(
                    characterName: character.name,
                    movieTitle: movie?.title ?? '',
                    imageReference: character.imageReference,
                    collectionId: movie?.collection ?? 'animated_movies',
                    size: 64,
                    borderRadius: 18,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(character.name, style: theme.textTheme.titleLarge),
                        if (movie != null)
                          Text(
                            movie!.title,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 12),
              Text(character.description, style: theme.textTheme.bodyMedium),
              if (associatedQuote != null) ...[
                const SizedBox(height: 10),
                Text(
                  '“${associatedQuote!.displayText(language)}”',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontStyle: FontStyle.italic,
                    fontSize: 14.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentQuoteChip extends StatelessWidget {
  const _RecentQuoteChip({
    required this.quote,
    this.character,
    required this.language,
    required this.onTap,
  });

  final QuoteModel quote;
  final CharacterModel? character;
  final AppLanguage language;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 220,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '“${quote.displayText(language)}”',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  character?.name ?? 'Original Quote',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyProgressCard extends StatelessWidget {
  const _DailyProgressCard({
    required this.streak,
    required this.quotesViewed,
    required this.favoritesCount,
    required this.onOpenCalendar,
  });

  final int streak;
  final int quotesViewed;
  final int favoritesCount;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    icon: Icons.local_fire_department_rounded,
                    value: '$streak',
                    label: 'Day Streak',
                    color: AppColors.mutedGold,
                  ),
                ),
                Expanded(
                  child: _StatTile(
                    icon: Icons.auto_stories_rounded,
                    value: '$quotesViewed',
                    label: 'Quotes Viewed',
                    color: theme.colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: _StatTile(
                    icon: Icons.favorite_rounded,
                    value: '$favoritesCount',
                    label: 'Saved',
                    color: AppColors.favoriteRose,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onOpenCalendar,
                icon: const Icon(Icons.calendar_today_rounded, size: 18),
                label: const Text('Open 365-Day Inspiration Calendar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 6),
        Text(value, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}
