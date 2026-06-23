import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../library/application/library_controller.dart';
import '../../player/application/player_controller.dart' as pc;
import '../../../core/storage/local_storage.dart';
import '../../library/presentation/widgets/song_context_menu.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _staggerController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // 4 sections: hero, recently added, recently played, quick actions
    _fadeAnimations = List.generate(4, (i) {
      final start = (i * 0.15).clamp(0.0, 1.0);
      final end = (start + 0.4).clamp(0.0, 1.0);
      return CurvedAnimation(
        parent: _staggerController,
        curve: Interval(start, end, curve: Curves.easeOut),
      );
    });
    _slideAnimations = List.generate(4, (i) {
      final start = (i * 0.15).clamp(0.0, 1.0);
      final end = (start + 0.4).clamp(0.0, 1.0);
      return Tween<Offset>(
        begin: const Offset(0, 0.15),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _staggerController,
        curve: Interval(start, end, curve: Curves.easeOut),
      ));
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(libraryControllerProvider.notifier).loadSongs().then((_) {
        if (mounted) _staggerController.forward();
      });
    });
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lib = ref.watch(libraryControllerProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ManKas Music'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: lib.status == LibraryStatus.loading
          ? _buildShimmer(context)
          : RefreshIndicator(
              onRefresh: () => ref.read(libraryControllerProvider.notifier).loadSongs(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
            _animatedSection(0, _buildHeroCard(context, lib.songs.length, colorScheme)),
                    const SizedBox(height: 24),
                    _animatedSection(1, _sectionBlock('Ajoutés récemment', _buildSongRow(context, lib.songs.take(5).toList()))),
                    const SizedBox(height: 24),
                    _animatedSection(2, _sectionBlock('Écoutés récemment', _buildRecentlyPlayed(context))),
                    const SizedBox(height: 24),
                    _animatedSection(3, _sectionBlock('Actions rapides', _buildQuickActions(context, lib.songs))),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }

  Widget _animatedSection(int index, Widget child) {
    return AnimatedBuilder(
      animation: _fadeAnimations[index],
      builder: (context, _) {
        return FadeTransition(
          opacity: _fadeAnimations[index],
          child: SlideTransition(
            position: _slideAnimations[index],
            child: child,
          ),
        );
      },
    );
  }

  Widget _sectionBlock(String title, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(title),
        const SizedBox(height: 8),
        content,
      ],
    );
  }

  Widget _buildShimmer(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero shimmer
        Container(
          height: 160,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                scheme.surfaceContainerHighest,
                scheme.surfaceContainerHigh,
                scheme.surfaceContainerHighest,
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Title shimmer
        _shimmerBar(context, width: 160, height: 20),
        const SizedBox(height: 12),
        // Song rows shimmer
        ...List.generate(5, (i) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              _shimmerCircle(context, 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmerBar(context, width: double.infinity, height: 14),
                    const SizedBox(height: 6),
                    _shimmerBar(context, width: 120, height: 12),
                  ],
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _shimmerBar(BuildContext context, {double width = double.infinity, required double height}) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withAlpha(150),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }

  Widget _shimmerCircle(BuildContext context, double size) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withAlpha(150),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, int count, ColorScheme scheme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, scheme.tertiary],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withAlpha(60),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count chansons',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'dans votre bibliothèque',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: scheme.onPrimary.withAlpha(200),
                ),
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: () {
              final songs = ref.read(libraryControllerProvider).songs;
              if (songs.isNotEmpty) {
                ref.read(pc.playerControllerProvider.notifier).loadAndPlay(songs, 0);
              }
            },
            icon: const Icon(Icons.shuffle),
            label: const Text('Lecture aléatoire'),
            style: FilledButton.styleFrom(
              backgroundColor: scheme.onPrimary.withAlpha(30),
              foregroundColor: scheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildSongRow(BuildContext context, List<SongModel> songs) {
    if (songs.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('Aucune chanson')),
        ),
      );
    }
    return Column(
      children: songs.asMap().entries.map((entry) {
        final song = entry.value;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: QueryArtworkWidget(
            id: song.id,
            type: ArtworkType.AUDIO,
            size: 48,
            artworkBorder: BorderRadius.circular(8),
            nullArtworkWidget: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.music_note),
            ),
          ),
          title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(song.artist ?? 'Artiste inconnu', maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: IconButton(
            icon: const Icon(Icons.more_vert, size: 20),
            onPressed: () {
              final allSongs = ref.read(libraryControllerProvider).songs;
              final idx = allSongs.indexWhere((s) => s.id == song.id);
              SongContextMenu.show(context, ref, song, allSongs, idx >= 0 ? idx : 0);
            },
          ),
          onTap: () {
            final songs = ref.read(libraryControllerProvider).songs;
            final idx = songs.indexWhere((s) => s.id == song.id);
            if (idx >= 0) {
              ref.read(pc.playerControllerProvider.notifier).loadAndPlay(songs, idx);
            }
          },
        );
      }).toList(),
    );
  }

  Widget _buildRecentlyPlayed(BuildContext context) {
    final recentIds = localStorage.recentlyPlayed;
    final allSongs = ref.watch(libraryControllerProvider).songs;
    final recentSongs = recentIds
        .map((id) => allSongs.where((s) => s.id.toString() == id).firstOrNull)
        .whereType<SongModel>()
        .take(5)
        .toList();

    if (recentSongs.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('Aucune chanson récente')),
        ),
      );
    }
    return _buildSongRow(context, recentSongs);
  }

  Widget _buildQuickActions(BuildContext context, List<SongModel> songs) {
    return Row(
      children: [
        Expanded(
          child: _actionCard(
            context,
            icon: Icons.shuffle,
            label: 'Tout mélanger',
            onTap: () {
              if (songs.isNotEmpty) {
                ref.read(pc.playerControllerProvider.notifier).loadAndPlay(songs, 0);
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionCard(
            context,
            icon: Icons.library_music,
            label: 'Bibliothèque',
            onTap: () => context.go('/library'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionCard(
            context,
            icon: Icons.explore,
            label: 'Catalogue',
            onTap: () => context.push('/catalog'),
          ),
        ),
      ],
    );
  }

  Widget _actionCard(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
          child: Column(
            children: [
              Icon(icon, size: 28, color: scheme.primary),
              const SizedBox(height: 8),
              Text(label, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
