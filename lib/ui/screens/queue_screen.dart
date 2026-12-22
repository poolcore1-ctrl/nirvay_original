import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/player_provider.dart';
import '../../models/music_track.dart';
import '../theme.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final playerProvider = Provider.of<PlayerProvider>(context);
    final currentTrack = playerProvider.currentTrack;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Related', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      backgroundColor: Colors.black, // Ensure background is black
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Current Track
              if (currentTrack != null) ...[
                 const Text('Now Playing', style: TextStyle(color: SpotifyColors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                 const SizedBox(height: 8),
                 _buildTrackTile(context, currentTrack, playerProvider, isCurrent: true),
                 const SizedBox(height: 24),
              ],
              
              // User Queue
              if (playerProvider.userQueue.isNotEmpty) ...[
                const Text('Next in Queue', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 16),
                ...playerProvider.userQueue.map((t) => _buildTrackTile(context, t, playerProvider)).toList(),
                const SizedBox(height: 24),
              ],

              // Related / Autoplay
              if (playerProvider.relatedTracks.isNotEmpty) ...[
                Text('Related to ${currentTrack?.title ?? "current song"}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 16),
                ...playerProvider.relatedTracks.map((t) => _buildTrackTile(context, t, playerProvider, isRelated: true)).toList(),
              ],
              
              if (playerProvider.relatedTracks.isEmpty && playerProvider.userQueue.isEmpty)
                const Center(child: Text('No upcoming tracks', style: TextStyle(color: Colors.grey))),
                
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTrackTile(BuildContext context, MusicTrack track, PlayerProvider provider, {bool isCurrent = false, bool isRelated = false}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.network(
          track.thumbnails?['small'] ?? track.thumbnails?['medium'] ?? track.albumArtUrl ?? '',
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 48,
            height: 48,
            color: SpotifyColors.darkGrey,
            child: const Icon(Icons.music_note, color: Colors.white),
          ),
        ),
      ),
      title: Text(
        track.title,
        style: TextStyle(color: isCurrent ? SpotifyColors.green : Colors.white, fontWeight: FontWeight.w500),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        track.artist,
        style: const TextStyle(color: SpotifyColors.grey, fontSize: 13),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: isRelated 
         ? IconButton(
             icon: const Icon(Icons.add_circle_outline, color: Colors.white),
             onPressed: () {
               provider.addToQueue(track);
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to Queue')));
             },
           )
         : null,
      onTap: () {
        if (isRelated) {
           // Play related immediately effectively "skips" to it
           provider.play(context, track); 
        } else if (!isCurrent) {
           // Skip to this track. 
           // Since we don't have a unified index anymore, we just play it.
           provider.play(context, track);
        }
      },
    );
  }
}
