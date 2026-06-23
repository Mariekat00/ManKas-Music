import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:on_audio_query/on_audio_query.dart';

import 'package:mankas_music/features/library/application/library_controller.dart';
import 'package:mankas_music/features/library/data/music_repository.dart';

class MockMusicRepository extends Mock implements MusicRepository {}

SongModel s({int id = 1, String title = 'Test', String artist = 'Test Artist', String album = 'Test Album', String data = '/music/test.mp3'}) {
  return SongModel({
    '_id': id,
    '_data': data,
    'title': title,
    'artist': artist,
    'album': album,
    '_display_name': '$title.mp3',
    '_display_name_wo_ext': title,
    'file_extension': 'mp3',
    'duration': 200000,
    '_size': 1000,
  });
}

ArtistModel a() => ArtistModel({'_id': 1, 'artist': 'Artist'});
AlbumModel al() => AlbumModel({'_id': 1, 'album': 'Album'});
GenreModel g() => GenreModel({'_id': 1, 'genre': 'Rock'});

({List<SongModel> songs, List<ArtistModel> artists, List<AlbumModel> albums, List<GenreModel> genres}) _result({
  List<SongModel> songs = const <SongModel>[],
  List<ArtistModel> artists = const <ArtistModel>[],
  List<AlbumModel> albums = const <AlbumModel>[],
  List<GenreModel> genres = const <GenreModel>[],
}) {
  return (songs: songs, artists: artists, albums: albums, genres: genres);
}

/// Sets up mocks so that [controller.loadSongs] succeeds with the given songs.
Future<void> givenSongs(MockMusicRepository mockRepo, List<SongModel> songs, {List<ArtistModel> artists = const <ArtistModel>[], List<AlbumModel> albums = const <AlbumModel>[], List<GenreModel> genres = const <GenreModel>[]}) async {
  when(() => mockRepo.checkPermissions()).thenAnswer((_) async => true);
  when(() => mockRepo.fetchAll()).thenAnswer((_) => Future.value(_result(songs: songs, artists: artists, albums: albums, genres: genres)));
}

