import 'package:flutter_test/flutter_test.dart';
import 'package:mankas_music/features/catalog/data/music_api.dart';

void main() {
  group('MusicTrack', () {
    test('fromJamendo parses valid track', () {
      final json = {
        'id': 12345,
        'name': 'Test Song',
        'artist_name': 'Test Artist',
        'album_name': 'Test Album',
        'audio': 'https://example.com/preview.mp3',
        'album_image': 'https://example.com/art.jpg',
        'duration': 180,
        'audiodownload_allowed': true,
        'audiodownload': 'https://example.com/full.mp3',
        'shareurl': 'https://jamendo.com/track/12345',
        'musicinfo': {
          'tags': {
            'genres': ['Pop'],
          },
        },
      };

      final track = MusicTrack.fromJamendo(json);

      expect(track.id, 12345);
      expect(track.name, 'Test Song');
      expect(track.artistName, 'Test Artist');
      expect(track.albumName, 'Test Album');
      expect(track.previewUrl, 'https://example.com/preview.mp3');
      expect(track.artworkUrl, 'https://example.com/art.jpg');
      expect(track.durationMs, 180000);
      expect(track.genre, 'Pop');
      expect(track.isStreamable, true);
      expect(track.jamendoDownloadUrl, 'https://example.com/full.mp3');
      expect(track.hasFullMp3, true);
    });

    test('fromJamendo handles missing fields with defaults', () {
      final json = <String, dynamic>{};

      final track = MusicTrack.fromJamendo(json);

      expect(track.id, 0);
      expect(track.name, 'Inconnu');
      expect(track.artistName, 'Artiste inconnu');
      expect(track.albumName, 'Album inconnu');
      expect(track.previewUrl, isNull);
      expect(track.artworkUrl, isNull);
      expect(track.durationMs, 0);
    });

    test('fromJamendo handles audiodownload_not_allowed', () {
      final json = {
        'id': 1,
        'name': 'Test',
        'artist_name': 'Artist',
        'album_name': 'Album',
        'audiodownload_allowed': false,
      };

      final track = MusicTrack.fromJamendo(json);

      expect(track.jamendoDownloadUrl, isNull);
      expect(track.hasFullMp3, false);
      expect(track.isPreview, true);
    });

    test('hasFullMp3 is false when no download URL available', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
      );

      expect(track.hasFullMp3, false);
      expect(track.isPreview, true);
    });

    test('hasFullMp3 is true when jamendoDownloadUrl is set', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
        jamendoDownloadUrl: 'https://example.com/full.mp3',
      );

      expect(track.hasFullMp3, true);
      expect(track.isPreview, false);
    });

    test('hasFullMp3 is true when archiveMp3Url is set', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
        archiveMp3Url: 'https://archive.org/download/test/song.mp3',
      );

      expect(track.hasFullMp3, true);
      expect(track.isPreview, false);
    });

    test('fullDownloadUrl prefers jamendo over archive', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
        jamendoDownloadUrl: 'https://jamendo.com/full.mp3',
        archiveMp3Url: 'https://archive.org/song.mp3',
      );

      expect(track.fullDownloadUrl, 'https://jamendo.com/full.mp3');
    });

    test('fullDownloadUrl falls back to preview', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
        previewUrl: 'https://example.com/preview.mp3',
      );

      expect(track.fullDownloadUrl, 'https://example.com/preview.mp3');
    });

    test('previewDuration formats seconds correctly', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
        durationMs: 30000,
      );

      expect(track.previewDuration, '30s');
    });

    test('previewDuration formats minutes correctly', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
        durationMs: 240000,
      );

      expect(track.previewDuration, '4m00');
    });

    test('previewDuration returns empty for null duration', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
      );

      expect(track.previewDuration, '');
    });

    test('audioFormat returns MP3 for jamendo download', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
        jamendoDownloadUrl: 'https://example.com/full.mp3',
      );

      expect(track.audioFormat, 'MP3');
    });

    test('audioFormat detects M4A from preview URL', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
        previewUrl: 'https://example.com/preview.m4a',
      );

      expect(track.audioFormat, 'M4A');
    });

    test('audioFormat detects MP3 from preview URL', () {
      final track = MusicTrack(
        id: 1,
        name: 'Test',
        artistName: 'Artist',
        albumName: 'Album',
        previewUrl: 'https://example.com/preview.mp3',
      );

      expect(track.audioFormat, 'MP3');
    });

    test('fromCcmixter parses valid track', () {
      final json = {
        'artist': 'Test Artist',
        'song': 'Test Song',
        'upload_url': 'https://ccmixter.org/content/test/test.mp3',
        'upload_page_url': 'https://ccmixter.org/upload/test',
      };

      final track = MusicTrack.fromCcmixter(json, 0);

      expect(track.id, -1);
      expect(track.name, 'Test Song');
      expect(track.artistName, 'Test Artist');
      expect(track.albumName, 'ccMixter');
      expect(track.archiveMp3Url, 'https://ccmixter.org/content/test/test.mp3');
      expect(track.source, MusicSource.ccmixter);
      expect(track.hasFullMp3, true);
    });

    test('fromCcmixter handles missing fields with defaults', () {
      final json = <String, dynamic>{};

      final track = MusicTrack.fromCcmixter(json, 5);

      expect(track.id, -6);
      expect(track.name, 'Inconnu');
      expect(track.artistName, 'Artiste inconnu');
      expect(track.archiveMp3Url, isNull);
      expect(track.hasFullMp3, false);
    });

    test('fromCcmixter uses negative sequential IDs', () {
      final json1 = <String, dynamic>{};
      final json2 = <String, dynamic>{};

      final track1 = MusicTrack.fromCcmixter(json1, 0);
      final track2 = MusicTrack.fromCcmixter(json2, 3);

      expect(track1.id, -1);
      expect(track2.id, -4);
    });
  });
}
