import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Favorites ──
  List<String> get favoriteIds =>
      _prefs.getStringList('favorites') ?? <String>[];

  Future<void> setFavoriteIds(List<String> ids) =>
      _prefs.setStringList('favorites', ids);

  bool isFavorite(String songId) => favoriteIds.contains(songId);

  Future<void> toggleFavorite(String songId) async {
    final ids = List<String>.from(favoriteIds);
    if (ids.contains(songId)) {
      ids.remove(songId);
    } else {
      ids.add(songId);
    }
    await setFavoriteIds(ids);
  }

  // ── Playlists ──
  String get playlistsJson => _prefs.getString('playlists') ?? '[]';

  Future<void> setPlaylistsJson(String json) =>
      _prefs.setString('playlists', json);

  List<Map<String, dynamic>> get playlists =>
      (jsonDecode(playlistsJson) as List).cast<Map<String, dynamic>>();

  Future<void> setPlaylists(List<Map<String, dynamic>> data) =>
      setPlaylistsJson(jsonEncode(data));

  // ── Recently Played ──
  List<String> get recentlyPlayed =>
      _prefs.getStringList('recently_played') ?? <String>[];

  Future<void> addRecentlyPlayed(String songId) async {
    final list = List<String>.from(recentlyPlayed);
    list.remove(songId);
    list.insert(0, songId);
    if (list.length > 30) list.removeRange(30, list.length);
    await _prefs.setStringList('recently_played', list);
  }

  // ── Play Counts ──
  Map<String, int> get playCounts {
    final raw = _prefs.getString('play_counts');
    if (raw == null) return {};
    return (jsonDecode(raw) as Map).map((k, v) => MapEntry(k as String, v as int));
  }

  Future<void> incrementPlayCount(String songId) async {
    final counts = playCounts;
    counts[songId] = (counts[songId] ?? 0) + 1;
    await _prefs.setString('play_counts', jsonEncode(counts));
  }

  // ── Listen Time (seconds) ──
  int get totalListenSeconds => _prefs.getInt('listen_time') ?? 0;

  Future<void> addListenTime(int seconds) =>
      _prefs.setInt('listen_time', totalListenSeconds + seconds);

  // ── Theme Mode ──
  int get themeModeIndex => _prefs.getInt('theme_mode') ?? 0;

  Future<void> setThemeModeIndex(int index) =>
      _prefs.setInt('theme_mode', index);

  // ── Artwork Quality ──
  int get artworkQuality => _prefs.getInt('artwork_quality') ?? 200;

  Future<void> setArtworkQuality(int quality) =>
      _prefs.setInt('artwork_quality', quality);
}

final localStorage = LocalStorage();
