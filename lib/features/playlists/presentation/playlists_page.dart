import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/playlists_controller.dart';

class PlaylistsPage extends ConsumerStatefulWidget {
  const PlaylistsPage({super.key});
  @override
  ConsumerState<PlaylistsPage> createState() => _PlaylistsPageState();
}

class _PlaylistsPageState extends ConsumerState<PlaylistsPage> {
  @override
  Widget build(BuildContext context) {
    final playlists = ref.watch(playlistsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Playlists')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: playlists.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.queue_music, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Aucune playlist'),
                  SizedBox(height: 8),
                  Text('Appuyez sur + pour créer une playlist.'),
                ],
              ),
            )
          : ListView.builder(
              itemCount: playlists.length,
              padding: const EdgeInsets.only(bottom: 80, top: 8),
              itemBuilder: (context, index) {
                final pl = playlists[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(child: Icon(Icons.queue_music)),
                    title: Text(pl['name'] as String),
                    subtitle: Text('${(pl['songIds'] as List).length} chansons'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'rename') _showRenameDialog(context, ref, pl);
                        if (v == 'delete') _deletePlaylist(ref, pl['id'] as String);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'rename', child: Text('Renommer')),
                        PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                      ],
                    ),
                    onTap: () => context.push('/playlist/${pl['id']}'),
                  ),
                );
              },
            ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nouvelle playlist'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nom de la playlist'),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (ctrl.text.trim().isNotEmpty) {
              ref.read(playlistsProvider.notifier).create(ctrl.text.trim());
              Navigator.pop(dialogContext);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                ref.read(playlistsProvider.notifier).create(ctrl.text.trim());
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }

  void _showRenameDialog(BuildContext context, WidgetRef ref, Map<String, dynamic> pl) {
    final ctrl = TextEditingController(text: pl['name'] as String);
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Renommer la playlist'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            if (ctrl.text.trim().isNotEmpty) {
              ref.read(playlistsProvider.notifier).rename(pl['id'] as String, ctrl.text.trim());
              Navigator.pop(dialogContext);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                ref.read(playlistsProvider.notifier).rename(pl['id'] as String, ctrl.text.trim());
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Renommer'),
          ),
        ],
      ),
    );
  }

  void _deletePlaylist(WidgetRef ref, String id) {
    ref.read(playlistsProvider.notifier).delete(id);
  }
}
