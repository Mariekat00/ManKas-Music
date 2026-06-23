import 'dart:async';
import 'dart:developer' as developer;

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:on_audio_query/on_audio_query.dart';

class ManKasPlayer {
  final AudioPlayer player = AudioPlayer();
  final List<SongModel> _songs = [];
  ConcatenatingAudioSource? _audioSource;

  StreamSubscription<void>? _sessionSub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  bool _audioFocusLost = false;

  List<SongModel> get songs => List.unmodifiable(_songs);

  ManKasPlayer() {
    _initAudioSession();
  }

  Future<void> _initAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.playback,
      avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
      avAudioSessionMode: AVAudioSessionMode.defaultMode,
      avAudioSessionRouteSharingPolicy: AVAudioSessionRouteSharingPolicy.defaultPolicy,
      avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
      androidAudioAttributes: AndroidAudioAttributes(
        contentType: AndroidAudioContentType.music,
        usage: AndroidAudioUsage.media,
      ),
      androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
      androidWillPauseWhenDucked: false,
    ));

    _sessionSub = session.becomingNoisyEventStream.listen((_) {
      if (player.playing) {
        player.pause();
        developer.log('Headphones disconnected - playback paused', name: 'AudioSession');
      }
    });

    _interruptionSub = session.interruptionEventStream.listen((event) {
      if (event.begin) {
        if (event.type == AudioInterruptionType.pause) {
          player.pause();
          _audioFocusLost = true;
          developer.log('Audio focus lost - playback paused', name: 'AudioSession');
        } else if (event.type == AudioInterruptionType.duck) {
          player.setVolume(0.2);
          developer.log('Audio focus ducked - volume reduced', name: 'AudioSession');
        }
      } else {
        if (_audioFocusLost) {
          _audioFocusLost = false;
          developer.log('Audio focus regained', name: 'AudioSession');
        }
        player.setVolume(1.0);
      }
    });
  }

  MediaItem _toMediaItem(SongModel song) {
    return MediaItem(
      id: song.uri.toString(),
      title: song.title,
      artist: song.artist ?? 'Artiste inconnu',
      album: song.album ?? 'Album inconnu',
      duration: Duration(milliseconds: song.duration ?? 0),
    );
  }

  Future<void> loadSongs(List<SongModel> songs) async {
    _songs
      ..clear()
      ..addAll(songs);

    final audioSources = songs.map((song) {
      return AudioSource.uri(
        Uri.parse(song.uri.toString()),
        tag: _toMediaItem(song),
      );
    }).toList();

    _audioSource = ConcatenatingAudioSource(children: audioSources);
    await player.setAudioSource(_audioSource!);
  }

  Future<void> playAtIndex(int index) async {
    _audioFocusLost = false;
    await player.seek(Duration.zero, index: index);
    await player.play();
  }

  int get currentIndex => player.currentIndex ?? 0;

  Future<void> addToQueueEnd(SongModel song) async {
    _songs.add(song);
    final source = AudioSource.uri(
      Uri.parse(song.uri.toString()),
      tag: _toMediaItem(song),
    );
    await _audioSource?.add(source);
  }

  Future<void> insertAfterCurrent(SongModel song) async {
    final insertIdx = currentIndex + 1;
    _songs.insert(insertIdx, song);
    final source = AudioSource.uri(
      Uri.parse(song.uri.toString()),
      tag: _toMediaItem(song),
    );
    await _audioSource?.insert(insertIdx, source);
  }

  void dispose() {
    _sessionSub?.cancel();
    _interruptionSub?.cancel();
    player.dispose();
  }
}
