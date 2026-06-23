import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../data/audio_handler.dart';
import '../../../core/storage/local_storage.dart';

final manKasPlayerProvider = Provider<ManKasPlayer>((ref) {
  throw UnimplementedError('Must be overridden at startup');
});

class MusicPlayerState {
  final Duration position;
  final Duration duration;
  final bool isPlaying;
  final int? currentIndex;
  final LoopMode loopMode;
  final bool shuffleEnabled;
  final List<SongModel> queue;

  const MusicPlayerState({
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isPlaying = false,
    this.currentIndex,
    this.loopMode = LoopMode.off,
    this.shuffleEnabled = false,
    this.queue = const [],
  });

  MusicPlayerState copyWith({
    Duration? position,
    Duration? duration,
    bool? isPlaying,
    int? currentIndex,
    LoopMode? loopMode,
    bool? shuffleEnabled,
    List<SongModel>? queue,
  }) {
    return MusicPlayerState(
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isPlaying: isPlaying ?? this.isPlaying,
      currentIndex: currentIndex ?? this.currentIndex,
      loopMode: loopMode ?? this.loopMode,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      queue: queue ?? this.queue,
    );
  }

  SongModel? get currentSong {
    if (currentIndex == null || currentIndex! >= queue.length) return null;
    return queue[currentIndex!];
  }
}

class PlayerController extends StateNotifier<MusicPlayerState> {
  final ManKasPlayer _player;

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<bool>? _playSub;
  StreamSubscription<int?>? _indexSub;
  StreamSubscription<LoopMode>? _loopSub;
  StreamSubscription<bool>? _shuffleSub;

  ManKasPlayer get audioPlayer => _player;

  PlayerController(this._player) : super(const MusicPlayerState()) {
    _listenToStreams();
  }

  void _listenToStreams() {
    _posSub = _player.player.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });

    _durSub = _player.player.durationStream.listen((dur) {
      state = state.copyWith(duration: dur ?? Duration.zero);
    });

    _playSub = _player.player.playingStream.listen((playing) {
      state = state.copyWith(isPlaying: playing);
    });

    _indexSub = _player.player.currentIndexStream.listen((index) {
      state = state.copyWith(currentIndex: index);
      if (index != null && index < state.queue.length) {
        final song = state.queue[index];
        localStorage.addRecentlyPlayed(song.id.toString());
        localStorage.incrementPlayCount(song.id.toString());
      }
    });

    _loopSub = _player.player.loopModeStream.listen((mode) {
      state = state.copyWith(loopMode: mode);
    });

    _shuffleSub = _player.player.shuffleModeEnabledStream.listen((enabled) {
      state = state.copyWith(shuffleEnabled: enabled);
    });
  }

  Future<void> loadAndPlay(List<SongModel> songs, int startIndex) async {
    try {
      await _player.loadSongs(songs);
      state = state.copyWith(queue: songs);
      await _player.playAtIndex(startIndex);
    } catch (e, st) {
      developer.log('loadAndPlay error: $e\n$st', name: 'PlayerController');
      state = state.copyWith(queue: songs, isPlaying: false, currentIndex: null);
    }
  }

  Future<void> togglePlayPause() async {
    if (_player.player.playing) {
      await _player.player.pause();
    } else {
      await _player.player.play();
    }
  }

  Future<void> play() => _player.player.play();
  Future<void> pause() => _player.player.pause();
  Future<void> next() => _player.player.seekToNext();
  Future<void> previous() => _player.player.seekToPrevious();
  Future<void> seek(Duration position) => _player.player.seek(position);

  Future<void> skipToIndex(int index) async {
    await _player.player.seek(Duration.zero, index: index);
  }

  Future<void> toggleLoop() async {
    final current = _player.player.loopMode;
    switch (current) {
      case LoopMode.off:
        await _player.player.setLoopMode(LoopMode.all);
        break;
      case LoopMode.all:
        await _player.player.setLoopMode(LoopMode.one);
        break;
      case LoopMode.one:
        await _player.player.setLoopMode(LoopMode.off);
        break;
    }
  }

  Future<void> toggleShuffle() async {
    final current = _player.player.shuffleModeEnabled;
    await _player.player.setShuffleModeEnabled(!current);
  }

  Future<void> addToQueueEnd(SongModel song) async {
    await _player.addToQueueEnd(song);
    state = state.copyWith(queue: _player.songs);
  }

  Future<void> insertAfterCurrent(SongModel song) async {
    await _player.insertAfterCurrent(song);
    state = state.copyWith(queue: _player.songs);
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _durSub?.cancel();
    _playSub?.cancel();
    _indexSub?.cancel();
    _loopSub?.cancel();
    _shuffleSub?.cancel();
    super.dispose();
  }
}

final playerControllerProvider =
    StateNotifierProvider<PlayerController, MusicPlayerState>((ref) {
  final player = ref.read(manKasPlayerProvider);
  return PlayerController(player);
});
