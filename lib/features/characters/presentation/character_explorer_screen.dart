import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/providers.dart';
import '../../../core/widgets/cinematic_artwork.dart';
import '../../../core/widgets/empty_error_states.dart';

class CharacterExplorerScreen extends ConsumerStatefulWidget {
  const CharacterExplorerScreen({super.key});

  @override
  ConsumerState<CharacterExplorerScreen> createState() =>
      _CharacterExplorerScreenState();
}

class _CharacterExplorerScreenState
    extends ConsumerState<CharacterExplorerScreen> {
  String _query = '';
  String? _collectionFilter;
  int _limit = 30;

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final theme = Theme.of(context);

    final filtered = content.allCharacters.where((char) {
      final movie = content.getMovieById(char.movieId);
      if (_collectionFilter != null &&
          (movie == null || !movie.belongsToCollection(_collectionFilter!))) {
        return false;
      }
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        final matchName = char.name.toLowerCase().contains(q);
        final matchMovie = movie?.title.toLowerCase().contains(q) ?? false;
        if (!matchName && !matchMovie) return false;
      }
      return true;
    }).toList();

    final shown = filtered.take(_limit).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Character Explorer')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search character or movie...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: (v) => setState(() {
                    _query = v;
                    _limit = 30;
                  }),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _collectionFilter == null,
                        onSelected: (_) =>
                            setState(() => _collectionFilter = null),
                      ),
                      const SizedBox(width: 8),
                      for (final col in CollectionType.values) ...[
                        ChoiceChip(
                          label: Text(col.displayName),
                          selected: _collectionFilter == col.id,
                          onSelected: (_) => setState(() {
                            _collectionFilter =
                                _collectionFilter == col.id ? null : col.id;
                          }),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const SceneEmptyState(
                    icon: Icons.person_search_rounded,
                    title: 'No characters matched',
                    subtitle: 'Try another character name or collection filter.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: shown.length + (filtered.length > _limit ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, idx) {
                      if (idx >= shown.length) {
                        return OutlinedButton(
                          onPressed: () => setState(() => _limit += 30),
                          child: const Text('Load More Characters'),
                        );
                      }
                      final char = shown[idx];
                      final movie = content.getMovieById(char.movieId);
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CharacterAvatarArt(
                            characterName: char.name,
                            movieTitle: movie?.title ?? '',
                            imageReference: char.imageReference,
                            collectionId: movie?.collection ?? 'animated_movies',
                            size: 56,
                            borderRadius: 16,
                          ),
                          title: Text(
                            char.name,
                            style: theme.textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            '${movie?.title ?? ''}\n${char.description}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push('/character/${char.id}'),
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
