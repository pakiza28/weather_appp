import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Temperature Unit'),
                    SegmentedButton<TemperatureUnit>(
                      segments: const [
                        ButtonSegment(value: TemperatureUnit.celsius, label: Text('°C')),
                        ButtonSegment(value: TemperatureUnit.fahrenheit, label: Text('°F')),
                      ],
                      selected: {settingsProvider.unit},
                      onSelectionChanged: (newSelection) {
                        settingsProvider.setUnit(newSelection.first);
                      },
                    ),
                  ],
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Dark Mode'),
                  value: settingsProvider.themeMode == ThemeMode.dark,
                  onChanged: (value) {
                    settingsProvider.toggleTheme();
                  },
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Enable Notifications'),
                  value: settingsProvider.notificationsEnabled,
                  onChanged: (value) {
                    settingsProvider.setNotifications(value);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
