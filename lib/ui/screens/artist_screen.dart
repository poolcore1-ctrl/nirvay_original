import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/music_provider.dart';
import '../../services/player_provider.dart';
import '../../services/favorites_provider.dart';
import '../../models/music_track.dart';
import '../widgets/track_options_bottom_sheet.dart';
import '../theme.dart';

class ArtistScreen extends StatelessWidget {
  final String artistId;
  final String artistName;
  final String? artistImageUrl;

  const ArtistScreen({
    super.key,
    required this.artistId,
    required this.artistName,
    this.artistImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final musicProvider = Provider.of<MusicProvider>(context, listen: false);

    return Scaffold(
      body: FutureBuilder<List<MusicTrack>>(
        future: musicProvider.getArtistTracks(artistId, artistName),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          var tracks = snapshot.data ?? [];

          // Ensure all tracks have an image and correct artist name
          tracks = tracks.map((t) {
            var updatedTrack = t;
            
            // Fix Artist if unknown (use current artist name as fallback)
            if ((updatedTrack.artist == 'Unknown' || updatedTrack.artist.isEmpty)) {
              updatedTrack = updatedTrack.copyWith(artist: artistName);
            }

            // Sync Images (use artist photo as fallback)
            if (artistImageUrl != null && artistImageUrl!.isNotEmpty) {
              if (updatedTrack.albumArtUrl == null || 
                  updatedTrack.albumArtUrl!.isEmpty || 
                  updatedTrack.albumArtUrl!.contains('on__music_logo_mono')) {
                
                final thumbs = Map<String, String>.from(updatedTrack.thumbnails ?? {});
                thumbs['large'] = artistImageUrl!;
                thumbs['medium'] = artistImageUrl!;
                thumbs['small'] = artistImageUrl!;
                
                updatedTrack = updatedTrack.copyWith(
                  albumArtUrl: artistImageUrl,
                  thumbnails: thumbs,
                );
              }
            }
            return updatedTrack;
          }).toList();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                centerTitle: false,
                title: Text(
                  artistName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                  ),
                ),
                actions: [
                  Consumer<FavoritesProvider>(
                    builder: (context, favorites, _) {
                      final isSaved = favorites.isSaved(artistId);
                      return IconButton(
                        icon: Icon(isSaved ? Icons.favorite : Icons.favorite_border),
                        color: isSaved ? SpotifyColors.green : Colors.white,
                        onPressed: () async {
                          await favorites.toggleSave(
                            MusicTrack(
                              id: artistId,
                              title: artistName,
                              artist: 'Artist',
                              album: 'Artist',
                              albumArtUrl: artistImageUrl ?? '',
                              source: MusicSource.youtube,
                            ),
                            'artist',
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
                      artistImageUrl != null
                          ? Image.network(artistImageUrl!, fit: BoxFit.cover)
                          : Container(color: Colors.grey[900], child: const Icon(Icons.person, size: 100)),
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
                  child: Text('Top Songs', style: Theme.of(context).textTheme.titleLarge),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final track = tracks[index];
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: track.albumArtUrl != null
                            ? Image.network(track.albumArtUrl!, width: 50, height: 50, fit: BoxFit.cover)
                            : const Icon(Icons.music_note),
                      ),
                      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(track.album, maxLines: 1, overflow: TextOverflow.ellipsis),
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
