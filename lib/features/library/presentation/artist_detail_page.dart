import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../application/library_controller.dart';
import '../../player/application/player_controller.dart' as pc;

class ArtistDetailPage extends ConsumerWidget {
  final int artistId;
  const ArtistDetailPage({super.key, required this.artistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryControllerProvider);
    final artist = lib.artists.where((a) => a.id == artistId).firstOrNull;
    final songs = lib.songs.where((s) => s.artistId == artistId).toList();

    return Scaffold(
      appBar: AppBar(title: Text(artist?.artist ?? 'Artiste inconnu')),
      body: songs.isEmpty
          ? const Center(child: Text('Aucune chanson trouvée'))
          : ListView(
              padding: const EdgeInsets.only(bottom: 80),
              children: [
                if (artist != null)
                  _buildHeader(context, artist),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text('${songs.length} titre(s)', style: Theme.of(context).textTheme.titleSmall),
                      const Spacer(),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          if (songs.isNotEmpty) {
                            ref.read(pc.playerControllerProvider.notifier).loadAndPlay(songs, 0);
                          }
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Tout lire'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ...songs.asMap().entries.map((entry) {
                  final song = entry.value;
                  return ListTile(
                    leading: QueryArtworkWidget(
                      id: song.id,
                      type: ArtworkType.AUDIO,
                      size: 48,
                      artworkBorder: BorderRadius.circular(8),
                      nullArtworkWidget: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.music_note),
                      ),
                    ),
                    title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(song.album ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () {
                      ref.read(pc.playerControllerProvider.notifier).loadAndPlay(songs, entry.key);
                    },
                  );
                }),
              ],
            ),
    );
  }

  Widget _buildHeader(BuildContext context, ArtistModel artist) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          QueryArtworkWidget(
            id: artist.id,
            type: ArtworkType.ARTIST,
            size: 200,
            artworkBorder: BorderRadius.circular(100),
            nullArtworkWidget: CircleAvatar(
              radius: 60,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: const Icon(Icons.person, size: 60),
            ),
          ),
          const SizedBox(height: 16),
          Text(artist.artist, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          if (artist.numberOfTracks != null)
            Text('${artist.numberOfTracks} chansons', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
