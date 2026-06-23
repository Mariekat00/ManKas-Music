import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../application/library_controller.dart';
import '../../player/application/player_controller.dart' as pc;

class AlbumDetailPage extends ConsumerWidget {
  final int albumId;
  const AlbumDetailPage({super.key, required this.albumId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryControllerProvider);
    final album = lib.albums.where((a) => a.id == albumId).firstOrNull;
    final songs = lib.songs.where((s) => s.albumId == albumId).toList();

    return Scaffold(
      appBar: AppBar(title: Text(album?.album ?? 'Album inconnu')),
      body: songs.isEmpty
          ? const Center(child: Text('Aucun titre trouvé'))
          : ListView(
              padding: const EdgeInsets.only(bottom: 80),
              children: [
                if (album != null)
                  _buildHeader(context, album),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text('${songs.length} chansons', style: Theme.of(context).textTheme.titleSmall),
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
                    leading: Text('${entry.key + 1}', style: Theme.of(context).textTheme.titleMedium),
                    title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(song.artist ?? 'Artiste inconnu', maxLines: 1, overflow: TextOverflow.ellipsis),
                    onTap: () {
                      ref.read(pc.playerControllerProvider.notifier).loadAndPlay(songs, entry.key);
                    },
                  );
                }),
              ],
            ),
    );
  }

  Widget _buildHeader(BuildContext context, AlbumModel album) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          QueryArtworkWidget(
            id: album.id,
            type: ArtworkType.ALBUM,
            size: 200,
            artworkBorder: BorderRadius.circular(16),
            nullArtworkWidget: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.album, size: 80),
            ),
          ),
          const SizedBox(height: 16),
          Text(album.album, style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          Text(album.artist ?? 'Artiste inconnu', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
