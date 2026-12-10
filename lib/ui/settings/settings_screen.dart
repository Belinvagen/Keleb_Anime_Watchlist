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
            onChanged: notifier.setNotificationsEnabled,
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
