import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../application/player_controller.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ps = ref.watch(playerControllerProvider);
    final song = ps.currentSong;
    if (song == null) return const SizedBox.shrink();

    final progress = ps.duration.inMilliseconds > 0
        ? ps.position.inMilliseconds / ps.duration.inMilliseconds
        : 0.0;
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: 'Lecteur en cours : ${song.title} par ${song.artist ?? "Artiste inconnu"}',
      button: true,
      child: GestureDetector(
      onTap: () => context.push('/now-playing'),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withAlpha(10)
                  : Colors.white.withAlpha(180),
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white.withAlpha(20)
                      : Colors.black.withAlpha(10),
                  width: 0.5,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withAlpha(20),
                  blurRadius: 16,
                  spreadRadius: -2,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
        child: Column(
          children: [
            SizedBox(
              height: 3,
              child: Stack(
                children: [
                  Container(
                    color: scheme.onSurfaceVariant.withAlpha(30),
                  ),
                  FractionallySizedBox(
                    widthFactor: progress.clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [scheme.primary, scheme.tertiary],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Hero(
                      tag: 'artwork_${song.id}',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: QueryArtworkWidget(
                          id: song.id,
                          type: ArtworkType.AUDIO,
                          size: 48,
                          artworkHeight: 48,
                          artworkWidth: 48,
                          nullArtworkWidget: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [scheme.primaryContainer, scheme.secondaryContainer],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.music_note, color: scheme.onPrimaryContainer),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            song.artist ?? 'Artiste inconnu',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Semantics(
                      label: ps.isPlaying ? 'Pause' : 'Lecture',
                      button: true,
                      child: IconButton(
                      icon: Icon(
                        ps.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: scheme.primary,
                      ),
                      onPressed: () => ref.read(playerControllerProvider.notifier).togglePlayPause(),
                    ),
                    ),
                    Semantics(
                      label: 'Chanson suivante',
                      button: true,
                      child: IconButton(
                      icon: Icon(Icons.skip_next_rounded, color: scheme.onSurface),
                      onPressed: () => ref.read(playerControllerProvider.notifier).next(),
                    ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
        ),
      ),
    ),
    );
  }
}
