import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mankas_music/features/player/application/player_controller.dart';
import 'package:mankas_music/features/player/data/audio_handler.dart';
import 'package:mankas_music/core/storage/local_storage.dart';

class MockAudioPlayer extends Mock implements AudioPlayer {}

class MockManKasPlayer extends Mock implements ManKasPlayer {}

void main() {
  late MockAudioPlayer mockAudioPlayer;
  late MockManKasPlayer mockPlayer;
  late PlayerController controller;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await localStorage.init();

    mockAudioPlayer = MockAudioPlayer();
    mockPlayer = MockManKasPlayer();

    when(() => mockPlayer.player).thenReturn(mockAudioPlayer);
    when(() => mockAudioPlayer.positionStream).thenAnswer((_) => const Stream.empty());
    when(() => mockAudioPlayer.durationStream).thenAnswer((_) => const Stream.empty());
    when(() => mockAudioPlayer.playingStream).thenAnswer((_) => const Stream.empty());
    when(() => mockAudioPlayer.currentIndexStream).thenAnswer((_) => const Stream.empty());
    when(() => mockAudioPlayer.loopModeStream).thenAnswer((_) => const Stream.empty());
    when(() => mockAudioPlayer.shuffleModeEnabledStream).thenAnswer((_) => const Stream.empty());

    controller = PlayerController(mockPlayer);
  });

  tearDown(() {
    controller.dispose();
  });

  SongModel song([int id = 1]) => SongModel({
        '_id': id,
        '_data': '/test.mp3',
        'title': 'Test Song',
        'artist': 'Test Artist',
        '_display_name': 'Test Song.mp3',
        '_display_name_wo_ext': 'Test Song',
        'file_extension': 'mp3',
        'duration': 200000,
        '_size': 1000,
      });

  group('initial state', () {
    test('has default values', () {
      expect(controller.state.isPlaying, false);
      expect(controller.state.position, Duration.zero);
      expect(controller.state.duration, Duration.zero);
      expect(controller.state.currentIndex, isNull);
      expect(controller.state.loopMode, LoopMode.off);
      expect(controller.state.shuffleEnabled, false);
      expect(controller.state.queue, isEmpty);
    });

    test('currentSong returns null when empty', () {
      expect(controller.state.currentSong, isNull);
    });
  });

  group('playback control', () {
    test('play delegates to audio player', () async {
      when(() => mockAudioPlayer.play()).thenAnswer((_) async {});
      await controller.play();
      verify(() => mockAudioPlayer.play()).called(1);
    });

    test('pause delegates to audio player', () async {
      when(() => mockAudioPlayer.pause()).thenAnswer((_) async {});
      await controller.pause();
      verify(() => mockAudioPlayer.pause()).called(1);
    });

    test('togglePlayPause pauses when playing', () async {
      when(() => mockAudioPlayer.playing).thenReturn(true);
      when(() => mockAudioPlayer.pause()).thenAnswer((_) async {});

      await controller.togglePlayPause();

      verify(() => mockAudioPlayer.pause()).called(1);
      verifyNever(() => mockAudioPlayer.play());
    });

    test('togglePlayPause plays when not playing', () async {
      when(() => mockAudioPlayer.playing).thenReturn(false);
      when(() => mockAudioPlayer.play()).thenAnswer((_) async {});

      await controller.togglePlayPause();

      verify(() => mockAudioPlayer.play()).called(1);
      verifyNever(() => mockAudioPlayer.pause());
    });

    test('next calls seekToNext', () async {
      when(() => mockAudioPlayer.seekToNext()).thenAnswer((_) async {});
      await controller.next();
      verify(() => mockAudioPlayer.seekToNext()).called(1);
    });

    test('previous calls seekToPrevious', () async {
      when(() => mockAudioPlayer.seekToPrevious()).thenAnswer((_) async {});
      await controller.previous();
      verify(() => mockAudioPlayer.seekToPrevious()).called(1);
    });

    test('seek delegates to audio player', () async {
      when(() => mockAudioPlayer.seek(const Duration(seconds: 30))).thenAnswer((_) async {});
      await controller.seek(const Duration(seconds: 30));
      verify(() => mockAudioPlayer.seek(const Duration(seconds: 30))).called(1);
    });

    test('skipToIndex calls seek with index', () async {
      when(() => mockAudioPlayer.seek(Duration.zero, index: 3))
          .thenAnswer((_) async {});
      await controller.skipToIndex(3);
      verify(() => mockAudioPlayer.seek(Duration.zero, index: 3)).called(1);
    });
  });

  group('loop mode', () {
    test('toggleLoop cycles off -> all', () async {
      when(() => mockAudioPlayer.loopMode).thenReturn(LoopMode.off);
      when(() => mockAudioPlayer.setLoopMode(LoopMode.all)).thenAnswer((_) async {});

      await controller.toggleLoop();

      verify(() => mockAudioPlayer.setLoopMode(LoopMode.all)).called(1);
    });

    test('toggleLoop cycles all -> one', () async {
      when(() => mockAudioPlayer.loopMode).thenReturn(LoopMode.all);
      when(() => mockAudioPlayer.setLoopMode(LoopMode.one)).thenAnswer((_) async {});

      await controller.toggleLoop();

      verify(() => mockAudioPlayer.setLoopMode(LoopMode.one)).called(1);
    });

    test('toggleLoop cycles one -> off', () async {
      when(() => mockAudioPlayer.loopMode).thenReturn(LoopMode.one);
      when(() => mockAudioPlayer.setLoopMode(LoopMode.off)).thenAnswer((_) async {});

      await controller.toggleLoop();

      verify(() => mockAudioPlayer.setLoopMode(LoopMode.off)).called(1);
    });
  });

  group('shuffle', () {
    test('toggleShuffle enables when off', () async {
      when(() => mockAudioPlayer.shuffleModeEnabled).thenReturn(false);
      when(() => mockAudioPlayer.setShuffleModeEnabled(true)).thenAnswer((_) async {});

      await controller.toggleShuffle();

      verify(() => mockAudioPlayer.setShuffleModeEnabled(true)).called(1);
    });

    test('toggleShuffle disables when on', () async {
      when(() => mockAudioPlayer.shuffleModeEnabled).thenReturn(true);
      when(() => mockAudioPlayer.setShuffleModeEnabled(false)).thenAnswer((_) async {});

      await controller.toggleShuffle();

      verify(() => mockAudioPlayer.setShuffleModeEnabled(false)).called(1);
    });
  });

  group('queue management', () {
    test('loadAndPlay calls loadSongs and playAtIndex', () async {
      final s = song();
      when(() => mockPlayer.loadSongs([s])).thenAnswer((_) async {});
      when(() => mockPlayer.playAtIndex(0)).thenAnswer((_) async {});

      await controller.loadAndPlay([s], 0);

      verify(() => mockPlayer.loadSongs([s])).called(1);
      verify(() => mockPlayer.playAtIndex(0)).called(1);
      expect(controller.state.queue, [s]);
    });

    test('loadAndPlay handles error gracefully', () async {
      final s = song();
      when(() => mockPlayer.loadSongs(any())).thenThrow(Exception('fail'));

      await controller.loadAndPlay([s], 0);

      expect(controller.state.queue, [s]);
      expect(controller.state.isPlaying, false);
      expect(controller.state.currentIndex, isNull);
    });

    test('addToQueueEnd delegates and updates state', () async {
      final s = song();
      when(() => mockPlayer.addToQueueEnd(s)).thenAnswer((_) async {});
      when(() => mockPlayer.songs).thenReturn([s]);

      await controller.addToQueueEnd(s);

      verify(() => mockPlayer.addToQueueEnd(s)).called(1);
      expect(controller.state.queue, [s]);
    });

    test('insertAfterCurrent delegates and updates state', () async {
      final existing = song(1);
      final newSong = song(2);

      when(() => mockPlayer.loadSongs(any())).thenAnswer((_) async {});
      when(() => mockPlayer.playAtIndex(any())).thenAnswer((_) async {});
      await controller.loadAndPlay([existing], 0);

      when(() => mockPlayer.insertAfterCurrent(newSong)).thenAnswer((_) async {});
      when(() => mockPlayer.songs).thenReturn([existing, newSong]);

      await controller.insertAfterCurrent(newSong);

      verify(() => mockPlayer.insertAfterCurrent(newSong)).called(1);
      expect(controller.state.queue.length, 2);
    });

  });

  group('audioPlayer getter', () {
    test('returns underlying player', () {
      expect(controller.audioPlayer, mockPlayer);
    });
  });
}
