import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:palette_generator/palette_generator.dart';

import '../../player/application/player_controller.dart';
import '../../favorites/application/favorites_controller.dart';
import '../../playlists/application/playlists_controller.dart';
import '../../../core/utils/format_utils.dart';

class NowPlayingPage extends ConsumerStatefulWidget {
  const NowPlayingPage({super.key});
  @override
  ConsumerState<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends ConsumerState<NowPlayingPage>
    with SingleTickerProviderStateMixin {
  Color? _dominantColor;
  int? _lastSongId;
  late AnimationController _rotateController;

  @override
  void initState() {
    super.initState();
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );
    ref.listen<MusicPlayerState>(playerControllerProvider, (prev, next) {
      final prevSongId = prev?.currentSong?.id;
      if (next.currentSong?.id != prevSongId && next.currentSong != null) {
        _updateColor();
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (next.isPlaying) {
          if (!_rotateController.isAnimating) _rotateController.repeat();
        } else {
          if (_rotateController.isAnimating) _rotateController.stop();
        }
      });
    });
  }

  @override
  void dispose() {
    _rotateController.dispose();
    super.dispose();
  }

  Future<void> _updateColor() async {
    final playerState = ref.read(playerControllerProvider);
    final song = playerState.currentSong;
    if (song == null) return;

    if (_lastSongId == song.id) return;
    _lastSongId = song.id;
    _dominantColor = null;

    final uri = song.uri;
    if (uri == null) return;

    try {
      final image = FileImage(File(Uri.parse(uri.toString()).path));
      final palette = await PaletteGenerator.fromImageProvider(
        image,
        size: const Size(200, 200),
      );
      if (mounted) {
        setState(() {
          _dominantColor = palette.dominantColor?.color;
        });
      }
    } catch (e) {
      developer.log('Palette extraction error: $e', name: 'NowPlaying');
    }
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerControllerProvider);
    final song = playerState.currentSong;
    final isFav = ref.watch(favoritesProvider).contains(song?.id.toString());

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: () => context.pop(),
        ),
        title: const Text('En cours'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.lyrics_outlined),
            onPressed: () => context.push('/lyrics'),
          ),
          IconButton(
            icon: const Icon(Icons.equalizer),
            onPressed: () => context.push('/equalizer'),
          ),
        ],
      ),
      body: song == null
           ? const Center(child: Text('Aucune chanson en cours'))
          : _buildBody(context, ref, song, playerState, isFav),
    );
  }

  Widget _buildBody(BuildContext context, WidgetRef ref, SongModel song, MusicPlayerState ps, bool isFav) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = _dominantColor ?? colorScheme.surface;
    final fgColor = _dominantColor != null
        ? (ThemeData.estimateBrightnessForColor(_dominantColor!) == Brightness.dark ? Colors.white : Colors.black87)
        : colorScheme.onSurface;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            bgColor,
            bgColor.withAlpha(200),
            bgColor.withAlpha(100),
            colorScheme.surface,
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final artworkSize = constraints.maxWidth * 0.7;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),
                    // Artwork with rotation + glow
                    _buildArtwork(artworkSize, song, colorScheme),
                    const SizedBox(height: 32),
                    // Title + Artist
                    _buildSongInfo(context, song, fgColor),
                    const SizedBox(height: 16),
                    // Action buttons
                    _buildActions(context, ref, song, ps, fgColor, colorScheme, isFav),
                    const SizedBox(height: 16),
                    // Custom SeekBar
                    _CustomSeekBar(
                      position: ps.position,
                      duration: ps.duration,
                      activeColor: colorScheme.primary,
                      inactiveColor: fgColor.withAlpha(60),
                      onSeek: (pos) => ref.read(playerControllerProvider.notifier).seek(pos),
                    ),
                    const SizedBox(height: 12),
                    // Player controls
                    _buildControls(context, ref, ps, fgColor, colorScheme),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildArtwork(double size, SongModel song, ColorScheme scheme) {
    return Center(
      child: AnimatedBuilder(
        animation: _rotateController,
        builder: (context, child) {
          return Transform.rotate(
            angle: _rotateController.value * 2 * pi,
            child: child,
          );
        },
        child: Container(
          width: size + 16,
          height: size + 16,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                Colors.white.withAlpha(25),
                Colors.white.withAlpha(10),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: Colors.white.withAlpha(30), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: (_dominantColor ?? scheme.primary).withAlpha(100),
                blurRadius: 48,
                spreadRadius: 8,
              ),
              BoxShadow(
                color: (_dominantColor ?? scheme.primary).withAlpha(40),
                blurRadius: 80,
                spreadRadius: 16,
              ),
            ],
          ),
          child: ClipOval(
            child: QueryArtworkWidget(
              id: song.id,
              type: ArtworkType.AUDIO,
              artworkBorder: BorderRadius.circular(200),
              artworkHeight: size,
              artworkWidth: size,
              nullArtworkWidget: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [scheme.primaryContainer, scheme.secondaryContainer],
                  ),
                ),
                child: Icon(Icons.music_note, size: size * 0.4, color: scheme.onPrimaryContainer),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSongInfo(BuildContext context, SongModel song, Color fgColor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withAlpha(25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                song.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: fgColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                song.artist ?? 'Artiste inconnu',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: fgColor.withAlpha(180),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              if (song.album != null) ...[
                const SizedBox(height: 2),
                Text(
                  song.album!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: fgColor.withAlpha(130),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, WidgetRef ref, SongModel song, MusicPlayerState ps, Color fgColor, ColorScheme scheme, bool isFav) {
    return Semantics(
      label: 'Actions : ${isFav ? "Retirer des favoris" : "Ajouter aux favoris"}, Mélanger ${ps.shuffleEnabled ? "activé" : "désactivé"}, Répéter ${ps.loopMode != LoopMode.off ? "activé" : "désactivé"}, Ajouter à une playlist',
      child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ActionPill(
          icon: isFav ? Icons.favorite : Icons.favorite_border,
          color: isFav ? scheme.error : fgColor,
          onTap: () => ref.read(favoritesProvider.notifier).toggle(song.id.toString()),
        ),
        const SizedBox(width: 12),
        _ActionPill(
          icon: Icons.shuffle,
          color: ps.shuffleEnabled ? scheme.primary : fgColor,
          active: ps.shuffleEnabled,
          onTap: () => ref.read(playerControllerProvider.notifier).toggleShuffle(),
        ),
        const SizedBox(width: 12),
        _ActionPill(
          icon: _getLoopIcon(ps.loopMode),
          color: ps.loopMode != LoopMode.off ? scheme.primary : fgColor,
          active: ps.loopMode != LoopMode.off,
          onTap: () => ref.read(playerControllerProvider.notifier).toggleLoop(),
        ),
        const SizedBox(width: 12),
        _ActionPill(
          icon: Icons.playlist_add,
          color: fgColor,
          onTap: () => _showAddToPlaylist(context, ref, song),
        ),
      ],
    ),
    );
  }

  Widget _buildControls(BuildContext context, WidgetRef ref, MusicPlayerState ps, Color fgColor, ColorScheme scheme) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(12),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withAlpha(20)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Semantics(
                label: 'Chanson précédente',
                button: true,
                child: IconButton(
                iconSize: 36,
                icon: Icon(Icons.skip_previous, color: fgColor),
                onPressed: () => ref.read(playerControllerProvider.notifier).previous(),
              ),
              ),
              Semantics(
                label: ps.isPlaying ? 'Pause' : 'Lecture',
                button: true,
                child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.tertiary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: scheme.primary.withAlpha(100),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: IconButton(
                  iconSize: 44,
                  icon: Icon(ps.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
                  onPressed: () => ref.read(playerControllerProvider.notifier).togglePlayPause(),
                ),
              ),
              ),
              Semantics(
                label: 'Chanson suivante',
                button: true,
                child: IconButton(
                iconSize: 36,
                icon: Icon(Icons.skip_next, color: fgColor),
                onPressed: () => ref.read(playerControllerProvider.notifier).next(),
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddToPlaylist(BuildContext context, WidgetRef ref, SongModel song) {
    final playlists = ref.read(playlistsProvider);
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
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
                      Navigator.pop(context);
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

  IconData _getLoopIcon(LoopMode mode) {
    switch (mode) {
      case LoopMode.off:
        return Icons.repeat;
      case LoopMode.all:
        return Icons.repeat;
      case LoopMode.one:
        return Icons.repeat_one;
    }
  }
}

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool active;

  const _ActionPill({
    required this.icon,
    required this.color,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: active ? color.withAlpha(30) : Colors.white.withAlpha(15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? color.withAlpha(60) : Colors.white.withAlpha(20),
          ),
          boxShadow: [
            BoxShadow(
              color: active ? color.withAlpha(30) : Colors.black.withAlpha(10),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}

class _CustomSeekBar extends StatefulWidget {
  final Duration position;
  final Duration duration;
  final Color activeColor;
  final Color inactiveColor;
  final ValueChanged<Duration>? onSeek;

  const _CustomSeekBar({
    required this.position,
    required this.duration,
    required this.activeColor,
    required this.inactiveColor,
    this.onSeek,
  });

  @override
  State<_CustomSeekBar> createState() => _CustomSeekBarState();
}

class _CustomSeekBarState extends State<_CustomSeekBar> {
  double? _dragValue;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final value = _dragValue ??
        (widget.duration.inMilliseconds > 0
            ? widget.position.inMilliseconds / widget.duration.inMilliseconds
            : 0.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: widget.activeColor,
            inactiveTrackColor: widget.inactiveColor,
            thumbColor: widget.activeColor,
            overlayColor: widget.activeColor.withAlpha(30),
          ),
          child: Slider(
            value: value.clamp(0.0, 1.0),
            onChanged: (v) {
              if (!_dragging) _dragging = true;
              setState(() => _dragValue = v);
            },
            onChangeStart: (_) => _dragging = true,
            onChangeEnd: (v) {
              _dragging = false;
              setState(() => _dragValue = null);
              widget.onSeek?.call(Duration(milliseconds: (v * widget.duration.inMilliseconds).round()));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatDuration(widget.position), style: Theme.of(context).textTheme.bodySmall),
              Text(formatDuration(widget.duration), style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
