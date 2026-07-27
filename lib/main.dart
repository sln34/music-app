import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'providers/discover_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_shell.dart';
import 'services/database_service.dart';
import 'services/lastfm_service.dart';
import 'services/settings_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MoodMusicApp());
}

class MoodMusicApp extends StatelessWidget {
  const MoodMusicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DiscoverProvider(LastFmService())),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(DatabaseService.instance)),
        ChangeNotifierProvider(create: (_) => SettingsProvider(SettingsService())),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'Moodify',
            themeMode: settings.themeMode,
            theme: ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: Brightness.light, useMaterial3: true),
            darkTheme: ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: Brightness.dark, useMaterial3: true),
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
