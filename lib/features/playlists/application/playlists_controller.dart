import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_storage.dart';

class PlaylistsController extends StateNotifier<List<Map<String, dynamic>>> {
  PlaylistsController() : super(localStorage.playlists);

  void _save() => localStorage.setPlaylists(state);

  void create(String name) {
    state = [
      ...state,
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'name': name,
        'songIds': <String>[],
      },
    ];
    _save();
  }

  void rename(String id, String newName) {
    state = [
      for (final pl in state)
        if (pl['id'] == id)
          {...pl, 'name': newName}
        else
          pl,
    ];
    _save();
  }

  void delete(String id) {
    state = state.where((pl) => pl['id'] != id).toList();
    _save();
  }

  void addSong(String playlistId, String songId) {
    state = [
      for (final pl in state)
        if (pl['id'] == playlistId)
          {
            ...pl,
            'songIds': [...(pl['songIds'] as List).cast<String>(), songId],
          }
        else
          pl,
    ];
    _save();
  }

  void removeSong(String playlistId, String songId) {
    state = [
      for (final pl in state)
        if (pl['id'] == playlistId)
          {
            ...pl,
            'songIds': (pl['songIds'] as List).where((s) => s != songId).toList(),
          }
        else
          pl,
    ];
    _save();
  }

  void replaceAllSongs(String playlistId, List<String> newSongIds) {
    state = [
      for (final pl in state)
        if (pl['id'] == playlistId)
          {...pl, 'songIds': newSongIds}
        else
          pl,
    ];
    _save();
  }
}

final playlistsProvider =
    StateNotifierProvider<PlaylistsController, List<Map<String, dynamic>>>((ref) {
  return PlaylistsController();
});