void main() {
  late MockMusicRepository mockRepo;
  late LibraryController controller;

  setUp(() {
    mockRepo = MockMusicRepository();
    controller = LibraryController(mockRepo);
  });

  group('initial state', () {
    test('has default values', () {
      expect(controller.state.status, LibraryStatus.initial);
      expect(controller.state.songs, isEmpty);
      expect(controller.state.filteredSongs, isEmpty);
      expect(controller.state.query, '');
      expect(controller.state.displayCount, LibraryState.pageSize);
      expect(controller.state.error, isNull);
    });

    test('hasMore is false', () {
      expect(controller.state.hasMore, false);
    });

    test('visibleSongs is empty', () {
      expect(controller.state.visibleSongs, isEmpty);
    });
  });

  group('search', () {
    test('filters by title', () async {
      final s1 = s(id: 1, title: 'Hello World');
      final s2 = s(id: 2, title: 'Goodbye Summer');
      await givenSongs(mockRepo, [s1, s2]);
      await controller.loadSongs();

      controller.search('Hello');

      expect(controller.state.query, 'Hello');
      expect(controller.state.filteredSongs, [s1]);
    });

    test('filters by artist', () async {
      final s1 = s(id: 1, title: 'A', artist: 'John');
      final s2 = s(id: 2, title: 'B', artist: 'Jane');
      await givenSongs(mockRepo, [s1, s2]);
      await controller.loadSongs();

      controller.search('Jane');

      expect(controller.state.filteredSongs, [s2]);
    });

    test('filters by album', () async {
      final s1 = s(id: 1, title: 'T1', album: 'Summer');
      final s2 = s(id: 2, title: 'T2', album: 'Winter');
      await givenSongs(mockRepo, [s1, s2]);
      await controller.loadSongs();

      controller.search('Winter');

      expect(controller.state.filteredSongs, [s2]);
    });

    test('is case insensitive', () async {
      final s1 = s(id: 1, title: 'Hello World');
      final s2 = s(id: 2, title: 'Goodbye');
      await givenSongs(mockRepo, [s1, s2]);
      await controller.loadSongs();

      controller.search('hello');

      expect(controller.state.filteredSongs, [s1]);
    });

    test('empty query resets to all', () async {
      final s1 = s(id: 1, title: 'One');
      final s2 = s(id: 2, title: 'Two');
      await givenSongs(mockRepo, [s1, s2]);
      await controller.loadSongs();

      controller.search('One');
      expect(controller.state.filteredSongs, [s1]);

      controller.search('');
      expect(controller.state.filteredSongs, [s1, s2]);
    });

    test('no match returns empty', () async {
      await givenSongs(mockRepo, [s(id: 1, title: 'Alpha')]);
      await controller.loadSongs();

      controller.search('Zeta');

      expect(controller.state.filteredSongs, isEmpty);
    });
  });

  group('loadSongs', () {
    test('transitions from loading to loaded', () async {
      final song1 = s();
      when(() => mockRepo.checkPermissions()).thenAnswer((_) async => true);
      when(() => mockRepo.fetchAll()).thenAnswer((_) => Future.value(_result(songs: [song1], artists: [a()], albums: [al()], genres: [g()])));

      await controller.loadSongs();

      expect(controller.state.error, isNull);
      expect(controller.state.status, LibraryStatus.loaded);
      expect(controller.state.songs, [song1]);
    });

    test('handles permission denied', () async {
      when(() => mockRepo.checkPermissions()).thenAnswer((_) async => false);
      when(() => mockRepo.requestPermissions()).thenAnswer((_) async => false);

      await controller.loadSongs();

      expect(controller.state.status, LibraryStatus.permissionDenied);
    });

    test('handles fetch error', () async {
      when(() => mockRepo.checkPermissions()).thenAnswer((_) async => true);
      when(() => mockRepo.fetchAll()).thenThrow(Exception('DB error'));

      await controller.loadSongs();

      expect(controller.state.status, LibraryStatus.error);
      expect(controller.state.error, contains('DB error'));
    });

    test('groups songs by folder', () async {
      final s1 = s(id: 1, data: '/Music/Rock/s1.mp3');
      final s2 = s(id: 2, data: '/Music/Rock/s2.mp3');
      final s3 = s(id: 3, data: '/Music/Jazz/s1.mp3');
      when(() => mockRepo.checkPermissions()).thenAnswer((_) async => true);
      when(() => mockRepo.fetchAll()).thenAnswer((_) => Future.value(_result(songs: [s1, s2, s3])));

      await controller.loadSongs();

      expect(controller.state.folders.length, 2);
      expect(controller.state.folders['/Music/Rock']!.length, 2);
      expect(controller.state.folders['/Music/Jazz']!.length, 1);
    });
  });

  group('loadMore', () {
    test('increases displayCount', () async {
      final many = List.generate(120, (i) => s(id: i));
      await givenSongs(mockRepo, many);
      await controller.loadSongs();

      expect(controller.state.displayCount, 50);
      expect(controller.state.visibleSongs.length, 50);

      controller.loadMore();
      expect(controller.state.displayCount, 100);
      expect(controller.state.visibleSongs.length, 100);
    });

    test('caps at total', () async {
      final many = List.generate(70, (i) => s(id: i));
      await givenSongs(mockRepo, many);
      await controller.loadSongs();

      controller.loadMore();
      expect(controller.state.displayCount, 70);
      expect(controller.state.visibleSongs.length, 70);

      controller.loadMore();
      expect(controller.state.displayCount, 70);
      expect(controller.state.visibleSongs.length, 70);
    });

    test('hasMore', () async {
      final many = List.generate(120, (i) => s(id: i));
      await givenSongs(mockRepo, many);
      await controller.loadSongs();

      expect(controller.state.hasMore, true);
      controller.loadMore();
      expect(controller.state.hasMore, true);
      controller.loadMore();
      expect(controller.state.hasMore, false);
    });
  });

  group('permissions', () {
    test('requestPermissions delegates', () async {
      when(() => mockRepo.requestPermissions()).thenAnswer((_) async => true);
      expect(await controller.requestPermissions(), true);
      verify(() => mockRepo.requestPermissions()).called(1);
    });

    test('checkPermissions delegates', () async {
      when(() => mockRepo.checkPermissions()).thenAnswer((_) async => false);
      expect(await controller.checkPermissions(), false);
      verify(() => mockRepo.checkPermissions()).called(1);
    });
  });
}
