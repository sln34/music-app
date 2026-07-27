import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/discover_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: settings.darkMode,
            onChanged: settings.setDarkMode,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.tune),
            title: const Text('Results per search'),
            subtitle: Slider(
              value: settings.resultLimit.toDouble(),
              min: 10,
              max: 50,
              divisions: 8,
              label: '${settings.resultLimit}',
              onChanged: (value) {
                settings.setResultLimit(value.round());
                context.read<DiscoverProvider>().setResultLimit(value.round());
              },
            ),
            trailing: Text('${settings.resultLimit}'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
            title: const Text('Clear all favorites'),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Clear all favorites?'),
                      content: const Text('This removes every saved track. This can\'t be undone.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
                      ],
                    ),
                  ) ??
                  false;
              if (confirmed && context.mounted) {
                await context.read<FavoritesProvider>().clearAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Favorites cleared')),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
