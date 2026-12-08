import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/constants/app_constants.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utilities/date_utils.dart';
import '../../../core/widgets/cinematic_artwork.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(appSessionProvider);
    final profile = session.profile;
    final theme = Theme.of(context);
    final streak = SceneDateUtils.calculateDailyStreak(
      profile?.streakDates ?? const [],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
        children: [
          // User Identity Header
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      CharacterAvatarArt(
                        characterName: profile?.preferredName ?? 'SceneEcho',
                        movieTitle: AppConstants.appName,
                        imageReference: profile?.photoUrl,
                        size: 68,
                        borderRadius: 20,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile?.preferredName.isNotEmpty == true
                                  ? profile!.preferredName
                                  : 'SceneEcho Explorer',
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile?.email ?? '',
                              style: theme.textTheme.bodyMedium,
                            ),
                            if (session.isOfflinePreview) ...[
                              const SizedBox(height: 6),
                              Chip(
                                label: const Text('Local Offline Preview'),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit preferred name',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _showEditNameDialog(
                          context,
                          ref,
                          profile?.preferredName ?? '',
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileStat(
                          value: '${session.favorites.length}',
                          label: 'Favorites',
                        ),
                      ),
                      Expanded(
                        child: _ProfileStat(
                          value: '${profile?.viewedQuoteIds.length ?? 0}',
                          label: 'Viewed',
                        ),
                      ),
                      Expanded(
                        child: _ProfileStat(
                          value: '$streak',
                          label: 'Day Streak',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          Text('Preferences', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline_rounded),
                  title: const Text('Preferred Name'),
                  subtitle: Text(profile?.preferredName ?? 'Not set'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showEditNameDialog(
                    context,
                    ref,
                    profile?.preferredName ?? '',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: const Text('Language'),
                  subtitle: Text(session.languagePreference.nativeLabel),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showLanguageDialog(
                    context,
                    ref,
                    session.languagePreference,
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Appearance'),
                  subtitle: Text(session.themePreference.label),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showThemeDialog(
                    context,
                    ref,
                    session.themePreference,
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_outlined),
                  title: const Text('Daily Quote Reminder'),
                  subtitle: Text(
                    session.notificationsEnabled
                        ? 'Scheduled daily at ${session.notificationTime.format(context)}'
                        : 'Reminders paused',
                  ),
                  value: session.notificationsEnabled,
                  onChanged: (enabled) {
                    ref
                        .read(appSessionProvider.notifier)
                        .updateNotificationSettings(
                          enabled: enabled,
                          time: session.notificationTime,
                        );
                  },
                ),
                if (session.notificationsEnabled) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.schedule_rounded),
                    title: const Text('Reminder Time'),
                    subtitle: Text(session.notificationTime.format(context)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: session.notificationTime,
                      );
                      if (picked != null) {
                        await ref
                            .read(appSessionProvider.notifier)
                            .updateNotificationSettings(
                              enabled: true,
                              time: picked,
                            );
                      }
                    },
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 20),
          Text('Archive & Legal', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.calendar_month_rounded),
                  title: const Text('365-Day Inspiration Calendar'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/calendar'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showLegalSheet(
                    context,
                    title: 'Privacy Policy',
                    body:
                        'SceneEcho stores only your preferred name, email (when signed in), language/theme preferences, daily streak dates, and saved favorite quotes. Public movie, character, and quote libraries are read-only. You can delete your account and all associated personal data at any time from this screen.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Terms & Content Attribution'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showLegalSheet(
                    context,
                    title: 'Terms & Content Attribution',
                    body:
                        'SceneEcho clearly distinguishes verified dialogue excerpts, translated quotes, character-inspired life lessons, and original SceneEcho quotes. Movie and character names are referenced strictly for educational and inspirational commentary.',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => ref.read(appSessionProvider.notifier).signOut(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign Out'),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => _confirmDeleteAccount(context, ref),
            icon: const Icon(Icons.delete_forever_outlined),
            label: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditNameDialog(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final controller = TextEditingController(text: currentName);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Preferred Name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Your preferred name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref
                    .read(appSessionProvider.notifier)
                    .updatePreferredName(controller.text);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    AppLanguage current,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Select Language'),
        children: [
          for (final lang in AppLanguage.values)
            ListTile(
              title: Text(lang.nativeLabel),
              trailing: lang == current ? const Icon(Icons.check_rounded) : null,
              onTap: () {
                ref
                    .read(appSessionProvider.notifier)
                    .updateLanguagePreference(lang);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  Future<void> _showThemeDialog(
    BuildContext context,
    WidgetRef ref,
    AppThemePreference current,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Select Theme'),
        children: [
          for (final pref in AppThemePreference.values)
            ListTile(
              title: Text(pref.label),
              trailing: pref == current ? const Icon(Icons.check_rounded) : null,
              onTap: () {
                ref
                    .read(appSessionProvider.notifier)
                    .updateThemePreference(pref);
                Navigator.pop(ctx);
              },
            ),
        ],
      ),
    );
  }

  void _showLegalSheet(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(ctx).textTheme.headlineMedium),
            const SizedBox(height: 12),
            Text(body, style: Theme.of(ctx).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text(
          'This will permanently remove your SceneEcho profile, favorites, and streak history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(appSessionProvider.notifier).deleteAccount();
    }
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.labelSmall),
      ],
    );
  }
}
