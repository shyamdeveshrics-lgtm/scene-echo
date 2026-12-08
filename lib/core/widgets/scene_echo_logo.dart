import 'package:flutter/material.dart';
import '../../app/constants/app_constants.dart';
import '../../app/theme/app_colors.dart';

/// Custom SceneEcho brand emblem combining a cinematic film frame,
/// speech bubble tail, and concentric echo waves.
class SceneEchoLogo extends StatelessWidget {
  const SceneEchoLogo({
    super.key,
    this.size = 44,
    this.showWordmark = false,
    this.showTagline = false,
    this.monochromeColor,
  });

  final double size;
  final bool showWordmark;
  final bool showTagline;
  final Color? monochromeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final frameColor =
        monochromeColor ?? (isDark ? AppColors.softWhite : AppColors.deepTeal);
    final goldColor =
        monochromeColor ??
        (isDark ? AppColors.darkGold : AppColors.mutedGold);
    final wavePrimary =
        monochromeColor ?? (isDark ? AppColors.darkTeal : AppColors.deepTeal);

    final emblem = Semantics(
      label: 'SceneEcho logo',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _SceneEchoLogoPainter(
            frameColor: frameColor,
            goldColor: goldColor,
            wavePrimary: wavePrimary,
          ),
        ),
      ),
    );

    if (!showWordmark && !showTagline) return emblem;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        emblem,
        if (showWordmark) ...[
          const SizedBox(height: 14),
          Text(
            AppConstants.appName,
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: monochromeColor ?? theme.colorScheme.onSurface,
            ),
          ),
        ],
        if (showTagline) ...[
          const SizedBox(height: 6),
          Text(
            AppConstants.tagline,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontStyle: FontStyle.italic,
              color:
                  monochromeColor?.withValues(alpha: 0.85) ??
                  theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _SceneEchoLogoPainter extends CustomPainter {
  _SceneEchoLogoPainter({
    required this.frameColor,
    required this.goldColor,
    required this.wavePrimary,
  });

  final Color frameColor;
  final Color goldColor;
  final Color wavePrimary;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 128.0;
    final strokeW = 6.0 * s;

    final framePaint = Paint()
      ..color = frameColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Rounded cinematic film frame
    final frameRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(14 * s, 18 * s, 100 * s, 80 * s),
      Radius.circular(18 * s),
    );
    canvas.drawRRect(frameRect, framePaint);

    // Speech bubble tail
    final tailPath = Path()
      ..moveTo(38 * s, 98 * s)
      ..lineTo(30 * s, 114 * s)
      ..lineTo(54 * s, 98 * s);
    canvas.drawPath(tailPath, framePaint);

    // Sprocket perforations
    final sprocketPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.fill;
    for (final y in [33.0, 53.0, 73.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(22 * s, y * s, 5.5 * s, 9 * s),
          Radius.circular(2.5 * s),
        ),
        sprocketPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(100.5 * s, y * s, 5.5 * s, 9 * s),
          Radius.circular(2.5 * s),
        ),
        sprocketPaint,
      );
    }

    // Voice origin dot
    canvas.drawCircle(Offset(48 * s, 58 * s), 6.5 * s, sprocketPaint);

    // Concentric echo arcs
    final arc1Paint = Paint()
      ..color = wavePrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5 * s
      ..strokeCap = StrokeCap.round;

    final arc2Paint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5 * s
      ..strokeCap = StrokeCap.round;

    final arc3Paint = Paint()
      ..color = wavePrimary.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5 * s
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: Offset(48 * s, 58 * s), radius: 18 * s),
      -0.85,
      1.7,
      false,
      arc1Paint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(48 * s, 58 * s), radius: 30 * s),
      -0.95,
      1.9,
      false,
      arc2Paint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset(48 * s, 58 * s), radius: 41 * s),
      -0.95,
      1.9,
      false,
      arc3Paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SceneEchoLogoPainter oldDelegate) {
    return oldDelegate.frameColor != frameColor ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.wavePrimary != wavePrimary;
  }
}
