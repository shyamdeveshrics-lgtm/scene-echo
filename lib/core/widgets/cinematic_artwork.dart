import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../app/constants/app_constants.dart';
import '../../app/theme/app_colors.dart';

/// Resolves either a network image URL (`http://`/`https://`) or a bundled
/// local asset (`assets/...`, supporting `.svg` and raster formats), falling
/// back to [fallback] if unset or on load failure.
Widget _buildArtworkMedia({
  required String? reference,
  required Widget fallback,
}) {
  final ref = reference?.trim();
  if (ref == null || ref.isEmpty) {
    return fallback;
  }

  if (ref.startsWith('https://') || ref.startsWith('http://')) {
    return CachedNetworkImage(
      imageUrl: ref,
      fit: BoxFit.cover,
      placeholder: (context, url) => fallback,
      errorWidget: (context, url, error) => fallback,
    );
  }

  if (ref.startsWith('assets/')) {
    if (ref.toLowerCase().endsWith('.svg')) {
      return SvgPicture.asset(
        ref,
        fit: BoxFit.cover,
        placeholderBuilder: (_) => fallback,
      );
    }
    return Image.asset(
      ref,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }

  return fallback;
}

/// Displays permitted/licensed character artwork when an HTTPS URL is configured,
/// or a bespoke, copyright-safe cinematic portrait emblem & monogram fallback.
class CharacterAvatarArt extends StatelessWidget {
  const CharacterAvatarArt({
    super.key,
    required this.characterName,
    required this.movieTitle,
    this.imageReference,
    this.collectionId = 'animated_movies',
    this.size = 84,
    this.borderRadius = 24,
    this.accentColor,
  });

  final String characterName;
  final String movieTitle;
  final String? imageReference;
  final String collectionId;
  final double size;
  final double borderRadius;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final palette = _paletteFor(characterName, collectionId, accentColor);

    return Semantics(
      label: '$characterName portrait from $movieTitle',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [palette.$1, palette.$2],
          ),
          boxShadow: [
            BoxShadow(
              color: palette.$1.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: AppColors.mutedGold.withValues(alpha: 0.45),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _buildArtworkMedia(
          reference: imageReference,
          fallback: _IllustratedPortraitFallback(
            name: characterName,
            collectionId: collectionId,
            size: size,
          ),
        ),
      ),
    );
  }

  static (Color, Color) _paletteFor(
    String seed,
    String collectionId,
    Color? accent,
  ) {
    if (accent != null) {
      return (accent, accent.withValues(alpha: 0.72));
    }
    final base = AppColors.collectionGradients[collectionId] ??
        const [AppColors.deepTeal, AppColors.tealLight];
    final hash = seed.codeUnits.fold<int>(0, (a, b) => a + b);
    final shift = (hash % 3) * 0.08;
    return (
      Color.lerp(base[0], AppColors.deepCharcoal, shift) ?? base[0],
      Color.lerp(base[1], AppColors.mutedGold, shift) ?? base[1],
    );
  }
}

class _IllustratedPortraitFallback extends StatelessWidget {
  const _IllustratedPortraitFallback({
    required this.name,
    required this.collectionId,
    required this.size,
  });

  final String name;
  final String collectionId;
  final double size;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'SE';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  IconData get _motifIcon {
    switch (collectionId) {
      case 'animated_movies':
        return Icons.auto_awesome;
      case 'tamil_cinema':
        return Icons.movie_filter_rounded;
      case 'hollywood':
        return Icons.theaters_rounded;
      case 'cartoons':
        return Icons.brush_rounded;
      case 'anime':
        return Icons.bolt_rounded;
      default:
        return Icons.format_quote_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Subtle radial spotlight
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(-0.35, -0.4),
              radius: 1.1,
              colors: [
                Colors.white.withValues(alpha: 0.22),
                Colors.transparent,
              ],
            ),
          ),
        ),
        // Subtle echo rings
        CustomPaint(
          painter: _PortraitRingsPainter(),
        ),
        // Bottom silhouette arc
        Positioned(
          bottom: -size * 0.16,
          left: size * 0.15,
          right: size * 0.15,
          child: Container(
            height: size * 0.38,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(size * 0.35),
              ),
            ),
          ),
        ),
        // Monogram
        Center(
          child: Text(
            _initials,
            style: TextStyle(
              color: AppColors.softWhite,
              fontSize: size * 0.32,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ),
        // Corner collection badge
        if (size >= 60)
          Positioned(
            right: size * 0.08,
            bottom: size * 0.08,
            child: Container(
              padding: EdgeInsets.all(size * 0.055),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.28),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _motifIcon,
                size: size * 0.16,
                color: AppColors.darkGold,
              ),
            ),
          ),
      ],
    );
  }
}

class _PortraitRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final center = Offset(size.width * 0.5, size.height * 0.45);
    canvas.drawCircle(center, size.width * 0.36, paint);
    canvas.drawCircle(center, size.width * 0.48, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Editorial movie/series poster widget with licensed URL support +
/// original typographic cinematic poster fallback.
class MoviePosterArt extends StatelessWidget {
  const MoviePosterArt({
    super.key,
    required this.title,
    required this.collectionId,
    this.releaseYear,
    this.posterReference,
    this.width = 132,
    this.height = 186,
    this.borderRadius = 18,
  });

  final String title;
  final String collectionId;
  final int? releaseYear;
  final String? posterReference;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final gradient = AppColors.collectionGradients[collectionId] ??
        const [AppColors.deepTeal, AppColors.deepCharcoal];

    final fallback = _EditorialPosterFallback(
      title: title,
      collectionId: collectionId,
      releaseYear: releaseYear,
    );

    final isLocalAsset =
        posterReference != null && posterReference!.trim().startsWith('assets/');

    return Semantics(
      label: '$title poster',
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [gradient[0], Color.lerp(gradient[1], Colors.black, 0.35)!],
          ),
          border: Border.all(
            color: AppColors.mutedGold.withValues(alpha: 0.35),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.16),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildArtworkMedia(
              reference: posterReference,
              fallback: fallback,
            ),
            if (isLocalAsset)
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.78),
                    ],
                    stops: const [0.45, 1.0],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.softWhite,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          height: 1.15,
                        ),
                      ),
                      if (releaseYear != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          '$releaseYear',
                          style: TextStyle(
                            color: AppColors.darkGold.withValues(alpha: 0.92),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EditorialPosterFallback extends StatelessWidget {
  const _EditorialPosterFallback({
    required this.title,
    required this.collectionId,
    this.releaseYear,
  });

  final String title;
  final String collectionId;
  final int? releaseYear;

  @override
  Widget build(BuildContext context) {
    final collection = CollectionType.fromId(collectionId);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Film frame border inset
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                  width: 1,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.32),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        collection.displayName.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.darkGold,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.softWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.18,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    width: 18,
                    height: 2,
                    color: AppColors.darkGold,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    releaseYear != null ? '$releaseYear' : 'SceneEcho',
                    style: TextStyle(
                      color: AppColors.softWhite.withValues(alpha: 0.78),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
