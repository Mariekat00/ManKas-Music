import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../library/application/library_controller.dart';
import '../../../core/storage/local_storage.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allSongs = ref.watch(libraryControllerProvider).songs;
    final playCounts = localStorage.playCounts;
    final totalListenSeconds = localStorage.totalListenSeconds;
    final totalMinutes = (totalListenSeconds / 60).floor();
    final totalHours = (totalListenSeconds / 3600).floor();

    String? mostPlayedId;
    int maxCount = 0;
    for (final entry in playCounts.entries) {
      if (entry.value > maxCount) {
        maxCount = entry.value;
        mostPlayedId = entry.key;
      }
    }
    final mostPlayedSong = mostPlayedId != null
        ? allSongs.where((s) => s.id.toString() == mostPlayedId).firstOrNull
        : null;

    Map<String, int> artistCounts = {};
    for (final entry in playCounts.entries) {
      final song = allSongs.where((s) => s.id.toString() == entry.key).firstOrNull;
      if (song != null) {
        final artist = song.artist ?? 'Inconnu';
        artistCounts[artist] = (artistCounts[artist] ?? 0) + entry.value;
      }
    }
    String? topArtist;
    int topArtistCount = 0;
    for (final entry in artistCounts.entries) {
      if (entry.value > topArtistCount) {
        topArtistCount = entry.value;
        topArtist = entry.key;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _statCard(context, icon: Icons.timer, label: 'Temps d\'écoute total', value: totalHours > 0 ? '${totalHours}h ${totalMinutes % 60}m' : '$totalMinutes min'),
          const SizedBox(height: 12),
          _statCard(context, icon: Icons.music_note, label: 'Chansons dans la bibliothèque', value: '${allSongs.length}'),
          const SizedBox(height: 12),
          _statCard(context, icon: Icons.play_circle, label: 'Écoutes totales', value: '${playCounts.values.fold<int>(0, (a, b) => a + b)}'),
          if (mostPlayedSong != null) ...[
            const SizedBox(height: 12),
            _statCard(context, icon: Icons.star, label: 'Chanson la plus écoutée', value: '${mostPlayedSong.title} ($maxCount écoutes)'),
          ],
          if (topArtist != null) ...[
            const SizedBox(height: 12),
            _statCard(context, icon: Icons.person, label: 'Artiste le plus écouté', value: '$topArtist ($topArtistCount écoutes)'),
          ],
        ],
      ),
    );
  }

  Widget _statCard(BuildContext context, {required IconData icon, required String label, required String value}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 2),
                  Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
