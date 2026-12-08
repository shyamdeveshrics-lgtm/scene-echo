import 'package:flutter/material.dart';
import '../../app/constants/app_constants.dart';
import '../../app/theme/app_colors.dart';

/// Displays an accurate attribution badge for quote types so verified excerpts,
/// translations, character-inspired lessons, and original SceneEcho quotes
/// are always transparently distinguished.
class QuoteTypeBadge extends StatelessWidget {
  const QuoteTypeBadge({
    super.key,
    required this.quoteType,
    this.tamil = false,
  });

  final QuoteType quoteType;
  final bool tamil;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final (Color bg, Color fg, IconData icon) = switch (quoteType) {
      QuoteType.actualDialogue => (
        AppColors.deepTeal.withValues(alpha: isDark ? 0.28 : 0.12),
        isDark ? AppColors.darkTeal : AppColors.deepTeal,
        Icons.verified_rounded,
      ),
      QuoteType.translatedDialogue => (
        AppColors.mutedGold.withValues(alpha: isDark ? 0.24 : 0.16),
        isDark ? AppColors.darkGold : const Color(0xFF7D5919),
        Icons.translate_rounded,
      ),
      QuoteType.originalInspired => (
        AppColors.mutedGold.withValues(alpha: isDark ? 0.2 : 0.14),
        isDark ? AppColors.darkGold : const Color(0xFF7C5615),
        Icons.auto_awesome_rounded,
      ),
      QuoteType.originalQuote => (
        theme.colorScheme.secondaryContainer,
        theme.colorScheme.onSecondaryContainer,
        Icons.edit_note_rounded,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            tamil ? quoteType.tamilLabel : quoteType.displayName,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
