import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mankas_music/core/utils/format_utils.dart';
import 'package:on_audio_query/on_audio_query.dart';

import 'song_context_menu.dart';

class SongTile extends StatefulWidget {
  final SongModel song;
  final VoidCallback? onTap;
  final bool isPlaying;
  final List<SongModel> allSongs;
  final int index;

  const SongTile({
    super.key,
    required this.song,
    this.onTap,
    this.isPlaying = false,
    this.allSongs = const [],
    this.index = 0,
  });

  @override
  State<SongTile> createState() => _SongTileState();
}

class _SongTileState extends State<SongTile> with TickerProviderStateMixin {
  late AnimationController _eqController;

  @override
  void initState() {
    super.initState();
    _eqController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.isPlaying) {
      _eqController.repeat();
    }
  }

  @override
  void didUpdateWidget(SongTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _eqController.repeat();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _eqController.stop();
      _eqController.reset();
    }
  }

  @override
  void dispose() {
    _eqController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      label: '${widget.song.title} par ${widget.song.artist ?? "Artiste inconnu"}${widget.isPlaying ? ", en cours de lecture" : ""}',
      button: true,
      child: ListTile(
      onTap: widget.onTap,
      leading: _buildArtwork(context),
      title: Text(
        widget.song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: widget.isPlaying ? scheme.primary : null,
          fontWeight: widget.isPlaying ? FontWeight.w600 : null,
        ),
      ),
      subtitle: Text(
        '${widget.song.artist ?? "Artiste inconnu"} \u2022 ${widget.song.album ?? "Album inconnu"}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.isPlaying)
            _EqualizerBars(controller: _eqController, color: scheme.primary)
          else
            Text(
              formatDuration(Duration(milliseconds: widget.song.duration ?? 0)),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          const SizedBox(width: 4),
          Consumer(
            builder: (context, ref, _) => IconButton(
              icon: const Icon(Icons.more_vert, size: 20),
              onPressed: () => SongContextMenu.show(context, ref, widget.song, widget.allSongs, widget.index),
            ),
          ),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 2,
      ),
    ),
    );
  }

  Widget _buildArtwork(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: QueryArtworkWidget(
            id: widget.song.id,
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
              child: Icon(
                Icons.music_note,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
        if (widget.isPlaying)
          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.surface, width: 2),
              ),
              child: Icon(Icons.play_arrow, size: 8, color: scheme.onPrimary),
            ),
          ),
      ],
    );
  }
}

class _EqualizerBars extends StatelessWidget {
  final AnimationController controller;
  final Color color;

  const _EqualizerBars({required this.controller, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(4, (i) {
            final seed = (controller.value * 2 * pi + i * 0.8);
            final h = 4 + (sin(seed) * 0.5 + 0.5) * 14;
            return Container(
              width: 3,
              height: h,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: color.withAlpha(180 + (i * 20)),
                borderRadius: BorderRadius.circular(1.5),
              ),
            );
          }),
        );
      },
    );
  }
}
