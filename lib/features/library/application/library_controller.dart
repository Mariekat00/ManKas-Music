import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

import '../data/music_repository.dart';

final musicRepositoryProvider = Provider<MusicRepository>((ref) {
  return MusicRepository();
});

enum LibraryStatus { initial, loading, loaded, error, permissionDenied }

class LibraryState {
  final LibraryStatus status;
  final List<SongModel> songs;
  final List<SongModel> filteredSongs;
  final List<ArtistModel> artists;
  final List<AlbumModel> albums;
  final List<GenreModel> genres;
  final Map<String, List<SongModel>> folders;
  final String query;
  final String? error;
  final int displayCount;
  static const int pageSize = 50;

  const LibraryState({
    this.status = LibraryStatus.initial,
    this.songs = const [],
    this.filteredSongs = const [],
    this.artists = const [],
    this.albums = const [],
    this.genres = const [],
    this.folders = const {},
    this.query = '',
    this.error,
    this.displayCount = pageSize,
  });

  LibraryState copyWith({
    LibraryStatus? status,
    List<SongModel>? songs,
    List<SongModel>? filteredSongs,
    List<ArtistModel>? artists,
    List<AlbumModel>? albums,
    List<GenreModel>? genres,
    Map<String, List<SongModel>>? folders,
    String? query,
    String? error,
    int? displayCount,
  }) {
    return LibraryState(
      status: status ?? this.status,
      songs: songs ?? this.songs,
      filteredSongs: filteredSongs ?? this.filteredSongs,
      artists: artists ?? this.artists,
      albums: albums ?? this.albums,
      genres: genres ?? this.genres,
      folders: folders ?? this.folders,
      query: query ?? this.query,
      error: error,
      displayCount: displayCount ?? this.displayCount,
    );
  }

  List<SongModel> get visibleSongs =>
      filteredSongs.length > displayCount
          ? filteredSongs.sublist(0, displayCount)
          : filteredSongs;

  bool get hasMore => filteredSongs.length > displayCount;
}

class LibraryController extends StateNotifier<LibraryState> {
  final MusicRepository _repository;

  LibraryController(this._repository) : super(const LibraryState());

  void search(String query) {
    if (query.isEmpty) {
      state = state.copyWith(filteredSongs: state.songs, query: '');
    } else {
      final lower = query.toLowerCase();
      final filtered = state.songs.where((song) {
        return song.title.toLowerCase().contains(lower) ||
            (song.artist?.toLowerCase().contains(lower) ?? false) ||
            (song.album?.toLowerCase().contains(lower) ?? false);
      }).toList();
      state = state.copyWith(filteredSongs: filtered, query: query);
    }
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    return await _repository.requestPermissions();
  }

  Future<bool> checkPermissions() async {
    if (kIsWeb) return false;
    return await _repository.checkPermissions();
  }

  Future<void> openAppSettingsPage() async {
    await openAppSettings();
  }

  Future<void> loadSongs() async {
    state = state.copyWith(status: LibraryStatus.loading);
    try {
      final hasPermission = await checkPermissions();
      if (!hasPermission) {
        final granted = await requestPermissions();
        if (!granted) {
          state = state.copyWith(status: LibraryStatus.permissionDenied);
          return;
        }
      }

      final all = await _repository.fetchAll();
      final folders = _groupByFolder(all.songs);

      state = state.copyWith(
        status: LibraryStatus.loaded,
        songs: all.songs,
        filteredSongs: all.songs,
        artists: all.artists,
        albums: all.albums,
        genres: all.genres,
        folders: folders,
      );
    } catch (e) {
      state = state.copyWith(
        status: LibraryStatus.error,
        error: e.toString(),
      );
    }
  }

  void loadMore() {
    final next = state.displayCount + LibraryState.pageSize;
    if (next < state.filteredSongs.length) {
      state = state.copyWith(displayCount: next);
    } else {
      state = state.copyWith(displayCount: state.filteredSongs.length);
    }
  }

  Map<String, List<SongModel>> _groupByFolder(List<SongModel> songs) {
    final map = <String, List<SongModel>>{};
    for (final song in songs) {
      final path = song.data;
      final lastSlash = path.lastIndexOf('/');
      if (lastSlash > 0) {
        final dir = path.substring(0, lastSlash);
        map.putIfAbsent(dir, () => []).add(song);
      }
    }
    return map;
  }
}

final libraryControllerProvider =
    StateNotifierProvider<LibraryController, LibraryState>((ref) {
  return LibraryController(ref.read(musicRepositoryProvider));
});
