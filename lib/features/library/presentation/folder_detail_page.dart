import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../application/library_controller.dart';
import '../../player/application/player_controller.dart' as pc;

class FolderDetailPage extends ConsumerWidget {
  final String folderPath;
  const FolderDetailPage({super.key, required this.folderPath});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryControllerProvider);
    final songs = lib.folders[folderPath] ?? [];
    final folderName = folderPath.split('/').last;

    return Scaffold(
      appBar: AppBar(
        title: Text(folderName),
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
          ? const Center(child: Text('Aucune chanson dans ce dossier'))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: songs.length,
              itemBuilder: (context, index) {
                final song = songs[index];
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
                  subtitle: Text(song.artist ?? 'Artiste inconnu', maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: () {
                    ref.read(pc.playerControllerProvider.notifier).loadAndPlay(songs, index);
                  },
                );
              },
            ),
    );
  }
}
