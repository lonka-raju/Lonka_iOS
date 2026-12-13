import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:open_air/src/screens/shell_page.dart';
import 'package:open_air/src/services/archive_catalog.dart';
import 'package:open_air/src/state/library_controller.dart';
import 'package:open_air/src/state/player_controller.dart';
import 'package:open_air/src/storage/audio_cache_factory.dart';
import 'package:open_air/src/storage/library_repository.dart';
import 'package:open_air/src/theme/air_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (!kIsWeb) {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.openair.open_air.audio',
        androidNotificationChannelName: 'Open Air',
        androidNotificationOngoing: true,
      );
    }

    final prefs = await SharedPreferences.getInstance();
    final cache = createAudioCache();
    await cache.init();
    final library = LibraryController(LibraryRepository(prefs, cache));
    await library.load();
    final player = PlayerController(AudioPlayer());
    await player.init();

    runApp(OpenAirApp(library: library, player: player));
  } catch (error, stackTrace) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Text('$error\n\n$stackTrace'),
            ),
          ),
        ),
      ),
    );
  }
}

class OpenAirApp extends StatelessWidget {
  const OpenAirApp({
    super.key,
    required this.library,
    required this.player,
  });

  final LibraryController library;
  final PlayerController player;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ArchiveCatalog>(
          create: (_) => ArchiveCatalog(),
          dispose: (_, catalog) => catalog.close(),
        ),
        ChangeNotifierProvider<LibraryController>.value(value: library),
        ChangeNotifierProvider<PlayerController>.value(value: player),
      ],
      child: MaterialApp(
        title: 'Open Air',
        debugShowCheckedModeBanner: false,
        theme: airTheme(),
        home: const ShellPage(),
      ),
    );
  }
}
