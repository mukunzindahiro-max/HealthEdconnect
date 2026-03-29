import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/settings_provider.dart';

const _blue = Color(0xFF4A6CF7);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: _blue, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Settings',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _blue),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  const _SectionHeader(title: 'Appearance'),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            isDark ? Icons.dark_mode : Icons.light_mode,
                            color: _blue,
                          ),
                          title: const Text('Theme',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                          subtitle: Text(_themeLabel(settings.themeMode)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () =>
                              _showThemePicker(context, notifier, settings),
                        ),
                        Divider(height: 1, color: Colors.grey.shade100),
                        ListTile(
                          leading: const Icon(Icons.text_fields, color: _blue),
                          title: const Text('Font Size',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                          subtitle: Text(_fontLabel(settings.fontScale)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () =>
                              _showFontPicker(context, notifier, settings),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _SectionHeader(title: 'Notifications'),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                    child: SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined,
                          color: _blue),
                      title: const Text('Push Notifications',
                          style: TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: Text(settings.notificationsEnabled
                          ? 'Receive alerts for likes, comments & new posts'
                          : 'Notifications are off'),
                      value: settings.notificationsEnabled,
                      activeTrackColor: _blue,
                      onChanged: (v) => notifier.setNotificationsEnabled(v),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _SectionHeader(title: 'Language'),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.language, color: _blue),
                      title: const Text('Language',
                          style: TextStyle(fontWeight: FontWeight.w500)),
                      subtitle: Text(_languageLabel(settings.language)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          _showLanguagePicker(context, notifier, settings),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      default:
        return 'System default';
    }
  }

  String _fontLabel(double scale) {
    if (scale <= 0.85) return 'Small';
    if (scale >= 1.15) return 'Large';
    return 'Medium (default)';
  }

  String _languageLabel(String code) {
    switch (code) {
      case 'fr':
        return 'Français';
      case 'rw':
        return 'Kinyarwanda';
      default:
        return 'English';
    }
  }

  void _showThemePicker(
      BuildContext context, SettingsNotifier notifier, AppSettings s) {
    final options = {
      ThemeMode.system: ('System default', Icons.settings_suggest),
      ThemeMode.light: ('Light', Icons.light_mode),
      ThemeMode.dark: ('Dark', Icons.dark_mode),
    };
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Choose Theme',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final entry in options.entries)
              ListTile(
                leading: Icon(entry.value.$2, color: _blue),
                title: Text(entry.value.$1),
                trailing: s.themeMode == entry.key
                    ? const Icon(Icons.check_circle, color: _blue)
                    : null,
                onTap: () {
                  notifier.setThemeMode(entry.key);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showFontPicker(
      BuildContext context, SettingsNotifier notifier, AppSettings s) {
    final options = {0.85: 'Small', 1.0: 'Medium', 1.2: 'Large'};
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Font Size',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final entry in options.entries)
              ListTile(
                title: Text(entry.value,
                    style: TextStyle(fontSize: 14 * entry.key)),
                trailing: s.fontScale == entry.key
                    ? const Icon(Icons.check_circle, color: _blue)
                    : null,
                onTap: () {
                  notifier.setFontScale(entry.key);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker(
      BuildContext context, SettingsNotifier notifier, AppSettings s) {
    final options = {'en': 'English', 'fr': 'Français', 'rw': 'Kinyarwanda'};
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Choose Language',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final entry in options.entries)
              ListTile(
                title: Text(entry.value),
                trailing: s.language == entry.key
                    ? const Icon(Icons.check_circle, color: _blue)
                    : null,
                onTap: () {
                  notifier.setLanguage(entry.key);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: _blue,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
