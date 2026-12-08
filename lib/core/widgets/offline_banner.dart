import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

/// Subtle non-intrusive banner shown when the device is offline.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    this.tamil = false,
  });

  final bool tamil;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      label: 'Offline mode active, showing cached inspiration',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.warning.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.warning.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 17,
              color: AppColors.warning,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                tamil
                    ? 'இணையம் இல்லை — சேமிக்கப்பட்ட மேற்கோள்கள் காட்டப்படுகின்றன.'
                    : 'Offline mode — showing cached quotes & library.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
