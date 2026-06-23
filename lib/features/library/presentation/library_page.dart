import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../library/application/library_controller.dart';
import '../../player/application/player_controller.dart' as pc;
import 'package:mankas_music/features/library/presentation/widgets/song_tile.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});
  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(libraryControllerProvider.notifier).loadSongs();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bibliothèque'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: const [
            Tab(text: 'Chansons'),
            Tab(text: 'Artistes'),
            Tab(text: 'Albums'),
            Tab(text: 'Genres'),
            Tab(text: 'Dossiers'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _SongsTab(),
          _ArtistsTab(),
          _AlbumsTab(),
          _GenresTab(),
          _FoldersTab(),
        ],
      ),
    );
  }
}

// ── Songs Tab ──
class _SongsTab extends ConsumerStatefulWidget {
  const _SongsTab();
  @override
  ConsumerState<_SongsTab> createState() => _SongsTabState();
}

class _SongsTabState extends ConsumerState<_SongsTab> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(libraryControllerProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lib = ref.watch(libraryControllerProvider);
    final songs = lib.visibleSongs;

    if (lib.status == LibraryStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (lib.filteredSongs.isEmpty) {
      return const Center(child: Text('Aucune chanson trouvée'));
    }

    return ListView.builder(
      controller: _scrollCtrl,
      itemCount: songs.length + (lib.hasMore ? 1 : 0),
      padding: const EdgeInsets.only(bottom: 80),
      itemBuilder: (context, index) {
        if (index == songs.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        final song = songs[index];
        final playerState = ref.read(pc.playerControllerProvider);
        final isPlaying = playerState.currentSong?.id == song.id;

        return SongTile(
          song: song,
          isPlaying: isPlaying,
          allSongs: lib.filteredSongs,
          index: lib.filteredSongs.indexOf(song),
          onTap: () {
            final full = ref.read(libraryControllerProvider).filteredSongs;
            final idx = full.indexOf(song);
            if (idx >= 0) {
              ref.read(pc.playerControllerProvider.notifier).loadAndPlay(full, idx);
            }
          },
        );
      },
    );
  }
}

int _gridCrossAxisCount(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  if (width > 1200) return 6;
  if (width > 800) return 4;
  if (width > 500) return 3;
  return 2;
}

// ── Artists Tab ──
class _ArtistsTab extends ConsumerWidget {
  const _ArtistsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryControllerProvider);
    final artists = lib.artists;

    if (artists.isEmpty) {
      return const Center(child: Text('Aucun artiste trouvé'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _gridCrossAxisCount(context),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.72,
      ),
      itemCount: artists.length,
      itemBuilder: (context, index) {
        final artist = artists[index];
        return _ArtistCard(artist: artist);
      },
    );
  }
}

class _ArtistCard extends StatelessWidget {
  final ArtistModel artist;
  const _ArtistCard({required this.artist});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        onTap: () => context.push('/artist/${artist.id}'),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  QueryArtworkWidget(
                    id: artist.id,
                    type: ArtworkType.ARTIST,
                    artworkBorder: BorderRadius.zero,
                    nullArtworkWidget: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [scheme.primaryContainer, scheme.tertiaryContainer],
                        ),
                      ),
                      child: Icon(Icons.person, size: 40, color: scheme.onPrimaryContainer),
                    ),
                  ),
                  // Bottom gradient overlay
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withAlpha(180),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 6,
                    left: 8,
                    right: 8,
                    child: Text(
                      artist.artist,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Albums Tab ──
class _AlbumsTab extends ConsumerWidget {
  const _AlbumsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryControllerProvider);
    final albums = lib.albums;

    if (albums.isEmpty) {
      return const Center(child: Text('Aucun album trouvé'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _gridCrossAxisCount(context),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.72,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        return _AlbumCard(album: album);
      },
    );
  }
}

class _AlbumCard extends StatelessWidget {
  final AlbumModel album;
  const _AlbumCard({required this.album});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: InkWell(
        onTap: () => context.push('/album/${album.id}'),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  QueryArtworkWidget(
                    id: album.id,
                    type: ArtworkType.ALBUM,
                    artworkBorder: BorderRadius.zero,
                    nullArtworkWidget: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [scheme.secondaryContainer, scheme.primaryContainer],
                        ),
                      ),
                      child: Icon(Icons.album, size: 40, color: scheme.onSecondaryContainer),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withAlpha(180),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 6,
                    left: 8,
                    right: 8,
                    child: Text(
                      album.album,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        shadows: [Shadow(blurRadius: 4, color: Colors.black54)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Genres Tab ──
class _GenresTab extends ConsumerWidget {
  const _GenresTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryControllerProvider);
    final genres = lib.genres;

    if (genres.isEmpty) {
      return const Center(child: Text('Aucun genre trouvé'));
    }

    final genreColors = [
      Colors.red.shade300,
      Colors.blue.shade300,
      Colors.green.shade300,
      Colors.orange.shade300,
      Colors.purple.shade300,
      Colors.teal.shade300,
      Colors.pink.shade300,
      Colors.indigo.shade300,
    ];

    return ListView.builder(
      itemCount: genres.length,
      padding: const EdgeInsets.only(bottom: 80, left: 12, right: 12, top: 12),
      itemBuilder: (context, index) {
        final genre = genres[index];
        final color = genreColors[index % genreColors.length];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  genre.genre.isNotEmpty ? genre.genre[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            title: Text(genre.genre, style: const TextStyle(fontWeight: FontWeight.w500)),
            subtitle: Text('${genre.numOfSongs} titre(s)'),
            trailing: Icon(Icons.chevron_right, color: color),
          ),
        );
      },
    );
  }
}

// ── Folders Tab ──
class _FoldersTab extends ConsumerWidget {
  const _FoldersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lib = ref.watch(libraryControllerProvider);
    final folders = lib.folders;

    if (folders.isEmpty) {
      return const Center(child: Text('Aucun dossier trouvé'));
    }

    final folderEntries = folders.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return ListView.builder(
      itemCount: folderEntries.length,
      padding: const EdgeInsets.only(bottom: 80, left: 12, right: 12, top: 12),
      itemBuilder: (context, index) {
        final entry = folderEntries[index];
        final folderName = entry.key.split('/').last;
        final songs = entry.value;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer.withAlpha(100),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.folder_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            title: Text(folderName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w500)),
            subtitle: Text('${songs.length} titre(s)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/folder?path=${Uri.encodeComponent(entry.key)}'),
          ),
        );
      },
    );
  }
}
