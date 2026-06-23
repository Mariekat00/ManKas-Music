import 'package:flutter/foundation.dart';
import 'package:on_audio_query/on_audio_query.dart';

class MusicRepository {
  final OnAudioQuery _audioQuery = OnAudioQuery();

  Future<bool> checkPermissions() async {
    if (kIsWeb) return false;
    return await _audioQuery.permissionsStatus();
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    return await _audioQuery.permissionsRequest();
  }

  Future<List<SongModel>> fetchSongs() async {
    if (kIsWeb) return [];
    return await _audioQuery.querySongs(
      sortType: SongSortType.DATE_ADDED,
      orderType: OrderType.DESC_OR_GREATER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
  }

  Future<List<ArtistModel>> fetchArtists() async {
    if (kIsWeb) return [];
    return await _audioQuery.queryArtists(
      sortType: ArtistSortType.ARTIST,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
  }

  Future<List<AlbumModel>> fetchAlbums() async {
    if (kIsWeb) return [];
    return await _audioQuery.queryAlbums(
      sortType: AlbumSortType.ALBUM,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
  }

  Future<List<GenreModel>> fetchGenres() async {
    if (kIsWeb) return [];
    return await _audioQuery.queryGenres(
      sortType: GenreSortType.GENRE,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
  }

  Future<({
    List<SongModel> songs,
    List<ArtistModel> artists,
    List<AlbumModel> albums,
    List<GenreModel> genres,
  })> fetchAll() async {
    final results = await Future.wait([
      fetchSongs(),
      fetchArtists(),
      fetchAlbums(),
      fetchGenres(),
    ]);
    return (
      songs: results[0] as List<SongModel>,
      artists: results[1] as List<ArtistModel>,
      albums: results[2] as List<AlbumModel>,
      genres: results[3] as List<GenreModel>,
    );
  }
}
