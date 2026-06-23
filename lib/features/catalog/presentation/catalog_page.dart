import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/music_api.dart';

final _searchQueryProvider = StateProvider<String>((ref) => '');

final _searchProvider = FutureProvider.autoDispose<List<MusicTrack>>((ref) async {
  final query = ref.watch(_searchQueryProvider);
  return query.isEmpty
      ? await MusicApi.searchTop('popular music')
      : await MusicApi.search(query);
});

final _playingIdProvider = StateProvider<int?>((ref) => null);
final _previewLoadingProvider = StateProvider<bool>((ref) => false);

class CatalogPage extends ConsumerStatefulWidget {
  const CatalogPage({super.key});
  @override
  ConsumerState<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends ConsumerState<CatalogPage> {
  final _searchCtrl = TextEditingController();
  AudioPlayer? _player;
  StreamSubscription<bool>? _playSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _player = AudioPlayer();
      _playSub = _player!.playingStream.listen((playing) {
        if (!playing && mounted) {
          ref.read(_playingIdProvider.notifier).state = null;
        }
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _playSub?.cancel();
    _player?.dispose();
    super.dispose();
  }

  String? _bestAudioUrl(MusicTrack track) {
    return track.jamendoDownloadUrl ?? track.archiveMp3Url ?? track.previewUrl;
  }

  Future<void> _togglePlay(MusicTrack track) async {
    final currentId = ref.read(_playingIdProvider);

    if (currentId == track.id && _player?.playing == true) {
      await _player!.pause();
      ref.read(_playingIdProvider.notifier).state = null;
      return;
    }

    final url = _bestAudioUrl(track);
    if (url == null) return;
    if (_player == null) return;

    ref.read(_previewLoadingProvider.notifier).state = true;
    try {
      await _player!.stop();
      final source = AudioSource.uri(
        Uri.parse(url),
        tag: MediaItem(
          id: url,
          title: track.name,
          artist: track.artistName,
          album: track.albumName,
          artUri: track.artworkUrl != null ? Uri.parse(track.artworkUrl!) : null,
          duration: track.durationMs != null ? Duration(milliseconds: track.durationMs!) : null,
        ),
      );
      await _player!.setAudioSource(source);
      ref.read(_playingIdProvider.notifier).state = track.id;
      ref.read(_previewLoadingProvider.notifier).state = false;
      await _player!.play();
    } catch (e) {
      ref.read(_previewLoadingProvider.notifier).state = false;
      ref.read(_playingIdProvider.notifier).state = null;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la lecture')),
        );
      }
    }
  }

  Future<void> _downloadTrack(MusicTrack track) async {
    final scaffold = ScaffoldMessenger.of(context);

    if (!await _requestStoragePermission()) {
      scaffold.showSnackBar(const SnackBar(content: Text('Permission de stockage refusée')));
      return;
    }

    final appDir = await getApplicationDocumentsDirectory();
    final downloadDir = Directory('${appDir.path}/ManKas Music/Downloads');
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }

    final safeName = '${track.artistName} - ${track.name}'
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    final filePath = '${downloadDir.path}/$safeName.mp3';
    final file = File(filePath);

    if (file.existsSync()) {
      scaffold.showSnackBar(SnackBar(content: Text('Déjà téléchargé: ${track.name}')));
      return;
    }

    scaffold.showSnackBar(SnackBar(content: Text('Téléchargement: ${track.name}...')));

    try {
      String? downloadUrl;
      String sourceLabel = '';

      if (track.jamendoDownloadUrl != null) {
        downloadUrl = track.jamendoDownloadUrl;
        sourceLabel = 'Jamendo (Creative Commons)';
      } else if (track.archiveMp3Url != null) {
        downloadUrl = track.archiveMp3Url;
        sourceLabel = 'Internet Archive';
      } else {
        final archiveUrl = await MusicApi.findOnArchive(track.artistName, track.name);
        if (archiveUrl != null) {
          downloadUrl = archiveUrl;
          sourceLabel = 'Internet Archive';
        }
      }

      if (downloadUrl == null) {
        scaffold.showSnackBar(const SnackBar(content: Text('Aucune source de téléchargement')));
        return;
      }

      final request = http.Request('GET', Uri.parse(downloadUrl));
      final response = await http.Client().send(request);

      if (response.statusCode == 200) {
        final ext = downloadUrl.contains('.mp3') ? '.mp3' : '.m4a';
        final finalPath = '${downloadDir.path}/$safeName$ext';
        await response.stream.pipe(File(finalPath).openWrite());
        scaffold.showSnackBar(
          SnackBar(content: Text('Téléchargé ($sourceLabel): $safeName$ext')),
        );
      } else {
        scaffold.showSnackBar(
          const SnackBar(content: Text('Erreur lors du téléchargement')),
        );
      }
    } catch (e) {
      scaffold.showSnackBar(
        const SnackBar(content: Text('Erreur lors du téléchargement')),
      );
    }
  }

  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      if (await Permission.storage.isGranted) return true;
      final status = await Permission.storage.request();
      return status.isGranted;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final searchAsync = ref.watch(_searchProvider);
    final playingId = ref.watch(_playingIdProvider);
    final isLoading = ref.watch(_previewLoadingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Catalogue musical')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un artiste, une chanson...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(_searchQueryProvider.notifier).state = '';
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (v) => ref.read(_searchQueryProvider.notifier).state = v.trim(),
            ),
          ),
          Expanded(
            child: searchAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
  error: (e, _) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant),
        SizedBox(height: 16),
        Text('Erreur de chargement', textAlign: TextAlign.center),
      ],
    ),
  ),
              data: (tracks) {
                if (tracks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant),
                        SizedBox(height: 16),
                        Text('Aucun résultat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('Essayez un autre terme de recherche.', textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: tracks.length,
                  padding: const EdgeInsets.only(bottom: 80),
                  itemBuilder: (context, index) {
                    final track = tracks[index];
                    final isPlaying = playingId == track.id;
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 56,
                          height: 56,
                          child: track.artworkUrl != null
                              ? Image.network(
                                  track.artworkUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => _placeholder(context),
                                )
                              : _placeholder(context),
                        ),
                      ),
                      title: Text(track.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${track.artistName} · ${track.albumName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          _buildBadge(track),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (track.jamendoDownloadUrl != null || track.archiveMp3Url != null || track.previewUrl != null)
                            IconButton(
                              icon: isPlaying && isLoading
                                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                                  : Icon(isPlaying ? Icons.pause_circle : Icons.play_circle),
                              color: isPlaying ? Theme.of(context).colorScheme.primary : null,
                              onPressed: () => _togglePlay(track),
                            ),
                          if (track.jamendoDownloadUrl != null || track.archiveMp3Url != null)
                            IconButton(
                              icon: const Icon(Icons.download),
                              onPressed: () => _downloadTrack(track),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(MusicTrack track) {
    if (!track.hasFullMp3) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.orange.withAlpha(30),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'Aperçu ${track.previewDuration} ${track.audioFormat}',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: Colors.orange.shade700,
          ),
        ),
      );
    }
    final label = switch (track.source) {
      MusicSource.jamendo => 'Jamendo',
      MusicSource.ccmixter => 'ccMixter',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.green.withAlpha(30),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        '$label · ${track.previewDuration}',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Colors.green.shade700,
        ),
      ),
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: const Icon(Icons.music_note),
    );
  }
}
