import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/cinematic_artwork.dart';
import '../../../core/widgets/quote_type_badge.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, this.initialCollection});

  final String? initialCollection;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  String? _selectedCollection;
  String _selectedTab = 'movies'; // movies, series, quotes
  String? _selectedCategory;
  int _visibleLimit = 24;

  @override
  void initState() {
    super.initState();
    _selectedCollection = widget.initialCollection;
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCollection != oldWidget.initialCollection &&
        widget.initialCollection != null) {
      setState(() {
        _selectedCollection = widget.initialCollection;
        _visibleLimit = 24;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final session = ref.watch(appSessionProvider);
    final theme = Theme.of(context);
    final lang = session.languagePreference;

    final filteredMovies = content.allMovies.where((m) {
      if (_selectedCollection != null &&
          !m.belongsToCollection(_selectedCollection!)) {
        return false;
      }
      if (_selectedTab == 'series' && !m.isSeries) return false;
      if (_selectedTab == 'movies' && m.isSeries) return false;
      return true;
    }).toList();

    final filteredQuotes = content.allQuotes.where((q) {
      if (_selectedCollection != null) {
        final movie = content.getMovieById(q.movieId);
        if (movie == null || !movie.belongsToCollection(_selectedCollection!)) {
          return false;
        }
      }
      if (_selectedCategory != null && q.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            tooltip: 'Search all content',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.push('/search'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            sliver: SliverList.list(
              children: [
                // Character Explorer Banner
                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => context.push('/characters'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.groups_rounded,
                              color: theme.colorScheme.onPrimaryContainer,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Character Explorer',
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Browse ${content.allCharacters.length} characters & their life lessons',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Text('Collections', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 12),

                SizedBox(
                  height: 118,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _CollectionCard(
                        title: 'All Titles',
                        subtitle: '${content.allMovies.length} total',
                        selected: _selectedCollection == null,
                        gradient: const [
                          AppColors.deepCharcoal,
                          Color(0xFF3A414A),
                        ],
                        onTap: () => setState(() {
                          _selectedCollection = null;
                          _visibleLimit = 24;
                        }),
                      ),
                      const SizedBox(width: 10),
                      for (final col in CollectionType.values) ...[
                        _CollectionCard(
                          title: col.displayName,
                          subtitle:
                              '${content.moviesByCollection(col.id).length} titles',
                          selected: _selectedCollection == col.id,
                          gradient: AppColors.collectionGradients[col.id] ??
                              const [AppColors.deepTeal, AppColors.tealLight],
                          onTap: () => setState(() {
                            _selectedCollection = col.id;
                            _visibleLimit = 24;
                          }),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'movies', label: Text('Movies')),
                    ButtonSegment(value: 'series', label: Text('Series')),
                    ButtonSegment(value: 'quotes', label: Text('Quotes')),
                  ],
                  selected: {_selectedTab},
                  onSelectionChanged: (val) => setState(() {
                    _selectedTab = val.first;
                    _visibleLimit = 24;
                  }),
                ),

                if (_selectedTab == 'quotes') ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ChoiceChip(
                          label: const Text('All Themes'),
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                        const SizedBox(width: 8),
                        for (final cat in QuoteCategories.all) ...[
                          ChoiceChip(
                            label: Text(cat),
                            selected: _selectedCategory == cat,
                            onSelected: (_) => setState(() {
                              _selectedCategory =
                                  _selectedCategory == cat ? null : cat;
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

          if (_selectedTab != 'quotes')
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 185,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.68,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final movie = filteredMovies[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => context.push('/movie/${movie.id}'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: MoviePosterArt(
                              title: movie.title,
                              collectionId: movie.collection,
                              releaseYear: movie.releaseYear,
                              posterReference: movie.posterReference,
                              width: double.infinity,
                              height: double.infinity,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            movie.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${movie.releaseYear ?? ''} • ${movie.language}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall,
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: filteredMovies.length > _visibleLimit
                      ? _visibleLimit
                      : filteredMovies.length,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: filteredQuotes.length > _visibleLimit
                    ? _visibleLimit
                    : filteredQuotes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final quote = filteredQuotes[index];
                  final char = content.getCharacterById(quote.characterId);
                  final movie = content.getMovieById(quote.movieId);
                  return Card(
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
                                Text(
                                  quote.category,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.mutedGold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '“${quote.displayText(lang)}”',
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

          // Pagination Load More button
          if ((_selectedTab != 'quotes' &&
                  filteredMovies.length > _visibleLimit) ||
              (_selectedTab == 'quotes' &&
                  filteredQuotes.length > _visibleLimit))
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: OutlinedButton(
                  onPressed: () => setState(() => _visibleLimit += 24),
                  child: const Text('Load More'),
                ),
              ),
            )
          else
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.gradient,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final List<Color> gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 152,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
          border: selected
              ? Border.all(color: AppColors.darkGold, width: 2.5)
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
