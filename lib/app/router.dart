import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/home/presentation/home_page.dart';
import '../features/library/presentation/library_page.dart';
import '../features/favorites/presentation/favorites_page.dart';
import '../features/playlists/presentation/playlists_page.dart';
import '../features/settings/presentation/settings_page.dart';
import '../features/player/presentation/now_playing_page.dart';
import '../features/search/presentation/search_page.dart';
import '../features/equalizer/presentation/equalizer_page.dart';
import '../features/catalog/presentation/catalog_page.dart';
import '../features/lyrics/presentation/lyrics_page.dart';
import '../features/stats/presentation/stats_page.dart';
import '../features/about/presentation/about_page.dart';
import '../features/player/presentation/widgets/mini_player.dart';
import '../features/library/presentation/artist_detail_page.dart';
import '../features/library/presentation/album_detail_page.dart';
import '../features/library/presentation/folder_detail_page.dart';
import '../features/playlists/presentation/playlist_detail_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

CustomTransitionPage<void> _slideUpTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        )),
        child: child,
      );
    },
  );
}

CustomTransitionPage<void> _slideFromRightTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final tween = Tween<Offset>(
        begin: const Offset(0.3, 0),
        end: Offset.zero,
      ).chain(CurveTween(curve: Curves.easeOutCubic));

      return SlideTransition(
        position: animation.drive(tween),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
          ),
          child: child,
        ),
      );
    },
  );
}

final routerProvider = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (_, s) => const HomePage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/library', builder: (_, s) => const LibraryPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/favorites', builder: (_, s) => const FavoritesPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/playlists', builder: (_, s) => const PlaylistsPage()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/settings', builder: (_, s) => const SettingsPage()),
        ]),
      ],
    ),
    GoRoute(
      path: '/now-playing',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) => _slideUpTransition(s, const NowPlayingPage()),
    ),
    GoRoute(
      path: '/search',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) => _slideFromRightTransition(s, const SearchPage()),
    ),
    GoRoute(
      path: '/equalizer',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) => _slideFromRightTransition(s, const EqualizerPage()),
    ),
    GoRoute(
      path: '/catalog',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) => _slideFromRightTransition(s, const CatalogPage()),
    ),
    GoRoute(
      path: '/lyrics',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) => _slideFromRightTransition(s, const LyricsPage()),
    ),
    GoRoute(
      path: '/stats',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) => _slideFromRightTransition(s, const StatsPage()),
    ),
    GoRoute(
      path: '/about',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) => _slideFromRightTransition(s, const AboutPage()),
    ),
    GoRoute(
      path: '/artist/:id',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) {
        final id = int.tryParse(s.pathParameters['id'] ?? '');
        return _slideFromRightTransition(
          s,
          id != null ? ArtistDetailPage(artistId: id) : const Scaffold(body: Center(child: Text('ID invalide'))),
        );
      },
    ),
    GoRoute(
      path: '/album/:id',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) {
        final id = int.tryParse(s.pathParameters['id'] ?? '');
        return _slideFromRightTransition(
          s,
          id != null ? AlbumDetailPage(albumId: id) : const Scaffold(body: Center(child: Text('ID invalide'))),
        );
      },
    ),
    GoRoute(
      path: '/playlist/:id',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) => _slideFromRightTransition(
        s,
        PlaylistDetailPage(playlistId: s.pathParameters['id']!),
      ),
    ),
    GoRoute(
      path: '/folder',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (_, s) => _slideFromRightTransition(
        s,
        FolderDetailPage(folderPath: s.uri.queryParameters['path'] ?? ''),
      ),
    ),
  ],
);

class ScaffoldWithNavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) {
              navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
              NavigationDestination(icon: Icon(Icons.library_music_outlined), selectedIcon: Icon(Icons.library_music), label: 'Bibliothèque'),
              NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Favoris'),
              NavigationDestination(icon: Icon(Icons.queue_music_outlined), selectedIcon: Icon(Icons.queue_music), label: 'Playlists'),
              NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Paramètres'),
            ],
          ),
        ],
      ),
    );
  }
}
