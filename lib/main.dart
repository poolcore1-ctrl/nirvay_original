import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'ui/screens/home_screen.dart';
import 'services/music_provider.dart';
import 'services/player_provider.dart';
import 'services/download_provider.dart';
import 'services/playlist_provider.dart';
import 'services/favorites_provider.dart';
import 'services/database_service.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'ui/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
    androidNotificationChannelName: 'Audio playback',
    androidNotificationOngoing: true,
  );
  
  await DatabaseService.init();

  final downloadProvider = DownloadProvider();
  await downloadProvider.init();

  final playlistProvider = PlaylistProvider();
  await playlistProvider.loadPlaylists();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MusicProvider()),
        ChangeNotifierProvider(create: (_) => PlayerProvider()),
        ChangeNotifierProvider.value(value: downloadProvider),
        ChangeNotifierProvider.value(value: playlistProvider),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()..loadFavorites()),
      ],
      child: const NirvayApp(),
    ),
  );
}

class NirvayApp extends StatelessWidget {
  const NirvayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nirvay',
      theme: SpotifyTheme.theme,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
