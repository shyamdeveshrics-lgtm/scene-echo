import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/services/share_service.dart';
import '../../../core/widgets/cinematic_artwork.dart';
import '../../../core/widgets/empty_error_states.dart';
import '../../../core/widgets/scene_echo_logo.dart';

enum ShareCardTemplate { warmEditorial, deepTealCinema, obsidianGold }

enum ShareCardFormat {
  squarePost('Instagram Post (1:1)', 1.0),
  storyStatus('Story / WhatsApp Status (9:16)', 9 / 16);

  const ShareCardFormat(this.label, this.aspectRatio);
  final String label;
  final double aspectRatio;
}

class ShareCardScreen extends ConsumerStatefulWidget {
  const ShareCardScreen({super.key, required this.quoteId});

  final String quoteId;

  @override
  ConsumerState<ShareCardScreen> createState() => _ShareCardScreenState();
}

class _ShareCardScreenState extends ConsumerState<ShareCardScreen> {
  final _repaintKey = GlobalKey();
  ShareCardTemplate _template = ShareCardTemplate.deepTealCinema;
  ShareCardFormat _format = ShareCardFormat.squarePost;
  bool _exporting = false;

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentRepositoryProvider);
    final session = ref.watch(appSessionProvider);
    final lang = session.languagePreference;

    final quote = content.getQuoteById(widget.quoteId);
    if (quote == null) {
      return const Scaffold(
        body: SceneErrorState(message: 'Quote not found.'),
      );
    }

    final character = content.getCharacterById(quote.characterId);
    final movie = content.getMovieById(quote.movieId);
    final shareText = ShareService.formatShareText(
      quote: quote,
      character: character,
      movie: movie,
      language: lang,
    );

    final (List<Color> bgColors, Color textColor, Color accentColor) =
        switch (_template) {
          ShareCardTemplate.warmEditorial => (
            [AppColors.warmCream, AppColors.softBeige],
            AppColors.deepCharcoal,
            AppColors.deepTeal,
          ),
          ShareCardTemplate.deepTealCinema => (
            [const Color(0xFF0D3B3B), const Color(0xFF16242B)],
            AppColors.softWhite,
            AppColors.darkGold,
          ),
          ShareCardTemplate.obsidianGold => (
            [const Color(0xFF121316), const Color(0xFF221E18)],
            AppColors.softWhite,
            AppColors.darkGold,
          ),
        };

    return Scaffold(
      appBar: AppBar(title: const Text('Share Quote Studio')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: RepaintBoundary(
                key: _repaintKey,
                child: AspectRatio(
                  aspectRatio: _format.aspectRatio,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: bgColors,
                      ),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                SceneEchoLogo(
                                  size: 28,
                                  monochromeColor: accentColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  AppConstants.appName,
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              quote.category.toUpperCase(),
                              style: TextStyle(
                                color: accentColor,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '“${quote.displayText(lang)}”',
                              style: AppTypography.quoteStyle(
                                context,
                                fontSize: _format == ShareCardFormat.squarePost
                                    ? 22
                                    : 25,
                                color: textColor,
                                isTamil: lang == AppLanguage.tamil,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                CharacterAvatarArt(
                                  characterName:
                                      character?.name ?? AppConstants.appName,
                                  movieTitle:
                                      movie?.title ?? AppConstants.appName,
                                  collectionId:
                                      movie?.collection ?? 'animated_movies',
                                  size: 44,
                                  borderRadius: 14,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        character?.name ?? 'Original Quote',
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (movie != null)
                                        Text(
                                          movie.title,
                                          style: TextStyle(
                                            color: accentColor,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Text(
                          AppConstants.tagline,
                          style: TextStyle(
                            color: textColor.withValues(alpha: 0.7),
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text('Template Style', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Deep Teal'),
                selected: _template == ShareCardTemplate.deepTealCinema,
                onSelected: (_) => setState(
                  () => _template = ShareCardTemplate.deepTealCinema,
                ),
              ),
              ChoiceChip(
                label: const Text('Warm Cream'),
                selected: _template == ShareCardTemplate.warmEditorial,
                onSelected: (_) =>
                    setState(() => _template = ShareCardTemplate.warmEditorial),
              ),
              ChoiceChip(
                label: const Text('Obsidian Gold'),
                selected: _template == ShareCardTemplate.obsidianGold,
                onSelected: (_) =>
                    setState(() => _template = ShareCardTemplate.obsidianGold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Card Format', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final fmt in ShareCardFormat.values)
                ChoiceChip(
                  label: Text(fmt.label),
                  selected: _format == fmt,
                  onSelected: (_) => setState(() => _format = fmt),
                ),
            ],
          ),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: _exporting
                ? null
                : () async {
                    setState(() => _exporting = true);
                    try {
                      await ShareService.shareWidgetAsImage(
                        _repaintKey,
                        shareText: shareText,
                        fileName: 'sceneecho_${quote.id}.png',
                      );
                    } finally {
                      if (mounted) setState(() => _exporting = false);
                    }
                  },
            icon: const Icon(Icons.image_outlined),
            label: Text(
              _exporting ? 'Preparing Image...' : 'Share Quote Image',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: () =>
                    ShareService.copyToClipboard(context, text: shareText),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Text'),
              ),
              OutlinedButton.icon(
                onPressed: () => ShareService.shareViaWhatsApp(shareText),
                icon: const Icon(Icons.chat_rounded),
                label: const Text('WhatsApp'),
              ),
              OutlinedButton.icon(
                onPressed: () => ShareService.shareViaTelegram(shareText),
                icon: const Icon(Icons.send_rounded),
                label: const Text('Telegram'),
              ),
              OutlinedButton.icon(
                onPressed: () => ShareService.shareNative(shareText),
                icon: const Icon(Icons.share_rounded),
                label: const Text('System Share'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
