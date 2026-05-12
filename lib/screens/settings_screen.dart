import 'package:flutter/material.dart';
import 'package:calcnest/services/theme_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _buildSectionHeader(context, 'Appearance'),
          _buildThemeOption(context, 'System Default', ThemeMode.system, Icons.brightness_auto),
          _buildThemeOption(context, 'Light Mode', ThemeMode.light, Icons.light_mode),
          _buildThemeOption(context, 'Dark Mode', ThemeMode.dark, Icons.dark_mode),
          const Divider(),
          _buildSectionHeader(context, 'About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('CalcNest'),
            subtitle: Text('Version 1.0.0\nA comprehensive calculator suite.'),
          ),
          const ListTile(
            leading: Icon(Icons.copyright),
            title: Text('Copyright'),
            subtitle: Text('© 2025 CalcNest'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).primaryColor,
        ),
      ),
    );
  }

  Widget _buildThemeOption(BuildContext context, String title, ThemeMode mode, IconData icon) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeService().themeMode,
      builder: (context, currentMode, _) {
        return RadioListTile<ThemeMode>(
          title: Row(
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(title)),
            ],
          ),
          value: mode,
          groupValue: currentMode,
          onChanged: (ThemeMode? value) {
            if (value != null) {
              ThemeService().setTheme(value);
            }
          },
        );
      },
    );
  }
}
