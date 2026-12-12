import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_notifier.dart';

/// Theme choice and the background-update switches. Only draws
/// [SettingsState] and forwards changes to [SettingsNotifier].
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        key: const PageStorageKey('settings-list'),
        children: [
          const _SectionHeader('Appearance'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (selected) =>
                  notifier.setThemeMode(selected.first),
            ),
          ),
          const Divider(),
          const _SectionHeader('Background updates'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Episode notifications'),
            subtitle: const Text(
              'Check the shows you are watching for new episodes',
            ),
            value: state.notificationsEnabled,
            onChanged: (value) async {
              final ok = await notifier.setNotificationsEnabled(value);
              if (!ok && context.mounted) {
                _showMessage(
                  context,
                  'Notifications are blocked. Allow them for Anime Watchlist '
                  'in system settings to get episode updates.',
                );
              }
            },
          ),
          SwitchListTile(
            secondary: const Icon(Icons.wifi),
            title: const Text('Sync on Wi-Fi only'),
            subtitle: const Text('Skip background checks on mobile data'),
            value: state.wifiOnlySync,
            // Only matters while the background check is on.
            onChanged:
                state.notificationsEnabled ? notifier.setWifiOnlySync : null,
          ),
          ListTile(
            leading: const Icon(Icons.sync),
            title: const Text('Check now'),
            subtitle: const Text('Look for new episodes in the background'),
            enabled: state.notificationsEnabled,
            onTap: () async {
              await notifier.checkNow();
              if (context.mounted) {
                _showMessage(context, 'Checking for new episodes…');
              }
            },
          ),
          // Never part of a release build.
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.bug_report_outlined),
              title: const Text('Debug: pretend an episode is missing'),
              subtitle: const Text(
                'Lowers a stored episode count so the next check finds a change',
              ),
              onTap: () async {
                final title = await notifier.debugRewindEpisode();
                if (!context.mounted) return;
                _showMessage(
                  context,
                  title == null
                      ? 'Add a show to Watching first'
                      : 'Lowered the episode count of $title. Tap Check now.',
                );
              },
            ),
          const Divider(),
          const _SectionHeader('About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Anime data'),
            subtitle: Text(
              'From the Jikan API (an unofficial MyAnimeList API). '
              'Your list is stored only on this device.',
            ),
          ),
        ],
      ),
    );
  }
}

void _showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
