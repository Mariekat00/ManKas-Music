import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../library/application/library_controller.dart';
import '../../player/application/player_controller.dart' as pc;
import '../application/playlists_controller.dart';

class PlaylistDetailPage extends ConsumerWidget {
  final String playlistId;
  const PlaylistDetailPage({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider);
    final playlist = playlists.where((p) => p['id'] == playlistId).firstOrNull;
    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Playlist')),
        body: const Center(child: Text('Playlist introuvable')),
      );
    }

    final songIds = (playlist['songIds'] as List).cast<String>();
    final allSongs = ref.watch(libraryControllerProvider).songs;
    final songs = songIds
        .map((id) => allSongs.where((s) => s.id.toString() == id).firstOrNull)
        .whereType<SongModel>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist['name'] as String),
        actions: [
          if (songs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () {
                ref.read(pc.playerControllerProvider.notifier).loadAndPlay(songs, 0);
              },
            ),
        ],
      ),
      body: songs.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.queue_music, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Playlist vide'),
                  SizedBox(height: 8),
                  Text('Ajoutez des chansons depuis la lecture en cours.'),
                ],
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: songs.length,
              onReorder: (oldIndex, newIndex) {
                final notifier = ref.read(playlistsProvider.notifier);
                final currentIds = List<String>.from(songIds);
                if (newIndex > oldIndex) newIndex--;
                final item = currentIds.removeAt(oldIndex);
                currentIds.insert(newIndex, item);
                notifier.replaceAllSongs(playlistId, currentIds);
              },
              itemBuilder: (context, index) {
                final song = songs[index];
                return ListTile(
                  key: ValueKey(song.id),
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
                  subtitle: Text(song.artist ?? 'Artiste inconnu', maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () {
                          ref.read(playlistsProvider.notifier).removeSong(playlistId, song.id.toString());
                        },
                      ),
                      const Icon(Icons.drag_handle),
                    ],
                  ),
                  onTap: () {
                    ref.read(pc.playerControllerProvider.notifier).loadAndPlay(songs, index);
                  },
                );
              },
            ),
    );
  }
}
