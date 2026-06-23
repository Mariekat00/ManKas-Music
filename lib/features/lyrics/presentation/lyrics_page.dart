import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../player/application/player_controller.dart';

class LyricsPage extends ConsumerWidget {
  const LyricsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(playerControllerProvider);
    final song = playerState.currentSong;

    return Scaffold(
      appBar: AppBar(title: const Text('Paroles')),
      body: song == null
          ? const Center(child: Text('Aucune chanson en cours'))
          : _LyricsBody(song: song),
    );
  }
}

class _LyricsBody extends ConsumerStatefulWidget {
  final SongModel song;
  const _LyricsBody({required this.song});

  @override
  ConsumerState<_LyricsBody> createState() => _LyricsBodyState();
}

class _LyricsBodyState extends ConsumerState<_LyricsBody> {
  late Future<String?> _future;

  @override
  void initState() {
    super.initState();
    _future = _extractLyrics(widget.song);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final lyrics = snapshot.data;

        if (lyrics != null && lyrics.isNotEmpty) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.song.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.song.artist ?? 'Artiste inconnu',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                Text(
                  lyrics,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.8),
                ),
              ],
            ),
          );
        }

        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lyrics_outlined, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'Paroles non disponibles',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Les paroles intégrées aux tags ID3 de cette chanson n\'ont pas été trouvées.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String?> _extractLyrics(SongModel song) async {
    if (song.uri == null) return null;
    try {
      final file = File(Uri.parse(song.uri.toString()).path);
      if (!await file.exists()) return null;

      final bytes = await file.readAsBytes();
      if (bytes.length < 10) return null;

      // Check for ID3v2 tag: "ID3"
      if (bytes[0] != 0x49 || bytes[1] != 0x44 || bytes[2] != 0x33) return null;

      // Parse syncsafe size (bytes 6-9)
      final tagSize = (bytes[6] << 24) | (bytes[7] << 16) | (bytes[8] << 8) | bytes[9];
      if (bytes.length < 10 + tagSize) return null;

      final tagBytes = bytes.sublist(10, 10 + tagSize);

      // Search for USLT frame (lyrics)
      int pos = 0;
      while (pos < tagBytes.length - 10) {
        final frameId = String.fromCharCodes(tagBytes.sublist(pos, pos + 4));
        if (frameId == 'USLT') {
          final frameSize = (tagBytes[pos + 4] << 24) | (tagBytes[pos + 5] << 16) | (tagBytes[pos + 6] << 8) | tagBytes[pos + 7];
          final frameEnd = pos + 10 + frameSize;
          if (frameEnd > tagBytes.length) break;

          int contentStart = pos + 10;
          while (contentStart < frameEnd && tagBytes[contentStart] != 0) {
            contentStart++;
          }
          contentStart++;

          if (contentStart < frameEnd) {
            return String.fromCharCodes(tagBytes.sublist(contentStart, frameEnd));
          }
          break;
        }
        final frameSize = (tagBytes[pos + 4] << 24) | (tagBytes[pos + 5] << 16) | (tagBytes[pos + 6] << 8) | tagBytes[pos + 7];
        if (frameSize <= 0) break;
        pos += 10 + frameSize;
      }
    } catch (e) {
      developer.log('Lyrics extraction error: $e', name: 'Lyrics');
    }
    return null;
  }
}
