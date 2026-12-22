import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/music_provider.dart';
import '../../services/player_provider.dart';
import '../../services/favorites_provider.dart';
import '../../models/music_track.dart';
import '../widgets/track_options_bottom_sheet.dart';
import '../theme.dart';

class AlbumScreen extends StatelessWidget {
  final String albumId;
  final String albumName;
  final String artistName;
  final String? albumArtUrl;

  const AlbumScreen({
    super.key,
    required this.albumId,
    required this.albumName,
    required this.artistName,
    this.albumArtUrl,
  });

  @override
  Widget build(BuildContext context) {
    final musicProvider = Provider.of<MusicProvider>(context, listen: false);

    return Scaffold(
      body: FutureBuilder<List<MusicTrack>>(
        future: musicProvider.getAlbumTracks(albumId, albumName, artistName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          var tracks = snapshot.data ?? [];
          
          // Ensure all tracks have the album art and correct artist name
          tracks = tracks.map((t) {
            var updatedTrack = t;
            
            // Fix Artist if unknown
            if ((updatedTrack.artist == 'Unknown' || updatedTrack.artist.isEmpty) && artistName != 'Unknown') {
              updatedTrack = updatedTrack.copyWith(artist: artistName);
            }

            // Sync Images (Force album art for consistency if track art is missing/low quality)
            if (albumArtUrl != null && albumArtUrl!.isNotEmpty) {
              if (updatedTrack.albumArtUrl == null || 
                  updatedTrack.albumArtUrl!.isEmpty || 
                  updatedTrack.albumArtUrl!.contains('on__music_logo_mono')) {
                
                final thumbs = Map<String, String>.from(updatedTrack.thumbnails ?? {});
                thumbs['large'] = albumArtUrl!;
                thumbs['medium'] = albumArtUrl!;
                thumbs['small'] = albumArtUrl!;
                
                updatedTrack = updatedTrack.copyWith(
                  albumArtUrl: albumArtUrl,
                  thumbnails: thumbs,
                );
              }
            }
            return updatedTrack;
          }).toList();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                centerTitle: false,
                title: Text(
                  albumName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  Consumer<FavoritesProvider>(
                    builder: (context, favorites, _) {
                      final isSaved = favorites.isSaved(albumId);
                      return IconButton(
                        icon: Icon(isSaved ? Icons.favorite : Icons.favorite_border),
                        color: isSaved ? SpotifyColors.green : Colors.white,
                        onPressed: () async {
                          await favorites.toggleSave(
                            MusicTrack(
                              id: albumId,
                              title: albumName,
                              artist: artistName,
                              album: albumName,
                              albumArtUrl: albumArtUrl ?? '',
                              source: MusicSource.youtube,
                            ),
                            'album',
                          );
                        },
                      );
                    },
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'album_$albumId',
                        child: albumArtUrl != null
                            ? Image.network(albumArtUrl!, fit: BoxFit.cover)
                            : Container(color: Colors.grey[900], child: const Icon(Icons.album, size: 100)),
                      ),
                      // Gradient Overlay for visibility
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black87,
                              Colors.transparent,
                              Colors.transparent,
                              Colors.black54,
                            ],
                            stops: [0.0, 0.3, 0.7, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(artistName, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white70)),
                      const SizedBox(height: 8),
                      Text('${tracks.length} songs', style: const TextStyle(color: Colors.white54)),
                    ],
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final track = tracks[index];
                    return ListTile(
                      leading: Text('${index + 1}', style: const TextStyle(color: Colors.white54)),
                      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      onLongPress: () => TrackOptionsBottomSheet.show(context, track),
                      trailing: IconButton(
                        icon: const Icon(Icons.more_vert),
                        onPressed: () => TrackOptionsBottomSheet.show(context, track),
                      ),
                      onTap: () => Provider.of<PlayerProvider>(context, listen: false).play(context, track, initialQueue: tracks),
                    );
                  },
                  childCount: tracks.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
