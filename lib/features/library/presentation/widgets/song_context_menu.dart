import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../player/application/player_controller.dart' as pc;
import '../../../favorites/application/favorites_controller.dart';
import '../../../playlists/application/playlists_controller.dart';
import '../../data/media_delete_service.dart';
import '../../application/library_controller.dart';

class SongContextMenu extends ConsumerWidget {
  final SongModel song;
  final List<SongModel> allSongs;
  final int index;

  const SongContextMenu({
    super.key,
    required this.song,
    required this.allSongs,
    required this.index,
  });

  static void show(BuildContext context, WidgetRef ref, SongModel song, List<SongModel> allSongs, int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SongContextMenu(song: song, allSongs: allSongs, index: index),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favoritesProvider).contains(song.id.toString());
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: scheme.onSurfaceVariant.withAlpha(80),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: QueryArtworkWidget(
                        id: song.id,
                        type: ArtworkType.AUDIO,
                        size: 56,
                        artworkBorder: BorderRadius.circular(8),
                        nullArtworkWidget: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.music_note),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                          Text(song.artist ?? 'Artiste inconnu', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              _MenuItem(
                icon: Icons.play_arrow,
                title: 'Lire tout',
                onTap: () {
                  Navigator.pop(context);
                  ref.read(pc.playerControllerProvider.notifier).loadAndPlay(allSongs, index);
                },
              ),
              _MenuItem(
                icon: Icons.queue,
                title: 'Ajouter à la file d\'attente',
                onTap: () async {
                  Navigator.pop(context);
                  await ref.read(pc.playerControllerProvider.notifier).addToQueueEnd(song);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ajouté à la file d\'attente')),
                    );
                  }
                },
              ),
              _MenuItem(
                icon: Icons.playlist_play,
                title: 'Ajouter juste après',
                onTap: () async {
                  Navigator.pop(context);
                  await ref.read(pc.playerControllerProvider.notifier).insertAfterCurrent(song);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ajouté après la chanson en cours')),
                    );
                  }
                },
              ),
              _MenuItem(
                icon: Icons.info_outline,
                title: 'Informations',
                onTap: () {
                  Navigator.pop(context);
                  _showInfo(context);
                },
              ),
              _MenuItem(
                icon: Icons.playlist_add,
                title: 'Ajouter à une playlist',
                onTap: () {
                  Navigator.pop(context);
                  _showAddToPlaylist(context, ref);
                },
              ),
              _MenuItem(
                icon: Icons.music_note,
                title: 'Définir comme sonnerie',
                onTap: () async {
                  Navigator.pop(context);
                  await _setAsRingtone(context);
                },
              ),
              _MenuItem(
                icon: isFav ? Icons.favorite : Icons.favorite_border,
                title: isFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
                iconColor: isFav ? Colors.red : null,
                onTap: () {
                  Navigator.pop(context);
                  ref.read(favoritesProvider.notifier).toggle(song.id.toString());
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(isFav ? 'Retiré des favoris' : 'Ajouté aux favoris')),
                  );
                },
              ),
              _MenuItem(
                icon: Icons.delete_outline,
                title: 'Supprimer',
                iconColor: Colors.red,
                onTap: () async {
                  Navigator.pop(context);
                  await _deleteSong(context, ref);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showInfo(BuildContext context) {
    final duration = Duration(milliseconds: song.duration ?? 0);
    final sizeKb = (song.size / 1024).round();
    final sizeMb = (sizeKb / 1024).round();
    final path = song.data;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow('Titre', song.title),
            _infoRow('Artiste', song.artist ?? 'Inconnu'),
            _infoRow('Album', song.album ?? 'Inconnu'),
            _infoRow('Durée', '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}'),
            _infoRow('Taille', '$sizeMb MB ($sizeKb KB)'),
            _infoRow('Format', path.split('.').last.toUpperCase()),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Fermer')),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  void _showAddToPlaylist(BuildContext context, WidgetRef ref) {
    final playlists = ref.read(playlistsProvider);
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Ajouter à une playlist', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            if (playlists.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Aucune playlist. Créez-en une d\'abord.'),
              )
            else
              ...playlists.map((pl) => ListTile(
                    leading: const Icon(Icons.queue_music),
                    title: Text(pl['name'] as String),
                    onTap: () {
                      ref.read(playlistsProvider.notifier).addSong(pl['id'] as String, song.id.toString());
                      Navigator.pop(sheetContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Ajouté à ${pl['name']}')),
                      );
                    },
                  )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Future<void> _setAsRingtone(BuildContext context) async {
    try {
      final uri = song.uri;
      if (uri == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('URI de la chanson introuvable')),
          );
        }
        return;
      }

      if (!await Permission.audio.request().isGranted) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permission audio requise')),
          );
        }
        return;
      }

      final file = File(Uri.parse(uri.toString()).path);
      if (!file.existsSync()) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fichier introuvable')),
          );
        }
        return;
      }

      final appDir = await getApplicationDocumentsDirectory();
      final ringtoneDir = Directory('${appDir.path}/ManKas Music/Ringtones');
      if (!await ringtoneDir.exists()) {
        await ringtoneDir.create(recursive: true);
      }

      final safeName = '${song.artist ?? "Inconnu"} - ${song.title}'
          .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
      final destPath = '${ringtoneDir.path}/$safeName.${song.data.split('.').last}';
      await file.copy(destPath);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sonnerie copiée: $safeName')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la définition de la sonnerie')),
        );
      }
    }
  }

  Future<void> _deleteSong(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la chanson'),
        content: Text('Supprimer "${song.title}" de l\'appareil ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    if (Platform.isAndroid) {
      final status = await Permission.manageExternalStorage.status;
      if (!status.isGranted) {
        final granted = await Permission.manageExternalStorage.request();
        if (!granted.isGranted) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Permission requise pour supprimer. Activez "Fichiers et médias" dans les paramètres.')),
            );
          }
          return;
        }
      }
    }

    try {
      final path = song.data;
      if (path.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chemin du fichier introuvable')),
          );
        }
        return;
      }

      final success = await MediaDeleteService.deleteByPath(path);

      if (success) {
        await ref.read(libraryControllerProvider.notifier).loadSongs();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chanson supprimée')),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Échec de la suppression')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la suppression')),
        );
      }
    }
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? iconColor;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title),
      onTap: onTap,
      dense: true,
    );
  }
}
