import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../library/application/library_controller.dart';
import '../../player/application/player_controller.dart' as pc;
import '../../favorites/application/favorites_controller.dart';
import 'package:mankas_music/features/library/presentation/widgets/song_tile.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favIds = ref.watch(favoritesProvider);
    final allSongs = ref.watch(libraryControllerProvider).songs;
    final favSongs = favIds
        .map((id) => allSongs.where((s) => s.id.toString() == id).firstOrNull)
        .whereType<SongModel>()
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoris'),
        actions: [
          if (favSongs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.shuffle),
              onPressed: () {
                ref.read(pc.playerControllerProvider.notifier).loadAndPlay(favSongs, 0);
              },
            ),
        ],
      ),
      body: favSongs.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Aucun favori'),
                  SizedBox(height: 8),
                  Text('Appuyez sur le cœur pour ajouter une chanson.'),
                ],
              ),
            )
          : ListView.builder(
              itemCount: favSongs.length,
              padding: const EdgeInsets.only(bottom: 80),
              itemBuilder: (context, index) {
                final song = favSongs[index];
                final playerState = ref.read(pc.playerControllerProvider);
                final isPlaying = playerState.currentSong?.id == song.id;
                return SongTile(
                  song: song,
                  isPlaying: isPlaying,
                  allSongs: favSongs,
                  index: index,
                  onTap: () {
                    ref.read(pc.playerControllerProvider.notifier).loadAndPlay(favSongs, index);
                  },
                );
              },
            ),
    );
  }
}
